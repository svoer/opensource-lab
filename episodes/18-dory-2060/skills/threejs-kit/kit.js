// kit.js : boîte à outils Three.js 0.160.0 fournie avec le skill threejs-kit (OPENSOURCE LAB, 24/12/2026). Aucune scène dedans : des briques.
import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js';
import { RenderPass } from 'three/addons/postprocessing/RenderPass.js';
import { ShaderPass } from 'three/addons/postprocessing/ShaderPass.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';
import { OutputPass } from 'three/addons/postprocessing/OutputPass.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';
export { THREE };
document.body.style.cssText = 'margin:0;overflow:hidden;background:#000';
export const renderer = new THREE.WebGLRenderer({ antialias: true, powerPreference: 'high-performance' });
renderer.setPixelRatio(Math.min(devicePixelRatio, 1.5)); renderer.setSize(innerWidth, innerHeight);
renderer.toneMapping = THREE.ACESFilmicToneMapping; renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.domElement.style.display = 'block'; document.body.appendChild(renderer.domElement);
export const scene = new THREE.Scene();
export const camera = new THREE.PerspectiveCamera(42, innerWidth / innerHeight, 0.1, 3000);
export const uTime = { value: 0 };
export const NOISE = /* glsl */`
float hash(vec3 p){ p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float noise(vec3 x){ vec3 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f);
  return mix(mix(mix(hash(i), hash(i + vec3(1,0,0)), f.x), mix(hash(i + vec3(0,1,0)), hash(i + vec3(1,1,0)), f.x), f.y),
             mix(mix(hash(i + vec3(0,0,1)), hash(i + vec3(1,0,1)), f.x), mix(hash(i + vec3(0,1,1)), hash(i + vec3(1,1,1)), f.x), f.y), f.z); }
float fbm(vec3 p){ float a = 0.5, s = 0.0; for (int i = 0; i < 5; i++) { s += a * noise(p); p = p * 2.03 + 11.7; a *= 0.5; } return s; }
`;
/** Accepte [x, y, z], un Vector3 ou un nombre. */
const v3 = (v, d = [0, 0, 0]) => v === undefined || v === null ? d : Array.isArray(v) ? [v[0] ?? d[0], v[1] ?? d[1], v[2] ?? d[2]] : typeof v === 'number' ? [v, v, v] : [v.x ?? d[0], v.y ?? d[1], v.z ?? d[2]];
const vec = (v, ...r) => new THREE.Vector3(...(typeof v === 'number' ? [v, ...r] : v3(v)));
export const rand = (a = 0, b = 1) => a + Math.random() * (b - a);
export const pick = (list) => list[Math.floor(Math.random() * list.length)];
/** Bruit doux entre 0 et 1, pour les terrains et les bords irréguliers. */
export function noise2(x, z) {
  const h = (i, j) => { const s = Math.sin(i * 127.1 + j * 311.7) * 43758.5453; return s - Math.floor(s); };
  const i = Math.floor(x), j = Math.floor(z), f = x - i, g = z - j, u = f * f * (3 - 2 * f), v = g * g * (3 - 2 * g);
  return (h(i, j) * (1 - u) + h(i + 1, j) * u) * (1 - v) + (h(i, j + 1) * (1 - u) + h(i + 1, j + 1) * u) * v;
}
export function instances(geometry, material, items, shadows = true) {
  if (!Array.isArray(items) || !items.length) throw new Error('K.instances(geometry, material, items): items must be a non-empty array of { p, s, r, c, w }');
  const m = new THREE.InstancedMesh(geometry, typeof material === 'number' ? windMaterial() : material, items.length), o = new THREE.Object3D(), c = new THREE.Color();
  const wind = new Float32Array(items.length);
  items.forEach((it, i) => {
    o.position.set(...v3(it.p ?? it.position)); o.scale.set(...v3(it.s ?? it.scale, [1, 1, 1])); o.rotation.set(...v3(it.r ?? it.rotation)); o.updateMatrix();
    m.setMatrixAt(i, o.matrix); m.setColorAt(i, c.set(it.c ?? it.color ?? 0xffffff).offsetHSL((Math.random() - 0.5) * 0.02, 0, (Math.random() - 0.5) * 0.06)); wind[i] = it.w || 0;
  });
  m.geometry = geometry.clone(); m.geometry.setAttribute('aWind', new THREE.InstancedBufferAttribute(wind, 1));
  m.castShadow = m.receiveShadow = shadows; m.frustumCulled = false; scene.add(m); return m;
}

