import * as THREE from 'three';
import * as K from './kit.js';

const NUM_LANTERNS = 110;
const lanterns = [];
const plates = [];

for (let i = 0; i < NUM_LANTERNS; i++) {
  let x = K.rand(-45, 45);
  let z = K.rand(-38, 28);

  // Constraint: at least 5 away from x = 0 when z > 10
  if (z > 10 && Math.abs(x) < 5) {
    x = Math.random() < 0.5 ? 5 : -5;
  }

  const color = K.pick([0xffb050, 0xff7a50, 0xffd890, 0xff9ab0]);
  const rotationY = K.rand(-Math.PI, Math.PI);

  // Lantern box
  lanterns.push({
    p: [x, 0.4, z],
    s: [0.7, 0.7, 0.7],
    r: [0, rotationY, 0],
    c: color
  });

  // Wooden plate
  plates.push({
    p: [x, 0.05, z],
    s: [1, 0.1, 1],
    r: [0, 0, 0],
    c: 0x3a2418
  });
}

// Lanterns
K.instances(new THREE.BoxGeometry(0.7, 0.7, 0.7), new THREE.MeshBasicMaterial({ color: new THREE.Color(2.4, 1.9, 1.6) }), lanterns);

// Plates
K.instances(new THREE.BoxGeometry(1, 0.1, 1), new THREE.MeshBasicMaterial({ color: 0x3a2418 }), plates);