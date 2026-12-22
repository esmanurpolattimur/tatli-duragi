"""The six customers of Tatlı Durağı, rendered in Blender (original designs).

Usage:
  blender -b --factory-startup -P tools/art/customers.py -- assets/art

Writes customer/<id>_<mood>.png, 900x1100, transparent, for the moods
neutral, happy and sad. The framing matches the placeholder figure in
lib/features/counter/figures.dart (head centre at 33 % of the height, body
from 50 % down), so swapping art for placeholder moves nothing on screen.
"""
import bpy, math, os, sys

args = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
OUT = os.path.join(os.path.abspath(args[0] if args else 'assets/art'), 'customer')
os.makedirs(OUT, exist_ok=True)

W, H = 900, 1100
ASPECT = H / W  # canvas is 1 unit wide, ASPECT units high


def lin(h):
    h = h.lstrip('#')
    return [(int(h[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)] + [1]


def at(x, y, depth=0.0):
    """Figure canvas (x 0-1, y 0-ASPECT, y down) to world; depth +towards camera."""
    return (x - 0.5, -depth, ASPECT / 2 - y)


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items]
    sc.render.engine = 'BLENDER_EEVEE_NEXT' if 'BLENDER_EEVEE_NEXT' in engines else 'BLENDER_EEVEE'
    sc.render.resolution_x, sc.render.resolution_y = W, H
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = 'PNG'
    sc.render.image_settings.color_mode = 'RGBA'
    sc.view_settings.view_transform = 'Standard'
    world = bpy.data.worlds.new('w')
    world.use_nodes = True
    world.node_tree.nodes['Background'].inputs[0].default_value = (1, .97, .93, 1)
    world.node_tree.nodes['Background'].inputs[1].default_value = 0.35
    sc.world = world
    cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam'))
    cam.data.type = 'ORTHO'
    cam.data.ortho_scale = ASPECT  # the taller side
    cam.location = (0, -6, 0)
    cam.rotation_euler = (math.pi / 2, 0, 0)
    sc.collection.objects.link(cam)
    sc.camera = cam
    for loc, energy, size in (((-2.5, -4, 3), 420, 7), ((3, -2.5, 0.5), 140, 7), ((0, 3, 2.5), 220, 5)):
        l = bpy.data.objects.new('l', bpy.data.lights.new('l', 'AREA'))
        l.data.energy, l.data.size = energy, size
        l.location = loc
        from mathutils import Vector
        l.rotation_euler = (Vector((0, 0, 0)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
        sc.collection.objects.link(l)


_mats = {}


def mat(color, rough=0.6, sss=0.0, metal=0.0):
    key = (color, rough, sss, metal)
    if key in _mats:
        return _mats[key]
    m = bpy.data.materials.new(color)
    m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = lin(color)
    b.inputs['Roughness'].default_value = rough
    b.inputs['Metallic'].default_value = metal
    if sss and 'Subsurface Weight' in b.inputs:
        b.inputs['Subsurface Weight'].default_value = sss
        b.inputs['Subsurface Radius'].default_value = (0.2, 0.08, 0.05)
    _mats[key] = m
    return m


def finish(o, m, smooth=True):
    o.data.materials.clear()
    o.data.materials.append(m)
    if smooth and hasattr(o.data, 'polygons'):
        for p in o.data.polygons:
            p.use_smooth = True
    return o


def ball(loc, r, m, scale=(1, 1, 1), seg=48):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=seg // 2, radius=r, location=loc)
    o = bpy.context.object
    o.scale = scale
    return finish(o, m)


def tube(points, r, m, cyclic=False):
    cu = bpy.data.curves.new('c', 'CURVE')
    cu.dimensions = '3D'
    cu.bevel_depth = r
    cu.bevel_resolution = 4
    cu.use_fill_caps = True
    sp = cu.splines.new('POLY')
    sp.points.add(len(points) - 1)
    for p, co in zip(sp.points, points):
        p.co = (*co, 1)
    sp.use_cyclic_u = cyclic
    o = bpy.data.objects.new('c', cu)
    bpy.context.scene.collection.objects.link(o)
    o.data.materials.append(m)
    return o


def arc(cx, cy, depth, rx, ry, a0, a1, r, m, n=24):
    """An arc on the face plane (angles in radians, 0 = right, y down)."""
    pts = [at(cx + math.cos(a0 + (a1 - a0) * k / n) * rx, cy + math.sin(a0 + (a1 - a0) * k / n) * ry, depth) for k in range(n + 1)]
    return tube(pts, r, m)


# ---- one figure --------------------------------------------------------------

HEAD = (0.5, 0.33 * 1.2)  # same as the placeholder (h = 1.2 w)
HR = 0.2


def face_depth(x, y):
    """Distance in front of the head centre plane at canvas (x, y)."""
    dx, dy = x - HEAD[0], y - HEAD[1]
    return math.sqrt(max(HR * HR - dx * dx - dy * dy, 0)) + 0.004


def body(c):
    # torso: a soft rounded block from 50 % down, past the bottom edge
    o = ball(at(0.5, 0.88), 0.33, mat(c['shirt'], 0.8), scale=(1, 0.62, 1.25), seg=64)
    o.modifiers.new('s', 'SUBSURF').levels = 1
    # neck
    ball(at(0.5, 0.56, 0.0), 0.075, mat(c['skin'], 0.55, 0.25), scale=(1, 1, 1.1))
    # collar or apron etc.
    if c.get('apron'):
        # a bib apron on the chest, tied at the neck
        ball(at(0.5, 0.86, 0.17), 0.17, mat(c['apron'], 0.85), scale=(1, 0.3, 1.45))
        for side in (-1, 1):
            tube([at(0.5 + side * 0.12, 0.66, 0.2), at(0.5 + side * 0.07, 0.58, 0.09)], 0.01, mat(c['apron'], 0.85))
        ball(at(0.5, 0.9, 0.235), 0.05, mat('#E4DCCD', 0.85), scale=(1.2, 0.3, 0.8))
    if c.get('vest'):
        for side in (-1, 1):
            v = ball(at(0.5 + side * 0.16, 0.9, 0.11), 0.16, mat(c['vest'], 0.7), scale=(0.8, 0.35, 1.5))
        for k in range(3):
            ball(at(0.5 + 0.035, 0.72 + k * 0.09, 0.2), 0.012, mat('#E9D27A', 0.3, metal=0.6))
    if c.get('buttons'):
        for k in range(3):
            ball(at(0.5, 0.7 + k * 0.09, 0.205), 0.014, mat(c['buttons'], 0.4))
    if c.get('strap'):
        tube([at(0.27, 0.62, 0.19), at(0.5, 0.8, 0.21), at(0.73, 1.02, 0.18)], 0.018, mat(c['strap'], 0.6))
    if c.get('lanyard'):
        tube([at(0.42, 0.6, 0.18), at(0.5, 0.78, 0.2), at(0.58, 0.6, 0.18)], 0.007, mat(c['lanyard'], 0.5))
        b = ball(at(0.5, 0.82, 0.21), 0.04, mat('#F6F1E6', 0.4), scale=(1, 0.25, 1.3))
    if c.get('pin'):
        ball(at(0.62, 0.72, 0.2), 0.03, mat(c['pin'], 0.5), scale=(1.4, 0.4, 0.7))
    # head and ears
    ball(at(*HEAD), HR, mat(c['skin'], 0.55, 0.25), seg=64)
    for side in (-1, 1):
        ball(at(HEAD[0] + side * 0.195, HEAD[1] + 0.02, 0), 0.04, mat(c['skin'], 0.55, 0.25), scale=(0.6, 0.8, 1))


def hair(c):
    h = mat(c['hair'], 0.75)
    style = c['style']
    # a cap of hair over the top of the head
    cap = ball(at(HEAD[0], HEAD[1] - 0.01, -0.005), HR * 1.06, h, seg=64)
    bpy.context.view_layer.objects.active = cap
    for v in cap.data.vertices:
        if v.co.z < -0.02 * (0 if style == 'long' else 1):
            v.co.z = max(v.co.z, -0.02)
    # keep the forehead free: push the front of the cap up
    for v in cap.data.vertices:
        if v.co.y < -0.12 and v.co.z < 0.1:
            v.co.z = 0.1 + (v.co.z - 0.1) * 0.15
    if style == 'bun':
        ball(at(HEAD[0], HEAD[1] - 0.22, 0.0), 0.075, h)
    if style == 'curly':
        for k in range(11):
            a = math.pi + k * math.pi / 10
            ball(at(HEAD[0] + math.cos(a) * 0.2, HEAD[1] + math.sin(a) * 0.2 + 0.02, 0.02), 0.055, h)
    if style == 'long':
        ball(at(HEAD[0], HEAD[1] + 0.14, -0.06), 0.22, h, scale=(1.05, 0.6, 1.2))
    if style == 'bob':
        for side in (-1, 1):
            ball(at(HEAD[0] + side * 0.17, HEAD[1] + 0.06, 0.0), 0.08, h, scale=(0.7, 1, 1.3))


def hat(c):
    t = c.get('hat')
    if t == 'guide':
        crown = ball(at(HEAD[0], HEAD[1] - 0.16, 0.0), 0.17, mat(c['hatColor'], 0.6), scale=(1.08, 1.0, 0.42))
        ball(at(HEAD[0], HEAD[1] - 0.12, 0.17), 0.1, mat(c['hatColor'], 0.5), scale=(1.4, 0.7, 0.12))
        ball(at(HEAD[0], HEAD[1] - 0.18, 0.165), 0.018, mat('#E9D27A', 0.3, metal=0.7))
    if t == 'baker':
        for k, (dx, dy) in enumerate(((0, -0.25), (-0.085, -0.22), (0.085, -0.22), (-0.045, -0.28), (0.045, -0.28))):
            ball(at(HEAD[0] + dx, HEAD[1] + dy, 0), 0.07, mat('#FAF7F0', 0.8))
        ball(at(HEAD[0], HEAD[1] - 0.17, 0), 0.2, mat('#FAF7F0', 0.8), scale=(1.02, 1.02, 0.3))
    if t == 'beanie':
        ball(at(HEAD[0], HEAD[1] - 0.09, 0), HR * 1.1, mat(c['hatColor'], 0.9), scale=(1, 1, 0.75))
    if t == 'band':
        tube([at(HEAD[0] - 0.2, HEAD[1] - 0.06, 0.03), at(HEAD[0], HEAD[1] - 0.16, 0.14), at(HEAD[0] + 0.2, HEAD[1] - 0.06, 0.03)], 0.02, mat(c['hatColor'], 0.7))
        ball(at(HEAD[0] + 0.09, HEAD[1] - 0.13, 0.17), 0.035, mat('#2E3250', 0.2, metal=0.3), scale=(1, 0.6, 1))


def glasses(c):
    if not c.get('glasses'):
        return
    m = mat(c['glasses'], 0.3, metal=0.5)
    ey = HEAD[1] + 0.035
    for side in (-1, 1):
        x = HEAD[0] + side * 0.075
        pts = [at(x + math.cos(a) * 0.05, ey + math.sin(a) * 0.045, face_depth(x, ey) + 0.02) for a in [k * math.pi / 16 for k in range(33)]]
        tube(pts, 0.006, m)
    tube([at(HEAD[0] - 0.025, ey, face_depth(HEAD[0], ey) + 0.02), at(HEAD[0] + 0.025, ey, face_depth(HEAD[0], ey) + 0.02)], 0.005, m)


def face(c, mood):
    ink = mat('#2E3250', 0.4)
    ey = HEAD[1] + 0.04
    for side in (-1, 1):
        x = HEAD[0] + side * 0.075
        d = face_depth(x, ey)
        if mood == 'happy':
            arc(x, ey + 0.012, d, 0.03, 0.026, math.pi * 1.05, math.pi * 1.95, 0.008, ink)
        else:
            sleepy = c.get('sleepy')
            ball(at(x, ey, d - 0.004), 0.02, ink, scale=(0.9, 0.5, 0.65 if sleepy else 1.15))
            ball(at(x - 0.007, ey - 0.008, d + 0.006), 0.006, mat('#FFFFFF', 0.2))
            if sleepy:
                arc(x, ey - 0.006, d + 0.004, 0.026, 0.01, math.pi * 1.1, math.pi * 1.9, 0.006, mat(c['skin'], 0.55, 0.25))
        # brows
        by = ey - 0.06
        tilt = {'happy': 0.0, 'neutral': 0.0, 'sad': 0.018}[mood]
        tube([at(x - 0.028, by + (tilt if side < 0 else -tilt) * 0, face_depth(x - 0.028, by) + 0.003),
              at(x + 0.028, by + (tilt if side < 0 else 0) - (0 if side < 0 else -tilt), face_depth(x + 0.028, by) + 0.003)],
             0.007, mat(c['hair'], 0.7))
        # cheeks
        cx, cy = HEAD[0] + side * 0.12, ey + 0.055
        ball(at(cx, cy, face_depth(cx, cy) - 0.008), 0.032, mat('#E8857A', 0.7), scale=(1, 0.3, 0.7))
    # nose
    ball(at(HEAD[0], HEAD[1] + 0.085, face_depth(HEAD[0], HEAD[1] + 0.085)), 0.018, mat(c['skin'], 0.5, 0.25))
    # mouth
    my = HEAD[1] + 0.125
    d = face_depth(HEAD[0], my)
    if mood == 'happy':
        arc(HEAD[0], my - 0.012, d, 0.05, 0.035, math.pi * 0.1, math.pi * 0.9, 0.009, mat('#8C3A3A', 0.5))
    elif mood == 'sad':
        arc(HEAD[0], my + 0.025, d, 0.04, 0.025, math.pi * 1.15, math.pi * 1.85, 0.008, ink)
    else:
        tube([at(HEAD[0] - 0.03, my, d), at(HEAD[0] + 0.03, my, d)], 0.007, ink)


CUSTOMERS = {
    # Tram museum guide: navy guide cap, auburn bob, coral jacket, lanyard with a pass.
    'nehir': dict(skin='#F2CDB0', hair='#8A3B22', style='bob', shirt='#E8857A', hat='guide', hatColor='#2E3A66', lanyard='#2E3A66'),
    # Night-shift baker: baker's hat, flour-white apron over a blue shirt, sleepy eyes.
    'tuna': dict(skin='#9C6B4E', hair='#2B1D16', style='short', shirt='#6C7FB8', hat='baker', apron='#F4EFE6', sleepy=True),
    # Retired tailor: silver bun, round glasses, lilac cardigan with buttons.
    'safiye': dict(skin='#F0D2BE', hair='#C9C6C8', style='bun', shirt='#B48AC0', glasses='#6B5A3E', buttons='#F4EFE6'),
    # Street musician: curly hair, mustard jacket, guitar strap across the chest.
    'aras': dict(skin='#D7A57E', hair='#4A2C1C', style='curly', shirt='#E7B24C', strap='#7A4A2E'),
    # Botany student: long dark hair, green shirt, a leaf pin.
    'defne': dict(skin='#C99272', hair='#2A1E1A', style='long', shirt='#6FAF8E', pin='#3F8A55'),
    # Clock repairer: brown vest with brass buttons, a loupe on a head band.
    'kerem': dict(skin='#E0B48E', hair='#3C3632', style='short', shirt='#F2EDE4', vest='#8C6E5A', hat='band', hatColor='#5A4636'),
}

for cid, c in CUSTOMERS.items():
    for mood in ('neutral', 'happy', 'sad'):
        reset()
        _mats.clear()
        body(c)
        hair(c)
        hat(c)
        glasses(c)
        face(c, mood)
        bpy.context.scene.render.filepath = os.path.join(OUT, f'{cid}_{mood}.png')
        bpy.ops.render.render(write_still=True)

print('CUSTOMERS DONE')
