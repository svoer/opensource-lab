# -*- coding: utf-8 -*-
"""Station spatiale. Etapes 1-3 : volumes, interieur du hangar, couleurs/fenetres/panneaux/reservoirs/antennes."""
import bpy, math, random
from mathutils import Vector, Matrix

HERE = ".."
bpy.ops.wm.read_factory_settings(use_empty=True)

# ---------------------------------------------------------------- materiaux
def make_mat(name, color, rough=0.75, metal=0.0, emis=None, estr=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*color, 1.0)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if emis is not None:
        b.inputs["Emission Color"].default_value = (*emis, 1.0)
        b.inputs["Emission Strength"].default_value = estr
    return m

CREME, ORANGE, ACIER, VERRE, SOLAIRE, FENETRE, LUMIERE, SOL, MARQUAGE = range(9)
MATS = [
    make_mat("creme",   (0.72, 0.64, 0.50), 0.60, 0.0),
    make_mat("orange",  (0.62, 0.20, 0.07), 0.60, 0.0),
    make_mat("acier",   (0.06, 0.065, 0.075), 0.45, 0.65),
    make_mat("verre",   (0.05, 0.09, 0.16), 0.15, 0.40),
    make_mat("solaire", (0.03, 0.05, 0.14), 0.30, 0.30),
    make_mat("fenetre", (0.95, 0.92, 0.75), 0.40, 0.0, (0.95, 0.90, 0.70), 2.0),
    make_mat("lumiere", (0.95, 0.93, 0.85), 0.40, 0.0, (1.00, 0.95, 0.85), 5.0),
    make_mat("sol",     (0.72, 0.71, 0.68), 0.70, 0.0),
    make_mat("marquage",(0.85, 0.55, 0.15), 0.70, 0.0),
]

