extends CanvasLayer
## Interface fine : vitesse, altitude, état du vaisseau, rappel des touches.

var vaisseau: Node3D

var _vitesse: Label
var _altitude: Label
var _etat: Label
var _aide: Label

const COULEUR := Color(1.0, 0.91, 0.72)
const FOND := Color(0.02, 0.02, 0.05, 0.55)

func _ready() -> void:
	_vitesse = _etiquette(Vector2(48.0, 24.0), 30)
	_altitude = _etiquette(Vector2(48.0, 66.0), 30)
	_etat = _etiquette(Vector2(48.0, 108.0), 22)
	_aide = _etiquette(Vector2.ZERO, 18)
	_aide.text = "W/S poussée-frein   A/D tonneaux   Souris piloter   Maj rapide   E se poser / décoller"
	_aide.modulate = Color(0.95, 0.85, 0.65, 0.8)
	# ancré en bas de l'écran, à 48 px du bord
	_aide.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_aide.offset_left = 48.0
	_aide.offset_right = 48.0 + 900.0
	_aide.offset_top = -48.0 - 24.0
	_aide.offset_bottom = -48.0

func _process(_delta: float) -> void:
	if vaisseau == null:
		return
	var vitesse: float = vaisseau.vitesse.length()
	_vitesse.text = "VITESSE  %d m/s   (%d km/h)" % [int(vitesse), int(vitesse * 3.6)]
	_altitude.text = "ALTITUDE  %d m" % int(vaisseau.hauteur_sol)
	var noms := ["EN VOL", "DESCENTE", "POSÉ", "DÉCOLLAGE"]
	_etat.text = "%s   —   réacteurs %d %%   train %s" % [
			noms[vaisseau.etat], int(vaisseau.gaz * 100.0),
			"sorti" if vaisseau._deplie > 0.5 else "rangé"]

func _etiquette(position: Vector2, taille: int) -> Label:
	var label := Label.new()
	label.position = position
	label.add_theme_font_size_override("font_size", taille)
	label.add_theme_color_override("font_color", COULEUR)
	label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.02, 0.9))
	label.add_theme_constant_override("outline_size", 5)
	add_child(label)
	return label