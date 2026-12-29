import * as THREE from 'three';
import * as K from './kit.js';

const islands = [
  { pos: [-19, 5, -16], R: 2.5, depth: 3 },
  { pos: [18, 8, -20], R: 3, depth: 3 },
  { pos: [-10, 12, -30], R: 2, depth: 3 }
];

for (const island of islands) {
  const cubes = [];
  const S = 0.5;
  const R = island.R;
  const depth = island.depth;
  const center = island.pos;
  
  for (let x = -R - 1; x <= R + 1; x += S) {
    for (let z = -R - 1; z <= R + 1; z += S) {
      const d = Math.hypot(x, z) + (K.noise2(x * 0.35 + 9, z * 0.35) - 0.5) * 4;
      if (d >= R) continue;
      const top = Math.round(K.noise2(x * 0.2, z * 0.2) * 3) * S - S;
      const depthVal = 6 * Math.pow(1 - d / R, 0.7) + K.noise2(x, z) * 1.5;
      for (let k = 0; k * S <= depthVal; k++) {
        const color = k === 0 ? K.pick([0x5f9a40, 0x6aa648]) : k < 3 ? 0x7a5636 : K.pick([0x707078, 0x808088]);
        cubes.push({ p: [center[0] + x, top - k * S + center[1], center[2] + z], c: color });
      }
    }
  }
  
  K.instances(new THREE.BoxGeometry(S, S, S), new THREE.MeshStandardMaterial({ roughness: 0.9 }), cubes);
  
  const trunk = K.mesh(new THREE.BoxGeometry(0.8, 1.4, 0.8), 0x4a3020, center[0], center[1] + 0.7, center[2]);
  
  const treeCubes = [];
  for (let i = 0; i < 260; i++) {
    const angle = K.rand(0, 6.283);
    const r = K.rand(0.5, 1.2);
    const x = center[0] + Math.cos(angle) * r;
    const z = center[2] + Math.sin(angle) * r;
    const y = center[1] + K.rand(0.3, 0.9);
    treeCubes.push({ p: [x, y, z], c: 0xffb8d4 });
  }
  K.instances(new THREE.BoxGeometry(0.3, 0.3, 0.3), new THREE.MeshStandardMaterial({ color: 0xffb8d4 }), treeCubes);
}
