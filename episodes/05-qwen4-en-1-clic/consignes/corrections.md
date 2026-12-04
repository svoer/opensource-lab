# Les messages de correction envoyés à Qwen 4

Chaque démo part de sa consigne (les fichiers .txt de ce dossier). Quand le résultat avait un défaut à l'écran, Qwen 4 a reçu un message de plus, dans la même session. Les voici, tels qu'ils ont été envoyés, dans l'ordre.

## tetris · 2026-12-04 11:11:00

Dans le navigateur, quand une ligne est complète, elle clignote sans fin : la ligne ne disparaît jamais, plus aucune pièce ne tombe et la partie reste bloquée. Autre défaut : le score affiché reste à 0 quand on fait tomber une pièce avec Espace.

## boule · 2026-12-04 13:50:54

(Le résultat de ce message n'a pas été gardé : la vidéo et le dossier `demos/boule` montrent la première version.)

A l ecran, trois choses ne vont pas. 1) Le sol dans la boule est marron fonce : il doit etre une neige blanche et bosselee, bien eclairee. 2) L aurore boreale ne se voit pas du tout : elle doit etre un grand voile vert lumineux qui ondule dans le haut de la boule, visible depuis tous les angles de la camera. 3) Les flocons ne se voient presque pas : rends-les plus gros, plus blancs et plus nombreux. Garde tout le reste tel quel, et verifie de nouveau qu il n y a aucune erreur.

## bac · 2026-12-04 14:05:07

Le bac marche bien. Ajoute trois choses, sans rien casser. 1) Une matiere Bois : solide comme le mur, mais elle brule lentement au contact du feu ou de la lave, en faisant des flammes et un peu de fumee grise qui monte. 2) Une matiere Acide : un liquide vert vif qui coule comme l eau et qui ronge peu a peu le sable, le bois, la pierre et le mur qu il touche (pas le verre), en disparaissant lui-meme petit a petit. 3) Le verre : quand du sable touche de la lave, le sable devient du verre, un solide bleu tres clair et translucide qui ne bouge plus. Ajoute les boutons Bois et Acide dans la barre (touches 8 et 9), garde la Gomme, et porte la taille maximale du pinceau a 40. Mets aussi le mode demonstration a jour pour montrer le bois qui brule, l acide qui ronge et le sable qui devient verre sur la lave. Verifie qu il n y a aucune erreur JavaScript.

## zombies · 2026-12-04 14:37:23

Deux defauts a l ecran. 1) En mode demonstration, le joueur automatique tire dans un pilier : il vise le zombie le plus proche meme quand un pilier est entre les deux. Verifie la ligne de tir (rayon entre la camera et le zombie) : si un obstacle bloque, le joueur automatique se decale sur le cote jusqu a voir le zombie, puis tire. 2) La station est beaucoup trop sombre, on ne voit presque rien : ajoute de la lumiere (neons plus forts, lumiere ambiante bleutee, eclairage du quai), rends les zombies bien visibles avec une couleur claire et des yeux lumineux, et garde l ambiance de nuit. Garde tout le reste, et verifie qu il n y a aucune erreur.

## bac · 2026-12-04 14:49:09

J ai teste les trois nouveautes a l ecran, avec un pinceau de 16. 1) Le bois ne brule pas : j ai pose du feu sur un toit en bois pendant deux secondes, rien ne s enflamme, le bois reste intact. Il doit prendre feu au contact du feu ou de la lave, bruler pendant quelques secondes avec des flammes visibles et de la fumee grise, puis disparaitre. 2) Le verre n apparait pas : j ai verse de la lave sur un tas de sable, la lave reste posee dessus et aucun grain ne devient du verre. Tout grain de sable voisin d une cellule de lave doit devenir du verre (bleu tres clair), et la lave qui l a touche doit refroidir en pierre de temps en temps. 3) L acide coule bien mais ronge le mur tres lentement : rends-le nettement plus rapide, avec une petite fumee verte. Verifie toi-meme chaque reaction avec un petit test dans le code avant de dire que c est termine.

## zombies · 2026-12-04 15:03:01

En mode demonstration on ne voit presque pas les zombies : le joueur automatique les abat de trop loin, ce sont de petites silhouettes au fond du quai. Fais que, en mode demonstration, il attende que le zombie le plus proche soit a moins de 8 metres avant de tirer, que les vagues comptent plus de zombies qui arrivent en groupe, et que les zombies soient bien eclaires et bien visibles a l ecran. Le joueur ne doit toujours pas tirer dans un pilier. Verifie avec une capture d ecran avant de terminer.
