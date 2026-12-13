# Cargo spatial - construction parametrique (1u = 1m, avant = +Y, haut = +Z, sol z=0)
# blender -b -P modeles/cargo.py
import bpy, bmesh, math
from mathutils import Vector, Matrix

bpy.ops.wm.read_factory_settings(use_empty=True)

# ---------------------------------------------------------------- materiaux
def mat(name, col, rough=0.6, emit=None, strength=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*col, 1.0)
    b.inputs["Roughness"].default_value = rough
    if emit:
        b.inputs["Emission Color"].default_value = (*emit, 1.0)
        b.inputs["Emission Strength"].default_value = strength
    return m

M_ORANGE = mat("orange_brule", (0.62, 0.20, 0.07))
M_CREME  = mat("creme", (0.72, 0.64, 0.50))
M_STEEL  = mat("acier_fonce", (0.06, 0.065, 0.075), 0.55)
M_VERRE  = mat("verre_cage", (0.10, 0.14, 0.17), 0.15)
M_GLOW   = mat("coeur_orange", (0.9, 0.35, 0.05), 0.4, emit=(1.0, 0.45, 0.10), strength=6.0)
M_JAUNE  = mat("coeur_pale", (0.95, 0.90, 0.60), 0.4, emit=(1.0, 0.95, 0.65), strength=3.0)
M_VIF    = mat("coeur_vif", (0.90, 0.40, 0.08), 0.4, emit=(1.0, 0.50, 0.12), strength=2.0)
M_SOMBR  = mat("coeur_sombre", (0.70, 0.28, 0.05), 0.4, emit=(0.9, 0.38, 0.08), strength=0.8)
M_NOIR   = mat("noir", (0.015, 0.015, 0.018), 0.8)

# ---------------------------------------------------------------- helpers
def mesh_obj(name, verts, faces, m):
    me = bpy.data.meshes.new(name); me.from_pydata(verts, [], faces); me.validate()
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); me.materials.append(m)
    bpy.context.collection.objects.link(ob)
    return ob

def loft(name, rings, m, cap0=True, cap1=True):
    n = len(rings[0]); verts = []; faces = []
    for r in rings: verts.extend(r)
    nr = len(rings)
    for i in range(nr - 1):
        for j in range(n):
            k = (j + 1) % n
            faces.append((i*n+j, i*n+k, (i+1)*n+k, (i+1)*n+j))
    if cap0: faces.append(tuple(range(n-1, -1, -1)))
    if cap1: faces.append(tuple(range((nr-1)*n, nr*n)))
    return mesh_obj(name, verts, faces, m)

def octo(y, w, z0, z1, ct=1.3, cb=None):
    if cb is None: cb = ct
    pts = [(-w+cb, z0), (w-cb, z0), (w, z0+cb), (w, z1-ct),
           (w-ct, z1), (-w+ct, z1), (-w, z1-ct), (-w, z0+cb)]
    return [(x, y, z) for x, z in pts]

def cylinder(name, r, a, b, m, seg=20, cap0=True, cap1=True):
    a = Vector(a); b = Vector(b); d = (b - a); dn = d.normalized()
    up = Vector((0, 0, 1)) if abs(dn.z) < 0.9 else Vector((1, 0, 0))
    x = dn.cross(up).normalized(); y = dn.cross(x).normalized()
    rings = []
    for p in (a, b):
        rings.append([tuple(p + x*math.cos(2*math.pi*k/seg)*r + y*math.sin(2*math.pi*k/seg)*r)
                      for k in range(seg)])
    return loft(name, rings, m, cap0=cap0, cap1=cap1)

