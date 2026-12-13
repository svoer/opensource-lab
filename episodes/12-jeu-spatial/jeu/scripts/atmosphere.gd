extends MeshInstance3D
## Halo atmosphérique visible de l'espace : coque additive sur le bord.
## Sous la coque (caméra près du sol), la force est nulle : c'est le ciel
## qui fait le travail. Au-dessus, l'opacité retombe à 0 au bord extérieur
## (calcul fait dans le shader, par distance minimale au centre).

var sun_dir := Vector3(-0.6, 0.2, -0.75).normalized()

var _mat: ShaderMaterial

func _ready() -> void:
	var sm := SphereMesh.new()
	sm.radius = Planete.RAYON + 95.0
	sm.height = (Planete.RAYON + 95.0) * 2.0
	sm.rings = 64
	sm.radial_segments = 96
	mesh = sm
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://shaders/atmosphere.gdshader")
	_mat.set_shader_parameter("rayon_interieur", Planete.RAYON)
	_mat.set_shader_parameter("rayon_exterieur", Planete.RAYON + 95.0)
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	name = "Atmosphere"

func _process(_delta: float) -> void:
	_mat.set_shader_parameter("sun_dir", sun_dir)
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	_mat.set_shader_parameter("cam_pos", cam.global_position)
	# sous la coque : plus de halo ; au-dessus : halo complet
	var distance := cam.global_position.length()
	var force := clampf((distance - (Planete.RAYON + 95.0)) / 80.0, 0.0, 1.0)
	_mat.set_shader_parameter("force", force)