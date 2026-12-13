extends Node3D
## Pilotage du cargo : poussée, gravité vers le centre de la planète,
## sol impénétrable, atterrissage / décollage automatiques (touche E).
## Toute la physique vit dans simuler(delta, entrees) : le mode test
## l'appelle avec les mêmes entrées que le joueur, en accéléré.
##
## Entrees (Dictionary) : avant, rapide, gauche, droite (bool),
## tangage, lacet (-1..1), roulis (-1..0..1).

const POUSEE := 60.0             # m/s²
const POUSEE_RAPIDE := 260.0     # m/s² avec Maj
const FREINEE := 90.0            # m/s²
const VITESSE_MAX := 1400.0      # m/s
const GRAVITE := 12.0            # m/s² à la surface
const ROT := 1.3                 # rad/s tangage / lacet
const ROULIS := 2.0              # rad/s tonneaux
const SENSIBILITE_SOURIS := 0.0022
const ATMO := 1600.0             # altitude où la traînée redevient forte (m)
const VITESSE_DESCENTE := 35.0   # m/s en descente automatique
const VITESSE_FINALE := 10.0     # m/s près du sol

enum Etat { VOL, DESCENTE, POSE, DECOLLAGE }

var etat: int = Etat.VOL
var vitesse := Vector3.ZERO
var gaz := 0.0                   # 0..1, pilote les flammes (effets)
var chaleur := 0.0               # 0..1, échauffement à l'entrée (effets)
var hauteur_sol := 0.0           # m au-dessus du sol
var min_hauteur := 1e9           # pire altitude depuis le dernier placement
var simuler_actif := true        # faux en mode test (pilote le testeur)
var en_test := false

var _souris := Vector2.ZERO
var _train: Node3D
var _pivot_train: Node3D
var _reacteur_d: Node3D
var _reacteur_g: Node3D
var _deplie := 0.0               # 0 train rangé, 1 train sorti
var _deplie_cible := 0.0

func _ready() -> void:
	_train = _trouver(self, "train")
	_reacteur_d = _trouver(self, "reacteur_d")
	_reacteur_g = _trouver(self, "reacteur_g")
	if _train != null:
		_pivot_train = Node3D.new()
		_pivot_train.name = "PivotTrain"
		_pivot_train.position = Vector3(0.0, 4.3, 0.0)
		add_child(_pivot_train)
		_train.get_parent().remove_child(_train)
		_pivot_train.add_child(_train)
		_train.position = Vector3(0.0, -4.3, 0.0)

static func _trouver(noeud: Node, fragment: String) -> Node3D:
	for enfant in noeud.get_children():
		if enfant is Node3D and enfant.name.find(fragment) != -1:
			return enfant
		var trouve := _trouver(enfant, fragment)
		if trouve != null:
			return trouve
	return null

## Place le vaisseau et son train d'atterrissage sans passer par la physique.
func placer(d: Vector3, altitude: float, en_vol: bool, vitesse_initiale := Vector3.ZERO) -> void:
	d = d.normalized()
	global_position = d * (Planete.rayon(d) + altitude)
	var haut := d
	# on oriente le cargo dans le sens de sa vitesse, sinon vers -Z
	var avant: Vector3
	if vitesse_initiale.length_squared() > 0.01:
		avant = vitesse_initiale - haut * vitesse_initiale.dot(haut)
	else:
		avant = Vector3(0.0, 0.0, -1.0) - haut * haut.dot(Vector3(0.0, 0.0, -1.0))
	if avant.length_squared() < 0.01:
		avant = haut.cross(Vector3.RIGHT)
	avant = avant.normalized()
	var droite := avant.cross(haut).normalized()
	global_transform.basis = Basis(droite, haut, -avant)
	vitesse = vitesse_initiale
	etat = Etat.VOL if en_vol else Etat.POSE
	_deplie = 0.0 if en_vol else 1.0
	_deplie_cible = _deplie
	_pivot_train.scale.y = lerpf(0.08, 1.0, _deplie)
	gaz = 0.0
	chaleur = 0.0
	min_hauteur = 1e9

func demarrer_atterrissage() -> void:
	if etat == Etat.VOL:
		etat = Etat.DESCENTE

func demarrer_decollage() -> void:
	if etat == Etat.POSE:
		etat = Etat.DECOLLAGE

## Bascule posé <-> vol (touche E).
func basculer() -> void:
	match etat:
		Etat.POSE:
			demarrer_decollage()
		Etat.VOL:
			demarrer_atterrissage()

