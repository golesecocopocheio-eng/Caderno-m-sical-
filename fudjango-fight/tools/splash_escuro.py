#!/usr/bin/env python3
"""Tira a tela branca do Android ao abrir o jogo (pedido do Sanka, ficha de 27/12).

Antes do Godot mostrar a imagem de carregamento (boot splash, fundo escuro), o próprio Android mostra
a sua tela de abertura com o ícone. O modelo de exportação do Godot 4.5.1 não dá cor a essa tela:
  - Android 12 ou mais novo: android:windowSplashScreenBackground aponta para uma imagem
    (@mipmap/icon_background), que o sistema não aceita como cor, e cai no fundo do tema;
  - Android 7 a 11: a tela de abertura usa o fundo do tema (?android:windowBackground).
Com o celular no modo claro esse fundo é BRANCO.

Este script troca, dentro do resources.arsc do APK exportado (ainda sem assinatura), esses valores
pela mesma cor escura do boot splash (project.godot: boot_splash/bg_color). Só muda valores no lugar
(mesmo tamanho): nada de arquivos, ordem ou alinhamento do zip muda, só o CRC do resources.arsc.
O pacote, a versão e a chave continuam iguais, então o APK oficial instala por cima sem perder nada.

Uso: python3 tools/splash_escuro.py jogo-sem-assinatura.apk [RRGGBB]
"""
import re
import struct
import sys
import zlib
import zipfile

# atributos do Android e do androidx.core.splashscreen
ANDROID_SPLASH_BG = 0x0101062C        # android:windowSplashScreenBackground (Android 12+)
ESTILOS = ("GodotAppSplashTheme", "Theme.SplashScreen")
ATTR_COMPAT = "windowSplashScreenBackground"   # app:windowSplashScreenBackground (Android 7 a 11)
TYPE_REF, TYPE_ATTR, TYPE_ARGB8 = 0x01, 0x02, 0x1C


def cor_do_projeto(pasta="."):
    try:
        t = open(f"{pasta}/project.godot", encoding="utf-8").read()
        m = re.search(r"^boot_splash/bg_color=Color\(([^)]*)\)", t, re.M)
        r, g, b = (max(0, min(255, round(float(x) * 255))) for x in m.group(1).split(",")[:3])
        return 0xFF000000 | (r << 16) | (g << 8) | b
    except Exception:
        return 0xFF1A0A03


def pool(buf, off):
    """lê um ResStringPool; devolve a lista de textos"""
    _t, hs, _sz, n, _st, flags, s_start, _ = struct.unpack_from("<HHIIIIII", buf, off)
    utf8 = flags & 0x100
    offs = struct.unpack_from(f"<{n}I", buf, off + hs)
    out = []
    for o in offs:
        p = off + s_start + o
        if utf8:
            ln = buf[p]; p += 1
            if ln & 0x80: p += 1
            ln = buf[p]; p += 1
            if ln & 0x80: ln = ((ln & 0x7F) << 8) | buf[p]; p += 1
            out.append(bytes(buf[p:p + ln]).decode("utf-8", "replace"))
        else:
            ln = struct.unpack_from("<H", buf, p)[0]; p += 2
            if ln & 0x8000: ln = ((ln & 0x7FFF) << 16) | struct.unpack_from("<H", buf, p)[0]; p += 2
            out.append(bytes(buf[p:p + ln * 2]).decode("utf-16le", "replace"))
    return out


