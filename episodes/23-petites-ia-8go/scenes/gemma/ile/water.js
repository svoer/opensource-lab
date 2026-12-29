import * as THREE from 'three';
import * as K from './kit.js';

// Stream implementation
const stream = [];
const count = 60;
const startZ = -1;
const endZ = 6;
const startX = 2;
const endX = 6.5;
const stepZ = (endZ - startZ) / (count - 1);

for (let i = 0; i < count; i++) {
  const z = startZ + i * stepZ;
  // Small sideways curve based on z position
  const x = startX + (z - startZ) * (endX - startX) / (endZ - startZ) + Math.sin(z * 1.5) * 0.3;
  const y = 1.05;
  stream.push({ p: [x, y, z], s: [1.3, 0.12, 1.3], c: 0x58c8e0, w: 0.0 });
}

const streamMaterial = new THREE.MeshStandardMaterial({ roughness: 0.15, emissive: 0x0a3a4a });
K.instances(new THREE.BoxGeometry(1.3, 0.12, 1.3), streamMaterial, stream);

// Waterfall
K.waterfall(new THREE.Vector3(6.5, 1.1, 6), new THREE.Vector3(0.7, 0, 0.714), 1.7, 15);

// Mist at waterfall's foot
K.particles({ count: 260, box: [5, 5, 5], center: [8.5, -11, 8], color: 0xe8f8ff, size: 90, fall: 0.4 });