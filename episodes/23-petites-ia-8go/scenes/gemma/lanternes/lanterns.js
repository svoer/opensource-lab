import * as THREE from 'three';
import * as K from './kit.js';

const N = 800, BOX = [-62, 62, -42, 26], RISE = '58.0', BOTTOM = 'vec3(1.0, 0.66, 0.24)', TOP = 'vec3(0.92, 0.22, 0.05)', POWER = '1.0';
const geo = new THREE.CylinderGeometry(0.62, 0.44, 1.25, 14, 1, true), seeds = new Float32Array(N), m = new THREE.Matrix4();
for (let i = 0; i < N; i++) seeds[i] = Math.random();
geo.setAttribute('aSeed', new THREE.InstancedBufferAttribute(seeds, 1));
const objects = new THREE.InstancedMesh(geo, new THREE.ShaderMaterial({ side: THREE.DoubleSide, uniforms: { uTime: K.uTime },
  vertexShader: `attribute float aSeed; uniform float uTime; varying float vY, vS;
void main(){ vY = uv.y; vS = aSeed; vec4 p = instanceMatrix * vec4(position, 1.0);
  p.y += mod(aSeed * ${RISE} + uTime * (0.55 + aSeed * 0.5), ${RISE}) - 1.0;
  p.x += sin(uTime * 0.35 + aSeed * 40.0) * 1.3; p.z += cos(uTime * 0.28 + aSeed * 70.0);
  gl_Position = projectionMatrix * modelViewMatrix * p; }`,
  fragmentShader: `uniform float uTime; varying float vY, vS;
void main(){ float flame = 0.85 + 0.15 * sin(uTime * 7.0 + vS * 90.0);
  gl_FragColor = vec4(mix(${BOTTOM}, ${TOP}, vY) * (0.7 + 1.1 * pow(1.0 - vY, 2.0)) * flame * ${POWER}, 1.0); }` }), N);
for (let i = 0; i < N; i++) {
  const s = K.rand(0.7, 1.25), z = K.rand(BOX[2], BOX[3]); let x = K.rand(BOX[0], BOX[1]);
  if (z > 5 && Math.abs(x) < 7) x += x < 0 ? -7 : 7;      // free space in front of the camera
  objects.setMatrixAt(i, m.makeScale(s, s, s).setPosition(x, 0, z));
}
objects.frustumCulled = false; K.scene.add(objects);