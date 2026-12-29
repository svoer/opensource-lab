import * as THREE from 'three';
import * as K from './kit.js';

const sunDir = new THREE.Vector3(-0.55, 0.22, -0.8);
K.skyDome(sunDir, 0xe8743c, 0x9a4a80, 0x24346e);
K.sunLight(new THREE.Vector3(-14, 16, 14), 0xffe0b8, 3.2);
const hemi = new THREE.HemisphereLight(0xffd8d8, 0x6a5a80, 0.9);
K.scene.add(hemi);
