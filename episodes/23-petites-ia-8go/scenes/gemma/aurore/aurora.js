import * as THREE from 'three';
import * as K from './kit.js';

const COUNT = 5, LOW = 'vec3(0.05, 1.0, 0.42)', HIGH = 'vec3(0.62, 0.12, 0.95)', POWER = '0.75', HEIGHT = 40, Y = 36, Z = -62;

for (let i = 0; i < COUNT; i++) {
  const curtain = new THREE.Mesh(new THREE.PlaneGeometry(260, HEIGHT, 260, 1), new THREE.ShaderMaterial({ transparent: true, depthWrite: false, side: THREE.DoubleSide, blending: THREE.AdditiveBlending,
    uniforms: { uTime: K.uTime, uK: { value: i } },
    vertexShader: `uniform float uTime, uK; varying vec2 vUv;
void main(){ vUv = uv; vec3 p = position;
  p.z += sin(p.x * 0.045 + uTime * 0.25 + uK * 1.7) * 9.0 + sin(p.x * 0.11 - uTime * 0.18 + uK) * 4.0;
  p.y += sin(p.x * 0.03 + uK * 2.0 + uTime * 0.12) * 6.0;
  gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0); }`,
    fragmentShader: K.NOISE + `uniform float uTime, uK; varying vec2 vUv;
void main(){
  float rays = 0.25 + 1.1 * pow(noise(vec3(vUv.x * 95.0 + uK * 13.0, uTime * 0.5, uK)), 1.5);
  float big = smoothstep(0.35, 0.80, noise(vec3(vUv.x * 5.0 - uTime * 0.06, uK * 4.0, uTime * 0.07)));
  float v = smoothstep(0.0, 0.12, vUv.y) * pow(1.0 - vUv.y, 1.8);
  gl_FragColor = vec4(mix(${LOW}, ${HIGH}, smoothstep(0.10, 0.65, vUv.y)) * rays * big * v * ${POWER}, 1.0);
}` }));
  curtain.position.set(0, Y, Z - i * 9); curtain.frustumCulled = false; K.scene.add(curtain);
}