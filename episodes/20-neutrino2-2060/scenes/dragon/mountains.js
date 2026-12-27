import * as THREE from 'three';
import * as K from './kit.js';

const colors = [0x120c1c, 0x23152f, 0x3a2143, 0x5a3352];
for (let layer = 0; layer < 4; layer++) {
  const geo = new THREE.PlaneGeometry(420, 60, 260, 1);
  const pos = geo.attributes.position;
  for (let i = 0; i < pos.count; i++) {
    const x = pos.getX(i), y = pos.getY(i);
    if (y > 0) {
      const h = 8 + layer * 5 + K.noise2(x * 0.05 + layer * 10, layer) * 22 + K.noise2(x * 0.21, layer * 3) * 6;
      pos.setY(i, h);
    } else {
      pos.setY(i, -30);
    }
  }
  geo.computeVertexNormals();
  const mesh = new THREE.Mesh(geo, new THREE.MeshBasicMaterial({ color: colors[layer] }));
  mesh.position.set(0, 0, -45 - layer * 25);
  K.scene.add(mesh);
}