# ---------------------------------------------------------------- constructeur
class Part:
    def __init__(self):
        self.verts = []; self.faces = []; self.mats = []

    def add_poly(self, pts, m, expect=None):
        pts = [Vector(p) for p in pts]
        n = Vector((0, 0, 0))
        for i in range(len(pts)):
            a = pts[i]; b = pts[(i + 1) % len(pts)]
            n.x += (a.y - b.y) * (a.z + b.z)
            n.y += (a.z - b.z) * (a.x + b.x)
            n.z += (a.x - b.x) * (a.y + b.y)
        if expect is not None and n.dot(expect) < 0:
            pts.reverse()
        o = len(self.verts)
        self.verts.extend(pts)
        self.faces.append(list(range(o, o + len(pts))))
        self.mats.append(m)

    def box(self, c, s, m, rot=None):
        c = Vector(c); hx, hy, hz = Vector(s) / 2
        vs = [Vector((sx * hx, sy * hy, sz * hz)) for sz in (-1, 1)
              for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        if rot is not None:
            vs = [rot @ v for v in vs]
        vs = [v + c for v in vs]
        F = [((0, 3, 2, 1), (0, 0, -1)), ((4, 5, 6, 7), (0, 0, 1)),
             ((2, 3, 7, 6), (0, 1, 0)), ((0, 1, 5, 4), (0, -1, 0)),
             ((1, 2, 6, 5), (1, 0, 0)), ((0, 4, 7, 3), (-1, 0, 0))]
        for idx, en in F:
            e = rot @ Vector(en) if rot is not None else Vector(en)
            self.add_poly([vs[i] for i in idx], m, e)

    def cyl(self, p0, p1, r0, r1, m, n=20, cap0=True, cap1=True):
        p0 = Vector(p0); p1 = Vector(p1)
        ax = p1 - p0; ax.normalize()
        t = Vector((0, 0, 1)) if abs(ax.z) < 0.9 else Vector((1, 0, 0))
        u = ax.cross(t).normalized(); v = ax.cross(u).normalized()
        ring0 = [p0 + (u * math.cos(2 * math.pi * i / n) + v * math.sin(2 * math.pi * i / n)) * r0 for i in range(n)]
        ring1 = [p1 + (u * math.cos(2 * math.pi * i / n) + v * math.sin(2 * math.pi * i / n)) * r1 for i in range(n)]
        for i in range(n):
            j = (i + 1) % n
            am = (u * math.cos(math.pi * (i + .5) / n * 2) + v * math.sin(math.pi * (i + .5) / n * 2))
            self.add_poly([ring0[i], ring0[j], ring1[j], ring1[i]], m, am)
        if cap0:
            self.add_poly([p0] + ring0, m, -ax)
        if cap1:
            self.add_poly([p1] + ring1, m, ax)

    def tube(self, c, r_in, r_out, z0, z1, m, n=32):
        c = Vector(c)
        def ring(r, z):
            return [c + Vector((r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n), z)) for i in range(n)]
        o0, o1, i0, i1 = ring(r_out, z0), ring(r_out, z1), ring(r_in, z0), ring(r_in, z1)
        for i in range(n):
            j = (i + 1) % n
            am = Vector((math.cos(math.pi * (i + .5) / n * 2), math.sin(math.pi * (i + .5) / n * 2), 0))
            self.add_poly([o0[i], o0[j], o1[j], o1[i]], m, am)
            self.add_poly([i0[i], i0[j], i1[j], i1[i]], m, -am)
            self.add_poly([o1[i], o1[j], i1[j], i1[i]], m, (0, 0, 1))
            self.add_poly([o0[i], o0[j], i0[j], i0[i]], m, (0, 0, -1))

    def prism(self, pts, z0, z1, m):
        pts = [(x, y) for x, y in pts]
        lo = [Vector((x, y, z0)) for x, y in pts]
        hi = [Vector((x, y, z1)) for x, y in pts]
        N = len(pts)
        for i in range(N):
            j = (i + 1) % N
            dx = pts[j][0] - pts[i][0]; dy = pts[j][1] - pts[i][1]
            en = Vector((dy, -dx, 0)).normalized()
            self.add_poly([lo[i], lo[j], hi[j], hi[i]], m, en)
        self.add_poly(hi, m, (0, 0, 1))
        self.add_poly(lo, m, (0, 0, -1))

    def sphere(self, c, r, m, n=18, rings=10):
        c = Vector(c)
        def ring(ph):
            return [c + Vector((r * math.sin(ph) * math.cos(2 * math.pi * i / n),
                                r * math.sin(ph) * math.sin(2 * math.pi * i / n),
                                r * math.cos(ph))) for i in range(n)]
        top = c + Vector((0, 0, r)); bot = c - Vector((0, 0, r))
        r0 = ring(0)  # tous au pole nord (degeneres) ; on fait des ventilations
        r1 = ring(math.pi / rings)
        for i in range(n):
            j = (i + 1) % n
            mid = (top + r1[i] + r1[j]) / 3
            self.add_poly([top, r1[j], r1[i]], m, (mid - c))
        for k in range(1, rings - 1):
            ra, rb = ring(math.pi * k / rings), ring(math.pi * (k + 1) / rings)
            for i in range(n):
                j = (i + 1) % n
                mid = (ra[i] + ra[j] + rb[j] + rb[i]) / 4
                self.add_poly([ra[i], ra[j], rb[j], rb[i]], m, (mid - c))
        rl = ring(math.pi * (rings - 1) / rings)
        for i in range(n):
            j = (i + 1) % n
            mid = (bot + rl[i] + rl[j]) / 3
            self.add_poly([bot, rl[i], rl[j]], m, (mid - c))

    def make_object(self, name):
        me = bpy.data.meshes.new(name)
        me.from_pydata([tuple(v) for v in self.verts], [], self.faces)
        for mm in MATS:
            me.materials.append(mm)
        for p, mi in zip(me.polygons, self.mats):
            p.material_index = mi
        me.validate(); me.update()
        ob = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob

# ---------------------------------------------------------------- anneau
# profil de section : r de 110 a 130, z +-7, dessus/dessous plats, flancs en pente (CCW dans (r,z))
PROF = [(110, -4), (113, -7), (127, -7), (130, -4), (130, 4), (127, 7), (113, 7), (110, 4)]

