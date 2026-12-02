// Mise en forme française, utilisée partout dans la page.
const nombre = (valeur, decimales) =>
  valeur.toLocaleString("fr-FR", { minimumFractionDigits: decimales, maximumFractionDigits: decimales });

export const formatVitesse = (tokS) => `${nombre(tokS, 1)} tok/s`;
export const formatMemoire = (go) => `${nombre(go, 1)} Go`;
export const formatNote = (note, sur = 24) => `${note}/${sur}`;
