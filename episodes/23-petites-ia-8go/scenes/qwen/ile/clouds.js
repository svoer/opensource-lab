import * as THREE from 'three';
import * as K from './kit.js';

const LOW = 'vec3(0.16, 0.08, 0.26)', HIGH = 'vec3(0.85, 0.42, 0.38)', HORIZON = 'vec3(0.90, 0.40, 0.26)', Y = -22;

const clouds = new THREE.Mesh(new THREE.PlaneGeometry(700, 700, 380, 380).rotateX(-Math.PI / 2), new THREE.ShaderMaterial({ uniforms: { uTime: K.uTime },
  vertexShader: K.NOISE + `uniform float uTime; varying float vH, vD;
void main(){ vec3 p = position; vec2 q = p.xz * 0.045 + uTime * 0.02;
  float a = 1.0 - abs(noise(vec3(q, uTime * 0.02)) * 2.0 - 1.0), b = 1.0 - abs(noise(vec3(q * 2.7, 5.0)) * 2.0 - 1.0), c = noise(vec3(q * 7.0, 9.0));
  vH = a * 0.55 + b * 0.30 + c * 0.15; p.y += vH * 11.0; vD = length(p.xz);
  gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0); }`,
  fragmentShader: `varying float vH, vD;
void main(){ vec3 col = mix(${LOW}, ${HIGH}, smoothstep(0.25, 0.85, vH)); gl_FragColor = vec4(mix(col, ${HORIZON}, smoothstep(60.0, 260.0, vD)), 1.0); }` }));

clouds.position.y = Y; K.scene.add(clouds);
