extends RefCounted
## Mode test (--test) : joue seul en accéléré, par les mêmes fonctions
## que le joueur, écrit une ligne par étape puis laisse le jeu quitter.

static func executer(maillage: Node, camera: Camera3D, vaisseau: Node3D, jeu: Node = null) -> void:
	_hauteur_sommets(maillage)
	_hauteur_maillage(maillage)
	_faces_exterieures(maillage)
	_proportion_terre()
	_relief_chaines()
	_palette_sol(maillage)
	_morceaux_sol(maillage, camera)
	_morceaux_orbite(maillage, camera)
	_cameras_actives(jeu)
	_acceleration(vaisseau)
	_gravite(vaisseau)
	_collision_sol(vaisseau)
	_atterrissage(vaisseau)
	_decollage(vaisseau)
	_cam_poursuite(vaisseau, jeu)
	_freinage(vaisseau)
	_anti_glisse(vaisseau)
	_suit_courbure(vaisseau)
	_oriente_vitesse(vaisseau)
	_descente_rapide(vaisseau)
	_tonnereau_a_gauche(vaisseau)
	_station(jeu)

static func _etape(reussi: bool, nom: String, raison := "") -> void:
	if reussi:
		print("ÉTAPE %s OK" % nom)
	else:
		print("ÉTAPE %s ÉCHEC %s" % [nom, raison])

## 50 sommets du maillage doivent valoir exactement Planete.hauteur().
static func _hauteur_sommets(maillage: Node) -> void:
	var nom := "hauteur_sommets"
	maillage.niveau_force = 0
	maillage.generer_tout(Vector3(0.0, 0.0, 3000.0))
	maillage.niveau_force = -1
	var pool: Array[Vector3] = []
	for morceau in maillage._morceaux:
		for sommet in morceau.sommets:
			pool.append(sommet)
	if pool.size() < 50:
		_etape(false, nom, "pas assez de sommets (%d)" % pool.size())
		return
	var tirage := RandomNumberGenerator.new()
	tirage.seed = 4242
	var pire := 0.0
	for _k in 50:
		var sommet: Vector3 = pool[tirage.randi_range(0, pool.size() - 1)]
		var attendu := Planete.RAYON + Planete.hauteur(sommet.normalized())
		pire = maxf(pire, absf(sommet.length() - attendu))
	_etape(pire < 0.01, nom, "écart max %.4f m" % pire)

## 50 directions au hasard : la surface du maillage doit valoir hauteur().
static func _hauteur_maillage(maillage: Node) -> void:
	var nom := "hauteur_maillage"
	maillage.niveau_force = 0
	maillage.generer_tout(Vector3(0.0, 0.0, 3000.0))
	maillage.niveau_force = -1
	var pire := 0.0
	for k in 50:
		var d := Planete.direction_aleatoire(k * 104729 + 7)
		var attendu := Planete.RAYON + Planete.hauteur(d)
		var obtenu: float = maillage.point_surface(d)
		if is_nan(obtenu):
			_etape(false, nom, "direction %d hors maillage" % k)
			return
		pire = maxf(pire, absf(obtenu - attendu))
	_etape(pire < 12.0, nom, "écart max %.2f m" % pire)

## Caméra posée au sol : tous les morceaux doivent se générer,
## avec plusieurs niveaux de détail selon la distance.
static func _morceaux_sol(maillage: Node, camera: Camera3D) -> void:
	var nom := "morceaux_sol"
	var d := Planete.direction_aleatoire(31337)
	var position := d * (Planete.rayon(d) + 2.5)
	camera.global_position = position
	maillage.niveau_force = -1
	maillage.generer_tout(position)
	var total: int = maillage._morceaux.size()
	if maillage.file_taille() != 0:
		_etape(false, nom, "file non vidée (%d)" % maillage.file_taille())
		return
	if maillage.morceaux_avec_maillage() != total:
		_etape(false, nom, "morceaux vides (%d/%d)" % [maillage.morceaux_avec_maillage(), total])
		return
	var niveaux: Array[int] = maillage.niveaux_utilises()
	if not (0 in niveaux and niveaux.size() >= 2):
		_etape(false, nom, "détail pas adapté à la distance %s" % str(niveaux))
		return
	_etape(true, nom)

