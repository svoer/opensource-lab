import * as THREE from 'three';
import * as K from './kit.js';

K.skyDome(new THREE.Vector3(-8, 6, -14), 0x2a3f78, 0x14204a, 0x060a1e);
K.sunLight(new THREE.Vector3(-18, 24, 16), 0x9fb8ff, 1.3);

const lights = [];
for (let i = 0; i < 4; i++) {
  const a = i * Math.PI * 2 / 4;
  const x = 4.5 * Math.cos(a);
  const z = 4.5 * Math.sin(a);
  const light = new THREE.PointLight(0xffa040, 30, 14);
  light.position.set(x, 2, z);
  K.scene.add(light);
  lights.push(light);
}
