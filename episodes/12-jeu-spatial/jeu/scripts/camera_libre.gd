extends Camera3D
## Caméra libre provisoire. Touches physiques (QWERTY et AZERTY par position) :
## ZQSD/WASD ou flèches pour voler, Espace/E monter, C/Q descendre,
## Maj ou Ctrl pour accélérer, molette pour régler la vitesse.
## Clic gauche : capturer la souris ; Échap : la relâcher.

var vitesse := 90.0
var active := true
const _SENSIBILITE := 0.0024

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			MOUSE_BUTTON_WHEEL_UP:
				vitesse = clampf(vitesse * 1.5, 4.0, 9000.0)
			MOUSE_BUTTON_WHEEL_DOWN:
				vitesse = clampf(vitesse / 1.5, 4.0, 9000.0)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_repondre(event.relative)

func _repondre(mouvement_souris: Vector2) -> void:
	var haut := global_position.normalized()
	if haut.length_squared() < 0.01:
		haut = Vector3.UP
	var avant := -global_transform.basis.z
	avant = avant.rotated(haut, -mouvement_souris.x * _SENSIBILITE)
	var droite := avant.cross(haut).normalized()
	avant = avant.rotated(droite, -mouvement_souris.y * _SENSIBILITE)
	var inclinaison := avant.dot(haut)
	if absf(inclinaison) > 0.9995:
		avant = (avant - haut * inclinaison).normalized() + haut * signf(inclinaison) * 0.03
		avant = avant.normalized()
	look_at(global_position + avant, haut)

func _process(delta: float) -> void:
	if not active:
		return
	var b := global_transform.basis
	var avant := -b.z
	var droite := b.x
	var haut := global_position.normalized()
	if haut.length_squared() < 0.01:
		haut = Vector3.UP
	var mouvement := Vector3.ZERO
	if Input.is_action_pressed("avant"):
		mouvement += avant
	if Input.is_action_pressed("arriere"):
		mouvement -= avant
	if Input.is_action_pressed("droite"):
		mouvement += droite
	if Input.is_action_pressed("gauche"):
		mouvement -= droite
	if Input.is_action_pressed("monter"):
		mouvement += haut
	if Input.is_action_pressed("descendre"):
		mouvement -= haut
	if mouvement.length_squared() > 0.0:
		var facteur := 4.0 if Input.is_action_pressed("vitesse") else 1.0
		global_position += mouvement.normalized() * vitesse * facteur * delta

## Place la caméra (utilisé par les vues --vue=).
func teleposer(position: Vector3, cible: Vector3, haut: Vector3 = Vector3.UP) -> void:
	global_position = position
	look_at(cible, haut)