def box(name, c, s, m):
    x, y, z = c; hx, hy, hz = s[0]/2, s[1]/2, s[2]/2
    verts = [(x+dx*hx, y+dy*hy, z+dz*hz) for dz in (-1, 1) for dy in (-1, 1) for dx in (-1, 1)]
    faces = [(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]
    return mesh_obj(name, verts, faces, m)

def box0(name, s, m):
    hx, hy, hz = s[0]/2, s[1]/2, s[2]/2
    verts = [(dx*hx, dy*hy, dz*hz) for dz in (-1, 1) for dy in (-1, 1) for dx in (-1, 1)]
    faces = [(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]
    return mesh_obj(name, verts, faces, m)

def torus(name, R, r, loc, m, axis='Y', maj=26, mino=10):
    rot = {'Y': (math.pi/2, 0, 0), 'X': (0, math.pi/2, 0), 'Z': (0, 0, 0)}[axis]
    bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r,
                                     major_segments=maj, minor_segments=mino,
                                     location=loc, rotation=rot)
    ob = bpy.context.active_object; ob.name = name
    ob.data.materials.append(m)
    return ob

def blade(name, ang, loc, m, s=(0.55, 0.30, 0.12)):
    ob = box0(name, s, m)
    ob.matrix_world = Matrix.Translation(loc) @ Matrix.Rotation(ang, 4, 'Y')
    return ob

def strut(name, p0, p1, w=0.12, m=None):
    """montant rectangulaire de section w entre p0 et p1"""
    m = m if m else M_ORANGE
    p0 = Vector(p0); p1 = Vector(p1); d = p1 - p0
    ob = box0(name, (w, d.length, w), m)
    ob.matrix_world = Matrix.Translation((p0 + p1) / 2) @ d.to_track_quat('Y', 'Z').to_matrix().to_4x4()
    return ob

# ------------------------------------------------------- patchwork (materiaux par face)
PAL = {'O': 0, 'C': 1, 'G': 2}   # orange / creme / gris acier

def sym8(code):
    """code de 4 caracteres c0..c3 -> 8 faces, symetrie gauche-droite:
    c4=c2, c5=c1, c6=c0, c7=c3"""
    c = list(code)
    return [c[0], c[1], c[2], c[3], c[2], c[1], c[0], c[3]]

def patchwork(name, rings, colors, mats=(M_ORANGE, M_CREME, M_STEEL), cap0=True, cap1=True):
    """coque en lattes; colors[i][j] = index de materiau pour la face j de la tranche i"""
    n = len(rings[0]); verts = []; faces = []; midx = []
    for r in rings: verts.extend(r)
    for i in range(len(rings) - 1):
        for j in range(n):
            k = (j + 1) % n
            faces.append((i*n+j, i*n+k, (i+1)*n+k, (i+1)*n+j)); midx.append(colors[i][j])
    if cap0: faces.append(tuple(range(n-1, -1, -1))); midx.append(colors[0][0])
    if cap1: faces.append(tuple(range((len(rings)-1)*n, len(rings)*n))); midx.append(colors[-1][0])
    me = bpy.data.meshes.new(name); me.from_pydata(verts, [], faces); me.validate()
    for m in mats: me.materials.append(m)
    for p, mi in zip(me.polygons, midx): p.material_index = mi
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob)
    return ob

def joint(name, y, w, z0, z1, ct=1.3):
    """joint acier de 4 cm de large, saillie de 3 cm, entre deux tranches"""
    loft(name, [octo(y-0.02, w, z0-0.03, z1+0.03, ct), octo(y+0.02, w, z0-0.03, z1+0.03, ct)], M_STEEL)

# ================================================================ coque : patchwork 10 tranches x 8 pans
def coque():
    R = [octo(6.95, 3.15, 3.9, 8.9, 1.3), octo(5.1, 3.15, 3.9, 8.9, 1.3),
         octo(3.3, 3.15, 3.9, 8.9, 1.3), octo(1.5, 3.15, 3.9, 8.9, 1.3),
         octo(0.9, 3.40, 3.6, 9.2, 1.4), octo(-1.3, 3.40, 3.6, 9.2, 1.4),
         octo(-3.5, 3.40, 3.6, 9.2, 1.4),
         octo(-4.1, 3.30, 3.7, 9.0, 1.35), octo(-6.05, 3.30, 3.7, 9.0, 1.35),
         octo(-8.0, 3.30, 3.7, 9.0, 1.35),
         octo(-9.8, 3.05, 5.7, 8.5, 1.2)]
    # table ecrite a la main, symetrique g-d, ~55 % orange / 35 % creme / 10 % gris
    codes = ["OOOO", "OOCC", "COOG", "OOOO", "COOG",
             "CCOO", "CGOO", "CGOO", "COOG", "CCOO"]
    colors = [[PAL[ch] for ch in sym8(c)] for c in codes]
    patchwork("coque", R, colors)
    # joints acier de 4 cm entre les tranches (collars aux marches de rayon)
    for i, (y, w, z0, z1, ct) in enumerate([
            (5.1, 3.18, 3.9, 8.9, 1.3), (3.3, 3.18, 3.9, 8.9, 1.3),
            (1.5, 3.43, 3.6, 9.2, 1.4), (-1.3, 3.43, 3.6, 9.2, 1.4),
            (-3.5, 3.55, 3.55, 9.25, 1.45), (-6.05, 3.33, 3.7, 9.0, 1.35),
            (-8.0, 3.33, 3.7, 9.0, 1.35)]):
        joint(f"joint_coque_{i}", y, w, z0, z1, ct)

