// Vérifie les commandes d'un Tetris écrit par un modèle (01/12/2026, rappel de Sébastien : le Tetris de la première
// vidéo avait les commandes inversées). Chaque touche est pressée seule et l'effet est lu dans l'état du jeu.
// Usage : source env.sh && node test_touches.cjs PAGE.html
const path = require('node:path');
const lire = () => {
  const essaie = (noms, bon = v => !!v) => { for (const n of noms) { try { const v = (0, eval)(n); if (bon(v)) return v; } catch (e) {} } return null; };
  const grille = v => Array.isArray(v) && Array.isArray(v[0]);
  const forme = v => v && typeof v === 'object' && !(v instanceof Element) && grille(v.shape || v.matrix || v.cells || v.m || v.blocks);
  const B = essaie(['board', 'grid', 'field', 'arena', 'playfield', 'matrix', 'cells', 'game.board', 'game.grid', 'state.board', 'state.grid'], grille);
  const P = essaie(['current', 'piece', 'cur', 'active', 'currentPiece', 'activePiece', 'player', 'game.current', 'game.piece', 'state.current', 'state.piece'], forme);
  if (!B || !P) return null;
  const S = P.shape || P.matrix || P.cells || P.m || P.blocks;
  return {x: P.x ?? P.col ?? (P.pos && P.pos.x), y: P.y ?? P.row ?? (P.pos && P.pos.y), s: JSON.stringify(S.map(r => r.map(v => v ? 1 : 0))),
    pose: B.flat().filter(Boolean).length, pause: !!essaie(['paused', 'isPaused', 'game.paused', 'state.paused'], v => v === true)};
};
(async () => {
  const b = await require(process.env.LAB_NODE_MODULES + '/puppeteer-core').launch({executablePath: process.env.PUPPETEER_EXECUTABLE_PATH, headless: true, args: ['--allow-file-access-from-files']});
  const p = await b.newPage(); await p.setViewport({width: 1280, height: 900});
  const errs = []; p.on('pageerror', e => errs.push(e.message));
  const wait = ms => new Promise(r => setTimeout(r, ms));
  const etat = () => p.evaluate(`(${lire.toString()})()`);
  const neuf = async () => { await p.goto('file://' + path.resolve(process.argv[2]), {waitUntil: 'load'}); await wait(800); await p.keyboard.press('Enter'); await wait(500);
    for (let i = 0; i < 6 && !(await etat()); i++) { await p.keyboard.press('Enter'); await wait(300); } };
  const r = {};
  const essai = async (nom, touche, juge) => {
    await neuf(); let av = await etat(); if (!av) { r[nom] = 'plateau illisible'; return; }
    // une pièce carrée ne tourne pas : en chercher une autre pour le test de rotation
    for (let i = 0; nom === 'haut = tourner' && i < 8 && av.s.replace(/[^1]/g, '').length === 4 && /^\[\[1,1\],\[1,1\]\]$/.test(av.s); i++) { await p.keyboard.press('Space'); await wait(500); av = await etat(); }
    await p.keyboard.press(touche); await wait(nom.startsWith('espace') ? 500 : 120); const ap = await etat();
    r[nom] = juge(av, ap) ? 'OK' : `RATÉ (avant x=${av.x} y=${av.y}, après x=${ap && ap.x} y=${ap && ap.y})`;
  };
  await essai('gauche = à gauche', 'ArrowLeft', (a, z) => z.x === a.x - 1);
  await essai('droite = à droite', 'ArrowRight', (a, z) => z.x === a.x + 1);
  await essai('haut = tourner', 'ArrowUp', (a, z) => z.s !== a.s);
  await essai('bas = descendre', 'ArrowDown', (a, z) => z.y > a.y);
  await essai('espace = tomber', 'Space', (a, z) => z.pose > a.pose);
  await neuf(); await p.keyboard.press('KeyP'); await wait(200); const p1 = await etat(); await wait(1600); const p2 = await etat();
  r['P = pause'] = p1 && p2 && p1.y === p2.y && p1.pose === p2.pose ? 'OK' : 'RATÉ (la pièce continue de tomber)';
  await b.close();
  console.log(JSON.stringify(r, null, 1), errs.length ? 'erreurs : ' + errs.slice(0, 3).join(' | ') : 'aucune erreur JS');
})();
