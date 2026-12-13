extends Node3D
## Effets du vaisseau : traînées d'ailes en rubans translucides, lueur
## d'échauffement au nez et au ventre, cônes de flamme aux réacteurs,
## poussière près du sol. Tout est piloté par gaz / chaleur / vitesse /
## hauteur_sol du vaisseau ; rien ne dépend du joueur.

var vaisseau: Node3D

var _flammes: Array[MeshInstance3D] = []
var _flammes_lumiere: Array[OmniLight3D] = []
var _rubans: Array[MeshInstance3D] = []
var _lueurs: Array[MeshInstance3D] = []
var _lumiere_chaleur: OmniLight3D
var _poussiere: GPUParticles3D
var _sphère: SphereMesh

func _ready() -> void:
	_sphère = SphereMesh.new()
	_sphère.radius = 0.5
	_sphère.height = 1.0
	_sphère.rings = 6
	_sphère.radial_segments = 8
	if vaisseau == null:
		return
	# flammes : deux cônes lumineux dont la longueur suit « gaz »
	for reacteur in [_trouver(vaisseau, "reacteur_d"), _trouver(vaisseau, "reacteur_g")]:
		if reacteur == null:
			continue
		var flamme := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.85
		cone.height = 1.0
		cone.radial_segments = 10
		flamme.mesh = cone
		flamme.material_override = _shader("res://shaders/flamme.gdshader")
		reacteur.add_child(flamme)
		_flammes.append(flamme)
		var lumiere := OmniLight3D.new()
		lumiere.position = Vector3(0.0, 0.0, 2.0)
		lumiere.light_color = Color(1.0, 0.55, 0.20)
		lumiere.omni_range = 45.0
		lumiere.light_energy = 0.0
		reacteur.add_child(lumiere)
		_flammes_lumiere.append(lumiere)
	# traînées d'ailes : deux fins rubans (pointes à x = ±12,9 m)
	for x in [-12.9, 12.9]:
		var ancre := Node3D.new()
		ancre.position = Vector3(x, 6.6, 4.9)
		vaisseau.add_child(ancre)
		var ruban := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.06
		cyl.bottom_radius = 0.06
		cyl.height = 1.0
		cyl.radial_segments = 6
		ruban.mesh = cyl
		ruban.material_override = _shader("res://shaders/rubans.gdshader")
		ruban.visible = false
		ancre.add_child(ruban)
		_rubans.append(ruban)
	# échauffement : lueur orange douce au nez et au ventre, suit « chaleur »
	for regl in [Vector3(0.0, 4.5, -8.0), Vector3(0.0, -1.5, 1.0)]:
		var lueur := MeshInstance3D.new()
		var boule := _sphère.duplicate()
		lueur.material_override = _shader("res://shaders/lueur.gdshader")
		lueur.mesh = boule
		lueur.position = regl
		lueur.visible = false
		vaisseau.add_child(lueur)
		_lueurs.append(lueur)
	_lueurs[0].scale = Vector3(5.0, 3.0, 8.0)
	_lueurs[1].scale = Vector3(8.0, 3.0, 12.0)
	_lumiere_chaleur = OmniLight3D.new()
	_lumiere_chaleur.position = Vector3(0.0, 2.0, -6.0)
	_lumiere_chaleur.light_color = Color(1.0, 0.35, 0.10)
	_lumiere_chaleur.omni_range = 70.0
	_lumiere_chaleur.light_energy = 0.0
	vaisseau.add_child(_lumiere_chaleur)
	# poussière près du sol
	_poussiere = _particules(vaisseau, Vector3(0.0, 0.6, 0.0),
			_color_ramp(Color(0.62, 0.48, 0.34, 0.45), Color(0.55, 0.42, 0.30, 0.0)),
			BaseMaterial3D.BLEND_MODE_MIX, 4.0, 12.0, 1.6, 160, 0.6, 2.2)
	_poussiere.process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	_poussiere.process_material.emission_box_extents = Vector3(7.0, 0.6, 9.0)
	_poussiere.process_material.direction = Vector3(0.0, 0.35, 0.0)
	_poussiere.process_material.spread = 75.0
	_poussiere.process_material.gravity = Vector3(0.0, -4.0, 0.0)

