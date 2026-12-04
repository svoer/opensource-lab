# -*- coding: utf-8 -*-
"""Boule à neige de Noël — Blender 5.1.2, rendu headless.

Usage:  blender -b -P boule.py
        IMAGES=96 blender -b -P boule.py   (animation orbitale N images dans tour/)
"""
import bpy
import os
import math
import random
from mathutils import Vector

random.seed(7)

HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else os.getcwd()

# ---------------------------------------------------------------- scène vide
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.device = 'CPU'
scene.cycles.samples = 64
scene.cycles.use_denoising = True
scene.cycles.max_bounces = 16
scene.cycles.transmission_bounces = 16
scene.cycles.transparent_max_bounces = 16
scene.render.resolution_x = 1280
scene.render.resolution_y = 720
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = 'PNG'

# ---------------------------------------------------------------- constantes
GL_R = 1.0                      # rayon de la boule de verre
GL_C = Vector((0.0, 0.0, 1.45))  # centre de la boule
FLOOR = 0.78                    # altitude approximative du sol enneigé intérieur


# ---------------------------------------------------------------- utilitaires
def smooth(ob):
    bpy.ops.object.select_all(action='DESELECT')
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.shade_smooth()


def principled(name, color, rough=0.5, metal=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    p = m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value = (*color, 1.0)
    p.inputs["Roughness"].default_value = rough
    p.inputs["Metallic"].default_value = metal
    return m


def emission(name, color, strength):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    for n in list(nt.nodes):
        if n.type != 'OUTPUT_MATERIAL':
            nt.nodes.remove(n)
    out = nt.nodes["Material Output"]
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs["Color"].default_value = (*color, 1.0)
    em.inputs["Strength"].default_value = strength
    nt.links.new(em.outputs["Emission"], out.inputs["Surface"])
    return m


def glass_material():
    m = bpy.data.materials.new("Verre")
    m.use_nodes = True
    p = m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value = (1.0, 1.0, 1.0, 1.0)
    p.inputs["Roughness"].default_value = 0.02
    p.inputs["IOR"].default_value = 1.45
    for nm in ("Transmission Weight", "Transmission"):
        if nm in p.inputs:
            p.inputs[nm].default_value = 1.0
            break
    return m


def assign(ob, mat):
    ob.data.materials.append(mat)


def add_cyl(name, r, depth, loc, mat, verts=32, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=depth,
                                        location=loc, rotation=rot)
    ob = bpy.context.object
    ob.name = name
    assign(ob, mat)
    return ob


def add_cone(name, r1, depth, loc, mat, verts=24, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cone_add(vertices=verts, radius1=r1, depth=depth,
                                    location=loc, rotation=rot)
    ob = bpy.context.object
    ob.name = name
    assign(ob, mat)
    return ob


def add_cube(name, loc, scale, mat, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    ob = bpy.context.object
    ob.name = name
    ob.scale = scale
    assign(ob, mat)
    return ob


def add_sphere(name, r, loc, mat, seg=24, ring=16):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=ring,
                                         radius=r, location=loc)
    ob = bpy.context.object
    ob.name = name
    assign(ob, mat)
    smooth(ob)
    return ob


# ---------------------------------------------------------------- matériaux
mat_verre = glass_material()
mat_neige = principled("Neige", (0.92, 0.94, 0.98), rough=0.85)
mat_bois = principled("BoisSombre", (0.09, 0.05, 0.03), rough=0.55)
mat_table = principled("BoisTable", (0.05, 0.03, 0.02), rough=0.65)
mat_or = principled("Or", (1.0, 0.72, 0.28), rough=0.22, metal=1.0)
mat_sapin = principled("Sapin", (0.03, 0.14, 0.06), rough=0.9)
mat_tronc = principled("Tronc", (0.16, 0.09, 0.05), rough=0.8)
mat_fenetre = emission("Fenetre", (1.0, 0.72, 0.25), 9.0)
mat_lampe = emission("Lampe", (1.0, 0.8, 0.45), 18.0)
mat_etoile = emission("Etoile", (1.0, 0.85, 0.3), 40.0)
mat_bouton = principled("BoutonOr", (1.0, 0.75, 0.3), rough=0.3, metal=1.0)
mat_carotte = principled("Carotte", (0.9, 0.35, 0.05), rough=0.6)
mat_charbon = principled("Charbon", (0.02, 0.02, 0.02), rough=0.5)
mat_flocon = emission("Flocon", (0.95, 0.96, 1.0), 0.6)

murs = [principled("Mur%d" % i, c, rough=0.7) for i, c in enumerate([
    (0.45, 0.12, 0.10), (0.12, 0.22, 0.40), (0.35, 0.22, 0.10),
    (0.10, 0.30, 0.16), (0.40, 0.30, 0.18), (0.30, 0.12, 0.28)])]
boules_decors = [emission("BouleDeco%d" % i, c, 6.0) for i, c in enumerate([
    (1.0, 0.15, 0.1), (1.0, 0.75, 0.15), (0.2, 0.5, 1.0),
    (0.2, 1.0, 0.6), (1.0, 0.4, 0.8)])]


# ---------------------------------------------------------------- table et socle
add_cube("Table", (0, 0, -0.06), (6.0, 6.0, 0.12), mat_table)
add_cyl("Socle", 1.25, 0.5, (0, 0, 0.25), mat_bois, verts=64)
add_cyl("LiseretDore", 1.28, 0.06, (0, 0, 0.47), mat_or, verts=64)
add_cyl("LiseretBas", 1.26, 0.05, (0, 0, 0.05), mat_or, verts=64)


# ---------------------------------------------------------------- boule de verre
globe = add_sphere("Globe", GL_R, GL_C, mat_verre, seg=64, ring=32)


# ---------------------------------------------------------------- sol enneigé intérieur
bpy.ops.mesh.primitive_uv_sphere_add(segments=48, ring_count=24, radius=0.9,
                                     location=(0, 0, 0.55))
monticule = bpy.context.object
monticule.name = "MonticuleNeige"
monticule.scale = (1.0, 1.0, 0.3)
assign(monticule, mat_neige)
tex = bpy.data.textures.new("BruitNeige", type='CLOUDS')
tex.noise_scale = 0.35
disp = monticule.modifiers.new("Displace", 'DISPLACE')
disp.texture = tex
disp.strength = 0.05
disp.mid_level = 0.5
smooth(monticule)


# ---------------------------------------------------------------- grand sapin central
def sapin(name, x, y, h, decor=False):
    add_cyl(name + "_Tronc", h * 0.05, h * 0.18, (x, y, FLOOR + h * 0.09), mat_tronc)
    for i in range(3):
        r = h * (0.38 - 0.10 * i)
        d = h * 0.42
        z = FLOOR + h * (0.30 + 0.24 * i)
        add_cone(name + "_Etage%d" % i, r, d, (x, y, z), mat_sapin)
    top = FLOOR + h * 0.99
    if decor:
        for i in range(14):
            zz = FLOOR + h * random.uniform(0.25, 0.85)
            frac = (zz - FLOOR) / h
            rr = max(0.05, (0.38 - (frac - 0.30) / 0.24 * 0.10) * 0.8) if frac > 0.30 else 0.25
            a = random.uniform(0, 2 * math.pi)
            add_sphere(name + "_BouleDeco%d" % i, 0.024,
                       (x + rr * math.cos(a), y + rr * math.sin(a), zz),
                       random.choice(boules_decors), seg=12, ring=8)
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=0.05,
                                              location=(x, y, top + 0.05))
        etoile = bpy.context.object
        etoile.name = name + "_Etoile"
        assign(etoile, mat_etoile)
        lum = bpy.data.lights.new(name + "_LueurEtoile", type='POINT')
        lum.energy = 8.0
        lum.color = (1.0, 0.85, 0.4)
        lum.shadow_soft_size = 0.05
        ob = bpy.data.objects.new(name + "_LueurEtoile", lum)
        ob.location = (x, y, top + 0.05)
        bpy.context.scene.collection.objects.link(ob)


sapin("GrandSapin", 0, 0, 1.05, decor=True)

# petits sapins
for i, (sx, sy, sh) in enumerate([(-0.55, 0.42, 0.35), (0.6, -0.35, 0.30),
                                  (-0.3, -0.6, 0.28), (0.42, 0.55, 0.33)]):
    sapin("PetitSapin%d" % i, sx, sy, sh)


# ---------------------------------------------------------------- maisons
def maison(i, angle):
    x, y = 0.52 * math.cos(angle), 0.52 * math.sin(angle)
    d = Vector((-x, -y, 0)).normalized()          # direction vers le centre
    rot = math.atan2(d.y, d.x) - math.pi / 2      # façade face au centre
    t = Vector((-d.y, d.x, 0))                    # tangente
    add_cube("Maison%d_Mur" % i, (x, y, FLOOR + 0.09), (0.30, 0.24, 0.18),
             murs[i % len(murs)], rot=(0, 0, rot))
    add_cone("Maison%d_Toit" % i, 0.21, 0.14, (x, y, FLOOR + 0.18 + 0.07),
             mat_neige, verts=4, rot=(0, 0, rot + math.pi / 4))
    # fenêtre éclairée face au centre
    fw = Vector((x, y, FLOOR + 0.10)) + d * 0.125 + t * 0.055
    add_cube("Maison%d_Fenetre" % i, fw, (0.09, 0.02, 0.06), mat_fenetre,
             rot=(0, 0, rot))
    # porte
    pd = Vector((x, y, FLOOR + 0.06)) + d * 0.125 - t * 0.06
    add_cube("Maison%d_Porte" % i, pd, (0.07, 0.02, 0.11), mat_tronc,
             rot=(0, 0, rot))


for i in range(6):
    maison(i, math.radians(30 + i * 60))


# ---------------------------------------------------------------- bonhomme de neige
bx, by = 0.33, 0.20
add_sphere("Bonhomme_Bas", 0.095, (bx, by, FLOOR + 0.07), mat_neige)
add_sphere("Bonhomme_Milieu", 0.068, (bx, by, FLOOR + 0.20), mat_neige)
add_sphere("Bonhomme_Tete", 0.05, (bx, by, FLOOR + 0.30), mat_neige)
add_cone("Bonhomme_Nez", 0.012, 0.05, (bx, by - 0.06, FLOOR + 0.30),
         mat_carotte, rot=(math.radians(-90), 0, 0))
add_sphere("Bonhomme_OeilG", 0.007, (bx - 0.02, by - 0.045, FLOOR + 0.32), mat_charbon, seg=8, ring=6)
add_sphere("Bonhomme_OeilD", 0.007, (bx + 0.02, by - 0.045, FLOOR + 0.32), mat_charbon, seg=8, ring=6)
for k in range(2):
    add_sphere("Bonhomme_Bouton%d" % k, 0.008, (bx, by - 0.062, FLOOR + 0.17 + 0.05 * k),
               mat_bouton, seg=8, ring=6)


# ---------------------------------------------------------------- réverbères
for i, a in enumerate([math.radians(0), math.radians(120), math.radians(240)]):
    lx, ly = 0.66 * math.cos(a), 0.66 * math.sin(a)
    add_cyl("Reverbere%d_Poteau" % i, 0.009, 0.4, (lx, ly, FLOOR + 0.2), mat_charbon, verts=12)
    add_sphere("Reverbere%d_Lampe" % i, 0.03, (lx, ly, FLOOR + 0.43), mat_lampe, seg=12, ring=8)
    add_cone("Reverbere%d_Capit" % i, 0.04, 0.03, (lx, ly, FLOOR + 0.46), mat_or, verts=12)


# ---------------------------------------------------------------- flocons en suspension
fl_mesh = bpy.data.meshes.new("FloconMesh")
import bmesh
bm = bmesh.new()
bmesh.ops.create_icosphere(bm, subdivisions=1, radius=1.0)
bm.to_mesh(fl_mesh)
bm.free()
fl_mesh.materials.append(mat_flocon)

nb_flocons = 350
compte = 0
essais = 0
while compte < nb_flocons and essais < nb_flocons * 20:
    essais += 1
    p = Vector((random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(-1, 1)))
    if not (0.15 < p.length < 0.92):
        continue
    pos = GL_C + p
    if pos.z < 0.9:          # on garde les flocons au-dessus du village
        continue
    ob = bpy.data.objects.new("Flocon%d" % compte, fl_mesh)
    ob.location = pos
    s = random.uniform(0.008, 0.02)
    ob.scale = (s, s, s)
    scene.collection.objects.link(ob)
    compte += 1


# ---------------------------------------------------------------- monde sombre
world = bpy.data.worlds.new("Monde")
scene.world = world
world.use_nodes = True
bg = world.node_tree.nodes["Background"]
bg.inputs["Color"].default_value = (0.01, 0.012, 0.025, 1.0)
bg.inputs["Strength"].default_value = 1.0


# ---------------------------------------------------------------- lumières studio
def lampe(name, loc, energy, color, size):
    lum = bpy.data.lights.new(name, type='AREA')
    lum.energy = energy
    lum.color = color
    lum.size = size
    ob = bpy.data.objects.new(name, lum)
    ob.location = loc
    scene.collection.objects.link(ob)
    c = ob.constraints.new('TRACK_TO')
    c.target = pivot
    return ob


# pivot de la caméra (cible commune lumières/caméra)
pivot = bpy.data.objects.new("Pivot", None)
pivot.location = (0, 0, 1.25)
scene.collection.objects.link(pivot)

lampe("CleChaleureuse", (3.5, -2.5, 4.0), 600, (1.0, 0.87, 0.72), 3.0)
lampe("ContreJourBleu", (-3.5, 3.0, 2.5), 350, (0.55, 0.7, 1.0), 2.0)
lampe("Remplissage", (-2.5, -3.0, 1.5), 120, (0.9, 0.9, 1.0), 2.5)


# ---------------------------------------------------------------- caméra
cam_data = bpy.data.cameras.new("Camera")
cam_data.lens = 55
cam_data.dof.use_dof = True
cam_data.dof.focus_object = pivot
cam_data.dof.aperture_fstop = 3.5
cam = bpy.data.objects.new("Camera", cam_data)
cam.parent = pivot
cam.location = (3.3, -3.3, 1.35)   # trois quarts, légèrement au-dessus
scene.collection.objects.link(cam)
scene.camera = cam
c = cam.constraints.new('TRACK_TO')
c.target = pivot
c.track_axis = 'TRACK_NEGATIVE_Z'
c.up_axis = 'UP_Y'


# ---------------------------------------------------------------- rendu
n_images = int(os.environ.get("IMAGES", "0"))

if n_images > 0:
    # animation : tour complet de la caméra autour de la boule
    scene.cycles.samples = 32
    scene.frame_start = 1
    scene.frame_end = n_images
    pivot.rotation_euler = (0, 0, 0)
    pivot.keyframe_insert("rotation_euler", frame=1)
    pivot.rotation_euler = (0, 0, 2 * math.pi)
    pivot.keyframe_insert("rotation_euler", frame=n_images + 1)
    for fc in pivot.animation_data.action.fcurves:
        for kp in fc.keyframe_points:
            kp.interpolation = 'LINEAR'
    out = os.path.join(HERE, "tour")
    os.makedirs(out, exist_ok=True)
    scene.render.filepath = out + os.sep
    print("Rendu animation : %d images dans %s" % (n_images, out))
    bpy.ops.render.render(animation=True)
else:
    scene.cycles.samples = 64
    scene.render.filepath = os.path.join(HERE, "rendu.png")
    print("Rendu image fixe ->", scene.render.filepath)
    bpy.ops.render.render(write_still=True)

print("Terminé.")