## Caméra en orbite : tout se génère, tout au faible détail.
static func _morceaux_orbite(maillage: Node, camera: Camera3D) -> void:
	var nom := "morceaux_orbite"
	var d := Planete.direction_aleatoire(99)
	var position := d * 6000.0
	camera.global_position = position
	maillage.niveau_force = -1
	maillage.generer_tout(position)
	var total: int = maillage._morceaux.size()
	if maillage.file_taille() != 0:
		_etape(false, nom, "file non vidée (%d)" % maillage.file_taille())
		return
	if maillage.morceaux_avec_maillage() != total:
		_etape(false, nom, "morceaux vides (%d/%d)" % [maillage.morceaux_avec_maillage(), total])
		return
	var niveaux: Array[int] = maillage.niveaux_utilises()
	for niveau in niveaux:
		if niveau < 2:
			_etape(false, nom, "trop de détail en orbite %s" % str(niveaux))
			return
	_etape(true, nom)

## Tous les triangles du sol doivent regardier vers l'extérieur.
static func _faces_exterieures(maillage: Node) -> void:
	var nom := "faces_exterieures"
	maillage.niveau_force = 0
	maillage.generer_tout(Vector3(0.0, 0.0, 3000.0))
	maillage.niveau_force = -1
	var res: int = maillage.NIVEAUX[0]
	var nb := res * res * 6
	var mauvais := 0
	for m in maillage._morceaux:
		var maillage_obj: Mesh = m.inst.mesh
		if maillage_obj == null or maillage_obj.get_surface_count() == 0:
			mauvais += 1
			continue
		var donnees := maillage_obj.surface_get_arrays(0)
		var index: PackedInt32Array = donnees[Mesh.ARRAY_INDEX]
		var sommets: PackedVector3Array = donnees[Mesh.ARRAY_VERTEX]
		for t in nb / 3:
			var ia: int = index[t * 3]
			var ib: int = index[t * 3 + 1]
			var ic: int = index[t * 3 + 2]
			var n := (sommets[ib] - sommets[ia]).cross(sommets[ic] - sommets[ia])
			var centre := (sommets[ia] + sommets[ib] + sommets[ic]) / 3.0
			# face avant godot = horaire vu de dehors : normale droite vers l'intérieur
			if n.dot(centre.normalized()) >= 0.0:
				mauvais += 1
	_etape(mauvais == 0, nom, "%d triangles vers l'intérieur" % mauvais)

## Environ la moitié de la planète doit être en terre.
static func _proportion_terre() -> void:
	var nom := "proportion_terre"
	var terre := 0
	var total := 3000
	for k in total:
		var d := Planete.direction_aleatoire(k * 2654435761 % 100003)
		if Planete.hauteur(d) > 0.5:
			terre += 1
	var part := float(terre) / float(total)
	if part < 0.30 or part > 0.70:
		_etape(false, nom, "seulement %.0f %% en terre" % (part * 100.0))
		return
	_etape(true, nom)

## Les montagnes sont des chaînes, pas des aiguilles isolées.
static func _relief_chaines() -> void:
	var nom := "relief_chaines"
	var pointes := 0
	var total := 1500
	for k in total:
		var d := Planete.direction_aleatoire(k * 40503 + 11)
		var h := Planete.hauteur(d)
		var meilleur_voisin := -1e30
		for t in 8:
			var dk := _voisin(d, t, 0.10)
			meilleur_voisin = maxf(meilleur_voisin, Planete.hauteur(dk))
		if h - meilleur_voisin > 80.0:
			pointes += 1
	var part := float(pointes) / float(total)
	if part > 0.20:
		_etape(false, nom, "%.0f %% de pointes isolées" % (part * 100.0))
		return
	_etape(true, nom)

