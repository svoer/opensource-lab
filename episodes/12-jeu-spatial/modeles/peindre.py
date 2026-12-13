# Peinture du cargo par projection des 4 dessins orthographiques.
# blender -b -P modeles/peindre.py
# Importe assets/cargo.glb, projette peinture/{profil,face,arriere,dessus}.png
# sur les faces selon leur normale monde, exporte assets/cargo-peint.glb.
import bpy, bmesh, math
import numpy as np
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath="assets/cargo.glb")

# ---------------------------------------------------------------- images
ICHES = {}
for cle, chemin in (("profil", "peinture/profil.png"), ("face", "peinture/face.png"),
                    ("arriere", "peinture/arriere.png"), ("dessus", "peinture/dessus.png")):
    img = bpy.data.images.load(chemin)
    img.pack()
    ICHES[cle] = img

PX = {}
for cle, img in ICHES.items():
    w, h = img.size
    a = np.empty(w * h * 4, np.float32); img.pixels.foreach_get(a)
    PX[cle] = a.reshape(h, w, 4)

# cotes des vues : 1u = 1m, avant +Y, haut +Z
# profil : u=(12.5-y)/28  v=(14-z)/16   (nezo a gauche, meme image pour les 2 flancs)
# face   : u=(14-x)/28    v=(14-z)/16   (gauche image = x positif)
# arriere: u=(x+14)/28    v=(14-z)/16   (gauche image = x negatif)
# dessus : u=(12.5-y)/28  v=(14-x)/28   (nezo a gauche, haut image = x positif)
def uv_de(cle, x, y, z):
    if cle in ("profil", "dessus"):
        u = (12.5 - y) / 28.0
        v = (14.0 - z) / 16.0 if cle == "profil" else (14.0 - x) / 28.0
    elif cle == "face":
        u = (14.0 - x) / 28.0; v = (14.0 - z) / 16.0
    else:
        u = (x + 14.0) / 28.0; v = (14.0 - z) / 16.0
    return u, v

def echantillon(cle, u, v):
    if u is None or not (0.0 <= u < 1.0 and 0.0 <= v < 1.0):
        return None
    a = PX[cle]; h, w = a.shape[:2]
    xi = min(w - 1, max(0, int(u * w))); yi = min(h - 1, max(0, int((1.0 - v) * h)))
    return a[yi, xi, :3].copy()

def est_fond(col):
    return col is None or (col[0] > 0.55 and abs(col[0] - col[1]) < 0.06 and abs(col[1] - col[2]) < 0.06)

# ---------------------------------------------------------------- materiaux
def plat(name, col, rough=0.6, metal=0.25):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*col, 1.0)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    return m

def tex(name, img, rough=0.55, metal=0.35):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    t = m.node_tree.nodes.new("ShaderNodeTexImage"); t.image = img
    m.node_tree.links.new(t.outputs["Color"], b.inputs["Base Color"])
    return m

MAT_TEX = {cle: tex(f"peinture_{cle}", img) for cle, img in ICHES.items()}
MAT_SOMBRE = plat("dessous_usé", (0.13, 0.115, 0.105), 0.75, 0.2)
# palette limitee : au plus 16 materiaux plat_N pour tout le vaisseau
# (le moteur Godot accepte 256 surfaces par objet au plus)
PALETTE_MAX = 16
SEUIL_PALETTE = 0.12   # distance RVB sous ce seuil -> reutiliser le materiaux existant
cache_plat = {}
def _dist2(a, b):
    return sum((a[i] - b[i]) ** 2 for i in range(3))
def plat_de(col):
    # couleur existante assez proche : on reutilise
    for c, mat in cache_plat.items():
        if _dist2(col, c) < SEUIL_PALETTE ** 2:
            return mat
    # palette pleine : on renvoie le plus proche
    if len(cache_plat) >= PALETTE_MAX:
        plus_proche = min(cache_plat, key=lambda c: _dist2(col, c))
        return cache_plat[plus_proche]
    mat = plat(f"plat_{len(cache_plat)}", col)
    cache_plat[tuple(float(c) for c in col)] = mat
    return mat

# reglages des materiaux d'origine conserves
for m in bpy.data.materials:
    if not m.use_nodes: continue
    b = m.node_tree.nodes.get("Principled BSDF")
    if not b: continue
    if m.name == "acier_fonce":
        b.inputs["Metallic"].default_value = 0.8; b.inputs["Roughness"].default_value = 0.28
    elif m.name == "verre_cage":
        b.inputs["Base Color"].default_value = (0.05, 0.07, 0.09, 1.0)
        b.inputs["Metallic"].default_value = 0.0; b.inputs["Roughness"].default_value = 0.08
    elif m.name in ("orange_brule", "creme"):
        b.inputs["Metallic"].default_value = 0.25; b.inputs["Roughness"].default_value = 0.6

def est_emissif(m):
    if not m or not m.use_nodes: return False
    b = m.node_tree.nodes.get("Principled BSDF")
    if not b: return False
    return float(b.inputs["Emission Strength"].default_value) > 0.0

