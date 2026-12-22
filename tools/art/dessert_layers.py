"""Original dessert art for Tatlı Durağı, rendered in Blender.

Usage:
  blender -b --factory-startup -P tools/art/dessert_layers.py -- assets/art

Writes, all with transparent backgrounds:
  dessert/<ingredient id>.png  800x800 dough and cream layers. A front
                               orthographic camera maps the game's 0-1 dessert
                               canvas onto the image, so each layer sits exactly
                               on the geometry the rules use (dessert_shape.dart).
  decor/<ingredient id>.png    256x256 toppings, centred.
"""
import bpy, math, os, sys
from mathutils import Vector

args = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
OUT = os.path.abspath(args[0] if args else 'assets/art')
os.makedirs(os.path.join(OUT, 'dessert'), exist_ok=True)
os.makedirs(os.path.join(OUT, 'decor'), exist_ok=True)


def hexrgb(h, a=1.0):
    h = h.lstrip('#')
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [x ** 2.2 for x in c] + [a]  # sRGB -> linear


# ---- scene -----------------------------------------------------------------

def reset(size, ortho):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = 'BLENDER_EEVEE_NEXT' if 'BLENDER_EEVEE_NEXT' in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items] else 'BLENDER_EEVEE'
    sc.render.resolution_x = sc.render.resolution_y = size
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = 'PNG'
    sc.render.image_settings.color_mode = 'RGBA'
    sc.view_settings.view_transform = 'Standard'
    world = bpy.data.worlds.new('w')
    world.use_nodes = True
    world.node_tree.nodes['Background'].inputs[0].default_value = (1, 0.97, 0.93, 1)
    world.node_tree.nodes['Background'].inputs[1].default_value = 0.3
    sc.world = world
    cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam'))
    cam.data.type = 'ORTHO'
    cam.data.ortho_scale = ortho
    cam.location = (0, -6, 0)
    cam.rotation_euler = (math.pi / 2, 0, 0)
    sc.collection.objects.link(cam)
    sc.camera = cam
    for loc, energy, size_ in (((-2.5, -4, 3.5), 380, 7), ((3, -2, 1), 110, 7), ((0, 3, 2), 160, 5)):
        l = bpy.data.objects.new('l', bpy.data.lights.new('l', 'AREA'))
        l.data.energy = energy
        l.data.size = size_
        l.location = loc
        l.rotation_euler = (Vector((0, 0, 0)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
        sc.collection.objects.link(l)
    return sc


def material(name, color, rough=0.55, sheen=0.0, bump=0.0, bump_scale=40.0, sss=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = color
    b.inputs['Roughness'].default_value = rough
    if 'Sheen Weight' in b.inputs:
        b.inputs['Sheen Weight'].default_value = sheen
    if sss and 'Subsurface Weight' in b.inputs:
        b.inputs['Subsurface Weight'].default_value = sss
        b.inputs['Subsurface Radius'].default_value = (0.1, 0.05, 0.03)
    if bump:
        tex = nt.nodes.new('ShaderNodeTexNoise')
        tex.inputs['Scale'].default_value = bump_scale
        bn = nt.nodes.new('ShaderNodeBump')
        bn.inputs['Strength'].default_value = bump
        nt.links.new(tex.outputs['Fac'], bn.inputs['Height'])
        nt.links.new(bn.outputs['Normal'], b.inputs['Normal'])
    return m


def smooth(obj, levels=2):
    obj.modifiers.new('s', 'SUBSURF').levels = levels
    obj.modifiers['s'].render_levels = levels
    for p in obj.data.polygons:
        p.use_smooth = True
    return obj


def put(obj, mat):
    obj.data.materials.clear()
    obj.data.materials.append(mat)
    return obj


def canvas_xz(x, y):
    """Game canvas (0-1, y down) to the camera plane."""
    return (x - 0.5, 0.5 - y)


def render(path):
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


# ---- shapes ----------------------------------------------------------------

def capsule(x0, x1, zc, r, depth, name, flatten=1.0):
    """Rounded bar from x0 to x1 on the camera plane, radius r: a sphere whose
    two halves are pulled apart, so the outline is an exact stadium."""
    half = (x1 - x0) / 2 - r
    bpy.ops.mesh.primitive_uv_sphere_add(segments=96, ring_count=48, radius=1)
    o = bpy.context.object
    o.name = name
    for v in o.data.vertices:
        v.co.x = v.co.x * r + (half if v.co.x > 0 else -half)
        v.co.y *= depth * flatten
        v.co.z *= r
    o.location = ((x0 + x1) / 2, 0, zc)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def cupcake_liner(mat):
    # trapezoid: top y .56 (x .24-.76), bottom y .88 (x .31-.69)
    _, zt = canvas_xz(0.5, 0.56)
    _, zb = canvas_xz(0.5, 0.88)
    bpy.ops.mesh.primitive_cone_add(vertices=64, radius1=0.19, radius2=0.26, depth=zt - zb)
    o = bpy.context.object
    o.location = (0, 0, (zt + zb) / 2)
    # pleats: push every other column of vertices out a little
    for v in o.data.vertices:
        a = math.atan2(v.co.y, v.co.x)
        k = 1 + 0.025 * math.cos(a * 32)
        v.co.x *= k
        v.co.y *= k
    o.scale = (0.985, 0.6, 1)
    for p in o.data.polygons:
        p.use_smooth = False
    return put(o, mat)


def cupcake_cream(mat):
    objs = []
    for (cx, cy, rx, ry) in ((0.5, 0.53, 0.30, 0.12), (0.5, 0.44, 0.24, 0.14), (0.5, 0.32, 0.11, 0.10)):
        x, z = canvas_xz(cx, cy)
        bpy.ops.mesh.primitive_torus_add(major_radius=1, minor_radius=0.55, major_segments=64, minor_segments=24)
        t = bpy.context.object
        t.scale = (rx * 0.66, rx * 0.5, ry * 0.95)
        t.location = (x, -0.01, z)
        objs.append(smooth(put(t, mat), 1))
    bpy.ops.mesh.primitive_cone_add(vertices=48, radius1=0.08, radius2=0.0, depth=0.09)
    tip = bpy.context.object
    tip.location = (0, -0.01, canvas_xz(0.5, 0.27)[1])
    objs.append(smooth(put(tip, mat), 2))
    return objs


# ---- dessert layers ----------------------------------------------------------

DOUGH = {
    'eclair_dough_vanilla': '#D9A15B',
    'cupcake_dough_vanilla': '#E2B26A',
    'cupcake_dough_chocolate': '#6B4027',
    'cupcake_dough_matcha': '#8DB86A',
}
CREAM = {
    'eclair_glaze_dark': ('#4A2A1C', 0.18),
    'eclair_glaze_white': ('#F4EEE4', 0.2),
    'eclair_powdered_sugar': ('#FBF8F2', 0.9),
    'eclair_cream_blueberry': ('#8E6FB8', 0.45),
    'eclair_cream_pistachio': ('#A9C77A', 0.45),
    'cupcake_cream_vanilla': ('#FBF3E2', 0.5),
    'cupcake_cream_strawberry': ('#F4A7B9', 0.5),
    'cupcake_cream_chocolate': ('#7A4A2E', 0.45),
}

for id_, col in DOUGH.items():
    reset(800, 1.0)
    m = material(id_, hexrgb(col), rough=0.7, bump=0.25 if 'eclair' in id_ else 0.06, bump_scale=60)
    if id_.startswith('eclair'):
        x0, _ = canvas_xz(0.08, 0)
        x1, _ = canvas_xz(0.92, 0)
        _, zc = canvas_xz(0, 0.57)
        put(capsule(x0, x1, zc, 0.13, 0.12, 'dough'), m)
    else:
        cupcake_liner(m)
    render(os.path.join(OUT, 'dessert', id_ + '.png'))

for id_, (col, rough) in CREAM.items():
    reset(800, 1.0)
    m = material(id_, hexrgb(col), rough=rough, sheen=0.3 if 'powdered' in id_ else 0.0,
                 bump=0.5 if 'powdered' in id_ else 0.02, bump_scale=180 if 'powdered' in id_ else 30, sss=0.15)
    if id_.startswith('eclair'):
        x0, _ = canvas_xz(0.11, 0)
        x1, _ = canvas_xz(0.89, 0)
        _, zc = canvas_xz(0, 0.45)
        o = put(capsule(x0, x1, zc, 0.08, 0.07, 'cream', flatten=1.0), m)
        o.location.y = -0.08
    else:
        cupcake_cream(m)
    render(os.path.join(OUT, 'dessert', id_ + '.png'))


# ---- toppings ------------------------------------------------------------------

def sphere(r, loc=(0, 0, 0), scale=(1, 1, 1), mat=None, seg=48):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=seg // 2, radius=r, location=loc)
    o = bpy.context.object
    o.scale = scale
    for p in o.data.polygons:
        p.use_smooth = True
    return put(o, mat) if mat else o


def disc(r, depth, mat, loc=(0, 0, 0), verts=64):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=depth, location=loc, rotation=(math.pi / 2, 0, 0))
    o = bpy.context.object
    o.modifiers.new('b', 'BEVEL').width = depth * 0.4
    return put(o, mat)


def stem(points, r, mat):
    curve = bpy.data.curves.new('stem', 'CURVE')
    curve.dimensions = '3D'
    curve.bevel_depth = r
    sp = curve.splines.new('BEZIER')
    sp.bezier_points.add(len(points) - 1)
    for bp, p in zip(sp.bezier_points, points):
        bp.co = p
        bp.handle_left_type = bp.handle_right_type = 'AUTO'
    o = bpy.data.objects.new('stem', curve)
    bpy.context.scene.collection.objects.link(o)
    o.data.materials.append(mat)
    return o


def decor_cherry():
    sphere(0.55, (0, 0, -0.2), (1, 0.9, 0.95), material('c', hexrgb('#C8233A'), rough=0.18, sss=0.1))
    stem([(0, 0, 0.25), (0.25, -0.05, 0.7), (0.5, 0, 0.95)], 0.045, material('s', hexrgb('#5B7A2E'), 0.6))


def decor_orange():
    disc(0.85, 0.12, material('p', hexrgb('#F08A24'), 0.5))
    inner = material('f', hexrgb('#FFC15E'), 0.35, sss=0.3)
    for k in range(8):
        a = k * math.pi / 4
        bpy.ops.mesh.primitive_cone_add(vertices=3, radius1=0.34, depth=0.05, location=(math.cos(a + math.pi / 8) * 0.38, -0.07, math.sin(a + math.pi / 8) * 0.38),
                                        rotation=(math.pi / 2, 0, 0))
        w = bpy.context.object
        w.rotation_euler[1] = -(a + math.pi / 8) + math.pi / 2
        put(w, inner)


def decor_banana():
    disc(0.8, 0.14, material('b', hexrgb('#F6E7A8'), 0.55))
    seed = material('d', hexrgb('#6E5A2E'), 0.5)
    for k in range(5):
        a = k * 2 * math.pi / 5
        sphere(0.045, (math.cos(a) * 0.22, -0.09, math.sin(a) * 0.22), mat=seed, seg=12)


def decor_blueberry():
    sphere(0.6, mat=material('b', hexrgb('#3E4E9A'), 0.35, sheen=0.6))
    bpy.ops.mesh.primitive_torus_add(major_radius=0.12, minor_radius=0.04, location=(0, -0.45, 0.32), rotation=(math.pi / 2.6, 0, 0))
    put(bpy.context.object, material('c', hexrgb('#2A3160'), 0.6))


def decor_hazelnut():
    sphere(0.6, (0, 0, -0.1), (0.82, 0.8, 1), material('h', hexrgb('#9A6236'), 0.5, bump=0.3, bump_scale=25))
    sphere(0.36, (0, -0.08, 0.5), (1, 1, 0.45), material('c', hexrgb('#C79A6A'), 0.8, bump=0.4, bump_scale=60))


def decor_gummy():
    m = material('g', hexrgb('#E3473B', 1), 0.12, sss=0.6)
    sphere(0.55, (0, 0, -0.2), (1, 0.7, 1.05), m)
    sphere(0.36, (0, 0, 0.5), (1, 0.75, 0.9), m)
    for x in (-0.3, 0.3):
        sphere(0.15, (x, 0, 0.8), (1, 0.7, 1), m)
    sphere(0.2, (0, -0.32, -0.15), (1, 0.4, 1), material('y', hexrgb('#F4C43A'), 0.15, sss=0.5))


def decor_strawberry():
    o = sphere(0.6, (0, 0, -0.05), (0.9, 0.8, 1.05), material('s', hexrgb('#D8323F'), 0.3, bump=0.35, bump_scale=18))
    for v in o.data.vertices:
        if v.co.z < 0:
            f = 1 + v.co.z * 1.1
            v.co.x *= max(f, 0.15)
            v.co.y *= max(f, 0.15)
    leaf = material('l', hexrgb('#4F9A3E'), 0.6)
    for k in range(5):
        a = k * 2 * math.pi / 5
        sphere(0.2, (math.cos(a) * 0.22, -0.12 + math.sin(a) * 0.06, 0.52), (1.3, 0.5, 0.35), leaf, seg=16)


def decor_mint():
    o = sphere(0.7, mat=material('m', hexrgb('#4FAF68'), 0.45, bump=0.2, bump_scale=12))
    o.scale = (0.55, 0.12, 1)
    o.rotation_euler = (0, 0.5, 0)
    vein = material('v', hexrgb('#2F7D47'), 0.5)
    stem([(-0.25, -0.1, -0.55), (0, -0.1, 0), (0.3, -0.1, 0.5)], 0.02, vein)


DECOR = {
    'decor_cherry': decor_cherry, 'decor_orange': decor_orange, 'decor_banana': decor_banana,
    'decor_blueberry': decor_blueberry, 'decor_hazelnut': decor_hazelnut, 'decor_gummy': decor_gummy,
    'decor_strawberry': decor_strawberry, 'decor_mint': decor_mint,
}
for id_, make in DECOR.items():
    reset(256, 2.3)
    make()
    render(os.path.join(OUT, 'decor', id_ + '.png'))

print('ART DONE')
