import * as THREE from 'three';
import * as K from './kit.js';

const pagoda = new THREE.Group(); pagoda.position.set(17, 0, -46); pagoda.scale.set(1.35);

// Stone base
pagoda.add(new THREE.Mesh(new THREE.BoxGeometry(13, 1.2, 13), new THREE.MeshStandardMaterial({ color: 0x3a3a48, roughness: 0.95 })));

// 5 floors
for (let i = 0; i < 5; i++) {
  const w = 7 - i * 1.05, y = 1 + i * 3.4;
  // Wall
  pagoda.add(new THREE.Mesh(new THREE.BoxGeometry(w, 2.3, w), new THREE.MeshStandardMaterial({ color: 0x6a1e1e, roughness: 0.9 })));
  // Lit band
  pagoda.add(new THREE.Mesh(new THREE.BoxGeometry(w * 1.02, 1.0, w * 1.02), new THREE.MeshBasicMaterial({ color: new THREE.Color(2.2, 1.15, 0.38) })));
  // Roof
  pagoda.add(new THREE.Mesh(new THREE.CylinderGeometry(w * 0.55, w * 1.12, 1.0, 4), new THREE.MeshStandardMaterial({ color: 0x1c2440 })));
  pagoda.children[i + 1].rotation.y = Math.PI / 4;
  pagoda.children[i + 1].position.y = y + 2.85;
}

// Golden needle
pagoda.add(new THREE.Mesh(new THREE.CylinderGeometry(0.06, 0.2, 4, 8), new THREE.MeshStandardMaterial({ color: 0xd8a848, emissive: 0x806010, emissiveIntensity: 0.5 })));

// Dark bank along shore
pagoda.add(new THREE.Mesh(new THREE.BoxGeometry(260, 1.4, 14), new THREE.MeshStandardMaterial({ color: 0x12182c, roughness: 0.95 })));
pagoda.children[5].position.set(0, 0, -52);

K.scene.add(pagoda);
