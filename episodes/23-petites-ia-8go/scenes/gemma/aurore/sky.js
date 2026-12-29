import * as THREE from 'three';
import * as K from './kit.js';

// Night Sky Sphere
const skyGeometry = new THREE.SphereGeometry(900, 48, 24);
const skyMaterial = new THREE.ShaderMaterial({
  side: THREE.BackSide,
  depthWrite: false,
  uniforms: {},
  vertexShader: `varying vec3 vD;
void main(){ vD = normalize(position); gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }`,
  fragmentShader: `varying vec3 vD;
void main(){ gl_FragColor = vec4(mix(vec3(0.03, 0.09, 0.16), vec3(0.004, 0.010, 0.035), smoothstep(0.0, 0.5, vD.y)), 1.0); }`
});
const sky = new THREE.Mesh(skyGeometry, skyMaterial);
K.scene.add(sky);

// Stars (3500 stars)
const pts = [];
for (let i = 0; i < 3500; i++) {
  const v = new THREE.Vector3().randomDirection().multiplyScalar(600);
  pts.push(v.x, v.y, v.z);
}
const sg = new THREE.BufferGeometry();
sg.setAttribute('position', new THREE.Float32BufferAttribute(pts, 3));
K.scene.add(new THREE.Points(sg, new THREE.PointsMaterial({ color: 0xffffff, size: 1.6, sizeAttenuation: false })));

// Weak Moonlight
const moonLight = new THREE.DirectionalLight(0xa8c8ff, 1.1);
moonLight.position.set(-20, 30, 20);
K.scene.add(moonLight);

// Hemisphere Light
const hemiLight = new THREE.HemisphereLight(0x3fae90, 0x101828, 0.9);
K.scene.add(hemiLight);