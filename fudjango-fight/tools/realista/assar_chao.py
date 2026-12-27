"""Assa (bake) a textura do chão de um mundo: cor, relevo (normal) e brilho (rugosidade), 8x8 m, e deixa sem emenda.
Uso: python3 assar_chao.py <mundo> <saida_prefixo> [res]"""
import sys, os
sys.path.insert(0, __import__('os').path.dirname(__import__('os').path.abspath(__file__)))
import bpy
import lib
import numpy as np

mundo = sys.argv[1]; pref = sys.argv[2]; res = int(sys.argv[3]) if len(sys.argv) > 3 else 2048
lib.reset(3)
sc = bpy.context.scene
sc.cycles.samples = 8
sc.cycles.use_denoising = False
if mundo == 'ruinas':
    m = lib.mat_ground('chao', stone=(0.20, 0.185, 0.15), mud=(0.05, 0.04, 0.028), puddles=0.35, moss_amt=0.7, tile=8.0)
elif mundo == 'cachoeira':
    m = lib.mat_ground('chao', stone=(0.13, 0.13, 0.13), mud=(0.05, 0.05, 0.045), moss=(0.06, 0.11, 0.035), puddles=0.55, moss_amt=0.45, cobble=0.55, tile=8.0)
else:
    raise SystemExit('mundo?')
S = 8.0
o = lib.mesh_obj('p', [(0, 0, 0), (S, 0, 0), (S, S, 0), (0, S, 0)], [(0, 1, 2, 3)])
o.data.uv_layers.new(name='uv')
for i, l in enumerate(o.data.loops):
    v = o.data.vertices[l.vertex_index].co
    o.data.uv_layers['uv'].data[i].uv = (v.x / S, v.y / S)
o.data.materials.append(m)
bpy.context.view_layer.objects.active = o; o.select_set(True)
nt = m.node_tree
saidas = {}
for tipo, nome in (('DIFFUSE', 'cor'), ('ROUGHNESS', 'brilho'), ('NORMAL', 'normal')):
    img = bpy.data.images.new(nome, res, res, float_buffer=(tipo == 'NORMAL'))
    if tipo != 'DIFFUSE':
        img.colorspace_settings.name = 'Non-Color'
    tn = nt.nodes.new('ShaderNodeTexImage'); tn.image = img
    nt.nodes.active = tn
    kw = {}
    if tipo == 'DIFFUSE':
        sc.render.bake.use_pass_direct = False; sc.render.bake.use_pass_indirect = False; sc.render.bake.use_pass_color = True
    if tipo == 'NORMAL':
        sc.render.bake.normal_space = 'TANGENT'
    bpy.ops.object.bake(type=tipo, margin=0)
    a = np.array(img.pixels[:], dtype=np.float32).reshape(res, res, 4)[::-1]
    saidas[nome] = a
    nt.nodes.remove(tn)


def sem_emenda(a, borda=0.18):
    """Mistura a imagem com ela mesma deslocada meio quadro, com máscara suave, para repetir sem linha."""
    h, w = a.shape[:2]
    b = np.roll(np.roll(a, h // 2, 0), w // 2, 1)
    y = np.abs(np.linspace(-1, 1, h))[:, None]; x = np.abs(np.linspace(-1, 1, w))[None, :]
    d = np.maximum(x, y)
    mk = np.clip((d - (1 - 2 * borda)) / (2 * borda), 0, 1)
    mk = mk * mk * (3 - 2 * mk)
    return a * (1 - mk[..., None]) + b * mk[..., None]


from PIL import Image
for nome, a in saidas.items():
    if nome == 'cor':
        # do linear para sRGB
        c = np.clip(a[..., :3], 0, 1)  # imagem de 8 bits já vem em sRGB
        im = Image.fromarray((c * 255 + 0.5).astype(np.uint8), 'RGB')
    elif nome == 'normal':
        n = a[..., :3]
        n = n / np.maximum(np.linalg.norm(n * 2 - 1, axis=2, keepdims=True), 1e-4) * 0.5 if False else n
        im = Image.fromarray((np.clip(n, 0, 1) * 255 + 0.5).astype(np.uint8), 'RGB')
    else:
        im = Image.fromarray((np.clip(a[..., 0], 0, 1) * 255 + 0.5).astype(np.uint8), 'L')
    im.save('%s_%s.png' % (pref, nome))
    print('ok', nome)
