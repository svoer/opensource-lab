import * as THREE from 'three';
import * as K from './kit.js';

const pagoda = new THREE.Group();
pagoda.position.set(17, 0, -46);
pagoda.scale.set(1.35, 1.35, 1.35);

const base = K.mesh(new THREE.BoxGeometry(13, 1.2, 13), 0x3a3a48, 0, 0.6, 0);
pagoda.add(base);

const floors = [];
for (let i = 0; i < 5; i++) {
  const w = 7 - i * 1.05;
  const y = 1 + i * 3.4;
  const wall = K.mesh(new THREE.BoxGeometry(w, 2.3, w), 0x6a1e1e, 0, y + 1.15, 0);
  const band = K.mesh(new THREE.BoxGeometry(w * 1.02, 1.0, w * 1.02), new THREE.MeshBasicMaterial({ color: new THREE.Color(2.2, 1.15, 0.38) }), 0, y + 1.2, 0);
  const roof = K.mesh(new THREE.CylinderGeometry(w * 0.55, w * 1.12, 1.0, 4), 0x1c2440, 0, y + 2.85, 0);
  roof.rotation.y = Math.PI / 4;
  floors.push({ y: y + 2.85, w: w });
  pagoda.add(wall);
  pagoda.add(band);
  pagoda.add(roof);
}

const needle = K.mesh(new THREE.CylinderGeometry(0.06, 0.2, 4, 8), 0xd8a848, 0, floors[4].y + 1.0, 0);
pagoda.add(needle);

const bank = K.mesh(new THREE.BoxGeometry(260, 1.4, 14), 0x12182c, 0, 0.7, -52);
K.scene.add(bank);
K.scene.add(pagoda);