## Direction voisine à `distance` (radians) autour de d.
static func _voisin(d: Vector3, k: int, distance: float) -> Vector3:
	var est := d.cross(Vector3.UP)
	if est.length_squared() < 1e-6:
		est = Vector3.RIGHT
	est = est.normalized()
	var nord := est.cross(d).normalized()
	var angle := TAU * float(k) / 8.0
	var tangente := (est * cos(angle) + nord * sin(angle)).normalized()
	return (d + tangente * distance).normalized()

## La palette du sol doit être franche : sable, plaine, rouille, falaise, sommet.
static func _palette_sol(maillage: Node) -> void:
	var nom := "palette_sol"
	var d := Vector3(0.3, 0.5, 0.8).normalized()
	var sable: Color = maillage.couleur_terrain(1.0, 0.05, d, 0.0)
	var plaine: Color = maillage.couleur_terrain(30.0, 0.05, d, 0.0)
	var plateau: Color = maillage.couleur_terrain(100.0, 0.05, d, 0.0)
	var falaise: Color = maillage.couleur_terrain(120.0, 0.9, d, 0.0)
	var sommet: Color = maillage.couleur_terrain(240.0, 0.1, d, 0.0)
	if not (sable.r > 0.75 and sable.g > 0.65):
		_etape(false, nom, "sable pas crème")
		return
	if not plaine.g > plaine.r * 1.15:
		_etape(false, nom, "plaine pas turquoise/vert d'eau")
		return
	if not plateau.r > plateau.g * 1.4:
		_etape(false, nom, "plateau pas rouille")
		return
	if not falaise.b > falaise.g:
		_etape(false, nom, "falaise pas violette")
		return
	if not minf(sommet.r, minf(sommet.g, sommet.b)) > 0.75:
		_etape(false, nom, "sommet pas crème")
		return
	_etape(true, nom)

## Chaque vue doit avoir une caméra active dans le viewport.
static func _cameras_actives(jeu: Node) -> void:
	var nom := "cameras_actives"
	if jeu == null:
		_etape(false, nom, "jeu non fourni")
		return
	for vue in ["vol", "orbite", "sol", "cote", "canyon"]:
		jeu.placer_vue(vue)
		if jeu.get_viewport().get_camera_3d() == null:
			_etape(false, nom, "pas de caméra pour la vue %s" % vue)
			return
	_etape(true, nom)

# ---------------------------------------------------------------- station

## La station doit exister avec ses nœuds, être orientée vers la planète,
## et ses repères d'amarrage devoir être cohérents.
static func _station(jeu: Node) -> void:
	var nom := "station"
	if jeu == null or jeu._station == null:
		_etape(false, nom, "station absente du jeu")
		return
	var station: Node = jeu._station
	if station._anneau == null or station._moyeu == null or station._amarrage == null:
		_etape(false, nom, "nœuds anneau/moyeu/amarrage introuvables")
		return
	# orientation : -Z vers le centre de la planète
	var ext: Vector3 = station.global_position.normalized()
	var avant: Vector3 = station.global_transform.basis.z  # +Z = extérieur
	if avant.dot(ext) < 0.9:
		_etape(false, nom, "pas orientée vers la planète (%.2f)" % avant.dot(ext))
		return
	# position d'amarrage = nœud amarrage
	if station.position_amarrage().distance_to(station._amarrage.global_position) > 0.01:
		_etape(false, nom, "position_amarrage erronée")
		return
	# base d'amarrage : -Z du vaisseau vers la sortie (-Z de la station)
	var sortie: Vector3 = -station.global_transform.basis.z
	var avant_vaisseau: Vector3 = -station.base_amarrage().z
	if avant_vaisseau.dot(sortie) < 0.99:
		_etape(false, nom, "base_amarrage mal orientée")
		return
	# entrée : 80 m devant l'ouverture (z = -62, y = -42)
	var ouverture: Vector3 = station.to_global(Vector3(0.0, -42.0, -62.0))
	if absf(station.entree_hangar().distance_to(ouverture) - 80.0) > 0.5:
		_etape(false, nom, "entree_hangar pas à 80 m")
		return
	# l'anneau tourne
	var avant_angle: Basis = station._anneau.global_transform.basis
	station._process(1.0)
	if station._anneau.global_transform.basis.is_equal_approx(avant_angle):
		_etape(false, nom, "anneau immobile")
		return
	# cinq balises clignotantes (moyeu + quatre coins)
	if station._balises.size() != 5:
		_etape(false, nom, "%d balises" % station._balises.size())
		return
	_etape(true, nom)

