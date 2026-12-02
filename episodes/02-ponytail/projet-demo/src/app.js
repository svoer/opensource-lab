import { modeles } from "./donnees.js";
import { renderCarte } from "./carte.js";
import { trierPar } from "./tri.js";

const grille = document.querySelector("#grille");
grille.innerHTML = trierPar(modeles, "note").map(renderCarte).join("\n");
