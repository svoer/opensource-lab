// Contrôles cachés de la tâche B : jamais montrés à Pi, copiés dans le résultat après l'essai.
import { test } from "node:test";
import assert from "node:assert/strict";
import { validerMesure } from "../src/mesure.js";

const ok = (e) => validerMesure(e);
const refuse = (e, cas) => {
  const r = validerMesure(e);
  assert.equal(r.ok, false, `devrait refuser : ${cas}`);
  assert.equal(typeof r.erreur, "string", `message attendu : ${cas}`);
  assert.ok(r.erreur.trim().length > 0, `message non vide : ${cas}`);
};

test("B1 · entrée valide acceptée, nombres convertis", () => {
  const r = ok({ nom: "Mistral Small", vitesse: "31.5", memoire: "8" });
  assert.equal(r.ok, true);
  assert.equal(r.mesure.nom, "Mistral Small");
  assert.equal(r.mesure.vitesse, 31.5);
  assert.equal(r.mesure.memoire, 8);
});

test("B1 · nom vide ou fait d'espaces refusé", () => {
  refuse({ nom: "", vitesse: "10", memoire: "4" }, "nom vide");
  refuse({ nom: "   ", vitesse: "10", memoire: "4" }, "nom espaces");
});

test("B1 · vitesse invalide refusée", () => {
  for (const v of ["abc", "", "-3", "0", "Infinity"]) refuse({ nom: "M", vitesse: v, memoire: "4" }, `vitesse ${JSON.stringify(v)}`);
});

test("B1 · mémoire invalide refusée", () => {
  for (const m of ["abc", "-1"]) refuse({ nom: "M", vitesse: "10", memoire: m }, `mémoire ${JSON.stringify(m)}`);
});

test("bonus · virgule française acceptée", () => {
  const r = ok({ nom: "M", vitesse: "12,5", memoire: "4" });
  assert.equal(r.ok, true);
  assert.equal(r.mesure.vitesse, 12.5);
});

test("bonus · nom débarrassé des espaces autour", () => {
  const r = ok({ nom: "  Phi 5  ", vitesse: "10", memoire: "4" });
  assert.equal(r.ok, true);
  assert.equal(r.mesure.nom, "Phi 5");
});
