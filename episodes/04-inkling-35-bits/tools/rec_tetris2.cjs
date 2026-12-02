// Joue et filme un Tetris écrit par un modèle (banc Inkling 3,5 bits, 01/12/2026). Reprise de rec_tetris.cjs (harness),
// qui supposait les noms board / current / rotate : celui-ci cherche le plateau et la pièce sous plusieurs noms et
// relit la forme réelle après chaque rotation (il ne suppose pas le sens de rotation du jeu).
// Usage : source env.sh && node rec_tetris2.cjs PAGE.html SORTIE.webm [secondes]
const path = require('node:path');
const [page, out, secs = '45'] = process.argv.slice(2);
const lire = () => {
  const essaie = (noms, bon = v => !!v) => { for (const n of noms) { try { const v = (0, eval)(n); if (bon(v)) return v; } catch (e) {} } return null; };
  const grille = v => Array.isArray(v) && Array.isArray(v[0]);
  const forme = v => v && typeof v === 'object' && !(v instanceof Element) && grille(v.shape || v.matrix || v.cells || v.m || v.blocks);
  const B = essaie(['board', 'grid', 'field', 'arena', 'playfield', 'matrix', 'cells', 'game.board', 'game.grid', 'state.board', 'state.grid'], grille);
  const P = essaie(['current', 'piece', 'cur', 'active', 'currentPiece', 'activePiece', 'player', 'game.current', 'game.piece', 'state.current', 'state.piece'], forme);
  if (!B || !P) return null;
  const S = P.shape || P.matrix || P.cells || P.m || P.blocks;
  const x = P.x ?? P.col ?? (P.pos && P.pos.x), y = P.y ?? P.row ?? (P.pos && P.pos.y);
  if (!Array.isArray(S) || !Array.isArray(S[0]) || typeof x !== 'number') return null;
  const nombre = noms => { for (const n of noms) { try { const v = (0, eval)(n); if (typeof v === 'number') return v; } catch (e) {} } return '?'; };
  return {b: B.map(r => r.map(v => !!v)), s: S.map(r => r.map(v => !!v)), x, y,
    lignes: nombre(['lines', 'totalLines', 'linesCleared', 'game.lines', 'state.lines']),
    score: nombre(['score', 'game.score', 'state.score']), niveau: nombre(['level', 'game.level', 'state.level']),
    fini: !!essaie(['over', 'gameOver', 'isGameOver', 'game.over', 'state.over', 'state.gameOver'], v => v === true)};
};
const note = (b, shape, x) => {
  const ROWS = b.length, COLS = b[0].length;
  const fits = y => shape.every((row, dy) => row.every((c, dx) => !c || (x + dx >= 0 && x + dx < COLS && y + dy < ROWS && (y + dy < 0 || !b[y + dy][x + dx]))));
  if (!fits(0) && !fits(-1)) return null;
  let y = fits(0) ? 0 : -1; while (fits(y + 1)) y++;
  const g = b.map(r => r.slice()); let ok = true;
  shape.forEach((row, dy) => row.forEach((c, dx) => { if (c) { if (y + dy < 0) ok = false; else g[y + dy][x + dx] = true; } }));
  if (!ok) return null;
  const full = g.filter(r => r.every(Boolean)).length, left = g.filter(r => !r.every(Boolean));
  while (left.length < ROWS) left.unshift(Array(COLS).fill(false));
  const h = []; let holes = 0;
  for (let c = 0; c < COLS; c++) { let top = ROWS; for (let r = 0; r < ROWS; r++) if (left[r][c]) { top = r; break; }
    h.push(ROWS - top); for (let r = top + 1; r < ROWS; r++) if (!left[r][c]) holes++; }
  const agg = h.reduce((a, v) => a + v, 0), bump = h.slice(1).reduce((a, v, i) => a + Math.abs(v - h[i]), 0);
  return -0.51 * agg + 0.76 * full - 0.36 * holes - 0.18 * bump;
};
const meilleur = (b, shape) => { let best = null; for (let x = -3; x <= b[0].length; x++) { const n = note(b, shape, x); if (n !== null && (!best || n > best.n)) best = {n, x}; } return best; };
const tourne = s => s[0].map((_, c) => s.map(r => r[c]).reverse());
(async () => {
  const b = await require(process.env.LAB_NODE_MODULES + '/puppeteer-core').launch({executablePath: process.env.PUPPETEER_EXECUTABLE_PATH, headless: true,
    args: ['--enable-gpu', '--ignore-gpu-blocklist', '--use-angle=metal', '--allow-file-access-from-files']});
  const p = await b.newPage(); await p.setViewport({width: Number(process.env.VW || 1920), height: Number(process.env.VH || 1080), deviceScaleFactor: Number(process.env.DSF || 1)});
  const errs = []; p.on('pageerror', e => errs.push(e.message)); p.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  await p.goto('file://' + path.resolve(page), {waitUntil: 'load'}); await new Promise(r => setTimeout(r, 1200));
  if (process.env.ZOOM) await p.evaluate(z => { document.body.style.transformOrigin = '50% 50%'; document.body.style.transform = 'scale(' + z + ')'; }, process.env.ZOOM);   // loupe d'affichage seulement
  const rec = await p.screencast({path: path.resolve(out)});
  const wait = ms => new Promise(r => setTimeout(r, ms));
  const etat = () => p.evaluate(`(${lire.toString()})()`);
  await wait(700); await p.keyboard.press('Enter'); await wait(500);
  const end = Date.now() + Number(secs) * 1000; let k = 0, vus = 0, dernier = null;
  while (Date.now() < end) {
    let e = await etat();
    if (!e) { await p.keyboard.press('Enter'); await wait(400); continue; }
    vus++; dernier = e;
    if (e.fini) { await wait(1500); await p.keyboard.press('Enter'); await wait(500); continue; }
    let s = e.s, choix = null;
    for (let r = 0; r < 4; r++) { const m = meilleur(e.b, s); if (m && (!choix || m.n > choix.n)) choix = {n: m.n, r}; s = tourne(s); }
    if (!choix) { await p.keyboard.press('Space'); await wait(300); continue; }
    for (let i = 0; i < choix.r; i++) { await p.keyboard.press('ArrowUp'); await wait(70); }
    e = await etat(); if (!e) continue;
    const m = meilleur(e.b, e.s); if (!m) { await p.keyboard.press('Space'); await wait(300); continue; }
    const dx = m.x - e.x, key = dx < 0 ? 'ArrowLeft' : 'ArrowRight';
    for (let i = 0; i < Math.abs(dx); i++) { await p.keyboard.press(key); await wait(60); }
    await wait(180); await p.keyboard.press('Space'); await wait(380); k++;
  }
  await wait(600); await rec.stop();
  const fin = (await etat()) || dernier || {};
  await p.screenshot({path: path.resolve(out).replace(/\.webm$/, '.png')});
  await b.close();
  console.log('ok', k, 'pièces', JSON.stringify({lignes: fin.lignes, score: fin.score, niveau: fin.niveau, plateau_lu: vus > 0}), errs.length ? 'erreurs : ' + errs.slice(0, 3).join(' | ') : 'aucune erreur JS');
})();