# ================================================================ cockpit : cage vitree
def cockpit():
    # --- nez plein orange, de z=4.2 a 5.6, ferme de tous les cotes
    def rect(y, hw, z0, z1):
        return [(-hw, y, z0), (hw, y, z0), (hw, y, z1), (-hw, y, z1)]
    loft("nez_plein", [rect(6.5, 2.60, 4.15, 5.60), rect(9.6, 1.90, 4.20, 5.60),
                       rect(10.0, 1.35, 4.45, 5.45)], M_ORANGE)
    # --- bandeau sombre + deux phares
    box("bandeau", (0, 9.78, 4.90), (3.5, 0.55, 0.55), M_STEEL)
    for s in (1, -1):
        tag = 'd' if s > 0 else 'g'
        cylinder(f"phaire_boitier_{tag}", 0.17, (0.6*s, 9.95, 4.90), (0.6*s, 10.08, 4.90), M_STEEL, 12)
        cylinder(f"phaire_{tag}", 0.11, (0.6*s, 10.06, 4.90), (0.6*s, 10.14, 4.90), M_GLOW, 12)
    # --- cage vitree : contours arriere (y=6.9) et avant (y=9.6), toit (z=7.9)
    zb, zt = 5.6, 7.9
    blb = Vector((-2.5, 6.9, zb)); brb = Vector((2.5, 6.9, zb))
    bfl = Vector((-1.9, 9.6, zb)); bfr = Vector((1.9, 9.6, zb))
    tlb = Vector((-1.6, 6.9, zt)); trb = Vector((1.6, 6.9, zt))
    tfl = Vector((-1.2, 8.0, zt)); tfr = Vector((1.2, 8.0, zt))
    mbl = (blb + bfl) / 2; mbr = (brb + bfr) / 2
    mtl = (tlb + tfl) / 2; mtr = (trb + tfr) / 2
    bfm = (bfl + bfr) / 2; tfm = (tfl + tfr) / 2
    def pane(name, pts):
        return mesh_obj(name, [tuple(p) for p in pts], [tuple(range(len(pts)))], M_VERRE)
    pane("pare_brise", [bfl, bfr, tfr, tfl])          # grand pare-brise incline
    pane("toit_vitre", [tlb, tfl, tfr, trb])          # toit vitre
    pane("vitre_side_ar_d", [brb, mbr, mtr, trb])     # grande vitre side arriere
    pane("vitre_angle_d", [mbr, bfr, tfr, mtr])       # vitre d'angle
    pane("vitre_side_ar_g", [blb, mbl, mtl, tlb])
    pane("vitre_angle_g", [mbl, bfl, tfl, mtl])
    # --- montants orange 12 cm sur chaque arete entre deux vitres
    edges = [
        (blb, mbl), (mbl, bfl), (bfl, bfm), (bfm, bfr), (bfr, mbr), (mbr, brb), (blb, brb),
        (tlb, mtl), (mtl, tfl), (tfl, tfm), (tfm, tfr), (tfr, mtr), (mtr, trb), (trb, tlb),
        (blb, tlb), (mbl, mtl), (bfl, tfl), (bfr, tfr), (mbr, mtr), (brb, trb),
        (bfm, tfm),                                     # milieu du pare-brise
        ((brb + mbr) / 2, (trb + mtr) / 2),            # milieu grande vitre
        ((mbr + bfr) / 2, (mtr + tfr) / 2),            # milieu vitre d'angle
        ((blb + mbl) / 2, (tlb + mtl) / 2),
        ((mbl + bfl) / 2, (mtl + tfl) / 2),
        ((mbl + tlb) / 2, (mtl + tfl) / 2),
        ((tlb + trb) / 2, tfm),                        # milieu du toit
    ]
    for i, (p, q) in enumerate(edges):
        strut(f"montant_{i}", p, q, 0.12)
    # --- deux antennes fines pointees vers l'avant
    for s in (1, -1):
        tag = 'd' if s > 0 else 'g'
        cylinder(f"antenne_{tag}", 0.045, (1.5*s, 8.6, 4.75), (2.1*s, 11.9, 4.55), M_STEEL, 8)

