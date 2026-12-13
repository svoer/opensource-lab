extends Camera3D
## Caméra de poursuite : garde un décalage relatif au vaisseau (jamais de
## retard dans le monde), ne traverse jamais le sol, élargit son champ avec
## la vitesse. En vol : 42 m derrière, 15 m au-dessus ; posé : 34 m / 13 m.
## Le regard vise 14 m devant le vaisseau, 6 m au-dessus.

var cible: Node3D

var _decalage := Vector3.ZERO
var _regard := Vector3.ZERO
var _haut_lisse := Vector3.UP
var _pret := false

func _process(delta: float) -> void:
	if cible == null:
		return
	var b := cible.global_transform.basis
	var haut := b.y
	var avant := -b.z
	var en_vol: bool = cible.etat != 2
	var dist := 42.0 if en_vol else 34.0
	var hauteur := 15.0 if en_vol else 13.0
	var voulu := -avant * dist + haut * hauteur
	var vitesse: float = cible.vitesse.length()
	if not _pret or global_position.distance_to(cible.global_position) > 300.0:
		_decalage = voulu
		_regard = avant * 14.0 + haut * 6.0
		_haut_lisse = haut
		_pret = true
	else:
		_decalage = _decalage.lerp(voulu, 1.0 - exp(-4.0 * delta))
	global_position = cible.global_position + _decalage
	# jamais sous le sol
	var rayon_min := Planete.rayon(global_position.normalized()) + 2.0
	if global_position.length() < rayon_min:
		global_position = global_position.normalized() * rayon_min
	# regard lissé devant le vaisseau (relatif au cargo, sinon il traîne à grande vitesse)
	var point := avant * 14.0 + haut * 6.0
	_regard = _regard.lerp(point, 1.0 - exp(-9.0 * delta))
	_haut_lisse = _haut_lisse.lerp(haut, 1.0 - exp(-4.0 * delta)).normalized()
	look_at(cible.global_position + _regard, _haut_lisse)
	# le champ de vision s'élargit avec la vitesse
	var fov_cible := clampf(62.0 + vitesse * 0.033, 62.0, 95.0)
	fov = lerpf(fov, fov_cible, 1.0 - exp(-3.0 * delta))