func _unhandled_input(event: InputEvent) -> void:
	if en_test:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_souris += event.relative

func _physics_process(delta: float) -> void:
	if not simuler_actif or en_test:
		return
	var entrees := {
		"avant": Input.is_action_pressed("avant"),
		"arriere": Input.is_action_pressed("arriere"),
		"rapide": Input.is_action_pressed("vitesse"),
		"gauche": Input.is_action_pressed("gauche"),
		"droite": Input.is_action_pressed("droite"),
		"tangage": clampf(-_souris.y * SENSIBILITE_SOURIS * 60.0, -1.0, 1.0),
		"lacet": clampf(-_souris.x * SENSIBILITE_SOURIS * 60.0, -1.0, 1.0),
	}
	_souris = Vector2.ZERO
	if Input.is_action_just_pressed("toucher"):
		basculer()
	simuler(delta, entrees)

## La physique complète, une passe. Appelé par le joueur ET par le testeur.
func simuler(delta: float, entrees: Dictionary) -> void:
	var haut := global_position.normalized()
	if haut.length_squared() < 0.01:
		haut = Vector3.UP
	var haut_avant := haut
	hauteur_sol = global_position.length() - Planete.rayon(haut)
	match etat:
		Etat.DESCENTE:
			_pilote_descente(delta, haut)
		Etat.DECOLLAGE:
			_pilote_decollage(delta, haut)
		Etat.POSE:
			vitesse = Vector3.ZERO
			_deplie_cible = 1.0
		_:
			_pilote_joueur(delta, entrees, haut)
	# gravité vers le centre, plus faible avec l'altitude
	var distance := global_position.length()
	var g := GRAVITE * pow(Planete.RAYON / maxf(distance, 1.0), 2.0)
	vitesse -= haut * (g * delta)
	# traînée atmosphérique
	var densite := clampf((ATMO - hauteur_sol) / ATMO, 0.0, 1.0)
	vitesse *= 1.0 - densite * 0.12 * delta
	# vitesse max
	if vitesse.length() > VITESSE_MAX:
		vitesse = vitesse.normalized() * VITESSE_MAX
	# intégration
	global_position += vitesse * delta
	haut = global_position.normalized()
	hauteur_sol = global_position.length() - Planete.rayon(haut)
	# sous 600 m, sans commande de tangage, le vaisseau et sa vitesse
	# suivent la courbure de la planète (la rotation ancien haut -> nouveau haut)
	if etat == Etat.VOL and absf(entrees.get("tangage", 0.0)) < 0.001 \
			and hauteur_sol < 600.0:
		var q := Quaternion(haut_avant, haut)
		global_transform.basis = Basis(q) * global_transform.basis
		vitesse = q * vitesse
	# le sol est impénétrable
	if hauteur_sol < 0.0:
		global_position = haut * Planete.rayon(haut)
		var radial := vitesse.dot(haut)
		if radial < 0.0:
			vitesse -= haut * radial
		vitesse *= 0.985
		hauteur_sol = 0.0
	min_hauteur = minf(min_hauteur, hauteur_sol)
	# échauffement visible à l'entrée dans l'atmosphère
	var chaleur_cible := clampf((vitesse.length() - 220.0) / 350.0, 0.0, 1.0) \
			* clampf((ATMO - hauteur_sol) / ATMO, 0.0, 1.0)
	chaleur = lerpf(chaleur, chaleur_cible, clampf(delta * 3.0, 0.0, 1.0))
	# animation du train d'atterrissage
	_deplie = move_toward(_deplie, _deplie_cible, delta * 0.8)
	if _pivot_train != null:
		_pivot_train.scale.y = lerpf(0.08, 1.0, _deplie)

