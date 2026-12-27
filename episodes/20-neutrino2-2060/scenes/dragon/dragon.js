import * as THREE from 'three';
import * as K from './kit.js';

const COUNT = 60000;
const pos = new Float32Array(COUNT * 3);
const aS = new Float32Array(COUNT);
const aR = new Float32Array(COUNT * 3);
const aSeed = new Float32Array(COUNT);
const aPart = new Float32Array(COUNT);

for (let i = 0; i < COUNT; i++) {
  const r = Math.random();
  aPart[i] = r < 0.62 ? 0.0 : r < 0.92 ? 1.0 : 2.0;
  aS[i] = Math.random();
  aSeed[i] = Math.random();
  const v = new THREE.Vector3(Math.random() * 2 - 1, Math.random() * 2 - 1, Math.random() * 2 - 1);
  if (v.length() === 0) v.set(0.1, 0.1, 0.1);
  v.normalize().multiplyScalar(Math.cbrt(Math.random()));
  aR[i * 3] = v.x; aR[i * 3 + 1] = v.y; aR[i * 3 + 2] = v.z;
  pos[i * 3] = 0; pos[i * 3 + 1] = 0; pos[i * 3 + 2] = 0;
}

const geo = new THREE.BufferGeometry();
geo.setAttribute('position', new THREE.BufferAttribute(pos, 3));
geo.setAttribute('aS', new THREE.BufferAttribute(aS, 1));
geo.setAttribute('aR', new THREE.BufferAttribute(aR, 3));
geo.setAttribute('aSeed', new THREE.BufferAttribute(aSeed, 1));
geo.setAttribute('aPart', new THREE.BufferAttribute(aPart, 1));

const vertexShader = `
uniform float uTime;
varying vec3 vColor;
varying float vAlpha;

attribute float aS;
attribute vec3 aR;
attribute float aSeed;
attribute float aPart;

vec3 P(float u) {
  return vec3(sin(u) * 15.0, 4.0 + sin(u * 2.0) * 2.6, cos(u) * 7.0);
}

void main() {
  float u = uTime * 0.35 - aS * 1.5;
  vec3 c = P(u);
  vec3 f = normalize(P(u + 0.02) - P(u - 0.02));
  vec3 side = normalize(cross(f, vec3(0.0, 1.0, 0.0)));
  vec3 up = cross(side, f);

  vec3 position = vec3(0.0);
  float heat = 0.0;

  if (aPart < 0.5) {
    float radius = 0.95 * sin(3.14159 * pow(1.0 - aS, 0.55)) * (1.0 - aS * 0.75) + 0.05;
    position = c + side * aR.x * radius + up * aR.y * radius + f * aR.z * 0.2 + up * sin(aS * 14.0 - uTime * 4.0) * 0.35 * aS;
    heat = 1.0 - length(aR);
  } else if (aPart < 1.5) {
    float w = aSeed;
    float sgn = aR.x > 0.0 ? 1.0 : -1.0;
    float s2 = 0.22 + 0.20 * aS * (1.0 - w * 0.55);
    float u2 = uTime * 0.35 - s2 * 1.5;
    vec3 c2 = P(u2);
    vec3 f2 = normalize(P(u2 + 0.02) - P(u2 - 0.02));
    vec3 side2 = normalize(cross(f2, vec3(0.0, 1.0, 0.0)));
    vec3 up2 = cross(side2, f2);
    position = c2 + side2 * sgn * w * 6.2 + up2 * (sin(uTime * 3.4) * 2.8 * w * w + sin(w * 3.14159) * 1.0) - f2 * w * w * 1.8;
    heat = 0.55 - 0.45 * w;
  } else {
    float u3 = uTime * 0.35;
    vec3 c3 = P(u3);
    vec3 f3 = normalize(P(u3 + 0.02) - P(u3 - 0.02));
    vec3 side3 = normalize(cross(f3, vec3(0.0, 1.0, 0.0)));
    vec3 up3 = cross(side3, f3);
    position = c3 + side3 * aR.x * 0.55 + up3 * aR.y * 0.5 + f3 * aR.z * 1.15;
    heat = 1.0 - length(aR);
    if (aSeed > 0.7) {
      float k = (aSeed - 0.7) / 0.3;
      float sgn = aR.x > 0.0 ? 1.0 : -1.0;
      position = c3 + side3 * sgn * 0.35 - f3 * k * 1.5 + up3 * (0.4 + k * 0.9);
      heat = 1.0 - length(aR);
    }
  }

  float flicker = 0.7 + 0.3 * sin(uTime * 9.0 + aSeed * 80.0);
  heat = clamp(heat, 0.0, 1.0);
  vec3 deep = vec3(0.75, 0.07, 0.01);
  vec3 orange = vec3(1.0, 0.36, 0.05);
  vec3 white = vec3(1.0, 0.86, 0.55);
  vec3 col = mix(deep, orange, smoothstep(0.0, 0.5, heat));
  col = mix(col, white, smoothstep(0.5, 1.0, heat));
  col *= flicker;
  vColor = col * 0.5;
  vAlpha = 1.0;

  vec4 mv = modelViewMatrix * vec4(position, 1.0);
  gl_Position = projectionMatrix * mv;
  gl_PointSize = (30.0 + 30.0 * aSeed) / -mv.z;
}
`;

const fragmentShader = `
varying vec3 vColor;
varying float vAlpha;
void main() {
  vec2 d = gl_PointCoord - 0.5;
  float d2 = dot(d, d);
  float alpha = exp(-d2 * 6.0) * vAlpha;
  gl_FragColor = vec4(vColor, alpha);
}
`;

const material = new THREE.ShaderMaterial({
  uniforms: { uTime: { value: 0 } },
  vertexShader,
  fragmentShader,
  transparent: true,
  depthWrite: false,
  blending: THREE.AdditiveBlending
});
material.uniforms.uTime = K.uTime;

const points = new THREE.Points(geo, material);
points.frustumCulled = false;
K.scene.add(points);
