import * as THREE from 'three';
import * as K from './kit.js';

{
  const COUNT = 2600;
  const seedA = new Float32Array(COUNT);
  const seedH = new Float32Array(COUNT);
  const seedR = new Float32Array(COUNT);
  const size = new Float32Array(COUNT);
  for (let i = 0; i < COUNT; i++) {
    seedA[i] = Math.random();
    seedH[i] = Math.random();
    seedR[i] = Math.random();
    size[i] = 0.4 + Math.random() * 1.4;
  }

  const geo = new THREE.BoxGeometry(0.10, 0.03, 0.16);
  geo.setAttribute('seedA', new THREE.InstancedBufferAttribute(seedA, 1, 1));
  geo.setAttribute('seedH', new THREE.InstancedBufferAttribute(seedH, 1, 1));
  geo.setAttribute('seedR', new THREE.InstancedBufferAttribute(seedR, 1, 1));
  geo.setAttribute('size', new THREE.InstancedBufferAttribute(size, 1, 1));

  const mat = new THREE.ShaderMaterial({
    uniforms: { uTime: { value: 0 } },
    vertexShader: `
      uniform float uTime;
      attribute float seedA;
      attribute float seedH;
      attribute float seedR;
      attribute float size;
      varying vec3 vSeed;
      varying float vSize;
      void main() {
        float h = fract(seedH + uTime * (0.05 + 0.08 * seedH)) * 11.0;
        float an = seedA * 6.2831853 + uTime * (3.2 - h * 0.12);
        float r = 0.8 + 0.30 * h + seedR * seedR * 4.0;
        vec3 centre = vec3(cos(an) * r, h, sin(an) * r);
        vec3 pos = centre + position * size;
        vSeed = vec3(seedA, seedH, seedR);
        vSize = size;
        gl_Position = projectionMatrix * modelViewMatrix * vec4(pos, 1.0);
      }
    `,
    fragmentShader: `
      varying vec3 vSeed;
      varying float vSize;
      void main() {
        vec3 dark = vec3(0.05, 0.035, 0.02);
        vec3 gold = vec3(0.5, 0.32, 0.14);
        vec3 col = mix(gold, dark, step(0.3, vSeed.z));
        col *= 1.0 + 0.3 * vSeed.y;
        gl_FragColor = vec4(col, 1.0);
      }
    `,
    depthTest: false,
    side: THREE.DoubleSide
  });
  mat.onBeforeRender = () => { mat.uniforms.uTime.value = K.uTime.value; };

  const mesh = new THREE.InstancedMesh(geo, mat, COUNT);
  mesh.frustumCulled = false;
  mesh.renderOrder = 5;
  K.scene.add(mesh);
}