# ================================================================ moteurs : patchwork 6 tranches x 12 secteurs
def moteur_base(s):
    tag = 'd' if s > 0 else 'g'; cx = 5.4*s; cz = 6.9
    ys = [0.6, -0.6, -3.2, -6.4, -7.6, -8.8, -10.0]
    rings = [[(cx + 2.1*math.cos(2*math.pi*k/12), y, cz + 2.1*math.sin(2*math.pi*k/12))
              for k in range(12)] for y in ys]
    # leve avant orange, large bande creme, large bande orange, anneau gris,
    # bande creme, tuyere gris acier sur le dernier 1,2 m
    codes = ["OOOOOOOOOOOO", "CCOOCCCCCCCC", "OOOOOOOOCCOO",
             "GGGGGGGGGGGG", "CCGGCCCCCCCC", "GGGGGGGGGGGG"]
    colors = [[PAL[c] for c in code] for code in codes]
    patchwork(f"moteur_{tag}", rings, colors, cap0=False, cap1=True)
    for i, y in enumerate([-0.6, -3.2, -6.4, -7.6, -8.8]):
        torus(f"joint_mot_{tag}_{i}", 2.13, 0.05, (cx, y, cz), M_STEEL, axis='Y', maj=24, mino=6)
    # deux bras épais vers la coque
    box(f"bras_avant_{tag}", (cx*0.82, -1.8, cz), (3.0, 1.2, 1.7), M_ORANGE)
    box(f"bras_arriere_{tag}", (cx*0.82, -3.4, cz), (3.0, 1.2, 1.7), M_ORANGE)
    empty = bpy.data.objects.new(f"reacteur_{tag}", None)
    empty.location = (cx, -10.6, cz); empty.empty_display_size = 0.5
    bpy.context.collection.objects.link(empty)

# ================================================================ ETAPE 1 : ailes
def aile(s):
    tag = 'd' if s > 0 else 'g'
    def ring(x, yf, t):
        return [(x*s, yf, 6.6+t), (x*s, -7.1, 6.6+t), (x*s, -7.1, 6.6-t), (x*s, yf, 6.6-t)]
    # racine orange, bout creme (comme la maquette)
    loft(f"aile_racine_{tag}", [ring(7.4, -1.5, 0.25), ring(11.2, -3.85, 0.146)], M_ORANGE)
    loft(f"aile_bout_{tag}", [ring(11.2, -3.85, 0.146), ring(12.9, -4.9, 0.10)], M_CREME)

