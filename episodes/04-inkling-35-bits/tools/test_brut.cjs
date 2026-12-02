// Presse des touches sur le fichier d'origine (non modifié) et relève les erreurs JavaScript après chacune. Usage : node test_brut.cjs PAGE.html
const path = require('node:path');
(async () => {
  const b = await require(process.env.LAB_NODE_MODULES + '/puppeteer-core').launch({executablePath: process.env.PUPPETEER_EXECUTABLE_PATH, headless: true, args: ['--allow-file-access-from-files']});
  const p = await b.newPage(); await p.setViewport({width: 1280, height: 900});
  const errs = []; p.on('pageerror', e => errs.push(e.message));
  await p.goto('file://' + path.resolve(process.argv[2]), {waitUntil: 'load'}); await new Promise(r => setTimeout(r, 1500));
  for (const k of ['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', 'Space']) {
    const n = errs.length; await p.keyboard.press(k); await new Promise(r => setTimeout(r, 600));
    console.log(k, errs.length > n ? 'ERREUR : ' + errs[n] : 'pas d\'erreur');
  }
  await p.screenshot({path: path.resolve(process.argv[3] || 'brut.png')});
  await b.close();
})();