def ring_segment(p, a0, a1, m, sub=3):
    def pt(a, rz):
        return Vector((math.cos(a) * rz[0], math.sin(a) * rz[0], rz[1]))
    for k in range(sub):
        b0 = a0 + (a1 - a0) * k / sub
        b1 = a0 + (a1 - a0) * (k + 1) / sub
        for i in range(len(PROF)):
            j = (i + 1) % len(PROF)
            r0, z0 = PROF[i]; r1, z1 = PROF[j]
            dx, dz = r1 - r0, z1 - z0
            am = (b0 + b1) / 2
            en = Vector((dz * math.cos(am), dz * math.sin(am), -dx))
            p.add_poly([pt(b0, PROF[i]), pt(b0, PROF[j]), pt(b1, PROF[j]), pt(b1, PROF[i])], m, en)
    p.add_poly([pt(a0, q) for q in PROF], m, Vector((math.sin(a0), -math.cos(a0), 0)))
    p.add_poly([pt(a1, q) for q in PROF], m, Vector((-math.sin(a1), math.cos(a1), 0)))

def build_anneau():
    p = Part()
    for i in range(24):
        a0 = i * math.pi / 12 + math.radians(0.15)
        a1 = (i + 1) * math.pi / 12 - math.radians(0.15)
        ring_segment(p, a0, a1, ORANGE if i % 3 == 0 else CREME)
        # joint en relief a la frontiere
        ab = i * math.pi / 12
        rot = Matrix.Rotation(ab, 3, "Z")
        c = Vector((math.cos(ab) * 120, math.sin(ab) * 120, 0))
        p.box(c, (22, 3.8, 15.8), ACIER, rot)
    # collier autour du moyeu (jeu de 2 m : moyeu r24 -> collier r26 interieur)
    p.tube(Vector((0, 0, 0)), 26, 32, -8, 8, CREME, n=32)
    # six rayons tubulaires
    for k in range(6):
        a = math.radians(30 + k * 60)
        d = Vector((math.cos(a), math.sin(a), 0))
        p.cyl(d * 30, d * 114, 4, 4, ACIER, n=12)
    # bandes orange sur le collier
    rng = random.Random(5)
    for k in range(6):
        a = math.radians(k * 60)
        rot = Matrix.Rotation(a, 3, "Z")
        p.box(Vector((math.cos(a) * 32.3, math.sin(a) * 32.3, 0)), (0.6, 12, 12), ORANGE, rot)
    # fenetres sur les flancs en pente de l'anneau, rangrees avec des trous au hasard
    for i in range(24):
        a0 = i * math.pi / 12
        for sgn in (1, -1):
            for off in (-0.17, 0.17):
                if rng.random() < 0.45:
                    continue
                a = a0 + math.pi / 24 + off
                u = Vector((math.cos(a), math.sin(a), 0))
                nv = (u * 3 + Vector((0, 0, sgn * 3))).normalized()
                ctr = u * 128.5 + Vector((0, 0, sgn * 5.5)) + nv * 0.02
                t = Vector((-math.sin(a), math.cos(a), 0))
                b = nv.cross(t)
                p.add_poly([ctr + t * 0.9 + b * 0.4, ctr + t * 0.9 - b * 0.4,
                            ctr - t * 0.9 - b * 0.4, ctr - t * 0.9 + b * 0.4], FENETRE, nv)
    # fenetres sur le collier (rangée, trous au hasard)
    for k in range(40):
        a = k * 2 * math.pi / 40
        if rng.random() < 0.35:
            continue
        u = Vector((math.cos(a), math.sin(a), 0))
        ctr = u * 32.22 + Vector((0, 0, 2.5))
        t = Vector((-math.sin(a), math.cos(a), 0))
        p.add_poly([ctr + t * 0.8 + Vector((0, 0, 0.35)), ctr + t * 0.8 - Vector((0, 0, 0.35)),
                    ctr - t * 0.8 - Vector((0, 0, 0.35)), ctr - t * 0.8 + Vector((0, 0, 0.35))], FENETRE, u)
    return p.make_object("anneau")

# ---------------------------------------------------------------- moyeu + hangar
HANG_XY = [(-24, 0), (24, 0), (32, 8), (32, 54), (24, 62), (-24, 62), (-32, 54), (-32, 8)]

