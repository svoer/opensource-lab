import * as THREE from 'three';
import * as K from './kit.js';

const SUN = 'normalize(vec3(-0.5, 0.16, 0.34))';
const VERT = 'varying vec3 vP, vN; void main(){ vP = normalize(position); vN = normalize(mat3(modelMatrix) * normal); gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }';
const planet = K.mesh(new THREE.SphereGeometry(10, 256, 128), new THREE.ShaderMaterial({ vertexShader: VERT, fragmentShader: K.NOISE + `
varying vec3 vP, vN;
void main(){
  float h = fbm(vP * 2.2 + 3.0), l = max(dot(vN, ${SUN}), 0.0);
  vec3 sea = mix(vec3(0.05, 0.38, 0.50), vec3(0.10, 0.25, 0.32), smoothstep(0.30, 0.50, h));
  vec3 land = mix(vec3(0.07, 0.28, 0.09), vec3(0.15, 0.22, 0.14), smoothstep(0.51, 0.56, h));
  land = mix(land, vec3(0.35, 0.30, 0.26), smoothstep(0.60, 0.66, h));
  land = mix(land, vec3(0.9), max(smoothstep(0.68, 0.72, h), smoothstep(0.80, 0.90, abs(vP.y) + (h - 0.5) * 0.3)));
  float ground = smoothstep(0.495, 0.505, h);
  vec3 col = mix(sea, land, ground) * (0.02 + 1.3 * l);
  col += vec3(1.0, 0.7, 0.3) * ground * smoothstep(0.66, 0.8, noise(vP * 70.0)) * smoothstep(0.45, 0.6, noise(vP * 9.0)) * (1.0 - smoothstep(0.0, 0.12, l));
  gl_FragColor = vec4(col, 1.0);
}` }), 0, 0, 0);
planet.castShadow = planet.receiveShadow = false;