extends Node3D
## Scène principale : assemble le monde (planète, ciel, océan, nuages,
## halo, soleil, caméra) et gère les arguments de ligne de commande :
##   --vue=NOM   place la caméra sur une vue sans interface (orbite, sol, cote, canyon)
##   --test      joue tout seul en accéléré, écrit une ligne par étape, puis quitte.

var SUN_DIR := Vector3(-0.62, 0.21, -0.76).normalized()

const MaillageScript := preload("res://scripts/maillage.gd")
const CielScript := preload("res://scripts/ciel.gd")
const NueesScript := preload("res://scripts/nuees.gd")
const AtmosphereScript := preload("res://scripts/atmosphere.gd")
const OceanScript := preload("res://scripts/ocean.gd")
const CameraScript := preload("res://scripts/camera_libre.gd")
const TesteurScript := preload("res://scripts/testeur.gd")
const VaisseauScript := preload("res://scripts/vaisseau.gd")
const EffetsScript := preload("res://scripts/vaisseau_effets.gd")
const PoursuiteScript := preload("res://scripts/camera_poursuite.gd")
const HudScript := preload("res://scripts/hud.gd")
const StationScript := preload("res://scripts/station.gd")

var _maillage: Node3D
var _camera: Camera3D
var _vaisseau: Node3D
var _station: Node3D
var _poursuite: Camera3D
var _hud: CanvasLayer
var _est_test := false

func _ready() -> void:
	_construire_monde()
	var arguments := OS.get_cmdline_user_args()
	for argument in arguments:
		if argument == "--test":
			_est_test = true
		elif argument.begins_with("--vue="):
			placer_vue(argument.get_slice("=", 1))
	if _est_test:
		_vaisseau.en_test = true
		_vaisseau.simuler_actif = false
		TesteurScript.executer(_maillage, _camera, _vaisseau, self)
		get_tree().quit()
	elif arguments.is_empty():
		# jeu normal : caméra de poursuite derrière le cargo
		var d := _direction_vol()
		_vaisseau.placer(d, 430.0, true, _tangente_soleil(d) * 300.0)
		_vaisseau.global_position = _station.entree_hangar()
		_vaisseau.global_basis = _station.base_amarrage()
		_vaisseau.vitesse = -_station.global_basis.z * 60.0
		_camera.current = false
		_poursuite.current = true

func _process(_delta: float) -> void:
	if _est_test:
		return
	# toujours la caméra active (libre ou poursuite), jamais _camera en dur
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		_maillage.mettre_a_jour(cam.global_position, 0.004)

# ---------------------------------------------------------------- assemblage
func _construire_monde() -> void:
	# soleil : lumière rasante chaude, ombres
	var soleil := DirectionalLight3D.new()
	soleil.name = "Soleil"
	var z := SUN_DIR  # +Z vers le soleil : la lumière voyage selon -Z
	var x := z.cross(Vector3.UP)
	if x.length_squared() < 1e-4:
		x = Vector3.RIGHT
	x = x.normalized()
	var y := z.cross(x).normalized()
	soleil.global_transform = Transform3D(Basis(x, y, z), Vector3.ZERO)
	soleil.light_energy = 1.7
	soleil.light_color = Color(1.0, 0.82, 0.60)
	soleil.shadow_enabled = true
	add_child(soleil)
	# environnement : ciel noir derrière le dôme, lueur (glow)
	var environnement := Environment.new()
	environnement.background_mode = Environment.BG_COLOR
	environnement.background_color = Color(0.004, 0.005, 0.012)
	environnement.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environnement.ambient_light_color = Color(0.34, 0.36, 0.50)
	environnement.ambient_light_energy = 1.0
	environnement.glow_enabled = true
	environnement.glow_intensity = 0.55
	environnement.glow_bloom = 0.12
	environnement.glow_hdr_threshold = 1.0
	var noeud_env := WorldEnvironment.new()
	noeud_env.environment = environnement
	add_child(noeud_env)
	# caméra libre
	_camera = CameraScript.new()
	_camera.name = "Camera"
	_camera.near = 0.1
	_camera.far = 120000.0
	_camera.fov = 62.0
	_camera.current = true
	add_child(_camera)
	# planète maillée
	_maillage = MaillageScript.new()
	_maillage.name = "PlaneteMaillagee"
	add_child(_maillage)
	# vaisseau + caméra de poursuite + interface
	_camera.active = false
	_poursuite = PoursuiteScript.new()
	_poursuite.name = "CameraPoursuite"
	_poursuite.near = 0.1
	_poursuite.far = 120000.0
	_poursuite.fov = 62.0
	var scène := load("res://assets/vaisseau.glb")
	_vaisseau = scène.instantiate()
	_vaisseau.name = "Vaisseau"
	_vaisseau.set_script(VaisseauScript)
	add_child(_vaisseau)
	_poursuite.cible = _vaisseau
	add_child(_poursuite)
	var effets := EffetsScript.new()
	effets.name = "EffetsVaisseau"
	effets.vaisseau = _vaisseau
	_vaisseau.add_child(effets)
	# station spatiale en orbite
	_station = StationScript.new()
	_station.name = "Station"
	_station.sun_dir = SUN_DIR
	add_child(_station)
	_hud = HudScript.new()
	_hud.vaisseau = _vaisseau
	add_child(_hud)
	# océan, ciel, nuages, halo : chacun suit la caméra active (viewport)
	for script in [OceanScript, CielScript, NueesScript, AtmosphereScript]:
		var noeud: Node = script.new()
		noeud.sun_dir = SUN_DIR
		add_child(noeud)

