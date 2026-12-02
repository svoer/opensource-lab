import { test } from "node:test";
import assert from "node:assert/strict";
import { trierPar } from "../src/tri.js";

const liste = [{ nom: "B", v: 2 }, { nom: "A", v: 3 }, { nom: "C", v: 2 }];

test("tri décroissant par défaut, égalités par nom", () => {
  assert.deepEqual(trierPar(liste, "v").map((m) => m.nom), ["A", "B", "C"]);
});

test("ne modifie pas la liste d'origine", () => {
  trierPar(liste, "v", "asc");
  assert.equal(liste[0].nom, "B");
});
