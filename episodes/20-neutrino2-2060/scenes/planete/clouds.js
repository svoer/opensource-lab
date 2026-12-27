import * as THREE from 'three';
import * as K from './kit.js';

const SUN = 'normalize(vec3(-30.0, 10.0, 16.0))';
const VERT = 'varying vec3 vP, vN; void main(){ vP = normalize(position); vN = normalize(mat3(modelMatrix) * normal); gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }';

K.mesh(new THREE.SphereGeometry(10.15, 128, 64), new THREE.ShaderMaterial({ transparent: true, depthWrite: false, uniforms: { uTime: K.uTime }, vertexShader: VERT, fragmentShader: K.NOISE + `
varying vec3 vP, vN; uniform float uTime;
void main(){ float l = max(dot(vN, ${SUN}), 0.0), c = smoothstep(0.50, 0.70, fbm(vec3(vP.x * 3.0, vP.y * 5.0, vP.z * 3.0) + uTime * 0.012)); gl_FragColor = vec4(vec3(0.03 + 1.1 * l), c * 0.9); }` }), 0, 0, 0);