func _process(_delta: float) -> void:
	if vaisseau == null:
		return
	var gaz: float = vaisseau.gaz
	var chaleur: float = vaisseau.chaleur
	var vitesse: float = vaisseau.vitesse.length()
	var hauteur_sol: float = vaisseau.hauteur_sol
	# cônes de flamme : longueur suit gaz
	var long := 1.0 + 12.0 * gaz
	for flamme in _flammes:
		flamme.visible = gaz > 0.02
		flamme.transform.basis = Basis(Vector3.RIGHT, PI / 2.0) \
				* Basis.from_scale(Vector3(1.0, long, 1.0))
		flamme.position = Vector3(0.0, 0.0, long / 2.0)
		flamme.material_override.set_shader_parameter("intensite", gaz)
	# rubans d'ailes : longueur suit la vitesse, 40 m au plus
	var trace := clampf((vitesse - 100.0) / 250.0, 0.0, 1.0) \
			if hauteur_sol < 2600.0 else clampf(chaleur, 0.0, 1.0)
	var long_ruban := trace * 40.0
	for ruban in _rubans:
		ruban.visible = long_ruban > 0.5
		ruban.transform.basis = Basis(Vector3.RIGHT, PI / 2.0) \
				* Basis.from_scale(Vector3(1.0, long_ruban, 1.0))
		ruban.position = Vector3(0.0, 0.0, long_ruban / 2.0)
	# lueurs d'échauffement
	for lueur in _lueurs:
		lueur.visible = chaleur > 0.01
		lueur.material_override.set_shader_parameter("intensite", chaleur)
	# lumières
	for lumiere in _flammes_lumiere:
		lumiere.light_energy = gaz * 7.0
	if _lumiere_chaleur != null:
		_lumiere_chaleur.light_energy = chaleur * 12.0
	var poussetiere := 0.0
	if hauteur_sol < 14.0 and (gaz > 0.2 or vitesse > 12.0):
		poussetiere = clampf((14.0 - hauteur_sol) / 14.0, 0.0, 1.0) \
				* clampf(gaz + vitesse / 60.0, 0.0, 1.0)
	_poussiere.amount_ratio = poussetiere

static func _shader(chemin: String) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load(chemin)
	return mat

func _particules(parent: Node3D, position: Vector3, rampe: Gradient,
		blend: int, vitesse_min: float, vitesse_max: float, duree: float,
		quantite: int, ech_min: float, ech_max: float) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.position = position
	p.amount = quantite
	p.lifetime = duree
	p.emitting = true
	p.amount_ratio = 0.0
	p.custom_aabb = AABB(Vector3(-400.0, -400.0, -400.0), Vector3(800.0, 800.0, 800.0))
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = 0.5
	m.direction = Vector3(0.0, 0.0, 1.0)
	m.spread = 7.0
	m.initial_velocity_min = vitesse_min
	m.initial_velocity_max = vitesse_max
	m.gravity = Vector3.ZERO
	m.scale_min = ech_min
	m.scale_max = ech_max
	var rampe_tex := GradientTexture1D.new()
	rampe_tex.gradient = rampe
	m.color_ramp = rampe_tex
	p.process_material = m
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = blend
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var sphere := _sphère.duplicate()
	sphere.material = mat
	p.draw_pass_1 = sphere
	parent.add_child(p)
	return p

static func _color_ramp(debut: Color, fin: Color) -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.colors = PackedColorArray([debut, fin])
	return g

static func _trouver(noeud: Node, fragment: String) -> Node3D:
	for enfant in noeud.get_children():
		if enfant is Node3D and enfant.name.find(fragment) != -1:
			return enfant
		var trouve := _trouver(enfant, fragment)
		if trouve != null:
			return trouve
	return null