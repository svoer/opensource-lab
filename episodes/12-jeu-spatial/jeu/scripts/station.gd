extends Node3D
## Station spatiale : charge assets/station.glb, la place en orbite,
## fait tourner l'anneau, éclaire le hangar et pose des balises clignotantes.
##
## Repères du modèle : centre à l'origine, nœuds `anneau`, `moyeu`,
## `amarrage`. Le hangar s'ouvre vers -Z (ouverture z = -62, large 48,
## haute 24, centrée y = -42).

const DISTANCE := 3500.0          # m du centre de la planète
const VITESSE_ANNEAU := 0.05      # rad/s

var sun_dir := Vector3(-0.62, 0.21, -0.76).normalized()

var _anneau: Node3D
var _moyeu: Node3D
var _amarrage: Node3D
var _balises: Array = []          # [{lumiere, boule, phase}]
var _temps := 0.0

func _ready() -> void:
	var scène := load("res://assets/station.glb")
	var station: Node3D = scène.instantiate()
	station.name = "Modele"
	add_child(station)
	_anneau = _trouver(station, "anneau")
	_moyeu = _trouver(station, "moyeu")
	_amarrage = _trouver(station, "amarrage")
	placer_en_orbite()
	_eclairer_hangar(station)
	_poser_balises(station)

func _process(delta: float) -> void:
	if _anneau != null:
		_anneau.rotate_object_local(Vector3.UP, VITESSE_ANNEAU * delta)
	_temps += delta
	var pulse := 0.5 + 0.5 * sin(_temps * 3.0)
	for balise in _balises:
		var allume := fmod(_temps + balise.phase, 1.4) < 0.9
		balise.lumiere.visible = allume
		balise.boule.visible = allume

## Place la station : -Z vers le centre de la planète, joueur face à elle
## en sortant du hangar.
func placer_en_orbite() -> void:
	var axe := sun_dir.cross(Vector3.UP)
	if axe.length_squared() < 1e-4:
		axe = sun_dir.cross(Vector3.RIGHT)
	axe = axe.normalized()
	var position := sun_dir.rotated(axe, 1.0) * DISTANCE
	global_position = position
	# -Z de la station vers le centre de la planète
	var z := position.normalized()                    # +Z = vers l'extérieur
	var haut := sun_dir - z * sun_dir.dot(z)
	if haut.length_squared() < 1e-4:
		haut = Vector3.UP - z * z.dot(Vector3.UP)
	haut = haut.normalized()
	var droite := haut.cross(z).normalized()
	global_transform.basis = Basis(droite, haut, z)

## Boîte englobante des maillages d'un nœud, dans son propre repère.
func _aabb_local(noeud: Node3D) -> AABB:
	var resultat := AABB()
	var premier := true
	for enfant in noeud.get_children(true):
		if enfant is MeshInstance3D:
			var maillage: MeshInstance3D = enfant
			if maillage.mesh == null:
				continue
			var aabb := noeud.global_transform.affine_inverse() * (
					maillage.global_transform * maillage.get_aabb())
			if premier:
				resultat = aabb
				premier = false
			else:
				resultat = resultat.merge(aabb)
	return resultat

func _trouver(noeud: Node, nom: String) -> Node3D:
	for enfant in noeud.get_children():
		if enfant.name == nom:
			return enfant
		var trouvé := _trouver(enfant, nom)
		if trouvé != null:
			return trouvé
	return null

# ---------------------------------------------------------------- lumières

func _nouvelle_lumiere(parent: Node3D, position: Vector3, couleur: Color,
		portée: float, énergie: float) -> OmniLight3D:
	var lumiere := OmniLight3D.new()
	lumiere.position = position
	lumiere.light_color = couleur
	lumiere.omni_range = portée
	lumiere.light_energy = énergie
	parent.add_child(lumiere)
	return lumiere

func _eclairer_hangar(parent: Node3D) -> void:
	# deux lampes blanc chaud au plafond du hangar
	_nouvelle_lumiere(parent, Vector3(-12.0, -34.0, -48.0),
			Color(1.0, 0.87, 0.70), 60.0, 3.0)
	_nouvelle_lumiere(parent, Vector3(12.0, -34.0, -56.0),
			Color(1.0, 0.87, 0.70), 60.0, 3.0)

func _pose_balise(parent: Node3D, position: Vector3, phase: float) -> void:
	var boule := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.8
	sphere.height = 1.6
	boule.mesh = sphere
	var materiau := StandardMaterial3D.new()
	materiau.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	materiau.albedo_color = Color(1.0, 0.55, 0.15)
	materiau.emission_enabled = true
	materiau.emission = Color(1.0, 0.55, 0.15)
	materiau.emission_energy_multiplier = 6.0
	boule.material_override = materiau
	boule.position = position
	parent.add_child(boule)
	var lumiere := _nouvelle_lumiere(parent, position, Color(1.0, 0.55, 0.15), 25.0, 8.0)
	_balises.append({"lumiere": lumiere, "boule": boule, "phase": phase})

func _poser_balises(parent: Node3D) -> void:
	# bout du moyeu : au-dessus de sa boîte englobante
	var bout := Vector3(0.0, 150.0, 0.0)
	if _moyeu != null:
		var aabb := _aabb_local(_moyeu)
		if aabb.size.length_squared() > 0.0:
			bout = Vector3(0.0, aabb.end.y + 6.0, 0.0)
	_pose_balise(parent, bout, 0.0)
	# quatre coins de l'ouverture du hangar (z = -62)
	for coin in [Vector3(-24.0, -54.0, -63.0), Vector3(24.0, -54.0, -63.0),
			Vector3(-24.0, -30.0, -63.0), Vector3(24.0, -30.0, -63.0)]:
		_pose_balise(parent, coin, _balises.size() * 0.35)

# ---------------------------------------------------------------- API

## Position d'amarrage dans le monde.
func position_amarrage() -> Vector3:
	if _amarrage != null:
		return _amarrage.global_position
	return global_position

## Orientation d'amarrage : avant du vaisseau (-Z) vers la sortie du hangar.
func base_amarrage() -> Basis:
	return global_transform.basis

## Point d'entrée du hangar : 80 m devant l'ouverture.
func entree_hangar() -> Vector3:
	return to_global(Vector3(0.0, -42.0, -142.0))