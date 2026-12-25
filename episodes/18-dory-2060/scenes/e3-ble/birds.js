import * as THREE from 'three';
import * as K from './kit.js';

const wing = new THREE.BufferGeometry(); wing.setAttribute('position', new THREE.Float32BufferAttribute([0, 0, 0, 0.7, 0.28, 0.12, 0.15, 0, 0.3, 0, 0, 0, -0.7, 0.28, 0.12, -0.15, 0, 0.3], 3));
for (let i = 0; i < 15; i++) { const s = i % 2 ? 1 : -1, k = Math.ceil(i / 2); K.mesh(wing, new THREE.MeshBasicMaterial({ color: 0x40241c, side: THREE.DoubleSide }), s * k * 1.2, 10 + k * 0.4, -55 + s * 10 * k); }