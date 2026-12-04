// Motor de gravação do Clan Music Studio: captura do microfone com Oboe (AAudio/OpenSL) e gravação em WAV PCM 16 bits.
// A função de áudio (callback) só copia amostras para um anel; uma thread separada grava no arquivo.
#include <jni.h>
#include <oboe/Oboe.h>
#include <android/log.h>
#include <atomic>
#include <thread>
#include <cstdio>
#include <cstring>
#include <cstdint>
#include <cmath>
#include <memory>
#include <chrono>
#include <string>

#define TAG "MotorAudio"
#define LOG(...) __android_log_print(ANDROID_LOG_INFO, TAG, __VA_ARGS__)

namespace {
constexpr uint32_t ANEL = 1u << 19;  // amostras no anel (cerca de 11 s a 48 kHz)
int16_t anel[ANEL];
std::atomic<uint64_t> escr{0}, leit{0};
std::atomic<bool> pausado{false}, erro{false}, rodando{false};
std::atomic<int> picoAcc{0};
std::atomic<uint64_t> somaAcc{0}, contAcc{0}, perdidos{0}, totalQuadros{0};
std::shared_ptr<oboe::AudioStream> fluxo;
std::thread escritor;
FILE* arq = nullptr;
int taxa = 48000;
std::string infoTxt = "{}";

void cabecalho(FILE* f, uint32_t dados) {
  uint8_t h[44]; uint32_t br = (uint32_t)taxa * 2, riff = 36 + dados;
  memcpy(h, "RIFF", 4); memcpy(h + 4, &riff, 4); memcpy(h + 8, "WAVEfmt ", 8);
  uint32_t fmt = 16; memcpy(h + 16, &fmt, 4); uint16_t pcm = 1, ch = 1, bits = 16, al = 2;
  memcpy(h + 20, &pcm, 2); memcpy(h + 22, &ch, 2); uint32_t sr = (uint32_t)taxa; memcpy(h + 24, &sr, 4); memcpy(h + 28, &br, 4);
  memcpy(h + 32, &al, 2); memcpy(h + 34, &bits, 2); memcpy(h + 36, "data", 4); memcpy(h + 40, &dados, 4);
  fseek(f, 0, SEEK_SET); fwrite(h, 1, 44, f); fseek(f, 0, SEEK_END);
}

class Cb : public oboe::AudioStreamDataCallback, public oboe::AudioStreamErrorCallback {
 public:
  oboe::DataCallbackResult onAudioReady(oboe::AudioStream*, void* dados, int32_t n) override {
    const int16_t* s = static_cast<const int16_t*>(dados);
    int pico = 0; uint64_t soma = 0;
    for (int32_t i = 0; i < n; i++) { int v = s[i] < 0 ? -(int)s[i] : s[i]; if (v > pico) pico = v; soma += (uint64_t)v * v; }
    int atual = picoAcc.load(std::memory_order_relaxed); while (pico > atual && !picoAcc.compare_exchange_weak(atual, pico)) {}
    somaAcc.fetch_add(soma, std::memory_order_relaxed); contAcc.fetch_add(n, std::memory_order_relaxed);
    if (pausado.load(std::memory_order_relaxed)) return oboe::DataCallbackResult::Continue;
    uint64_t w = escr.load(std::memory_order_relaxed), r = leit.load(std::memory_order_acquire);
    if (w + n - r > ANEL) { perdidos.fetch_add(n, std::memory_order_relaxed); return oboe::DataCallbackResult::Continue; }
    for (int32_t i = 0; i < n; i++) anel[(w + i) & (ANEL - 1)] = s[i];
    escr.store(w + n, std::memory_order_release); totalQuadros.fetch_add(n, std::memory_order_relaxed);
    return oboe::DataCallbackResult::Continue;
  }
  void onErrorAfterClose(oboe::AudioStream*, oboe::Result r) override { LOG("erro do fluxo: %s", oboe::convertToText(r)); erro.store(true); }
};
std::shared_ptr<Cb> cb;

void laco() {
  uint64_t gravados = 0, ultimoCab = 0; int16_t tmp[4096];
  auto drena = [&]() {
    while (true) {
      uint64_t w = escr.load(std::memory_order_acquire), r = leit.load(std::memory_order_relaxed); if (w == r) break;
      uint64_t n = w - r; if (n > 4096) n = 4096;
      for (uint64_t i = 0; i < n; i++) tmp[i] = anel[(r + i) & (ANEL - 1)];
      fwrite(tmp, 2, n, arq); gravados += n; leit.store(r + n, std::memory_order_release);
    }
  };
  while (rodando.load()) {
    drena();
    if (gravados - ultimoCab > (uint64_t)taxa) { cabecalho(arq, (uint32_t)(gravados * 2)); fflush(arq); ultimoCab = gravados; }
    std::this_thread::sleep_for(std::chrono::milliseconds(15));
  }
  drena(); cabecalho(arq, (uint32_t)(gravados * 2)); fflush(arq);
}

std::string montaInfo() {
  if (!fluxo) return "{}"; char b[512];
  snprintf(b, sizeof b, "{\"taxa\":%d,\"quadrosPorRajada\":%d,\"buffer\":%d,\"exclusivo\":%s,\"baixaLatencia\":%s,\"preset\":%d,\"api\":\"%s\"}",
    fluxo->getSampleRate(), fluxo->getFramesPerBurst(), fluxo->getBufferSizeInFrames(),
    fluxo->getSharingMode() == oboe::SharingMode::Exclusive ? "true" : "false",
    fluxo->getPerformanceMode() == oboe::PerformanceMode::LowLatency ? "true" : "false",
    (int)fluxo->getInputPreset(), fluxo->getAudioApi() == oboe::AudioApi::AAudio ? "AAudio" : "OpenSLES");
  return b;
}
}  // namespace