# ---------------------------------------------------------------- vues
func placer_vue(nom: String) -> void:
	_camera.current = true
	_poursuite.current = false
	match nom:
		"vol":
			# cargo vu de derrière et de côté à 120 m du sol, planète en bas
			var d := _direction_vol()
			var haut := d
			var avant := _tangente_soleil(d)
			_vaisseau.placer(d, 120.0, true, avant * 300.0)
			_vaisseau.gaz = 0.9
			_vaisseau.chaleur = 0.0
			var droite := avant.cross(haut).normalized()
			var position := _vaisseau.global_position \
					- avant * 70.0 + droite * 45.0 + haut * 22.0
			_camera.teleposer(position,
					_vaisseau.global_position + haut * 4.0, haut)
			_camera.current = true
			_poursuite.current = false
		"pose":
			var d := _direction_sol()
			_vaisseau.placer(d, 0.0, false)
			var haut := d
			var avant := _tangente_soleil(d)
			var position := _vaisseau.global_position + haut * 7.0 - avant * 26.0 + haut.cross(avant) * 14.0
			_camera.teleposer(position, _vaisseau.global_position + haut * 4.0, haut)
			_camera.current = true
			_poursuite.current = false
		"orbite":
			# trois quarts éclairés, planète grande et décalée sur un côté
			var axe := SUN_DIR.cross(Vector3.UP)
			if axe.length_squared() < 0.01:
				axe = SUN_DIR.cross(Vector3.RIGHT)
			axe = axe.normalized()
			var direction := SUN_DIR.rotated(axe, 1.25)
			var droite := direction.cross(Vector3.UP).normalized()
			_camera.teleposer(direction * 2450.0, droite * -650.0, Vector3.UP)
		"sol":
			# face à une chaîne de montagnes, sans rocher collé à la caméra
			var trouve := _direction_chaine()
			var d: Vector3 = trouve.get("d", Vector3.UP)
			var tangent: Vector3 = trouve.get("tangent", Vector3.RIGHT)
			var h := Planete.hauteur(d)
			var position := d * (Planete.RAYON + h + 2.2)
			var vers := (d + tangent * 0.20).normalized()
			var h_vers := Planete.hauteur(vers)
			_camera.teleposer(position,
					vers * (Planete.RAYON + h_vers + 30.0), d)
		"cote":
			# plage : mer et falaises au soleil, regard le long du rivage
			var d := _direction_cote()
			var h := Planete.hauteur(d)
			var position := d * (Planete.RAYON + maxf(h, 0.0) + 3.0)
			var tangent := _direction_rivage(d)
			_camera.teleposer(position, position + tangent * 500.0 - d * 10.0, d)
		"station":
			# trois quarts de la station au soleil, planète derrière
			var p: Vector3 = _station.global_position
			var ext := p.normalized()
			var haut := SUN_DIR - ext * SUN_DIR.dot(ext)
			if haut.length_squared() < 0.01:
				haut = Vector3.UP
			haut = haut.normalized()
			var droite := haut.cross(ext).normalized()
			var position := p + ext * 620.0 + droite * 780.0 + haut * 320.0
			_camera.teleposer(position, p, haut)
			_camera.current = true
			_poursuite.current = false
		"hangar":
			# depuis le fond du hangar, à hauteur du cargo : la sortie et la planète
			var position_h := _station.to_global(Vector3(0.0, -42.0, -20.0))
			var cible := _station.to_global(Vector3(0.0, -40.0, -400.0))
			var haut_h := _station.global_transform.basis.y
			_camera.teleposer(position_h, cible, haut_h)
			_camera.current = true
			_poursuite.current = false
		"canyon":
			# au-dessus d'un canyon de terre ferme, en biais vers l'horizon
			var d := _direction_canyon()
			var h := Planete.hauteur(d)
			var axe := _axe_canyon(d)
			var position := (d - axe * 0.10).normalized() * (Planete.RAYON + h + 130.0)
			var regard := ((d + axe * 0.30).normalized() - d * 0.06).normalized()
			_camera.teleposer(position, position + regard * 1000.0, d)
		_:
			push_warning("vue inconnue : %s" % nom)