def hangar_interieur(p):
    """Etape 2 : sol clair, piste marquee, bandes lumineuses plafond et contour de l'ouverture."""
    # dalle de sol claire, y 12..62, x +-24, epaisseur 0.3
    p.box((0, 37, -53.85), (48, 50, 0.3), SOL)
    # couloir central plus clair + pointilles orange de part et d'autre
    p.box((0, 37, -53.66), (8, 50, 0.08), LUMIERE)
    for xs in (-13, 13):
        for k in range(8):
            y = 16 + k * 6.2
            p.box((xs, y, -53.66), (1.0, 3.4, 0.08), MARQUAGE)
    # bandes lumineuses au plafond (2 longues + une paroi paroi)
    for xs in (-11, 11):
        p.box((xs, 37, -30.25), (3.2, 44, 0.5), LUMIERE)
    p.box((0, 37, -30.25), (2.0, 44, 0.5), LUMIERE)
    # bandes lumineuses sur le tour de l'ouverture (montants + linteau), posees en surface
    for xs in (-23.9, 23.9):
        p.box((xs, 61.9, -42), (0.25, 0.25, 23.6), LUMIERE)
    p.box((0, 61.9, -30.15), (47.5, 0.25, 0.25), LUMIERE)
    # panneaux eclairés sur le mur du fond (y = 12, face vers +y)
    for xs in (-14, 0, 14):
        for zs in (-48, -38):
            p.box((xs, 12.15, zs), (7.5, 0.3, 5.0), LUMIERE)
    # plinthes sombres en bas des murs interieur
    for xs in (-23.85, 23.85):
        p.box((xs, 37, -53.2), (0.3, 50, 1.6), ACIER)
    p.box((0, 12.2, -53.2), (48, 0.3, 1.6), ACIER)

def build_moyeu():
    p = Part()
    # colonne par etages (le bas r12 passe dans le mur du fond du hangar sans le percer)
    p.cyl((0, 0, -70), (0, 0, -25), 12, 12, ACIER, n=24)
    p.cyl((0, 0, -25), (0, 0, -10), 24, 24, ACIER, n=32)
    p.cyl((0, 0, -10), (0, 0, 10), 24, 24, CREME, n=32)   # zone collier, r24 vs collier r26
    p.cyl((0, 0, 10), (0, 0, 36), 15, 15, ACIER, n=24)
    p.cyl((0, 0, 36), (0, 0, 54), 13, 13, CREME, n=24)
    # tour de controle vitrée
    p.cyl((0, 0, 54), (0, 0, 58), 17, 17, ACIER, n=24)
    p.cyl((0, 0, 58), (0, 0, 70), 16.5, 16.5, VERRE, n=24)
    p.cyl((0, 0, 70), (0, 0, 76), 17, 4, CREME, n=24)
    p.cyl((0, 0, 76), (0, 0, 78), 4, 3, ACIER, n=16)
    # faisceau d'antennes
    p.cyl((0, 0, 78), (0, 0, 95), 0.6, 0.15, ACIER, n=8)
    p.cyl((3, 2, 74), (3, 2, 88), 0.35, 0.1, ACIER, n=6)
    p.cyl((-3, -1, 74), (-3, -1, 84), 0.35, 0.1, ACIER, n=6)
    # hangar : dalles a coins coupés + murs
    p.prism(HANG_XY, -59, -54, CREME)      # dalle basse
    p.prism(HANG_XY, -30, -25, CREME)      # dalle haute
    p.prism([(24, 0), (32, 0), (32, 54), (24, 62)], -54, -30, CREME)   # mur droit
    p.prism([(-24, 0), (-32, 0), (-32, 54), (-24, 62)], -54, -30, CREME)  # mur gauche
    p.box((0, 6, -42), (48, 12, 24), ACIER)   # mur du fond
    hangar_interieur(p)
    panneaux_couleur(p)
    fenetres_moyeu(p)
    panneaux_solaires(p)
    reservoirs(p)
    paraboles(p)
    return p.make_object("moyeu")