export function windMaterial(options = {}) {
  const m = new THREE.MeshStandardMaterial({ roughness: 0.85, ...options });
  m.onBeforeCompile = (sh) => {
    sh.uniforms.uTime = uTime;
    sh.vertexShader = 'uniform float uTime; attribute float aWind;\n' + sh.vertexShader.replace('#include <project_vertex>', `
      vec4 wp = modelMatrix * instanceMatrix * vec4(transformed, 1.0);
      float g = sin(uTime * 0.9 + wp.x * 0.35 + wp.z * 0.25) + 0.4 * sin(uTime * 2.3 + wp.x * 1.1);
      wp.x += g * aWind; wp.z += g * aWind * 0.5;
      vec4 mvPosition = viewMatrix * wp; gl_Position = projectionMatrix * mvPosition;`);
  };
  return m;
}

export function skyDome(sunDir = [0, 0.2, -1], horizon = 0xffa060, middle = 0xb06a90, zenith = 0x2a3a78) {
  const m = new THREE.Mesh(new THREE.SphereGeometry(900, 48, 24), new THREE.ShaderMaterial({ side: THREE.BackSide, depthWrite: false, fog: false,
    uniforms: { uSun: { value: vec(sunDir).normalize() }, a: { value: new THREE.Color(horizon) }, b: { value: new THREE.Color(middle) }, c: { value: new THREE.Color(zenith) }, uTime },
    vertexShader: 'varying vec3 vD; void main(){ vD = position; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
    fragmentShader: NOISE + `varying vec3 vD; uniform vec3 uSun, a, b, c; uniform float uTime;
      void main(){ vec3 d = normalize(vD); float h = max(d.y, 0.0), k = max(dot(d, uSun), 0.0);
        vec3 col = mix(mix(a, b, smoothstep(0.0, 0.3, h)), c, smoothstep(0.2, 0.9, h));
        vec2 u = d.xz / (h + 0.18); float f = smoothstep(0.45, 0.8, fbm(vec3(u * 1.6 + uTime * 0.01, 2.0))) * smoothstep(0.02, 0.2, h);
        col = mix(col, a * 1.1, f * 0.5);
        col += a * pow(k, 10.0) * 0.6 + mix(a, vec3(1.0), 0.5) * pow(k, 1200.0) * 7.0;   // halo dans la couleur de l'horizon : soleil ou lune
        gl_FragColor = vec4(col, 1.0); }` }));
  scene.add(m); return m;
}