# ================================================================ derives : 20 deg au-dessus de l'horizontale
def derive(s):
    tag = 'd' if s > 0 else 'g'
    t20 = math.tan(math.radians(20))
    RF = Vector((1.6*s, -8.2, 8.95)); RR = Vector((1.6*s, -9.9, 8.95))
    TR = Vector((4.6*s, -11.6, 8.95 + 3.0*t20)); TF = Vector((4.6*s, -9.9, 8.95 + 3.0*t20))
    n = (RR - RF).cross(TF - RF).normalized()
    if n.z < 0: n = -n
    t = n * 0.10                      # deux fois plus fines
    base = [RF, RR, TR, TF]
    verts = [tuple(p) for p in base] + [tuple(p + t) for p in base]
    faces = [(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]
    mesh_obj(f"derive_{tag}", verts, faces, M_ORANGE)
    # grille a cinq lames sur le dessus
    dspan = (TF - RF).normalized(); dchord = (RR - RF).normalized()
    for k in range(5):
        c = RF.lerp(TF, 0.22 + 0.14*k) + n * 0.03
        M = Matrix(((dspan.x, dchord.x, n.x, c.x),
                    (dspan.y, dchord.y, n.y, c.y),
                    (dspan.z, dchord.z, n.z, c.z),
                    (0, 0, 0, 1)))
        ob = box0(f"lame_derive_{tag}_{k}", (0.18, 1.2, 0.06), M_STEEL)
        ob.matrix_world = M

# ================================================================ pattes -> objet "train"
def patin(name, xc, y0, dy):
    """patin incline : epais 0,5 au centre, 0,15 a la pointe relevee"""
    prof = [(0.0, 0.0), (1.25*dy, 0.30), (1.25*dy, 0.45), (0.0, 0.50)]
    verts = [(xc-0.225, y0+py, pz) for py, pz in prof] + [(xc+0.225, y0+py, pz) for py, pz in prof]
    faces = [(0,1,2,3), (4,5,6,7), (0,4,5,1), (1,5,6,2), (2,6,7,3), (3,7,4,0)]
    return mesh_obj(name, verts, faces, M_ORANGE)

def pattes():
    parts = []
    for s in (1, -1):
        tag = 'd' if s > 0 else 'g'
        for y in (2.3, -6.9):
            yf = 'a' if y > 0 else 'r'
            # haut de jambe orange large de 1,3 m, de la coque jusqu'a z=1,4
            r0 = [(2.55*s-0.65, y-0.75, 4.30), (2.55*s+0.65, y-0.75, 4.30),
                  (2.55*s+0.65, y+0.75, 4.30), (2.55*s-0.65, y+0.75, 4.30)]
            r1 = [(3.35*s-0.65, y-0.55, 1.40), (3.35*s+0.65, y-0.55, 1.40),
                  (3.35*s+0.65, y+0.55, 1.40), (3.35*s-0.65, y+0.55, 1.40)]
            parts.append(loft(f"jambe_{tag}{yf}", [r0, r1], M_ORANGE))
            # piece creme entre jambe et cheville
            def rect(z, hw):
                return [(3.35*s-hw, y-hw, z), (3.35*s+hw, y-hw, z), (3.35*s+hw, y+hw, z), (3.35*s-hw, y+hw, z)]
            parts.append(loft(f"piece_{tag}{yf}", [rect(1.42, 0.55), rect(0.95, 0.42)], M_CREME))
            # cheville mecanique gris acier plus fine
            parts.append(cylinder(f"cheville_{tag}{yf}", 0.20, (3.35*s-0.50, y, 0.85), (3.35*s+0.50, y, 0.85), M_STEEL, 12))
            parts.append(box(f"boitier_cheville_{tag}{yf}", (3.35*s, y, 0.62), (0.50, 0.60, 0.45), M_STEEL))
            # pied en deux patins oranges inclines, pointe avant et pointe arriere
            parts.append(patin(f"patin_av_{tag}{yf}", 3.35*s, y, 1))
            parts.append(patin(f"patin_ar_{tag}{yf}", 3.35*s, y, -1))
            # verin gris acier epais de 20 cm, de la coque a la cheville
            parts.append(cylinder(f"verin_{tag}{yf}", 0.10, (1.7*s, y-1.15, 4.10), (3.25*s, y-0.55, 0.90), M_STEEL, 10))
    for o in bpy.context.scene.objects: o.select_set(False)
    for o in parts: o.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    bpy.context.active_object.name = "train"

coque(); cockpit()
for s in (1, -1):
    moteur_base(s); aile(s); derive(s)
pattes()

# ================================================================ moteurs en detail
def coeur_cane(name, cx, cz, y0, y1, r0):
    """cane au fond d'une bouche : 3 anneaux d'emission, sombre contre la paroi,
    vif a mi-hauteur, jaune pale au centre"""
    def ring(y, r):
        return [(cx + r*math.cos(2*math.pi*k/16), y, cz + r*math.sin(2*math.pi*k/16)) for k in range(16)]
    t = y1 - y0
    rings = [ring(y0 + t*f, r0*r) for f, r in ((0.0, 1.0), (0.45, 0.66), (0.75, 0.33), (1.0, 0.03))]
    colors = [[0]*16, [1]*16, [2]*16]
    return patchwork(name, rings, colors, mats=(M_SOMBR, M_VIF, M_JAUNE), cap0=False, cap1=True)

def moteur_detail(s):
    tag = 'd' if s > 0 else 'g'; cx = 5.4*s; cz = 6.9
    # --- leve ronde orange + gueule sombre
    torus(f"levre_{tag}", 1.82, 0.30, (cx, 0.6, cz), M_ORANGE)
    cylinder(f"gueule_{tag}", 1.78, (cx, 0.75, cz), (cx, -0.9, cz), M_STEEL, 24, cap0=False)
    # --- couronne de 20 lames acier autour de la leve, 1 m de long, visibles de cote
    #     saillie radiale limitee a 6 cm au-dela de la leve (rayon ext. 2.18)
    for k in range(20):
        a = 2*math.pi*k/20
        ob = box0(f"lame_{tag}_{k}", (0.09, 1.0, 0.42), M_STEEL)
        ob.matrix_world = (Matrix.Translation((cx + 1.97*math.cos(a), 0.05, cz + 1.97*math.sin(a)))
                           @ Matrix.Rotation(math.pi/2 - a, 4, 'Y'))
    # --- cane emis au fond de la gueule
    coeur_cane(f"coeur_avant_{tag}", cx, cz, -0.30, -0.85, 1.45)
    # --- tuyere arriere : tube creux gris fonce, lames, cane emis au fond
    torus(f"tuyere_{tag}", 1.82, 0.28, (cx, -10.0, cz), M_STEEL)
    cylinder(f"entonnoir_{tag}", 1.7, (cx, -9.9, cz), (cx, -10.55, cz), M_STEEL, 24, cap0=False, cap1=False)
    for k in range(12):
        a = k * math.pi / 6 + math.pi / 12
        blade(f"lame_ar_{tag}_{k}", a, (cx + 1.30*math.cos(a), -10.25, cz + 1.30*math.sin(a)), M_STEEL)
    coeur_cane(f"coeur_arriere_{tag}", cx, cz, -9.95, -10.60, 1.50)
    # --- deux petites plaques + une poignee sur le flanc exterieur
    xo = cx + s*2.06
    box(f"plaque_mot1_{tag}", (xo, -2.8, cz+0.4), (0.07, 0.62, 0.45), M_CREME)
    box(f"plaque_mot2_{tag}", (xo, -7.2, cz-0.5), (0.07, 0.75, 0.50), M_STEEL)
    for k, yy in enumerate((-5.05, -4.35)):
        box(f"poignee_fix{k}_{tag}", (cx + s*1.97, yy, cz+0.75), (0.18, 0.10, 0.18), M_STEEL)
    cylinder(f"poignee_{tag}", 0.045, (cx + s*2.02, -5.05, cz+0.82), (cx + s*2.02, -4.35, cz+0.82), M_STEEL, 8)

# ================================================================ ETAPE 4 : tuyaux, grilles, trappes, rampe
def arriere():
    # cadre octogonal sombre plus large que la coque
    loft("cadre_arriere", [octo(-9.95, 3.30, 5.30, 8.80, 1.2), octo(-9.75, 3.30, 5.30, 8.80, 1.2)], M_STEEL)
    # rampe occupant toute la largeur du cadre
    box("rampe", (0, -9.98, 6.90), (3.20, 0.14, 2.50), M_ORANGE)
    box("rampe_bande", (0, -10.02, 6.10), (3.20, 0.10, 0.70), M_CREME)
    box("rampe_lèvre", (0, -10.02, 8.05), (3.20, 0.10, 0.20), M_STEEL)
    # deux bouches rondes creuses au-dessus de la rampe
    for s in (1, -1):
        tag = 'd' if s > 0 else 'g'
        torus(f"bourlet_{tag}", 0.34, 0.10, (1.0*s, -10.05, 8.40), M_STEEL)
        cylinder(f"bouche_{tag}", 0.30, (1.0*s, -9.95, 8.40), (1.0*s, -10.08, 8.40), M_NOIR, 16)

def flancs():
    # tuyaux plus gros (rayon 0,22), acier et creme, plaques contre la coque,
    # coudes rentres dedans ; grille a six lames dessous ; porte
    for s in (1, -1):
        tag = 'd' if s > 0 else 'g'
        cylinder(f"tuyau_{tag}", 0.22, (3.22*s, 5.9, 5.9), (3.22*s, 1.4, 5.9), M_STEEL, 14)
        cylinder(f"tuyau_coude_{tag}", 0.22, (3.22*s, 5.9, 5.9), (3.02*s, 6.7, 5.3), M_STEEL, 14)
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.29, segments=12, ring_count=8, location=(3.22*s, 5.9, 5.9))
        ob = bpy.context.active_object; ob.name = f"coude_{tag}"; ob.data.materials.append(M_STEEL)
        cylinder(f"tuyau2_{tag}", 0.22, (3.18*s, 6.1, 7.3), (3.18*s, 1.6, 7.3), M_CREME, 14)
        cylinder(f"tuyau2_coude_{tag}", 0.22, (3.18*s, 6.1, 7.3), (2.98*s, 6.8, 6.7), M_CREME, 14)
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.29, segments=12, ring_count=8, location=(3.18*s, 6.1, 7.3))
        ob = bpy.context.active_object; ob.name = f"coude2_{tag}"; ob.data.materials.append(M_CREME)
        for k in range(6):
            box(f"lame_grille_{tag}_{k}", (3.16*s, 3.8, 5.15 + 0.14*k), (0.07, 2.4, 0.07), M_STEEL)
        box(f"porte_{tag}", (3.17*s, 2.0, 4.75), (0.05, 1.3, 1.4), M_STEEL)

