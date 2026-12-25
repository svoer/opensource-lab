import * as THREE from 'three';
import * as K from './kit.js';

K.skyDome(new THREE.Vector3(0, 4, -40), 0xff9a48, 0xe0607a, 0x35408a);
K.sunLight(new THREE.Vector3(0, 9, -40), 0xffb060, 4);
K.scene.fog = new THREE.Fog(0xf09a58, 24, 100);
const light = new THREE.DirectionalLight(0xffc890, 1.8);
light.position.set(4, 10, 24);
K.scene.add(light);