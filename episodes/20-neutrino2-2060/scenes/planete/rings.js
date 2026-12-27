import * as THREE from 'three';
import * as K from './kit.js';

const ring = K.mesh(new THREE.RingGeometry(14, 23, 256, 2), new THREE.ShaderMaterial({ side: THREE.DoubleSide, transparent: true, depthWrite: false,
  vertexShader: 'varying vec3 vP; void main(){ vP = position; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
  fragmentShader: K.NOISE + `varying vec3 vP; void main(){ float r = length(vP.xy), b = noise(vec3(r * 4.0, 0.0, 0.0)) * 0.6 + noise(vec3(r * 15.0, 3.0, 0.0)) * 0.5;
    float a = smoothstep(14.0, 14.5, r) * smoothstep(23.0, 22.5, r) * smoothstep(0.25, 0.8, b);
    gl_FragColor = vec4(mix(vec3(0.95, 0.80, 0.58), vec3(0.72, 0.50, 0.55), b), a); }` }), 0, 0, 0);
ring.rotation.x = -Math.PI / 2 + 0.35; ring.castShadow = ring.receiveShadow = false;
