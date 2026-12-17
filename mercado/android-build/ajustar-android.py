"""Ajustes do projeto Android gerado pelo Capacitor (rodado pelo workflow depois de `cap add android`).

- Abertura sem tela branca: fundo verde-escuro (#0B3D2E) na tela de abertura do Android 12+.
- Câmera: declara a intenção IMAGE_CAPTURE em <queries> (Android 11+), para as fotos de
  produto, nota fiscal e prateleira abrirem direto a câmera.
- Leitor de código de barras do Google (ML Kit): baixa o módulo junto com o app.
- Só processadores de celular (ARM), para o APK ficar menor.
"""
import re, shutil
from pathlib import Path

res = Path('android/app/src/main/res')
(res / 'drawable-nodpi').mkdir(exist_ok=True)
shutil.copy('assets/splash-icone.png', res / 'drawable-nodpi' / 'splash_icone.png')
(res / 'values' / 'mercado_cores.xml').write_text(
    '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="mercadoFundo">#0B3D2E</color>\n</resources>\n', encoding='utf-8')

estilos = res / 'values' / 'styles.xml'
s = estilos.read_text(encoding='utf-8')
lancamento = '''    <style name="AppTheme.NoActionBarLaunch" parent="Theme.SplashScreen">
        <item name="android:background">@drawable/splash</item>
        <item name="windowSplashScreenBackground">@color/mercadoFundo</item>
        <item name="windowSplashScreenAnimatedIcon">@drawable/splash_icone</item>
        <item name="postSplashScreenTheme">@style/AppTheme.NoActionBar</item>
        <item name="android:windowBackground">@color/mercadoFundo</item>
    </style>'''
s, n = re.subn(r'    <style name="AppTheme\.NoActionBarLaunch".*?</style>', lancamento, s, flags=re.S)
assert n == 1, 'estilo de abertura não encontrado'
s, n = re.subn(r'(<style name="AppTheme\.NoActionBar" parent="[^"]+">)', r'\1\n        <item name="android:windowBackground">@color/mercadoFundo</item>', s)
assert n == 1, 'estilo principal não encontrado'
estilos.write_text(s, encoding='utf-8')

manif = Path('android/app/src/main/AndroidManifest.xml')
m = manif.read_text(encoding='utf-8')
if 'IMAGE_CAPTURE' not in m:
    m = m.replace('</manifest>', '    <queries>\n        <intent>\n            <action android:name="android.media.action.IMAGE_CAPTURE" />\n        </intent>\n    </queries>\n</manifest>')
if 'com.google.mlkit.vision.DEPENDENCIES' not in m:
    m = m.replace('</application>', '        <meta-data android:name="com.google.mlkit.vision.DEPENDENCIES" android:value="barcode_ui" />\n    </application>', 1)
manif.write_text(m, encoding='utf-8')

gradle = Path('android/app/build.gradle')
g = gradle.read_text(encoding='utf-8')
if 'abiFilters' not in g:
    g, n = re.subn(r'(defaultConfig\s*\{)', r"\1\n        ndk { abiFilters 'arm64-v8a', 'armeabi-v7a' }", g, count=1)
    assert n == 1, 'defaultConfig não encontrado'
    gradle.write_text(g, encoding='utf-8')
print('ajustes do Android aplicados')
