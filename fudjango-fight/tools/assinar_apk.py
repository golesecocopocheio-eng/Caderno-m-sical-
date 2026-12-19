#!/usr/bin/env python3
"""Assina um APK com o Esquema de Assinatura APK v2 (Android 7.0+), sem precisar do Android SDK.

Uso:  python3 tools/assinar_apk.py entrada.apk saida.apk caminho/da/chave.keystore [alias]
A senha é pedida na hora (ou vem da variável de ambiente FUDJANGO_KEY_PASS).
A chave NÃO fica no repositório: guarde o arquivo .keystore e a senha fora dele.

O Godot exporta o APK já alinhado e sem assinatura (package/signed=false); este script
acrescenta o bloco de assinatura v2 entre os arquivos e o diretório central do zip.
Usar sempre a MESMA chave faz cada versão nova instalar por cima da anterior sem perder nada.
"""
import getpass
import hashlib
import os
import struct
import sys

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import padding
from cryptography.hazmat.primitives.serialization import pkcs12

APK_SIG_BLOCK_MAGIC = b"APK Sig Block 42"
V2_BLOCK_ID = 0x7109871A
RSA_PKCS1_SHA256 = 0x0103
CHUNK = 1024 * 1024


def lp(b: bytes) -> bytes:
    """valor com tamanho (uint32) na frente"""
    return struct.pack("<I", len(b)) + b


def find_eocd(data: bytes) -> int:
    for i in range(len(data) - 22, max(-1, len(data) - 22 - 65536), -1):
        if data[i:i + 4] == b"PK\x05\x06":
            return i
    raise ValueError("fim do zip (EOCD) não encontrado")


def chunk_digest(sections) -> bytes:
    digests = []
    for sec in sections:
        for off in range(0, len(sec), CHUNK):
            part = sec[off:off + CHUNK]
            digests.append(hashlib.sha256(b"\xa5" + struct.pack("<I", len(part)) + part).digest())
    return hashlib.sha256(b"\x5a" + struct.pack("<I", len(digests)) + b"".join(digests)).digest()


def sign(src: str, dst: str, ks: str, pwd: str, alias: str = "fudjango") -> None:
    data = open(src, "rb").read()
    eocd = find_eocd(data)
    cd_size, cd_off = struct.unpack("<II", data[eocd + 12:eocd + 20])
    if data[cd_off - 16:cd_off] == APK_SIG_BLOCK_MAGIC:
        raise ValueError("o APK já está assinado")
    entries = data[:cd_off]
    central = data[cd_off:cd_off + cd_size]
    eocd_b = bytearray(data[eocd:])

    key, cert, _ = pkcs12.load_key_and_certificates(open(ks, "rb").read(), pwd.encode())
    cert_der = cert.public_bytes(serialization.Encoding.DER)
    pub_der = key.public_key().public_bytes(serialization.Encoding.DER, serialization.PublicFormat.SubjectPublicKeyInfo)

    # o resumo usa o EOCD apontando para onde o diretório central estava (início do bloco)
    digest = chunk_digest([entries, central, bytes(eocd_b)])
    digests = lp(lp(struct.pack("<I", RSA_PKCS1_SHA256) + lp(digest)))
    certs = lp(lp(cert_der))
    signed_data = digests + certs + lp(b"")
    signature = key.sign(signed_data, padding.PKCS1v15(), hashes.SHA256())
    signer = lp(signed_data) + lp(lp(struct.pack("<I", RSA_PKCS1_SHA256) + lp(signature))) + lp(pub_der)
    v2 = lp(lp(signer))

    pair = struct.pack("<Q", 4 + len(v2)) + struct.pack("<I", V2_BLOCK_ID) + v2
    size = len(pair) + 8 + 16
    block = struct.pack("<Q", size) + pair + struct.pack("<Q", size) + APK_SIG_BLOCK_MAGIC

    new_cd_off = len(entries) + len(block)
    eocd_b[16:20] = struct.pack("<I", new_cd_off)
    open(dst, "wb").write(entries + block + central + bytes(eocd_b))
    print("assinado:", dst, "certificado SHA-256:", hashlib.sha256(cert_der).hexdigest())


if __name__ == "__main__":
    a = sys.argv[1:]
    if len(a) < 3:
        sys.exit(__doc__)
    pwd = os.environ.get("FUDJANGO_KEY_PASS") or getpass.getpass("Senha da chave: ")
    sign(a[0], a[1], a[2], pwd, a[3] if len(a) > 3 else "fudjango")
