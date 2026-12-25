import * as THREE from 'three';
import * as K from './kit.js';

K.skyDome(new THREE.Vector3(0, 5, -40), 0xffb070, 0xe08aa0, 0x4a5fb0);
K.sunLight(new THREE.Vector3(6, 22, -34), 0xffd0a0, 3.5);

const fillLight = new THREE.DirectionalLight(0xffd8c8, 2.2);
fillLight.position.set(6, 12, 26);
K.scene.add(fillLight);

const ambientLight = new THREE.AmbientLight(0xc0a8d0, 0.8);
K.scene.add(ambientLight);