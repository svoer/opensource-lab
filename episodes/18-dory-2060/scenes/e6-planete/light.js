import * as THREE from 'three';
import * as K from './kit.js';

const light = new THREE.DirectionalLight(0xfff0d8, 3.2);
light.position.set(-10 * 5, 4 * 5, 6 * 5);
light.castShadow = true;
K.scene.add(light);

const ambient = new THREE.AmbientLight(0x223044, 0.5);
K.scene.add(ambient);

const pts = [];
for (let i = 0; i < 7000; i++) {
  const v = new THREE.Vector3().randomDirection().multiplyScalar(600);
  pts.push(v.x, v.y, v.z);
}
const sg = new THREE.BufferGeometry();
sg.setAttribute('position', new THREE.Float32BufferAttribute(pts, 3));
K.scene.add(new THREE.Points(sg, new THREE.PointsMaterial({ color: 0xffffff, size: 1.6, sizeAttenuation: false })));