def dessus():
    # grande plaque acier a bords biseautes (20 cm de haut)
    box("plaque_dos", (0, -6.6, 9.05), (4.6, 3.4, 0.20), M_STEEL)
    # trois petits equipements dessus
    box("equip1", (-1.4, -6.2, 9.30), (0.8, 1.2, 0.40), M_STEEL)
    box("equip2", (0.2, -7.0, 9.28), (1.0, 0.8, 0.30), M_CREME)
    box("equip3", (1.5, -6.4, 9.29), (0.6, 1.0, 0.35), M_STEEL)

    # tourelle couchee sur l'axe du dos (remplace l'ancienne trappe ronde),
    # 60 cm de relief max : embase grise, deux blocs creme vers l'avant,
    # capot ovale, bras vers l'arrière
    box("tur_embbase", (0, 4.75, 9.02), (1.5, 1.7, 0.24), M_STEEL)
    box("tur_bloc_d", (0.42, 5.75, 9.12), (0.55, 1.15, 0.44), M_CREME)
    box("tur_bloc_g", (-0.42, 5.75, 9.12), (0.55, 1.15, 0.44), M_CREME)
    capot = cylinder("tur_capot", 0.50, (0, 3.35, 8.95), (0, 3.35, 9.45), M_STEEL, 16)
    for v in capot.data.vertices: v.co.y = 3.35 + (v.co.y - 3.35) * 1.5   # ovale allonge
    box("tur_bras", (0, 1.70, 9.38), (0.45, 2.20, 0.24), M_STEEL)
    box("tur_bras_fin", (0, 0.85, 9.30), (0.60, 0.50, 0.40), M_STEEL)

for s in (1, -1): moteur_detail(s)
arriere(); flancs(); dessus()

# ================================================================ ETAPE 5 : biseau + export
for ob in bpy.context.scene.objects:
    if ob.type == 'MESH':
        bv = ob.modifiers.new("biseau", 'BEVEL')
        bv.width = 0.02; bv.segments = 2
        bv.limit_method = 'ANGLE'; bv.angle_limit = math.radians(35)

dg = bpy.context.evaluated_depsgraph_get()
tris = 0
for ob in bpy.context.scene.objects:
    if ob.type == 'MESH':
        me = ob.evaluated_get(dg).to_mesh()
        tris += sum(len(p.vertices) - 2 for p in me.polygons)
        ob.evaluated_get(dg).to_mesh_clear()
print("triangles (bevel applique):", tris)

bpy.ops.export_scene.gltf(filepath="assets/cargo.glb", export_format='GLB', export_apply=True)
print("export OK")