import * as THREE from 'three';
import * as K from './kit.js';

// Stream: 60 flat boxes with a small sideways curve
const stream = [];
for (let i = 0; i < 60; i++) {
  const t = i / 60;
  const x = 2 + t * 4.5 + Math.sin(t * 12) * 0.2;
  const z = -1 + t * 7;
  stream.push({ p: [x, 1.05, z], s: [1.3, 0.12, 1.3], c: 0x58c8e0 });
}
K.instances(new THREE.BoxGeometry(1.3, 0.12, 1.3), new THREE.MeshStandardMaterial({ roughness: 0.15, emissive: 0x0a3a4a }), stream);

// Waterfall falling into the void
K.waterfall(new THREE.Vector3(6.5, 1.1, 6), new THREE.Vector3(0.7, 0, 0.714), 1.7, 15);

// Mist at the waterfall's foot
K.particles({ count: 260, box: [5, 5, 5], center: [8.5, -11, 8], color: 0xe8f8ff, size: 90, fall: 0.4 });