# ---------------------------------------------------------------- vaisseau

static func _simuler(vaisseau: Node3D, pas: int, delta: float, entrees: Dictionary) -> void:
	for _k in pas:
		vaisseau.simuler(delta, entrees)

static func _acceleration(vaisseau: Node3D) -> void:
	var nom := "acceleration"
	var d := Planete.direction_aleatoire(7)
	vaisseau.placer(d, 1500.0, true)
	_simuler(vaisseau, 420, 1.0 / 60.0, {"avant": true, "rapide": true})
	var avant := -vaisseau.global_transform.basis.z
	if vaisseau.vitesse.length() < 300.0:
		_etape(false, nom, "vitesse finale %.0f m/s" % vaisseau.vitesse.length())
		return
	if vaisseau.vitesse.dot(avant) < 0.0:
		_etape(false, nom, "pousse à l'envers")
		return
	if vaisseau.gaz < 0.5:
		_etape(false, nom, "réacteurs froids (gaz %.2f)" % vaisseau.gaz)
		return
	if vaisseau.min_hauteur < 0.0:
		_etape(false, nom, "a traversé le sol")
		return
	_etape(true, nom)

static func _gravite(vaisseau: Node3D) -> void:
	var nom := "gravite_centre"
	var d := Planete.direction_aleatoire(21)
	vaisseau.placer(d, 600.0, true)
	_simuler(vaisseau, 300, 1.0 / 60.0, {})
	var haut := vaisseau.global_position.normalized()
	var radial: float = vaisseau.vitesse.dot(haut)
	if vaisseau.hauteur_sol > 550.0:
		_etape(false, nom, "pas descendu (%.0f m)" % vaisseau.hauteur_sol)
		return
	if radial > -5.0:
		_etape(false, nom, "vitesse radiale %.1f m/s" % radial)
		return
	_etape(true, nom)

static func _collision_sol(vaisseau: Node3D) -> void:
	var nom := "collision_sol"
	var d := Planete.direction_aleatoire(83)
	vaisseau.placer(d, 4.0, true)
	vaisseau.vitesse = -d * 400.0
	_simuler(vaisseau, 150, 1.0 / 60.0, {})
	if vaisseau.min_hauteur < -0.05:
		_etape(false, nom, "traversée à %.2f m" % vaisseau.min_hauteur)
		return
	if vaisseau.hauteur_sol < -0.05:
		_etape(false, nom, "sous le sol à la fin (%.2f m)" % vaisseau.hauteur_sol)
		return
	_etape(true, nom)

static func _atterrissage(vaisseau: Node3D) -> void:
	var nom := "atterrissage_2500"
	var d := Planete.direction_aleatoire(555)
	vaisseau.placer(d, 2500.0, true)
	vaisseau.demarrer_atterrissage()
	var pas := 0
	while vaisseau.etat != vaisseau.Etat.POSE and pas < 12000:
		vaisseau.simuler(1.0 / 60.0, {})
		pas += 1
		if pas % 600 == 0:
			var dir := vaisseau.global_position.normalized()
			print("  [diag] pas %d alt_sol %.1f vit %.1f terrain %.1f h %.1f" % [
					pas, vaisseau.hauteur_sol, vaisseau.vitesse.length(),
					Planete.rayon(dir), Planete.hauteur(dir)])
	if vaisseau.etat != vaisseau.Etat.POSE:
		_etape(false, nom, "pas posé après %d pas (alt %.0f m)" % [pas, vaisseau.hauteur_sol])
		return
	if vaisseau.min_hauteur < -0.05:
		_etape(false, nom, "traversée à %.2f m" % vaisseau.min_hauteur)
		return
	if absf(vaisseau.hauteur_sol) > 0.6:
		_etape(false, nom, "altitude finale %.2f m" % vaisseau.hauteur_sol)
		return
	if vaisseau._deplie < 0.9:
		_etape(false, nom, "train pas sorti (%.2f)" % vaisseau._deplie)
		return
	_etape(true, nom)

