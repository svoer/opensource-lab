extends Node
## Autoload « Planete » : tout le relief de la planète.
## UNE seule fonction : hauteur(direction) -> altitude en mètres.
## 0 = niveau de la mer (surface de l'océan), positif = terres, négatif = fonds marins.
## Sert au maillage, au vaisseau, au marcheur et au placement des objets.

const RAYON := 1000.0  # rayon moyen de la planète (m)

var _continents: FastNoiseLite
var _masses: FastNoiseLite
var _montagnes: FastNoiseLite
var _canyons: FastNoiseLite
var _detail: FastNoiseLite

func _ready() -> void:
	_continents = _bruit(71, 1.05, 3, 0.5, FastNoiseLite.TYPE_SIMPLEX, FastNoiseLite.FRACTAL_FBM)
	_masses = _bruit(13, 0.85, 2, 0.5, FastNoiseLite.TYPE_SIMPLEX, FastNoiseLite.FRACTAL_FBM)
	_montagnes = _bruit(33, 1.7, 5, 0.52, FastNoiseLite.TYPE_SIMPLEX, FastNoiseLite.FRACTAL_RIDGED)
	_canyons = _bruit(91, 1.3, 3, 0.55, FastNoiseLite.TYPE_VALUE_CUBIC, FastNoiseLite.FRACTAL_FBM)
	_detail = _bruit(55, 9.0, 3, 0.5, FastNoiseLite.TYPE_SIMPLEX, FastNoiseLite.FRACTAL_FBM)

static func _bruit(graine: int, frequence: float, octaves: int, gain: float,
		type_noise: int, type_fractal: int) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = graine
	n.frequency = frequence
	n.noise_type = type_noise
	n.fractal_type = type_fractal
	n.fractal_octaves = octaves
	n.fractal_gain = gain
	n.fractal_lacunarity = 2.0
	return n

## Hauteur du terrain (mètres) dans la direction donnée (0 = mer).
## Chaînes larges à la base, vallées entre elles, plateaux en terrasses
## douces, plages aux côtes. Environ la moitié de la planète en terre.
func hauteur(direction: Vector3) -> float:
	var d := direction.normalized()
	var cont := _continents.get_noise_3d(d.x, d.y, d.z)
	# continents : masses larges, seuil calé pour environ la moitié en terre
	var terre := smoothstep(-0.04, 0.16, cont)
	# socle continental : plaines et plateaux amples
	var e := 30.0 * terre + 110.0 * smoothstep(0.08, 0.55, cont)
	# terrasses douces : des plateaux à flancs francs mais continus
	var pas := 60.0
	var x: float = e / pas
	var frac: float = x - floorf(x)
	e = lerpf(e, (floorf(x) + smoothstep(0.32, 0.68, frac)) * pas, 0.5 * terre)
	# chaînes de montagnes : masque basse fréquence, base large, crêtes
	var chaine := _masses.get_noise_3d(d.x + 17.0, d.y, d.z - 9.0)
	var masque := smoothstep(0.16, 0.58, chaine) * terre
	var crête := clampf(_montagnes.get_noise_3d(d.x, d.y, d.z), 0.0, 1.0)
	e += pow(crête, 1.7) * 250.0 * masque
	# vallées creusées entre les chaînes
	var vallee := absf(_canyons.get_noise_3d(d.x * 1.2 - 5.0, d.y * 1.2 + 3.0, d.z * 1.2))
	e -= smoothstep(0.30, 0.02, vallee) * 70.0 * masque
	# canyons ailleurs : entailles douces en ceintures précises
	var ceinture := smoothstep(0.25, 0.6,
		_masses.get_noise_3d(d.x * 0.6 + 41.0, d.y * 0.6 - 23.0, d.z * 0.6))
	e -= pow(1.0 - vallee, 4.0) * 80.0 * ceinture * terre * (1.0 - masque)
	# côtes douces : les basses terres s'abaissent en plage
	if e > 0.0:
		e *= 0.30 + 0.70 * smoothstep(0.0, 26.0, e)
	# approfondir les océans
	e -= smoothstep(-0.02, -0.7, cont) * 170.0
	# grain fin du sol, assez doux pour ne pas faire d'aiguilles
	e += _detail.get_noise_3d(d.x, d.y, d.z) * (2.0 + 5.0 * terre)
	return e

## Rayon de la surface solide dans cette direction.
func rayon(direction: Vector3) -> float:
	return RAYON + hauteur(direction)

## Direction tirée au hasard, déterministe pour une graine donnée.
static func direction_aleatoire(graine: int) -> Vector3:
	var tirage := RandomNumberGenerator.new()
	tirage.seed = graine
	var z := tirage.randf_range(-1.0, 1.0)
	var phi := tirage.randf() * TAU
	var rayon_cercle := sqrt(1.0 - z * z)
	return Vector3(rayon_cercle * cos(phi), z, rayon_cercle * sin(phi))