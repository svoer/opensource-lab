import * as THREE from 'three';
import * as K from './kit.js';

// Pagoda structure
const pagodaGroup = new THREE.Group();
pagodaGroup.scale.set(1.35, 1.35, 1.35);
pagodaGroup.position.set(17, 0, -46);

// Stone Base
const base = new THREE.Mesh(new THREE.BoxGeometry(13, 1.2, 13), new THREE.MeshStandardMaterial({ color: 0x3a3a48 }));
base.position.set(0, 0, 0);
pagodaGroup.add(base);

// Floors
for (let i = 0; i < 5; i++) {
  const w = 7 - i * 1.05;
  const y = 1 + i * 3.4;

  // Wall
  const wall = new THREE.Mesh(new THREE.BoxGeometry(w, 2.3, w), new THREE.MeshStandardMaterial({ color: 0x6a1e1e }));
  wall.position.set(0, y + 1.15, 0);
  pagodaGroup.add(wall);

  // Lit Band
  const litBand = new THREE.Mesh(new THREE.BoxGeometry(w * 1.02, 1.0, w * 1.02), new THREE.MeshBasicMaterial({ color: new THREE.Color(2.2, 1.15, 0.38) }));
  litBand.position.set(0, y + 1.2, 0);
  pagodaGroup.add(litBand);

  // Roof
  const roof = new THREE.Mesh(new THREE.CylinderGeometry(w * 0.55, w * 1.12, 1.0, 4), new THREE.MeshStandardMaterial({ color: 0x1c2440 }));
  roof.position.set(0, y + 2.85, 0);
  roof.rotation.y = Math.PI / 4;
  pagodaGroup.add(roof);

  // Golden Needle (only on the top floor)
  if (i === 4) {
    const needle = new THREE.Mesh(new THREE.CylinderGeometry(0.06, 0.2, 4, 8), new THREE.MeshStandardMaterial({ color: 0xd8a848 }));
    needle.position.set(0, y + 2.85 + 0.2, 0);
    pagodaGroup.add(needle);
  }
}

// Low dark bank along the shore (outside the group)
const bank = new THREE.Mesh(new THREE.BoxGeometry(260, 1.4, 14), new THREE.MeshStandardMaterial({ color: 0x12182c }));
bank.position.set(0, 0, -52);
K.scene.add(bank);

K.scene.add(pagodaGroup);