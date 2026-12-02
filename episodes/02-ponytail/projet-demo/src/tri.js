// Tri et filtre génériques : ne modifient jamais la liste reçue.
export function trierPar(liste, cle, sens = "desc") {
  const signe = sens === "asc" ? 1 : -1;
  return [...liste].sort((a, b) => (a[cle] - b[cle]) * signe || a.nom.localeCompare(b.nom, "fr"));
}

export function filtrer(liste, predicat) {
  return liste.filter(predicat);
}
