extends Node3D
## Couche de nuages : coque translucide au-dessus des plaines, tourne lentement.
## Les sommets les plus hauts percent parfois la couche.

var camera: Node3D
var sun_dir := Vector3(-0.6, 0.2, -0.75).normalized()

var _coque: MeshInstance3D
var _mat: ShaderMaterial

func _ready() -> void:
	var pivot := Node3D.new()
	pivot.name = "PivotNuages"
	pivot.rotation_degrees = Vector3(0.0, 0.0, 12.0)
	add_child(pivot)
	_coque = MeshInstance3D.new()
	_coque.name = "CoqueNuages"
	var sm := SphereMesh.new()
	sm.radius = Planete.RAYON + 62.0
	sm.height = (Planete.RAYON + 62.0) * 2.0
	sm.rings = 72
	sm.radial_segments = 120
	_coque.mesh = sm
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://shaders/nuees.gdshader")
	_coque.material_override = _mat
	_coque.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pivot.add_child(_coque)

func _process(delta: float) -> void:
	_coque.rotate_y(delta * 0.0035)
	_mat.set_shader_parameter("time", float(Time.get_ticks_msec()) / 1000.0)
	_mat.set_shader_parameter("sun_dir", sun_dir)