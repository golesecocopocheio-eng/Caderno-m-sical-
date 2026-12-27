"""Folha de 4 quadros de um pássaro voando (asas batendo), visto de baixo/lado. Uso: python3 passaro.py saida.png"""
import sys, math
sys.path.insert(0, __import__('os').path.dirname(__import__('os').path.abspath(__file__)))
import bpy, lib
from PIL import Image
out = sys.argv[1]
quadros = []
for f, ang in enumerate((35, 5, -30, 5)):
    sc = lib.reset(1)
    lib.sky(40, 200, 1.0)
    lib.sun_dir((0.3, 0.2, -1), 3.0)
    m = lib.mat_simple('p', (0.02, 0.018, 0.016), 1.0)
    lib.ico('corpo', (0, 0, 0), 1.0, 2, m, None, scale=(0.55, 0.16, 0.14))
    lib.ico('cab', (0.5, 0, 0.06), 0.11, 2, m)
    bico = lib.mesh_obj('bico', [(0.6, -0.025, 0.05), (0.6, 0.025, 0.05), (0.72, 0, 0.03)], [(0, 1, 2)]); bico.data.materials.append(m)
    cauda = lib.mesh_obj('cauda', [(-0.45, -0.03, 0), (-0.45, 0.03, 0), (-0.85, 0.16, 0.02), (-0.85, -0.16, 0.02)], [(0, 1, 2, 3)]); cauda.data.materials.append(m)
    for lado in (-1, 1):
        v = [(0.18, 0, 0), (-0.15, 0, 0), (-0.2, 0.55, 0), (-0.05, 1.05, 0), (0.12, 0.6, 0)]
        v = [(x, y * lado, z) for x, y, z in v]
        w = lib.mesh_obj('asa', v, [(0, 1, 2, 3, 4)]); w.data.materials.append(m)
        w.rotation_euler = (math.radians(ang) * -lado, 0, 0)
    c = bpy.data.cameras.new('c'); c.type = 'ORTHO'; c.ortho_scale = 2.6
    o = bpy.data.objects.new('c', c); lib.link(o); o.location = (0, -4.2, -4.2); o.rotation_euler = (math.radians(135), 0, 0); sc.camera = o
    sc.render.resolution_x = 128; sc.render.resolution_y = 64
    lib.render('/tmp/pass_%d.png' % f, 16, True)
    quadros.append(Image.open('/tmp/pass_%d.png' % f).convert('RGBA'))
sheet = Image.new('RGBA', (512, 64))
for i, q in enumerate(quadros):
    sheet.paste(q, (i * 128, 0))
sheet.save(out)
print('ok')