## Tangente au sol orientée vers le soleil (lumière rasante sur le vaisseau).
func _tangente_soleil(d: Vector3) -> Vector3:
	var avant := SUN_DIR - d * d.dot(SUN_DIR)
	if avant.length_squared() < 0.01:
		avant = d.cross(Vector3.UP)
	return avant.normalized()

func _point(meilleur: Callable, echantillons := 4000) -> Vector3:
	var score_max := -1e30
	var direction := Vector3.UP
	for k in echantillons:
		var d := Planete.direction_aleatoire(k * 7919 + 13)
		var score: float = meilleur.call(d)
		if score > score_max:
			score_max = score
			direction = d
	return direction

func _direction_sol() -> Vector3:
	return _point(func(d: Vector3) -> float:
		var h := Planete.hauteur(d)
		if h < 25.0 or absf(d.dot(SUN_DIR)) > 0.18:
			return -1e30
		return h)

## Point bas au pied d'une chaîne : on regarde vers le haut terrain, soleil de côté.
func _direction_chaine() -> Dictionary:
	var meilleur := -1e30
	var resultat := {"d": Vector3.UP, "tangent": Vector3.RIGHT}
	for k in 3000:
		var d := Planete.direction_aleatoire(k * 6151 + 3)
		var h := Planete.hauteur(d)
		if h < 8.0 or h > 130.0 or absf(d.dot(SUN_DIR)) > 0.75:
			continue
		var meilleure := -1e30
		var tangent := Vector3.RIGHT
		for t in 8:
			var dk := _voisin(d, t, 0.22)
			var hk := Planete.hauteur(dk)
			if hk > meilleure:
				meilleure = hk
				tangent = (dk - d * dk.dot(d)).normalized()
		var score := meilleure - h - absf(tangent.dot(SUN_DIR)) * 40.0
		if score > meilleur:
			meilleur = score
			resultat = {"d": d, "tangent": tangent}
	return resultat

## Tangente de plage idéale : falaises devant, mer à côté, soleil de trois quarts.
func _direction_rivage(d: Vector3) -> Vector3:
	var meilleur := -1e30
	var resultat := Vector3.RIGHT
	for t in 12:
		var dk := _voisin(d, t, 0.10)
		var dk2 := _voisin(d, t, 0.30)
		var hk2 := Planete.hauteur(dk2)
		var tang := (dk2 - d * d.dot(dk2)).normalized()
		var score := maxf(hk2, 0.0) + maxf(-hk2, 0.0) * 0.8
		score += 60.0 * (1.0 - absf(tang.dot(SUN_DIR)))
		if score > meilleur:
			meilleur = score
			resultat = tang
	return resultat

## Axe d'un canyon : la tangente qui descend le plus bas.
func _axe_canyon(d: Vector3) -> Vector3:
	var meilleure := 1e30
	var resultat := Vector3.RIGHT
	for t in 8:
		var dk := _voisin(d, t, 0.14)
		var hk := Planete.hauteur(dk)
		if hk < meilleure:
			meilleure = hk
			resultat = (dk - d * dk.dot(d)).normalized()
	return resultat

## Zone éclairée par le soleil, au-dessus de l'eau ou des plaines basses.
func _direction_vol() -> Vector3:
	return _point(func(d: Vector3) -> float:
		var vers_soleil := d.dot(SUN_DIR)
		if vers_soleil < 0.45:
			return -1e30
		var h := Planete.hauteur(d)
		if h > 80.0:
			return -1e30
		return vers_soleil * 100.0 - h * 0.2)

func _direction_cote() -> Vector3:
	return _point(func(d: Vector3) -> float:
		var h := Planete.hauteur(d)
		if h < -2.0 or h > 9.0 or d.dot(SUN_DIR) < -0.2:
			return -1e30
		var mer := false
		var terre := false
		for k in 8:
			var hk := Planete.hauteur(_voisin(d, k, 0.12))
			if hk < -25.0:
				mer = true
			if hk > 12.0:
				terre = true
		if mer and terre:
			return h + 10.0 + d.dot(SUN_DIR) * 30.0
		return -1e30)

func _direction_canyon() -> Vector3:
	return _point(func(d: Vector3) -> float:
		var h := Planete.hauteur(d)
		if h < -70.0 or h > 5.0:
			return -1e30
		var entourage := 0.0
		for k in 8:
			entourage += Planete.hauteur(_voisin(d, k, 0.15))
		return entourage / 8.0 - h)

## Direction voisine à `distance` (radians) autour de d.
func _voisin(d: Vector3, k: int, distance: float) -> Vector3:
	var est := d.cross(Vector3.UP)
	if est.length_squared() < 1e-6:
		est = Vector3.RIGHT
	est = est.normalized()
	var nord := est.cross(d).normalized()
	var angle := TAU * float(k) / 8.0
	var tangente := (est * cos(angle) + nord * sin(angle)).normalized()
	return (d + tangente * distance).normalized()