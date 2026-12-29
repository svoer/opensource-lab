import * as THREE from 'three';
import * as K from './kit.js';

const trees = [];
const treesLeft = [], treesRight = [];
const H = 10, R = 2.4, LAYERS = 6;

// Right shore: x 16-75, z -62 to -12
for (let i = 0; i < 85; i++) {
  const a = K.rand(0, 6.283), r = K.rand(16, 75), x = Math.cos(a) * r, z = Math.sin(a) * r;
  for (let k = 0; k < 3; k++) {
    const h = k / 3, yTop = 0.8 + (h + 1.35 / 3) * H, rMax = R * (1 - h * 0.88);
    for (let j = 0; j < 2600; j++) {
      const needle = { p: [Math.cos(a) * rMax, yTop - k * (H / 3) * 1.5 + K.rand(-0.08, 0.08), Math.sin(a) * rMax], s: [1, K.rand(0.7, 1.3), 1], r: [1.9 * Math.sin(a), 0, -1.9 * Math.cos(a)], c: k === 0 ? 0x16382e : k === 1 ? 0x1d4a3a : 0x16382e };
      trees.push(needle);
    }
  }
}

// Left shore: x -75 to -16, z -62 to -12
for (let i = 0; i < 85; i++) {
  const a = K.rand(0, 6.283), r = K.rand(16, 75), x = Math.cos(a) * r, z = Math.sin(a) * r;
  for (let k = 0; k < 3; k++) {
    const h = k / 3, yTop = 0.8 + (h + 1.35 / 3) * H, rMax = R * (1 - h * 0.88);
    for (let j = 0; j < 2600; j++) {
      const needle = { p: [Math.cos(a) * rMax, yTop - k * (H / 3) * 1.5 + K.rand(-0.08, 0.08), Math.sin(a) * rMax], s: [1, K.rand(0.7, 1.3), 1], r: [1.9 * Math.sin(a), 0, -1.9 * Math.cos(a)], c: k === 0 ? 0x16382e : k === 1 ? 0x1d4a3a : 0x16382e };
      trees.push(needle);
    }
  }
}

// Snow cones on top of each tree
for (let i = 0; i < trees.length; i++) {
  const p = trees[i].p, s = trees[i].s, c = trees[i].c;
  trees[i].p[1] += 0.12 * 10;
  trees[i].c = 0xd8e8f5;
}

K.instances(new THREE.ConeGeometry(0.045, 0.6, 4), new THREE.MeshStandardMaterial({ roughness: 0.8 }), trees);

// Snowy banks
K.mesh(new THREE.SphereGeometry(1, 48, 24), 0xc8d8e8, -49, -0.6, -38);
K.mesh(new THREE.SphereGeometry(1, 48, 24), 0xc8d8e8, 49, -0.6, -38);
