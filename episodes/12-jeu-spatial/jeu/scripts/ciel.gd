extends Node3D
## Ciel : dôme shader (dégradé, étoiles, nébuleuse, soleil) qui suit la caméra.
## Le passage espace <-> ciel se fait seul : le shader calcule l'épaisseur
## d'atmosphère traversée par le regard.

var sun_dir := Vector3(-0.6, 0.2, -0.75).normalized()

var _dome: MeshInstance3D
var _mat: ShaderMaterial

func _ready() -> void:
	_dome = MeshInstance3D.new()
	_dome.name = "DomeCiel"
	var sm := SphereMesh.new()
	sm.radius = 45000.0
	sm.height = 90000.0
	sm.rings = 48
	sm.radial_segments = 96
	_dome.mesh = sm
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://shaders/ciel.gdshader")
	_mat.set_shader_parameter("sun_dir", sun_dir)
	_dome.material_override = _mat
	_dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_dome)

func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	_dome.global_position = cam.global_position
	_mat.set_shader_parameter("cam_pos", cam.global_position)
	_mat.set_shader_parameter("time", float(Time.get_ticks_msec()) / 1000.0)