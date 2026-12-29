import * as THREE from 'three';
import * as K from './kit.js';

const mountains = [];
const rows = [
  { z: -58, base: 1, amp: 13, color: 0x1c2344 },
  { z: -80, base: 5, amp: 22, color: 0x33366a },
  { z: -105, base: 9, amp: 32, color: 0x5a4c86 },
  { z: -135, base: 12, amp: 42, color: 0x8a6296 }
];

for (const row of rows) {
  const shape = new THREE.Shape();
  for (let x = -190; x <= 190; x += 2) {
    const h = row.base + row.amp * K.noise2(x * 0.022 + row.z * 31, row.z * 9) + 3 * K.noise2(x * 0.12, row.z * 5);
    shape.lineTo(x, h);
  }
  shape.lineTo(190, -2);
  shape.lineTo(-190, -2);
  shape.lineTo(-190, 0);
  shape.lineTo(190, 0);
  shape.lineTo(190, -2);
  shape.lineTo(-190, -2);

  const mesh = K.mesh(new THREE.ShapeGeometry(shape), new THREE.MeshBasicMaterial({ color: row.color, side: THREE.DoubleSide }), 0, row.base, row.z);
  mesh.rotation.x = -Math.PI / 2;
  mesh.receiveShadow = true;
  mountains.push(mesh);
}

K.scene.add(...mountains);
