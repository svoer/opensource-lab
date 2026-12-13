extends MeshInstance3D
## Océan : sphère exacte au niveau zéro (hauteur 0 = surface de la mer).

var sun_dir := Vector3(-0.6, 0.2, -0.75).normalized()

var _mat: ShaderMaterial

func _ready() -> void:
	var rayon := Planete.RAYON - 0.03
	var sm := SphereMesh.new()
	sm.radius = rayon
	sm.height = rayon * 2.0
	sm.rings = 96
	sm.radial_segments = 128
	mesh = sm
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://shaders/ocean.gdshader")
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	name = "Ocean"

func _process(delta: float) -> void:
	_mat.set_shader_parameter("sun_dir", sun_dir)
	_mat.set_shader_parameter("time", float(Time.get_ticks_msec()) / 1000.0)
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		_mat.set_shader_parameter("cam_pos", cam.global_position)