def corrigir_arsc(arsc: bytearray, cor: int) -> list:
    feitos = []
    _t, hs, total, npk = struct.unpack_from("<HHII", arsc, 0)
    off = hs
    while off < total:
        ctype, chs, csz = struct.unpack_from("<HHI", arsc, off)
        if ctype == 0x0200:   # pacote
            pid = struct.unpack_from("<I", arsc, off + 8)[0]
            type_str_off, _lt, key_str_off, _lk = struct.unpack_from("<IIII", arsc, off + 268)
            tipos = pool(arsc, off + type_str_off)
            chaves = pool(arsc, off + key_str_off)
            # ids dos atributos do app (tipo "attr") e dos estilos, para achar pelo nome
            attr_ids, entradas = {}, []
            p = off + chs
            while p < off + csz:
                t2, h2, s2 = struct.unpack_from("<HHI", arsc, p)
                if t2 == 0x0201:   # ResTable_type
                    tid, flags, _r, count, start = struct.unpack_from("<BBHII", arsc, p + 8)
                    nome_tipo = tipos[tid - 1]
                    if flags & 0x01:   # esparso: (índice u16, offset/4 u16)
                        pares = [struct.unpack_from("<HH", arsc, p + h2 + 4 * i) for i in range(count)]
                        lista = [(i, o * 4) for i, o in pares]
                    elif flags & 0x02:  # offsets de 16 bits
                        lista = [(i, o * 4) for i, o in enumerate(struct.unpack_from(f"<{count}H", arsc, p + h2)) if o != 0xFFFF]
                    else:
                        lista = [(i, o) for i, o in enumerate(struct.unpack_from(f"<{count}I", arsc, p + h2)) if o != 0xFFFFFFFF]
                    for idx, eo in lista:
                        e = p + start + eo
                        esz, ef, key = struct.unpack_from("<HHI", arsc, e)
                        rid = (pid << 24) | (tid << 16) | idx
                        if nome_tipo == "attr":
                            attr_ids[chaves[key]] = rid
                        if nome_tipo == "style" and ef & 0x0001 and chaves[key] in ESTILOS:
                            entradas.append((chaves[key], e, esz))
                p += s2
            compat = attr_ids.get(ATTR_COMPAT)
            for nome, e, esz in entradas:
                _parent, n = struct.unpack_from("<II", arsc, e + 8)
                m = e + esz
                for i in range(n):
                    nm = struct.unpack_from("<I", arsc, m + 12 * i)[0]
                    vt = m + 12 * i + 4           # Res_value: size u16, res0 u8, dataType u8, data u32
                    vsz, _z, dtype, data = struct.unpack_from("<HBBI", arsc, vt)
                    if nm in (ANDROID_SPLASH_BG, compat) and vsz == 8 and dtype in (TYPE_REF, TYPE_ATTR):
                        struct.pack_into("<HBBI", arsc, vt, 8, 0, TYPE_ARGB8, cor)
                        feitos.append(f"{nome}: {'android:' if nm == ANDROID_SPLASH_BG else 'app:'}windowSplashScreenBackground")
        off += csz
    return feitos


def corrigir_apk(caminho: str, cor: int) -> list:
    with zipfile.ZipFile(caminho) as z:
        info = z.getinfo("resources.arsc")
        cd_info = [i for i in z.infolist()]
    if info.compress_type != zipfile.ZIP_STORED:
        raise SystemExit("resources.arsc comprimido: esperado guardado sem compressão (Android 11+)")
    f = open(caminho, "r+b")
    f.seek(info.header_offset)
    lh = f.read(30)
    if lh[:4] != b"PK\x03\x04":
        raise SystemExit("cabeçalho local do zip não encontrado")
    nlen, xlen = struct.unpack_from("<HH", lh, 26)
    dados_off = info.header_offset + 30 + nlen + xlen
    f.seek(dados_off)
    arsc = bytearray(f.read(info.file_size))
    if zlib.crc32(arsc) & 0xFFFFFFFF != info.CRC:
        raise SystemExit("CRC do resources.arsc não confere antes da troca")
    feitos = corrigir_arsc(arsc, cor)
    if not feitos:
        raise SystemExit("nenhum valor da tela de abertura encontrado (o modelo do Godot mudou?)")
    crc = zlib.crc32(arsc) & 0xFFFFFFFF
    f.seek(dados_off); f.write(arsc)
    f.seek(info.header_offset + 14); f.write(struct.pack("<I", crc))
    # CRC no diretório central
    f.seek(0, 2); fim = f.tell()
    f.seek(max(0, fim - 65558)); cauda = f.read()
    e = cauda.rfind(b"PK\x05\x06")
    cd_size, cd_off = struct.unpack_from("<II", cauda, e + 12)
    f.seek(cd_off); cd = bytearray(f.read(cd_size))
    p, achou = 0, False
    while p < len(cd):
        n, x, c = struct.unpack_from("<HHH", cd, p + 28)
        nome = bytes(cd[p + 46:p + 46 + n]).decode("utf-8", "replace")
        if nome == "resources.arsc":
            struct.pack_into("<I", cd, p + 16, crc); achou = True
        p += 46 + n + x + c
    if not achou:
        raise SystemExit("resources.arsc não está no diretório central")
    f.seek(cd_off); f.write(cd); f.close()
    with zipfile.ZipFile(caminho) as z:
        if z.testzip() is not None:
            raise SystemExit("zip estragado depois da troca")
    return feitos


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    cor = int("FF" + sys.argv[2], 16) if len(sys.argv) > 2 else cor_do_projeto()
    for linha in corrigir_apk(sys.argv[1], cor):
        print(f"tela de abertura escura (#{cor & 0xFFFFFF:06X}):", linha)