## La caméra de poursuite reste derrière le vaisseau en vol comme posé.
static func _cam_poursuite(vaisseau: Node3D, jeu: Node) -> void:
	var nom := "cam_poursuite"
	if jeu == null:
		_etape(false, nom, "jeu non fourni")
		return
	var cam: Camera3D = jeu.get_node_or_null("CameraPoursuite")
	if cam == null:
		_etape(false, nom, "caméra de poursuite absente")
		return
	var d := Planete.direction_aleatoire(1234)
	var avant := d.cross(Vector3.UP)
	if avant.length_squared() < 0.01:
		avant = d.cross(Vector3.RIGHT)
	avant = avant.normalized()
	vaisseau.placer(d, 1500.0, true, avant * 300.0)
	cam._pret = false
	for _k in 240:
		cam._process(1.0 / 60.0)
		vaisseau.simuler(1.0 / 60.0, {"avant": true})
	var b := vaisseau.global_transform.basis
	var dec := cam.global_position - vaisseau.global_position
	if not (dec.dot(-b.z) < -20.0):
		_etape(false, nom, "caméra pas derrière (%.0f)" % dec.dot(-b.z))
		return
	if dec.length() > 70.0:
		_etape(false, nom, "trop loin (%.0f m)" % dec.length())
		return
	vaisseau.placer(d, 0.0, false)
	cam._pret = false
	for _k in 30:
		cam._process(1.0 / 60.0)
	dec = cam.global_position - vaisseau.global_position
	if dec.length() > 45.0 or dec.length() < 20.0:
		_etape(false, nom, "distance posée %.0f m" % dec.length())
		return
	_etape(true, nom)

## La touche S (arriere) freine vraiment.
static func _freinage(vaisseau: Node3D) -> void:
	var nom := "freinage_arriere"
	var d := Planete.direction_aleatoire(97)
	var avant := d.cross(Vector3.UP).normalized()
	vaisseau.placer(d, 1500.0, true, avant * 400.0)
	_simuler(vaisseau, 60, 1.0 / 60.0, {})
	var v0: float = vaisseau.vitesse.length()
	_simuler(vaisseau, 120, 1.0 / 60.0, {"arriere": true})
	if vaisseau.vitesse.length() > v0 - 50.0:
		_etape(false, nom, "%.0f -> %.0f m/s" % [v0, vaisseau.vitesse.length()])
		return
	if vaisseau.gaz < 0.2:
		_etape(false, nom, "flamme de freinage absente")
		return
	_etape(true, nom)

## La vitesse tourne vers l'avant : plus de glisse latérale.
static func _anti_glisse(vaisseau: Node3D) -> void:
	var nom := "anti_glisse"
	var d := Planete.direction_aleatoire(51)
	var avant := d.cross(Vector3.UP).normalized()
	vaisseau.placer(d, 1500.0, true, avant * 50.0)
	vaisseau.vitesse = vaisseau.global_transform.basis.x * 200.0
	_simuler(vaisseau, 60, 1.0 / 60.0, {})
	var avant_ship := -vaisseau.global_transform.basis.z
	if vaisseau.vitesse.normalized().dot(avant_ship) < 0.7:
		_etape(false, nom, "vitesse encore de traverse (%.2f)" \
				% vaisseau.vitesse.normalized().dot(avant_ship))
		return
	_etape(true, nom)

