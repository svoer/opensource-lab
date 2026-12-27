import * as THREE from 'three';
import * as K from './kit.js';

const vertexShader = 'varying vec3 vP; void main(){ vP = normalize(position); gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }';
const fragmentShader = K.NOISE + `
varying vec3 vP;
void main(){
  float f = pow(fbm(vP * 2.5), 3.0);
  gl_FragColor = vec4(mix(vec3(0.02, 0.03, 0.10), vec3(0.22, 0.05, 0.20), fbm(vP * 1.7 + 5.0)) * f * 2.0, 1.0);
}`;

const nebula = K.mesh(new THREE.SphereGeometry(800, 64, 48), new THREE.ShaderMaterial({
  side: THREE.BackSide,
  depthWrite: false,
  vertexShader,
  fragmentShader
}), 0, 0, 0);
nebula.castShadow = nebula.receiveShadow = false;
