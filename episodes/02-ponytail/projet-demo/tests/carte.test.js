import { test } from "node:test";
import assert from "node:assert/strict";
import { renderCarte } from "../src/carte.js";

test("la carte échappe le nom", () => {
  const html = renderCarte({ id: "x", nom: "<b>", editeur: "E", vitesse: 10, memoire: 1, note: 3 });
  assert.ok(html.includes("&lt;b&gt;"));
  assert.ok(html.includes("10,0 tok/s"));
});