export function waterfall(at, dir, width = 1.2, height = 12) {
  at = vec(at); dir = vec(dir); dir.y = 0; dir.normalize();
  const g = new THREE.PlaneGeometry(1, 1, 8, 60), p = g.attributes.position, side = new THREE.Vector3(-dir.z, 0, dir.x);
  for (let i = 0; i < p.count; i++) {
    const across = p.getX(i) * width, t = 0.5 - p.getY(i), out = Math.sqrt(t) * 1.6, down = t * t * height;
    p.setXYZ(i, at.x + dir.x * out + side.x * across * (1 + t), at.y - down, at.z + dir.z * out + side.z * across * (1 + t));
  }
  const m = new THREE.Mesh(g, new THREE.ShaderMaterial({ transparent: true, depthWrite: false, side: THREE.DoubleSide, uniforms: { uTime },
    vertexShader: 'varying vec2 vUv; void main(){ vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
    fragmentShader: NOISE + `varying vec2 vUv; uniform float uTime; void main(){
      float f = fbm(vec3(vUv.x * 12.0, sqrt(1.0 - vUv.y) * 9.0 - uTime * 1.6, 0.0));
      float a = (0.35 + smoothstep(0.35, 0.75, f)) * smoothstep(0.0, 0.18, vUv.x) * smoothstep(1.0, 0.82, vUv.x) * smoothstep(0.0, 0.35, vUv.y);
      gl_FragColor = vec4(mix(vec3(0.35, 0.75, 0.95), vec3(1.0), smoothstep(0.4, 0.8, f)), a * 0.85); }` }));
  m.frustumCulled = false; scene.add(m); return m;
}

export function particles({ count = 1500, box = [40, 24, 40], center = [0, 6, 0], color = 0xffffff, size = 60, fall = 1.0, twinkle = 0.0, glow = 1.0 }) {
  const g = new THREE.BufferGeometry(), a = new Float32Array(count * 3), s = new Float32Array(count);
  for (let i = 0; i < count; i++) { a[i * 3] = Math.random(); a[i * 3 + 1] = Math.random(); a[i * 3 + 2] = Math.random(); s[i] = Math.random(); }
  g.setAttribute('position', new THREE.BufferAttribute(a, 3)); g.setAttribute('aSeed', new THREE.BufferAttribute(s, 1));
  const m = new THREE.Points(g, new THREE.ShaderMaterial({ transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
    uniforms: { uTime, uBox: { value: vec(box) }, uC: { value: vec(center) }, uCol: { value: new THREE.Color(color).multiplyScalar(glow) }, uSize: { value: size }, uFall: { value: fall }, uTw: { value: twinkle } },
    vertexShader: `attribute float aSeed; uniform float uTime, uSize, uFall, uTw; uniform vec3 uBox, uC; varying float vA;
      void main(){ vec3 q = position; q.y = fract(q.y - uTime * uFall * (0.6 + 0.8 * aSeed) / uBox.y);
        vec3 w = (q - 0.5) * uBox + uC; w.x += sin(uTime * 0.7 + aSeed * 40.0) * 0.6; w.z += cos(uTime * 0.5 + aSeed * 70.0) * 0.6;
        vec4 mv = modelViewMatrix * vec4(w, 1.0); gl_Position = projectionMatrix * mv;
        gl_PointSize = min(uSize * (0.4 + aSeed) / -mv.z, 90.0);
        vA = mix(1.0, pow(0.5 + 0.5 * sin(uTime * 4.0 + aSeed * 300.0), 6.0), uTw) * smoothstep(0.0, 0.1, q.y) * smoothstep(1.0, 0.9, q.y); }`,
    fragmentShader: `uniform vec3 uCol; varying float vA; void main(){ float d = length(gl_PointCoord - 0.5) * 2.0; gl_FragColor = vec4(uCol * smoothstep(1.0, 0.1, d) * vA, 1.0); }` }));
  m.frustumCulled = false; scene.add(m); return m;
}

export function lamps(points, radius = 0.06, power = 4.0) {
  const m = new THREE.InstancedMesh(new THREE.SphereGeometry(radius, 10, 8), new THREE.ShaderMaterial({ uniforms: { uTime, uP: { value: power } },
    vertexShader: 'varying vec3 vC; varying float vS; void main(){ vC = instanceColor; vS = instanceMatrix[3].x * 7.0 + instanceMatrix[3].y * 13.0; gl_Position = projectionMatrix * modelViewMatrix * instanceMatrix * vec4(position, 1.0); }',
    fragmentShader: 'varying vec3 vC; varying float vS; uniform float uTime, uP; void main(){ gl_FragColor = vec4(vC * uP * (0.55 + 0.45 * sin(uTime * 2.5 + vS)), 1.0); }' }), points.length);
  const o = new THREE.Object3D(), c = new THREE.Color();
  points.forEach((q, i) => { o.position.set(...v3(q.p ?? q.position ?? q)); o.updateMatrix(); m.setMatrixAt(i, o.matrix); m.setColorAt(i, c.set(q.c ?? q.color ?? 0xffd890)); });
  m.frustumCulled = false; scene.add(m); return m;
}

