import * as THREE from 'three';
import * as K from './kit.js';

const DEEP = 'vec3(0.008, 0.025, 0.050)', FAR = 'vec3(0.02, 0.13, 0.12)', LIGHT1 = 'vec3(0.06, 0.75, 0.38)', LIGHT2 = 'vec3(0.34, 0.10, 0.60)', POWER = '0.8', CRACKS = '0.12';
const water = new THREE.Mesh(new THREE.PlaneGeometry(300, 300), new THREE.ShaderMaterial({ uniforms: { uTime: K.uTime },
  vertexShader: 'varying vec3 vW; void main(){ vW = (modelMatrix * vec4(position, 1.0)).xyz; gl_Position = projectionMatrix * viewMatrix * vec4(vW, 1.0); }',
  fragmentShader: K.NOISE + `uniform float uTime; varying vec3 vW;
void main(){
  float far = smoothstep(45.0, -55.0, vW.z), w = noise(vec3(vW.x * 0.45, vW.z * 2.2, uTime * 0.7));
  vec3 col = mix(${DEEP}, ${FAR}, far * far) * (0.7 + 0.6 * w);
  float a = noise(vec3(vW.x * 0.30 + (w - 0.5) * 1.3, 4.0, uTime * 0.06)), b = noise(vec3(vW.x * 0.10 + (w - 0.5) * 0.5, 9.0, uTime * 0.10));
  col += (${LIGHT1} * pow(a, 4.0) * 1.6 + ${LIGHT2} * pow(b, 3.0)) * (0.35 + 0.65 * w) * ${POWER};
  col += vec3(0.5, 0.7, 0.8) * smoothstep(0.02, 0.0, abs(noise(vec3(vW.x * 0.3, vW.z * 0.3, 2.0)) - 0.5)) * ${CRACKS};
  gl_FragColor = vec4(col, 1.0);
}` }));
water.rotation.x = -Math.PI / 2; water.position.set(0, 0, 0); K.scene.add(water);
