extends Node3D
## Maillage de la planète : morceaux de bandes de latitude/longitude.
## - plusieurs niveaux de détail choisis selon la distance à la caméra,
## - génération réparti par budget de temps (sans bloquer l'image),
## - jupe vers l'intérieur le long des bords : aucun trou visible entre
##   deux morceaux de détails différents.
## La hauteur vient toujours de Planete.hauteur() : le maillage et la
## fonction ne peuvent pas diverger.

const BANDES_LON := 16
const BANDES_LAT := 10
const NIVEAUX: Array[int] = [48, 32, 20, 12]            # quads pour un côté
const SEUILS: Array[float] = [600.0, 1500.0, 3400.0]   # distances (m)
const FOUETTE := 26.0                                    # profondeur de la jupe (m)

var _morceaux: Array[Dictionary] = []
var _file: Array[int] = []
var niveau_force := -1          # >= 0 : impose un niveau (tests)
var _materiel: ShaderMaterial
var _region_n: FastNoiseLite

static func _bruit(graine: int, frequence: float, octaves: int, gain: float,
		type_noise: int, type_fractal: int) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = graine
	n.frequency = frequence
	n.noise_type = type_noise
	n.fractal_type = type_fractal
	n.fractal_octaves = octaves
	n.fractal_gain = gain
	n.fractal_lacunarity = 2.0
	return n

func _ready() -> void:
	_region_n = _bruit(5, 0.9, 2, 0.5, FastNoiseLite.TYPE_SIMPLEX, FastNoiseLite.FRACTAL_FBM)
	_materiel = ShaderMaterial.new()
	_materiel.shader = preload("res://shaders/sol.gdshader")
	for lig in BANDES_LAT:
		for col in BANDES_LON:
			var inst := MeshInstance3D.new()
			inst.name = "morceau_%02d_%02d" % [lig, col]
			add_child(inst)
			_morceaux.append({
				"ligne": lig, "colonne": col, "niveau": -1,
				"inst": inst, "sommets": PackedVector3Array(),
			})
			_file.push_back(_morceaux.size() - 1)

## Direction au centre d'un morceau.
func _centre(lig: int, col: int) -> Vector3:
	var lon := -PI + (float(col) + 0.5) * (TAU / BANDES_LON)
	var lat := -PI * 0.5 + (float(lig) + 0.5) * (PI / BANDES_LAT)
	return _direction(lon, lat)

static func _direction(lon: float, lat: float) -> Vector3:
	var cl := cos(lat)
	return Vector3(cl * cos(lon), sin(lat), cl * sin(lon))

func _niveau_pour(distance: float) -> int:
	for i in SEUILS.size():
		if distance < SEUILS[i]:
			return i
	return NIVEAUX.size() - 1

func _voisins(lig: int, col: int) -> Array[int]:
	var v: Array[int] = []
	for dc in [-1, 1]:
		v.append(lig * BANDES_LON + ((col + dc + BANDES_LON) % BANDES_LON))
	if lig > 0:
		v.append((lig - 1) * BANDES_LON + col)
	if lig < BANDES_LAT - 1:
		v.append((lig + 1) * BANDES_LON + col)
	return v

## Recalcule les niveaux de détail puis reconstruit un morceau par budget.
func mettre_a_jour(position_camera: Vector3, budget_secondes := 0.004) -> void:
	for i in _morceaux.size():
		var m: Dictionary = _morceaux[i]
		var niveau := niveau_force
		if niveau < 0:
			var centre := _centre(m.ligne, m.colonne)
			var distance := (centre * Planete.rayon(centre)).distance_to(position_camera)
			niveau = _niveau_pour(distance)
		if niveau != m.niveau:
			m.niveau = niveau
			if not _file.has(i):
				_file.push_back(i)
			for j in _voisins(m.ligne, m.colonne):
				if not _file.has(j):
					_file.push_back(j)
	_materiel.set_shader_parameter("cam_pos", position_camera)
	var debut := Time.get_ticks_usec()
	while not _file.is_empty():
		construire(_file.pop_front())
		if Time.get_ticks_usec() - debut > budget_secondes * 1e6:
			return

