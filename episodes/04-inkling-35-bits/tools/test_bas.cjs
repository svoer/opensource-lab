// Touche Bas maintenue 500 ms : la pièce descend-elle plus vite qu'au repos ? Usage : node test_bas.cjs PAGE_INSTRUMENTEE.html
const path = require('node:path');
(async () => {
  const b = await require(process.env.LAB_NODE_MODULES + '/puppeteer-core').launch({executablePath: process.env.PUPPETEER_EXECUTABLE_PATH, headless: true, args: ['--allow-file-access-from-files']});
  const p = await b.newPage(); const w = ms => new Promise(r => setTimeout(r, ms));
  const y = () => p.evaluate(() => current && current.y);
  await p.goto('file://' + path.resolve(process.argv[2])); await w(1000); await p.keyboard.press('Enter'); await w(400);
  const y0 = await y(); await w(500); const y1 = await y();
  await p.keyboard.down('ArrowDown'); await w(500); await p.keyboard.up('ArrowDown'); const y2 = await y();
  console.log(`au repos : +${y1 - y0} case(s) en 0,5 s ; Bas maintenu : +${y2 - y1} case(s) en 0,5 s`);
  await b.close();
})();
