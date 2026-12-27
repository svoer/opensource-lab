import * as THREE from 'three';
import * as K from './kit.js';

{
  const N = 9000;
  const pos = new Float32Array(N * 3), aR = new Float32Array(N * 3), aSeed = new Float32Array(N), aKind = new Float32Array(N);
  for (let i = 0; i < N; i++) {
    const v = new THREE.Vector3().randomDirection();
    aR[i * 3] = v.x; aR[i * 3 + 1] = v.y; aR[i * 3 + 2] = v.z;
    aSeed[i] = Math.random();
    aKind[i] = Math.random() < 0.55 ? 0.0 : 1.0;
    pos[i * 3] = 0; pos[i * 3 + 1] = 0; pos[i * 3 + 2] = 0;
  }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  geo.setAttribute('aR', new THREE.Float32BufferAttribute(aR, 3));
  geo.setAttribute('aSeed', new THREE.Float32BufferAttribute(aSeed, 1));
  geo.setAttribute('aKind', new THREE.Float32BufferAttribute(aKind, 1));

  const vertexShader = `
    uniform float uTime;
    attribute vec3 aR;
    attribute float aSeed;
    attribute float aKind;
    varying vec3 vCol;
    varying float vAlpha;
    vec3 P(float u) {
      return vec3(sin(u) * 15.0, 4.0 + sin(u * 2.0) * 2.6, cos(u) * 7.0);
    }
    void main() {
      float age = fract(aSeed + uTime * 0.45);
      float u = uTime * 0.35 - 1.5 * fract(aSeed * 17.0) - age * 0.7;
      vec3 trailPos = P(u) + aR * (0.4 + age * 2.2) - vec3(0.0, age * age * 2.2, 0.0);
      float on = smoothstep(0.35, 0.8, sin(uTime * 0.7));
      float h = uTime * 0.35;
      vec3 f = normalize(P(h + 0.02) - P(h - 0.02));
      vec3 firePos = P(h) + f * (1.3 + age * 9.0) + aR * age * 1.7;
      vec3 pos = mix(trailPos, firePos, aKind);
      vec3 trailCol = vec3(1.0, 0.55, 0.12) * (1.0 - age);
      vec3 fireCol = mix(vec3(1.0, 0.95, 0.6), vec3(1.0, 0.25, 0.05), age) * on * (1.0 - age);
      vec3 col = mix(trailCol, fireCol, aKind);
      vec4 mv = modelViewMatrix * vec4(pos, 1.0);
      gl_Position = projectionMatrix * mv;
      gl_PointSize = (22.0 + 60.0 * age * aKind) / -mv.z;
      vCol = col;
      vAlpha = 1.0 - age * 0.4;
    }
  `;
  const fragmentShader = `
    varying vec3 vCol;
    varying float vAlpha;
    void main() {
      float d = length(gl_PointCoord - 0.5);
      float a = smoothstep(0.5, 0.0, d) * vAlpha;
      gl_FragColor = vec4(vCol * a, a);
    }
  `;
  const mat = new THREE.ShaderMaterial({
    uniforms: { uTime: K.uTime },
    vertexShader, fragmentShader,
    transparent: true, depthWrite: false,
    blending: THREE.AdditiveBlending
  });
  const pts = new THREE.Points(geo, mat);
  pts.frustumCulled = false;
  K.scene.add(pts);
}