## Reconstruit tout de suite (mode test).
func generer_tout(position_camera: Vector3) -> void:
	mettre_a_jour(position_camera, 1.0e9)

func file_taille() -> int:
	return _file.size()

func forcer_niveau(niveau: int) -> void:
	niveau_force = niveau
	for i in _morceaux.size():
		_morceaux[i].niveau = -1
		if not _file.has(i):
			_file.push_back(i)
		for j in _voisins(_morceaux[i].ligne, _morceaux[i].colonne):
			if not _file.has(j):
				_file.push_back(j)

func niveaux_utilises() -> Array[int]:
	var v: Array[int] = []
	for m in _morceaux:
		if not m.niveau in v:
			v.append(m.niveau)
	return v

func morceaux_avec_maillage() -> int:
	var n := 0
	for m in _morceaux:
		var maillage: Mesh = m.inst.mesh
		if maillage != null and maillage.get_surface_count() > 0 \
				and maillage.surface_get_array_len(0) > 0:
			n += 1
	return n

# ---------------------------------------------------------------- construction
func construire(index: int) -> void:
	var m: Dictionary = _morceaux[index]
	var res: int = NIVEAUX[m.niveau]
	var pas := res + 1
	var lon0 := -PI + float(m.colonne) * (TAU / BANDES_LON)
	var lat0 := -PI * 0.5 + float(m.ligne) * (PI / BANDES_LAT)
	var dl := (TAU / BANDES_LON) / float(res)
	var dt := (PI / BANDES_LAT) / float(res)
	var positions := PackedVector3Array()
	var normales := PackedVector3Array()
	var couleurs := PackedColorArray()
	var uvs := PackedVector2Array()
	positions.resize(pas * pas)
	normales.resize(pas * pas)
	couleurs.resize(pas * pas)
	uvs.resize(pas * pas)
	for j in pas:
		var lat := lat0 + dt * j
		for i in pas:
			var d := _direction(lon0 + dl * i, lat)
			var h := Planete.hauteur(d)
			var k := j * pas + i
			positions[k] = d * (Planete.RAYON + h)
			var normale := _normale(d, dl, dt)
			normales[k] = normale
			var region := _region_n.get_noise_3d(d.x * 0.8, d.y * 0.8, d.z * 0.8)
			couleurs[k] = couleur_terrain(h, 1.0 - normale.dot(d), d, region)
			uvs[k] = Vector2(float(i) / res, float(j) / res)
	m.sommets = positions.slice(0, pas * pas)
	var triangles := PackedInt32Array()
	for j in res:
		for i in res:
			var a := j * pas + i
			var b := (j + 1) * pas + i
			var c := (j + 1) * pas + i + 1
			var dd := j * pas + i + 1
			# Godot affiche les sens horaire vus de l'extérieur : (a, c, b) et (a, dd, c)
			triangles.append(a)
			triangles.append(c)
			triangles.append(b)
			triangles.append(a)
			triangles.append(dd)
			triangles.append(c)
	# dans un relief très pentu un quad peut se replier : on remet chaque
	# triangle du quadrillage avec sa normale vers l'intérieur
	for t in res * res * 2:
		var ia: int = triangles[t * 3]
		var ib: int = triangles[t * 3 + 1]
		var ic: int = triangles[t * 3 + 2]
		var n := (positions[ib] - positions[ia]).cross(positions[ic] - positions[ia])
		var centre := (positions[ia] + positions[ib] + positions[ic]) / 3.0
		if n.dot(centre.normalized()) >= 0.0:
			triangles[t * 3 + 1] = ic
			triangles[t * 3 + 2] = ib
	_jupe(positions, normales, couleurs, uvs, triangles, pas, res)
	var maillage := ArrayMesh.new()
	var donnees: Array = []
	donnees.resize(Mesh.ARRAY_MAX)
	donnees[Mesh.ARRAY_VERTEX] = positions
	donnees[Mesh.ARRAY_NORMAL] = normales
	donnees[Mesh.ARRAY_COLOR] = couleurs
	donnees[Mesh.ARRAY_TEX_UV] = uvs
	donnees[Mesh.ARRAY_INDEX] = triangles
	maillage.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, donnees)
	m.inst.mesh = maillage
	m.inst.material_override = _materiel

