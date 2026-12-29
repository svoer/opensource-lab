import * as THREE from 'three';
import * as K from './kit.js';

// Set up the sky dome for sunset colors
const sunDir = new THREE.Vector3(-0.55, 0.22, -0.8);
K.skyDome(sunDir, 0xe8743c, 0x9a4a80, 0x24346e);

// Add the sun light with shadows and soft sky light
K.sunLight(new THREE.Vector3(-14, 16, 14), 0xffe0b8, 3.2);

// Add a hemisphere light for ambient fill
const hemiLight = new THREE.HemisphereLight(0xffd8d8, 0x6a5a80, 0.9);
K.scene.add(hemiLight);