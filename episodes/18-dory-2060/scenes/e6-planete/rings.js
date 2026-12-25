import * as THREE from 'three';
import * as K from './kit.js';

const ring = K.mesh(new THREE.RingGeometry(14, 23, 256, 2), new THREE.ShaderMaterial({ side: THREE.DoubleSide, transparent: true, depthWrite: false,
  vertexShader: 'varying vec3 vP; void main(){ vP = position; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
  fragmentShader: K.NOISE + `varying vec3 vP; void main(){ float r = length(vP.xy), b = noise(vec3(r * 4.0, 0.0, 0.0)) * 0.6 + noise(vec3(r * 15.0, 3.0, 0.0)) * 0.5;
    float a = smoothstep(14.0, 15.0, r) * smoothstep(23.0, 22.0, r) * smoothstep(0.25, 0.8, b); gl_FragColor = vec4(mix(vec3(0.38, 0.22, 0.12), vec3(0.85, 0.60, 0.34), b), a); }` }), 0, 0, 0);
ring.rotation.x = -Math.PI / 2 + 0.35; ring.castShadow = ring.receiveShadow = false;