## Normale par différences finies sur la sphère.
func _normale(d: Vector3, pas_lon: float, pas_lat: float) -> Vector3:
	var est := d.cross(Vector3.UP)
	if est.length_squared() < 1e-6:
		est = Vector3.RIGHT
	est = est.normalized()
	var nord := est.cross(d).normalized()
	var eps := maxf(pas_lon, pas_lat) * 0.5
	var r0 := Planete.RAYON + Planete.hauteur(d)
	var pe := (d + est * eps).normalized() * (Planete.RAYON + Planete.hauteur((d + est * eps).normalized()))
	var pn := (d + nord * eps).normalized() * (Planete.RAYON + Planete.hauteur((d + nord * eps).normalized()))
	# orientation extérieure : nord x est
	var n := (pn - d * r0).cross(pe - d * r0)
	return n.normalized() if n.length_squared() > 1e-9 else d

## Jupe interne le long des 4 bords (double face) : masque les coutures
## entre deux morceaux de détails différents.
func _jupe(positions: PackedVector3Array, normales: PackedVector3Array,
		couleurs: PackedColorArray, uvs: PackedVector2Array,
		triangles: PackedInt32Array, pas: int, res: int) -> void:
	var bord := _bord(pas, res)
	var sombre := Color(0.13, 0.10, 0.08)
	for k in bord.size():
		var k2 := (k + 1) % bord.size()
		var pa: Vector3 = positions[bord[k]]
		var pb: Vector3 = positions[bord[k2]]
		var va := positions.size()
		var vb := va + 1
		positions.append(pa.normalized() * (pa.length() - FOUETTE))
		positions.append(pb.normalized() * (pb.length() - FOUETTE))
		normales.append(pa.normalized())
		normales.append(pb.normalized())
		couleurs.append(sombre)
		couleurs.append(sombre)
		uvs.append(Vector2.ZERO)
		uvs.append(Vector2.ZERO)
		triangles.append(bord[k])
		triangles.append(bord[k2])
		triangles.append(va)
		triangles.append(bord[k2])
		triangles.append(vb)
		triangles.append(va)
		triangles.append(bord[k])
		triangles.append(va)
		triangles.append(bord[k2])
		triangles.append(bord[k2])
		triangles.append(va)
		triangles.append(vb)

static func _bord(pas: int, res: int) -> Array[int]:
	var bord: Array[int] = []
	for i in range(res + 1):
		bord.append(i)                                # bas : gauche -> droite
	for j in range(1, res + 1):
		bord.append(j * pas + res)                   # droite : bas -> haut
	for i in range(res - 1, -1, -1):
		bord.append(res * pas + i)                   # haut : droite -> gauche
	for j in range(res - 1, 0, -1):
		bord.append(j * pas)                         # gauche : haut -> bas
	return bord

# ---------------------------------------------------------------- couleurs
static func _hash(d: Vector3) -> float:
	return fposmod(sin(d.x * 127.1 + d.y * 311.7 + d.z * 74.7) * 43758.5453, 1.0)