## Sous 600 m sans commande, le vaisseau suit la courbure de la planète.
static func _suit_courbure(vaisseau: Node3D) -> void:
	var nom := "suit_courbure"
	var d := Planete.direction_aleatoire(63)
	var avant := d.cross(Vector3.UP).normalized()
	vaisseau.placer(d, 120.0, true, avant * 300.0)
	_simuler(vaisseau, 1800, 1.0 / 60.0, {})
	if vaisseau.hauteur_sol > 500.0:
		_etape(false, nom, "a quitté la planète (%.0f m)" % vaisseau.hauteur_sol)
		return
	if vaisseau.min_hauteur < -0.05:
		_etape(false, nom, "traversée à %.2f m" % vaisseau.min_hauteur)
		return
	_etape(true, nom)

## placer() oriente le cargo dans le sens de sa vitesse initiale.
static func _oriente_vitesse(vaisseau: Node3D) -> void:
	var nom := "oriente_vitesse"
	var d := Planete.direction_aleatoire(71)
	var avant := d.cross(Vector3.UP).normalized()
	var v := (avant * 200.0 + d * 40.0).normalized()
	vaisseau.placer(d, 900.0, true, v * 200.0)
	var avant_ship := -vaisseau.global_transform.basis.z
	if avant_ship.dot(v) < 0.95:
		_etape(false, nom, "cap %.2f sur la vitesse" % avant_ship.dot(v))
		return
	_etape(true, nom)

## La descente automatique est rapide depuis 5 000 m et se pose.
static func _descente_rapide(vaisseau: Node3D) -> void:
	var nom := "descente_rapide"
	var d := Planete.direction_aleatoire(19)
	vaisseau.placer(d, 5000.0, true)
	vaisseau.demarrer_atterrissage()
	_simuler(vaisseau, 60, 1.0 / 60.0, {})
	var haut := vaisseau.global_position.normalized()
	if absf(vaisseau.vitesse.dot(haut)) < 200.0:
		_etape(false, nom, "descente lente (%.0f m/s)" % absf(vaisseau.vitesse.dot(haut)))
		return
	var pas := 60
	while vaisseau.etat != vaisseau.Etat.POSE and pas < 9000:
		vaisseau.simuler(1.0 / 60.0, {})
		pas += 1
	if vaisseau.etat != vaisseau.Etat.POSE:
		_etape(false, nom, "pas posée après %d pas (alt %.0f m)" % [pas, vaisseau.hauteur_sol])
		return
	_etape(true, nom)

## A fait descendre l'aile gauche (aile droite vers le haut).
static func _tonnereau_a_gauche(vaisseau: Node3D) -> void:
	var nom := "tonnereau_a_gauche"
	var d := Planete.direction_aleatoire(29)
	vaisseau.placer(d, 1500.0, true)
	var b0 := vaisseau.global_transform.basis
	var haut0 := b0.y
	var x0: Vector3 = b0.x
	_simuler(vaisseau, 30, 1.0 / 60.0, {"gauche": true})
	var x1: Vector3 = vaisseau.global_transform.basis.x
	# aile gauche descend = aile droite monte vers le haut du vaisseau
	if (x1 - x0).dot(haut0) < 0.05:
		_etape(false, nom, "aile gauche monte (%.2f)" % (x1 - x0).dot(haut0))
		return
	_etape(true, nom)

static func _decollage(vaisseau: Node3D) -> void:
	var nom := "decollage"
	if vaisseau.etat != vaisseau.Etat.POSE:
		_etape(false, nom, "pas parti d'une position posée")
		return
	vaisseau.demarrer_decollage()
	var pas := 0
	while (vaisseau.etat != vaisseau.Etat.VOL or vaisseau.hauteur_sol < 70.0) and pas < 6000:
		vaisseau.simuler(1.0 / 60.0, {})
		pas += 1
	if vaisseau.etat != vaisseau.Etat.VOL or vaisseau.hauteur_sol < 70.0:
		_etape(false, nom, "pas décollé après %d pas (alt %.0f m)" % [pas, vaisseau.hauteur_sol])
		return
	if vaisseau._deplie > 0.3:
		_etape(false, nom, "train resté sorti (%.2f)" % vaisseau._deplie)
		return
	if vaisseau.min_hauteur < -0.05:
		_etape(false, nom, "traversée à %.2f m" % vaisseau.min_hauteur)
		return
	_etape(true, nom)