extern "C" {
JNIEXPORT jboolean JNICALL Java_br_bar_clanmusicstudio_MotorGravador_abrir(JNIEnv* env, jclass, jstring caminho) {
  if (rodando.load() || fluxo) return JNI_FALSE;
  const char* c = env->GetStringUTFChars(caminho, nullptr); std::string cam(c); env->ReleaseStringUTFChars(caminho, c);
  cb = std::make_shared<Cb>();
  struct Tent { oboe::SharingMode sh; oboe::InputPreset ip; };
  const Tent tents[] = { {oboe::SharingMode::Exclusive, oboe::InputPreset::Unprocessed}, {oboe::SharingMode::Shared, oboe::InputPreset::Unprocessed}, {oboe::SharingMode::Shared, oboe::InputPreset::Generic} };
  oboe::Result res = oboe::Result::ErrorInternal;
  for (const auto& t : tents) {
    oboe::AudioStreamBuilder b;
    b.setDirection(oboe::Direction::Input)->setFormat(oboe::AudioFormat::I16)->setChannelCount(oboe::ChannelCount::Mono)
      ->setPerformanceMode(oboe::PerformanceMode::LowLatency)->setSharingMode(t.sh)->setInputPreset(t.ip)
      ->setDataCallback(cb)->setErrorCallback(cb);
    res = b.openStream(fluxo); if (res == oboe::Result::OK) break; fluxo.reset();
  }
  if (res != oboe::Result::OK) { LOG("não abriu o microfone: %s", oboe::convertToText(res)); return JNI_FALSE; }
  taxa = fluxo->getSampleRate(); infoTxt = montaInfo();
  arq = fopen(cam.c_str(), "wb+"); if (!arq) { fluxo->close(); fluxo.reset(); return JNI_FALSE; }
  cabecalho(arq, 0);
  escr = 0; leit = 0; pausado = false; erro = false; picoAcc = 0; somaAcc = 0; contAcc = 0; perdidos = 0; totalQuadros = 0; rodando = true;
  escritor = std::thread(laco);
  res = fluxo->requestStart();
  if (res != oboe::Result::OK) { rodando = false; if (escritor.joinable()) escritor.join(); fclose(arq); arq = nullptr; fluxo->close(); fluxo.reset(); return JNI_FALSE; }
  infoTxt = montaInfo(); return JNI_TRUE;
}
JNIEXPORT void JNICALL Java_br_bar_clanmusicstudio_MotorGravador_pausar(JNIEnv*, jclass, jboolean p) { pausado = p == JNI_TRUE; }
JNIEXPORT jfloatArray JNICALL Java_br_bar_clanmusicstudio_MotorGravador_nivel(JNIEnv* env, jclass) {
  int pico = picoAcc.exchange(0); uint64_t soma = somaAcc.exchange(0), n = contAcc.exchange(0);
  float v[4] = { pico / 32768.0f, n ? (float)std::sqrt((double)soma / (double)n) / 32768.0f : 0.f, (float)totalQuadros.load() / (float)taxa, erro.load() ? 1.f : 0.f };
  jfloatArray a = env->NewFloatArray(4); env->SetFloatArrayRegion(a, 0, 4, v); return a;
}
JNIEXPORT jstring JNICALL Java_br_bar_clanmusicstudio_MotorGravador_info(JNIEnv* env, jclass) { return env->NewStringUTF(infoTxt.c_str()); }
JNIEXPORT jlongArray JNICALL Java_br_bar_clanmusicstudio_MotorGravador_parar(JNIEnv* env, jclass) {
  jlong v[3] = {0, 0, 0};
  if (fluxo) { fluxo->requestStop(); fluxo->close(); }
  rodando = false; if (escritor.joinable()) escritor.join();
  v[0] = (jlong)totalQuadros.load(); v[1] = (jlong)taxa; v[2] = (jlong)perdidos.load();
  if (arq) { fclose(arq); arq = nullptr; }
  fluxo.reset(); cb.reset();
  jlongArray a = env->NewLongArray(3); env->SetLongArrayRegion(a, 0, 3, v); return a;
}
}