## Couleur selon l'altitude, la pente et la région : palette franche 70s.
## sable crème, plaines turquoise ou vert d'eau, plateaux rouille,
## falaises violettes, sommets crème.
static func couleur_terrain(h: float, pente: float, d: Vector3, region: float) -> Color:
	var variation := 0.92 + 0.16 * _hash(d)
	if h < -6.0:
		var profond := clampf(-h / 180.0, 0.0, 1.0)
		return Color(0.04, 0.26, 0.28).lerp(Color(0.01, 0.06, 0.10), profond) * variation
	var sable := Color(0.93, 0.86, 0.66)
	var plaine := Color(0.19, 0.56, 0.50).lerp(Color(0.44, 0.64, 0.36), smoothstep(-0.35, 0.35, region))
	var rouille := Color(0.70, 0.38, 0.18)
	var falaise := Color(0.46, 0.34, 0.52)
	var creme := Color(0.95, 0.92, 0.84)
	var col := sable.lerp(plaine, smoothstep(2.5, 9.0, h))
	col = col.lerp(rouille, smoothstep(55.0, 95.0, h))
	col = col.lerp(creme, smoothstep(185.0, 235.0, h) * smoothstep(0.55, 0.25, pente))
	col = col.lerp(falaise, clampf(pente * 1.6 - 0.35, 0.0, 0.9))
	return col * variation

# ---------------------------------------------------------------- test
## Rayon de la surface lu DANS le maillage (interpolation triangle),
## pour vérifier la cohérence fonction <-> maillage.
func point_surface(direction: Vector3) -> float:
	var d := direction.normalized()
	var lat := asin(clampf(d.y, -1.0, 1.0))
	var lon := atan2(d.z, d.x)
	var col := posmod(int(floor((lon + PI) / (TAU / BANDES_LON))), BANDES_LON)
	var lig := clampi(int(floor((lat + PI * 0.5) / (PI / BANDES_LAT))), 0, BANDES_LAT - 1)
	var m: Dictionary = _morceaux[lig * BANDES_LON + col]
	var sommets: PackedVector3Array = m.sommets
	if sommets.is_empty():
		return NAN
	var res: int = NIVEAUX[m.niveau]
	var pas := res + 1
	var lon0 := -PI + float(col) * (TAU / BANDES_LON)
	var lat0 := -PI * 0.5 + float(lig) * (PI / BANDES_LAT)
	var u: float = (lon - lon0) / (TAU / BANDES_LON) * res
	var v: float = (lat - lat0) / (PI / BANDES_LAT) * res
	var ci := clampi(int(floor(u)), 0, res - 1)
	var cj := clampi(int(floor(v)), 0, res - 1)
	var a: Vector3 = sommets[cj * pas + ci]
	var b: Vector3 = sommets[(cj + 1) * pas + ci]
	var c: Vector3 = sommets[(cj + 1) * pas + ci + 1]
	var dd: Vector3 = sommets[cj * pas + ci + 1]
	var t1 := _plan_rayon(a, b, c, d)
	var t2 := _plan_rayon(a, c, dd, d)
	# retenir le triangle qui contient vraiment le rayon
	if _dans_triangle(a, b, c, d, t1):
		return t1
	if _dans_triangle(a, c, dd, d, t2):
		return t2
	if not is_nan(t1):
		return t1
	return t2

static func _plan_rayon(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> float:
	var n := (b - a).cross(c - a)
	var denom := n.dot(d)
	if absf(denom) < 1e-6:
		return NAN
	return n.dot(a) / denom

static func _dans_triangle(a: Vector3, b: Vector3, c: Vector3, d: Vector3, t: float) -> bool:
	if is_nan(t):
		return false
	var p := d * t
	var v0 := b - a
	var v1 := c - a
	var v2 := p - a
	var d00 := v0.dot(v0)
	var d01 := v0.dot(v1)
	var d11 := v1.dot(v1)
	var d20 := v2.dot(v0)
	var d21 := v2.dot(v1)
	var denom := d00 * d11 - d01 * d01
	if absf(denom) < 1e-9:
		return false
	var beta := (d11 * d20 - d01 * d21) / denom
	var gamma := (d00 * d21 - d01 * d20) / denom
	return beta >= -0.002 and gamma >= -0.002 and beta + gamma <= 1.002