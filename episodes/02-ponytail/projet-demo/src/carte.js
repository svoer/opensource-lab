import { formatMemoire, formatNote, formatVitesse } from "./format.js";

const VITESSE_MAX = 50; // tok/s, pleine largeur de la barre

const echapper = (texte) =>
  String(texte).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);

export function renderCarte(modele) {
  const largeur = Math.min(100, (modele.vitesse / VITESSE_MAX) * 100).toFixed(1);
  return `<article class="carte" data-id="${echapper(modele.id)}">
  <header><h3>${echapper(modele.nom)}</h3><span class="editeur">${echapper(modele.editeur)}</span></header>
  <p class="vitesse">${formatVitesse(modele.vitesse)}</p>
  <div class="barre"><span style="--largeur:${largeur}%"></span></div>
  <dl><dt>Mémoire</dt><dd>${formatMemoire(modele.memoire)}</dd><dt>Grille</dt><dd>${formatNote(modele.note)}</dd></dl>
</article>`;
}