export function sunLight(position, color = 0xffd0a0, power = 3.0, half = 18) {
  position = vec(position); if (position.length() < 20) position.setLength(40);
  const l = new THREE.DirectionalLight(color, power); l.position.copy(position); l.castShadow = true; l.shadow.mapSize.set(2048, 2048);
  Object.assign(l.shadow.camera, { left: -half, right: half, top: half, bottom: -half, near: 0.5, far: position.length() * 2 + half }); l.shadow.bias = -0.0005; l.shadow.normalBias = 0.04;
  scene.add(l, new THREE.HemisphereLight(0x9fb8ff, 0x5a4030, 0.7)); return l;
}

export function fullScreen(traceCode) {
  const m = new THREE.Mesh(new THREE.PlaneGeometry(2, 2), new THREE.ShaderMaterial({ depthTest: false, depthWrite: false,
    uniforms: { uTime, uCam: { value: camera.position }, uInv: { value: camera.projectionMatrixInverse }, uWorld: { value: camera.matrixWorld } },
    vertexShader: 'varying vec2 vUv; void main(){ vUv = uv; gl_Position = vec4(position.xy, 0.0, 1.0); }',
    fragmentShader: NOISE + 'varying vec2 vUv; uniform float uTime; uniform vec3 uCam; uniform mat4 uInv, uWorld;\n' + traceCode + `
      void main(){ vec4 v = uInv * vec4(vUv * 2.0 - 1.0, 1.0, 1.0); vec3 rd = normalize((uWorld * vec4(normalize(v.xyz / v.w), 0.0)).xyz); gl_FragColor = vec4(trace(uCam, rd), 1.0); }` }));
  m.frustumCulled = false; scene.add(m); return m;
}