# ---------------------------------------------------------------- direction -> dessin
DIRECTIONS = [(Vector((1, 0, 0)), "profil"), (Vector((-1, 0, 0)), "profil"),
              (Vector((0, 1, 0)), "face"), (Vector((0, -1, 0)), "arriere"),
              (Vector((0, 0, 1)), "dessus")]

SEUIL_IMAGE = 0.5      # en dessous : pas d'image (evite etirages et coutures)
SEUIL_AIRE = 0.12      # petites faces : couleur unie échantillonnée

def _ajouter(me, m):
    me.materials.append(m)
    return len(me.materials) - 1

for ob in list(bpy.context.scene.objects):
    if ob.type != 'MESH':
        continue
    # les deux coeurs avant disparaissent : l'entrée d'air devient une turbine
    if ob.name.startswith("coeur_avant"):
        bpy.data.objects.remove(ob, do_unlink=True)
        continue
    me = ob.data
    mw = ob.matrix_world
    nm = mw.to_3x3().inverted().transposed()
    if not me.uv_layers:
        me.uv_layers.new(name="UVMap")
    uv = me.uv_layers.active.data

    # repere des materiaux d'origine
    orig = [p.material_index for p in me.polygons]
    for p in me.polygons:
        mo = me.materials[orig[p.index]]
        n = (nm @ p.normal).normalized()
        c = mw @ p.center
        # meilleure direction et dessin correspondant
        best = max(DIRECTIONS, key=lambda d: n.dot(d[0]))
        dot = n.dot(best[0])
        cle = best[1]
        u, v = uv_de(cle, c.x, c.y, c.z)
        for li in p.loop_indices:
            vt = mw @ me.vertices[me.loops[li].vertex_index].co
            uu, vv = uv_de(cle, vt.x, vt.y, vt.z)
            uv[li].uv = (uu, vv)
        if est_emissif(mo):
            continue                       # phares et coeurs arrieres gardent leur lueur
        if mo and mo.name == "verre_cage":
            continue                       # verrière sombre et lisse
        if mo and mo.name in ("acier_fonce", "noir"):
            continue                       # pièces grises en acier brillant
        if dot >= SEUIL_IMAGE and p.area >= SEUIL_AIRE:
            p.material_index = list(me.materials).index(MAT_TEX[cle]) \
                if MAT_TEX[cle] in list(me.materials) else _ajouter(me, MAT_TEX[cle])
        else:
            if dot < 0.0:
                cible = MAT_SOMBRE        # dessous : couleur sombre usée
            else:
                col = echantillon(cle, u, v)
                cible = plat_de(col) if not est_fond(col) else mo
            if cible is not mo:
                p.material_index = list(me.materials).index(cible) \
                    if cible in list(me.materials) else _ajouter(me, cible)

# ---------------------------------------------------------------- turbine d'entrée d'air
def disque(name, cx, cz, y, r, seg=28):
    verts = [(cx + r * math.cos(2 * math.pi * k / seg), y,
              cz + r * math.sin(2 * math.pi * k / seg)) for k in range(seg)]
    faces = [tuple(range(seg))]
    me = bpy.data.meshes.new(name); me.from_pydata(verts, [], faces); me.validate()
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    # on veut la normale vers l'avant (+Y)
    if bm.faces[0].normal.y < 0:
        bmesh.ops.reverse_faces(bm, faces=[bm.faces[0]])
    bm.to_mesh(me); bm.free()
    me.uv_layers.new(name="UVMap")
    for li in range(len(me.loops)):
        vt = me.vertices[me.loops[li].vertex_index].co
        me.uv_layers.active.data[li].uv = uv_de("face", vt.x, vt.y, vt.z)
    ob = bpy.data.objects.new(name, me); me.materials.append(MAT_TEX["face"])
    bpy.context.collection.objects.link(ob)
    return ob

for s in (1, -1):
    tag = 'd' if s > 0 else 'g'; cx = 5.4 * s; cz = 6.9
    disque(f"turbine_{tag}", cx, cz, 0.30, 1.72)          # 30 cm en retrait de la lèvre
    # moyeu acier au centre
    bpy.ops.mesh.primitive_cylinder_add(vertices=16, radius=0.28, depth=0.22,
                                        location=(cx, 0.30, cz), rotation=(math.pi / 2, 0, 0))
    hub = bpy.context.active_object; hub.name = f"turbine_moyeu_{tag}"
    hub.data.materials.append(bpy.data.materials["acier_fonce"])

# ------------------------------------------------- nettoyage des materiaux
# retirer de chaque objet les materiaux qu'aucune face n'utilise,
# en renumerotant material_index
for ob in bpy.context.scene.objects:
    if ob.type != 'MESH':
        continue
    me = ob.data
    utilises = sorted({p.material_index for p in me.polygons})
    if len(utilises) == len(me.materials):
        continue
    remap = {ancien: nouveau for nouveau, ancien in enumerate(utilises)}
    for p in me.polygons:
        p.material_index = remap[p.material_index]
    nouveaux = [me.materials[i] for i in utilises]
    me.materials.clear()
    for m in nouveaux:
        me.materials.append(m)

bpy.ops.export_scene.gltf(filepath="assets/cargo-peint.glb", export_format='GLB')
print("peinture exportee OK")