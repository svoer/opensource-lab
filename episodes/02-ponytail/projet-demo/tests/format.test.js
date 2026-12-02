import { test } from "node:test";
import assert from "node:assert/strict";
import { formatMemoire, formatNote, formatVitesse } from "../src/format.js";

test("vitesse en français avec une décimale", () => {
  assert.equal(formatVitesse(42), "42,0 tok/s");
  assert.equal(formatVitesse(23.44), "23,4 tok/s");
});

test("mémoire et note", () => {
  assert.equal(formatMemoire(11.4), "11,4 Go");
  assert.equal(formatNote(19), "19/24");
});
