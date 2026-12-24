#!/usr/bin/env python3
"""Confere a assinatura v2 de um APK do FUDJANGO, sem precisar do Android SDK.

Uso:  python3 tools/conferir_assinatura.py arquivo.apk [sha256-esperado-do-certificado]

Confere três coisas:
  1. o resumo (digest) do conteúdo do APK bate com o que está assinado;
  2. a assinatura RSA confere com a chave pública do certificado;
  3. se for passado, o SHA-256 do certificado é o esperado (o oficial do jogo),
     o que garante que a versão nova instala por cima da antiga sem perder nada.
Sai com código 1 se qualquer conferência falhar.
"""
import hashlib
import struct
import sys

from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import padding

APK_SIG_BLOCK_MAGIC = b"APK Sig Block 42"
V2_BLOCK_ID = 0x7109871A
RSA_PKCS1_SHA256 = 0x0103
CHUNK = 1024 * 1024


def falha(msg: str) -> None:
    print("ERRO:", msg)
    sys.exit(1)


def ler_lp(buf: bytes, pos: int):
    """lê um valor com tamanho (uint32) na frente; devolve (valor, nova posição)"""
    (n,) = struct.unpack_from("<I", buf, pos)
    ini = pos + 4
    if ini + n > len(buf):
        falha("bloco de assinatura corrompido")
    return buf[ini:ini + n], ini + n


def ler_sequencia(buf: bytes):
    itens, pos = [], 0
    while pos < len(buf):
        item, pos = ler_lp(buf, pos)
        itens.append(item)
    return itens


def find_eocd(data: bytes) -> int:
    for i in range(len(data) - 22, max(-1, len(data) - 22 - 65536), -1):
        if data[i:i + 4] == b"PK\x05\x06":
            return i
    falha("fim do zip (EOCD) não encontrado")


def chunk_digest(sections) -> bytes:
    digests = []
    for sec in sections:
        for off in range(0, len(sec), CHUNK):
            part = sec[off:off + CHUNK]
            digests.append(hashlib.sha256(b"\xa5" + struct.pack("<I", len(part)) + part).digest())
    return hashlib.sha256(b"\x5a" + struct.pack("<I", len(digests)) + b"".join(digests)).digest()


def conferir(caminho: str, esperado: str = "") -> str:
    data = open(caminho, "rb").read()
    eocd = find_eocd(data)
    cd_size, cd_off = struct.unpack("<II", data[eocd + 12:eocd + 20])
    if data[cd_off - 16:cd_off] != APK_SIG_BLOCK_MAGIC:
        falha("o APK não tem bloco de assinatura v2 (está sem assinatura)")
    (size_fim,) = struct.unpack("<Q", data[cd_off - 24:cd_off - 16])
    bloco_ini = cd_off - size_fim - 8
    (size_ini,) = struct.unpack("<Q", data[bloco_ini:bloco_ini + 8])
    if size_ini != size_fim:
        falha("bloco de assinatura com tamanhos diferentes no início e no fim")

    # pares id/valor dentro do bloco
    pares, pos, fim = {}, bloco_ini + 8, cd_off - 24
    while pos < fim:
        (n,) = struct.unpack("<Q", data[pos:pos + 8])
        (pid,) = struct.unpack("<I", data[pos + 8:pos + 12])
        pares[pid] = data[pos + 12:pos + 8 + n]
        pos += 8 + n
    if V2_BLOCK_ID not in pares:
        falha("o bloco de assinatura não tem a assinatura v2")

    signers = ler_sequencia(ler_lp(pares[V2_BLOCK_ID], 0)[0])
    if len(signers) != 1:
        falha(f"esperava 1 assinante, achei {len(signers)}")
    signer = signers[0]
    signed_data, p = ler_lp(signer, 0)
    assinaturas_raw, p = ler_lp(signer, p)
    pub_der, _ = ler_lp(signer, p)

    digests_raw, p = ler_lp(signed_data, 0)
    certs_raw, _ = ler_lp(signed_data, p)
    certs = ler_sequencia(certs_raw)
    if not certs:
        falha("assinatura sem certificado")
    cert_der = certs[0]
    cert = x509.load_der_x509_certificate(cert_der)
    if cert.public_key().public_bytes(serialization.Encoding.DER,
                                      serialization.PublicFormat.SubjectPublicKeyInfo) != pub_der:
        falha("a chave pública não bate com a do certificado")

    # assinatura RSA sobre signed_data
    ok_assin = False
    for item in ler_sequencia(assinaturas_raw):
        (alg,) = struct.unpack_from("<I", item, 0)
        sig, _ = ler_lp(item, 4)
        if alg == RSA_PKCS1_SHA256:
            try:
                cert.public_key().verify(sig, signed_data, padding.PKCS1v15(), hashes.SHA256())
                ok_assin = True
            except Exception:
                falha("a assinatura RSA não confere")
    if not ok_assin:
        falha("nenhuma assinatura RSA/SHA-256 encontrada")

    # resumo do conteúdo (o EOCD conta como se o diretório central começasse no bloco)
    eocd_b = bytearray(data[eocd:])
    eocd_b[16:20] = struct.pack("<I", bloco_ini)
    calculado = chunk_digest([data[:bloco_ini], data[cd_off:cd_off + cd_size], bytes(eocd_b)])
    ok_digest = False
    for item in ler_sequencia(digests_raw):
        (alg,) = struct.unpack_from("<I", item, 0)
        dg, _ = ler_lp(item, 4)
        if alg == RSA_PKCS1_SHA256:
            if dg != calculado:
                falha("o conteúdo do APK não bate com o que foi assinado")
            ok_digest = True
    if not ok_digest:
        falha("resumo SHA-256 do conteúdo não encontrado")

    sha = hashlib.sha256(cert_der).hexdigest()
    print("assinatura v2 conferida; certificado SHA-256:", sha)
    if esperado:
        if sha != esperado.strip().lower():
            falha("o certificado NÃO é o oficial do jogo; este APK não instalaria por cima da versão do celular")
        print("certificado oficial confirmado")
    return sha


if __name__ == "__main__":
    a = sys.argv[1:]
    if not a:
        sys.exit(__doc__)
    conferir(a[0], a[1] if len(a) > 1 else "")