let reflets = null;
/** Matière brillante (boules, rubans, métal). */
export function shiny(color, roughness = 0.18) {
  reflets ??= new THREE.PMREMGenerator(renderer).fromScene(new RoomEnvironment(), 0.04).texture;   // reflets sur cette matière seulement, pas sur toute la scène
  return new THREE.MeshPhysicalMaterial({ color, metalness: 0.75, roughness, clearcoat: 1.0, envMap: reflets, envMapIntensity: 0.9 });
}
export function mesh(geometry, material, x = 0, y = 0, z = 0) {
  const m = new THREE.Mesh(geometry, typeof material === 'number' ? new THREE.MeshStandardMaterial({ color: material, roughness: 0.85 }) : material);
  m.position.set(x, y, z); m.castShadow = m.receiveShadow = true; scene.add(m); return m;
}
/** Ronds de lumière flous devant la caméra. */
export function bokeh(color = 0xffc070, count = 36, power = 0.28) {
  const g = new THREE.BufferGeometry(), a = new Float32Array(count * 3), s = new Float32Array(count);
  for (let i = 0; i < count; i++) { a.set([rand(-1.1, 1.1), rand(-1.1, 0.5), 0], i * 3); s[i] = Math.random(); }
  g.setAttribute('position', new THREE.BufferAttribute(a, 3)); g.setAttribute('aSeed', new THREE.BufferAttribute(s, 1));
  const m = new THREE.Points(g, new THREE.ShaderMaterial({ transparent: true, depthTest: false, depthWrite: false, blending: THREE.AdditiveBlending,
    uniforms: { uTime, uCol: { value: new THREE.Color(color) }, uP: { value: power } },
    vertexShader: `attribute float aSeed; uniform float uTime; varying float vS; void main(){ vS = aSeed; vec2 q = position.xy; q.x = mod(q.x + 1.2 + uTime * 0.012 * (0.4 + aSeed), 2.4) - 1.2; q.y += sin(uTime * 0.25 + aSeed * 30.0) * 0.06; gl_Position = vec4(q, 0.0, 1.0); gl_PointSize = 40.0 + 130.0 * aSeed * aSeed; }`,
    fragmentShader: `uniform vec3 uCol; uniform float uP, uTime; varying float vS; void main(){ float d = length(gl_PointCoord - 0.5) * 2.0; float e = smoothstep(1.0, 0.92, d) * (0.55 + 0.45 * smoothstep(0.6, 0.95, d)); gl_FragColor = vec4(uCol * e * uP * (0.25 + 0.2 * sin(uTime + vS * 50.0)), 1.0); }` }));
  m.frustumCulled = false; m.renderOrder = 999; scene.add(m); return m;
}
/** Lance l'image : caméra en boucle, halo, rayons de soleil. À appeler une fois, à la fin. */
export function start({ path, loop = 40, exposure = 1.0, bloom = 0.45, threshold = 0.85, sun = null, rays = 1.6, update = null }) {
  renderer.toneMappingExposure = exposure;
  const controls = new OrbitControls(camera, renderer.domElement); let until = 0;
  controls.addEventListener('start', () => { until = Infinity; }); controls.addEventListener('end', () => { until = performance.now() + 4000; });
  const composer = new EffectComposer(renderer); composer.addPass(new RenderPass(scene, camera));
  composer.addPass(new UnrealBloomPass(new THREE.Vector2(innerWidth, innerHeight), bloom, 0.6, threshold));
  let god = null; const v = new THREE.Vector3();
  if (sun) {
    god = new ShaderPass({ uniforms: { tDiffuse: { value: null }, uSun: { value: new THREE.Vector2() }, uPower: { value: 0 } },
  vertexShader: `varying vec2 vUv; void main(){ vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }`,
  fragmentShader: `varying vec2 vUv; uniform sampler2D tDiffuse; uniform vec2 uSun; uniform float uPower;
    void main(){ vec3 base = texture2D(tDiffuse, vUv).rgb; vec2 st = (vUv - uSun) / 60.0 * 0.9; vec2 p = vUv; vec3 acc = vec3(0.0); float w = 1.0;
      for (int i = 0; i < 60; i++) { p -= st; vec3 c = min(texture2D(tDiffuse, p).rgb, vec3(4.0)); acc += max(c - 0.9, 0.0) * w; w *= 0.965; }
      gl_FragColor = vec4(base + acc / 60.0 * uPower * vec3(1.0, 0.82, 0.55), 1.0); }`
    });
    composer.addPass(god);
  }
  composer.addPass(new OutputPass());
  addEventListener('resize', () => { camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); renderer.setSize(innerWidth, innerHeight); composer.setSize(innerWidth, innerHeight); });
  const clock = new THREE.Clock();
  renderer.setAnimationLoop(() => {
    const t = clock.getElapsedTime(); uTime.value = t; if (update) update(t);
    if (performance.now() > until) { const q = path(((t % loop) / loop) * Math.PI * 2, t); camera.position.set(...v3(q.from ?? q.position)); controls.target.set(...v3(q.to ?? q.target)); }
    controls.update(); camera.updateMatrixWorld();
    if (god) {
      v.copy(vec(sun)).normalize().multiplyScalar(900).add(camera.position).project(camera);
      god.uniforms.uSun.value.set(v.x * 0.5 + 0.5, v.y * 0.5 + 0.5);
      god.uniforms.uPower.value = v.z < 1 ? rays * Math.max(0, 1 - Math.hypot(v.x, v.y) * 0.5) : 0;
    }
    composer.render();
  });
}