def panneaux_couleur(p):
    """Grands panneaux crème/orange sur les étages du moyeu et le collier."""
    for k in range(6):   # panneaux orange sur l'étage sombre sous le collier (r24)
        a = math.radians(k * 60 + 30)
        rot = Matrix.Rotation(a, 3, "Z")
        p.box(Vector((math.cos(a) * 24.25, math.sin(a) * 24.25, -17.5)), (0.5, 11, 9), ORANGE, rot)
    for k in range(4):   # panneaux crème sur le mât (r15) + liseré orange
        a = math.radians(k * 90)
        rot = Matrix.Rotation(a, 3, "Z")
        p.box(Vector((math.cos(a) * 15.25, math.sin(a) * 15.25, 21)), (0.5, 9, 17), CREME, rot)
        p.box(Vector((math.cos(a) * 15.25, math.sin(a) * 15.25, 32)), (0.5, 6, 3), ORANGE, rot)
    for k in range(4):   # panneaux orange sur l'étage crème haut (r13)
        a = math.radians(k * 90 + 45)
        rot = Matrix.Rotation(a, 3, "Z")
        p.box(Vector((math.cos(a) * 13.25, math.sin(a) * 13.25, 44)), (0.5, 8, 8), ORANGE, rot)


def fenetres_moyeu(p):
    rng = random.Random(23)
    for r, z, cnt, skip in ((24.25, -14, 18, 0.5), (13.25, 49, 10, 0.35)):
        for k in range(cnt):
            a = k * 2 * math.pi / cnt
            if rng.random() < skip:
                continue
            u = Vector((math.cos(a), math.sin(a), 0))
            ctr = u * r + Vector((0, 0, z))
            t = Vector((-math.sin(a), math.cos(a), 0))
            p.add_poly([ctr + t * 0.7 + Vector((0, 0, 0.4)), ctr + t * 0.7 - Vector((0, 0, 0.4)),
                        ctr - t * 0.7 - Vector((0, 0, 0.4)), ctr - t * 0.7 + Vector((0, 0, 0.4))], FENETRE, u)


def panneaux_solaires(p):
    """Quatre grands panneaux inclinés en haut du moyeu, sur bras tubulaires."""
    for sx in (1, -1):
        for yc in (13.5, -13.5):
            p.cyl((sx * 5, yc * 0.6, 43), (sx * 46, yc, 57.5), 1.8, 1.8, ACIER, n=8)
            rot = Matrix.Rotation(math.radians(-35 * sx), 3, "Y")
            p.box((sx * 54, yc, 65), (30, 24, 1.2), SOLAIRE, rot)


def reservoirs(p):
    """Quatre réservoirs sphériques en bas, ancrés dans les parois et la dalle du hangar."""
    for x, y in ((24, 10), (-24, 10), (24, 52), (-24, 52)):
        p.sphere((x, y, -64), 13, CREME)
    for x, y in ((24, 10), (24, 52)):   # bandes orange sur deux réservoirs
        p.cyl((x, y, -66), (x, y, -62), 13.4, 13.4, ORANGE, n=18)


def paraboles(p):
    def dish(base, direction):
        d = Vector(direction).normalized(); b = Vector(base)
        p.cyl(b, b + d * 3, 1.5, 7.5, ACIER, n=16, cap1=False)
        p.cyl(b + d * 0.5, b + d * 6, 0.4, 0.4, ACIER, n=6)
        p.sphere(b + d * 6, 0.9, ACIER, n=8, rings=5)
    dish((-14, -6, 26), (-0.55, -0.25, 0.8))
    dish((12, 8, 42), (0.5, 0.35, 0.8))


build_anneau()
build_moyeu()
am = bpy.data.objects.new("amarrage", None)
am.location = (0, 37, -51)
bpy.context.scene.collection.objects.link(am)

# ---------------------------------------------------------------- export
bpy.ops.export_scene.gltf(filepath=f"{HERE}/assets/station.glb", export_format="GLB")
tris = sum(len(f.vertices) - 2 for ob in bpy.context.scene.objects if ob.type == "MESH" for f in ob.data.polygons)
print("STATION etape 3 | triangles:", tris, "| objets:", [o.name for o in bpy.context.scene.objects])