func _pilote_joueur(delta: float, entrees: Dictionary, haut: Vector3) -> void:
	var b := global_transform.basis
	var q := Quaternion(b)
	var tangage: float = entrees.get("tangage", 0.0)
	var lacet: float = entrees.get("lacet", 0.0)
	var roulis := 0.0
	if entrees.get("gauche", false):
		roulis -= 1.0
	if entrees.get("droite", false):
		roulis += 1.0
	q *= Quaternion(Vector3.RIGHT, tangage * ROT * delta)
	q *= Quaternion(Vector3.UP, lacet * ROT * delta)
	q *= Quaternion(Vector3(0.0, 0.0, -1.0), roulis * ROULIS * delta)
	global_transform.basis = Basis(q).orthonormalized()
	b = global_transform.basis
	var avant := -b.z
	# anti-glisse : la composante horizontale de la vitesse tourne vers
	# l'avant du vaisseau (la verticale, elle, est laissée à la gravité)
	if vitesse.length() > 20.0:
		vitesse = vitesse.normalized().slerp(avant, clampf(1.6 * delta, 0.0, 1.0)) * vitesse.length()
	var poussee := 0.0
	if entrees.get("avant", false):
		poussee = POUSEE_RAPIDE if entrees.get("rapide", false) else POUSEE
		vitesse += avant * (poussee * delta)
		gaz = move_toward(gaz, 1.0, delta * 3.0)
	else:
		gaz = move_toward(gaz, 0.0, delta * 1.5)
	if entrees.get("arriere", false):
		var freine := minf(FREINEE * delta, vitesse.length())
		if vitesse.length_squared() > 0.01:
			vitesse -= vitesse.normalized() * freine
		gaz = maxf(gaz, 0.35)
	if entrees.get("rapide", false) and poussee > 0.0:
		gaz = 1.0

func _pilote_descente(delta: float, haut: Vector3) -> void:
	_deplie_cible = 1.0 if hauteur_sol < 200.0 else 0.0
	if hauteur_sol > 150.0:
		# descente rapide proportionnelle à l'altitude : jamais lente en haut
		var v_desc := clampf(hauteur_sol / 4.0, 8.0, 450.0)
		if Planete.hauteur(global_position.normalized()) < 0.0:
			# au-dessus de la mer : d'abord vers la terre la plus proche
			var tang := _tangente_vers(_terre_proche())
			_niveller(delta, tang)
			vitesse = -haut * v_desc + tang * minf(150.0, v_desc)
		else:
			var v_h := vitesse - haut * vitesse.dot(haut)
			vitesse = -haut * v_desc + v_h * (1.0 - clampf(0.35 * delta, 0.0, 1.0))
	else:
		_niveller(delta)
		var v_desc := maxf(2.0, minf(35.0, hauteur_sol * 0.3))
		var v_h := vitesse - haut * vitesse.dot(haut)
		vitesse = -haut * v_desc + v_h * (1.0 - clampf(2.5 * delta, 0.0, 1.0))
	if hauteur_sol <= 0.2 and vitesse.length() < 4.0:
		etat = Etat.POSE
		vitesse = Vector3.ZERO

func _pilote_decollage(delta: float, haut: Vector3) -> void:
	_niveller(delta)
	gaz = move_toward(gaz, 1.0, delta * 3.0)
	var v_h := vitesse - haut * vitesse.dot(haut)
	vitesse = haut * 22.0 + v_h * (1.0 - clampf(2.0 * delta, 0.0, 1.0))
	if hauteur_sol > 25.0:
		_deplie_cible = 0.0
	if hauteur_sol > 60.0 and _deplie < 0.2:
		etat = Etat.VOL

## Tangente au sol vers une direction cible.
func _tangente_vers(cible: Vector3) -> Vector3:
	var haut := global_position.normalized()
	var t := cible - haut * cible.dot(haut)
	if t.length_squared() < 0.01:
		t = haut.cross(Vector3.RIGHT)
	return t.normalized()

## La terre émergée la plus proche, cherchée une fois puis mémorisée.
var _d_terre := Vector3.ZERO

func _terre_proche() -> Vector3:
	if _d_terre != Vector3.ZERO and Planete.hauteur(_d_terre) > 0.0:
		return _d_terre
	var d0 := global_position.normalized()
	var meilleur := -2.0
	var resultat := d0
	for k in 3000:
		var dk := Planete.direction_aleatoire(k * 7919 + 5)
		if Planete.hauteur(dk) < 3.0:
			continue
		var proche := d0.dot(dk)
		if proche > meilleur:
			meilleur = proche
			resultat = dk
	_d_terre = resultat
	return resultat

func _niveller(delta: float, direction := Vector3.ZERO) -> void:
	var haut := global_position.normalized()
	var avant := direction if direction != Vector3.ZERO else -global_transform.basis.z
	var avant_h := avant - haut * avant.dot(haut)
	if avant_h.length_squared() < 0.01:
		avant_h = haut.cross(Vector3.RIGHT)
		avant_h = avant_h.normalized() if avant_h.length_squared() > 0.01 else Vector3.RIGHT
	avant_h = avant_h.normalized()
	var droite := avant_h.cross(haut).normalized()
	var cible := Basis(droite, haut, -avant_h)
	global_transform.basis = global_transform.basis.slerp(cible, clampf(delta * 2.5, 0.0, 1.0))