---
name: threejs-recipes
description: How to build common 3D objects with kit.js - fir tree, wrapped gift, star, voxel island, trunk, weeping willow, leafy crown, field, flowers, forest, clouds, birds, planet, cloud layer, atmosphere, rings. Tested code with neutral sizes and colours to adapt.
---
# Recipes: how each object is built

Each recipe is one file. Copy the structure, then change sizes, places, counts and colours for your scene. In 3D, `y` is the height: every layer, branch or floor needs its own `y`.

## Fir tree (cone made of needles)
`h` goes from 0 (bottom) to 1 (top). Height grows with `h`, radius shrinks with `h`. Inside a layer, needles go down when they go out.
```js
const H = 6, R = 2.4, LAYERS = 6, needles = [];
for (let i = 0; i < LAYERS; i++) {
  const h = i / LAYERS, yTop = 0.8 + (h + 1.35 / LAYERS) * H, rMax = R * (1 - h * 0.88);
  for (let j = 0; j < 2600; j++) {
    const a = K.rand(0, 6.283), k = Math.sqrt(K.rand(0.02, 1)), r = k * rMax;
    needles.push({ p: [Math.cos(a) * r, yTop - k * (H / LAYERS) * 1.5 + K.rand(-0.08, 0.08), Math.sin(a) * r], s: [1, K.rand(0.7, 1.3), 1], r: [1.9 * Math.sin(a), 0, -1.9 * Math.cos(a)],
      c: k > 0.8 && Math.random() < 0.3 ? 0xdde8ee : k > 0.6 ? K.pick([0x2a7040, 0x357f4c]) : 0x14402a });
  }
}
K.instances(new THREE.ConeGeometry(0.045, 0.6, 4), new THREE.MeshStandardMaterial({ roughness: 0.8 }), needles);
K.mesh(new THREE.CylinderGeometry(0.2, 0.3, 1.6, 12), 0x4a3020, 0, 0.6, 0);   // trunk: brown, thin (a tenth of R), hidden by the first layer
```
The surface of this tree at `h` has radius `R * (1 - h * 0.88)` and height `0.8 + h * H`: use the same two formulas for lights and baubles, plus 0.15 so that they stay outside.

## Baubles on a cone
```js
for (let i = 0; i < 60; i++) {
  const h = K.rand(0.03, 0.88), a = K.rand(0, 6.283), r = 2.4 * (1 - h * 0.88) + 0.12;
  K.mesh(new THREE.SphereGeometry(K.rand(0.1, 0.18), 24, 16), K.shiny(K.pick([0x20a0a0, 0xc0c0c0])), Math.cos(a) * r, 0.8 + h * 6, Math.sin(a) * r);
}
```

## Star
```js
const shape = new THREE.Shape();
for (let i = 0; i < 10; i++) { const a = i * Math.PI / 5 + Math.PI / 2, r = i % 2 ? 0.2 : 0.5; shape[i ? 'lineTo' : 'moveTo'](Math.cos(a) * r, Math.sin(a) * r); }
const star = K.mesh(new THREE.ExtrudeGeometry(shape, { depth: 0.12, bevelEnabled: false }), new THREE.MeshBasicMaterial({ color: new THREE.Color(1.5, 1.5, 1.5), side: THREE.DoubleSide }), 0, 7.2, 0);
```

## Wrapped gift
Everything is placed relative to the group. The box centre is at half its height.
```js
function gift(x, z, w, h, d, paper, ribbon) {
  const g = new THREE.Group(), add = (geo, mat, px, py, pz) => { const m = new THREE.Mesh(geo, mat); m.position.set(px, py, pz); m.castShadow = m.receiveShadow = true; g.add(m); return m; };
  const rib = K.shiny(ribbon);
  add(new THREE.BoxGeometry(w, h, d), new THREE.MeshStandardMaterial({ color: paper, roughness: 0.4 }), 0, h / 2, 0);
  add(new THREE.BoxGeometry(w * 1.02, h * 1.02, 0.14), rib, 0, h / 2, 0);
  add(new THREE.BoxGeometry(0.14, h * 1.02, d * 1.02), rib, 0, h / 2, 0);
  for (const side of [-1, 1]) { const loop = add(new THREE.TorusGeometry(0.16, 0.05, 8, 20), rib, side * 0.17, h + 0.12, 0); loop.scale.set(1.2, 0.7, 1.4); loop.rotation.z = side * 0.5; }
  add(new THREE.SphereGeometry(0.08, 12, 10), rib, 0, h + 0.1, 0);
  g.position.set(x, 0, z); g.rotation.y = K.rand(-0.6, 0.6); K.scene.add(g);
}
for (let i = 0; i < 6; i++) { const a = K.rand(0.2, 2.94), r = K.rand(3, 4); gift(Math.cos(a) * r, Math.sin(a) * r, K.rand(0.6, 1.1), K.rand(0.5, 1), K.rand(0.6, 1.1), K.pick([0x207070, 0x888888]), 0xd0d0d0); }
```

## Snow or earth ground made of cubes
Neighbouring colours only, otherwise it looks like a mosaic.
```js
const floor = [];
for (let x = -30; x <= 30; x += 0.6) for (let z = -30; z <= 30; z += 0.6) {
  const d = Math.hypot(x, z), y = K.noise2(x * 0.12, z * 0.12) * Math.min(3, d * 0.09) - 0.45;
  floor.push({ p: [x, y, z], s: [1, 1, 1], c: K.pick([0xd8d8d8, 0xd0d0d4]) });
}
K.instances(new THREE.BoxGeometry(0.6, 0.6, 0.6), new THREE.MeshStandardMaterial({ roughness: 0.9 }), floor);
```

## Voxel island
Each column has a top and a depth. The depth is large in the middle and zero at the edge: that gives the pointed rock below.
```js
const cubes = [], S = 0.5, R = 7;
for (let x = -R - 2; x <= R + 2; x += S) for (let z = -R - 2; z <= R + 2; z += S) {
  const d = Math.hypot(x, z) + (K.noise2(x * 0.35 + 9, z * 0.35) - 0.5) * 4;
  if (d >= R) continue;
  const top = Math.round(K.noise2(x * 0.2, z * 0.2) * 3) * S - S, depth = 6 * Math.pow(1 - d / R, 0.7) + K.noise2(x, z) * 1.5;
  for (let k = 0; k * S <= depth; k++) cubes.push({ p: [x, top - k * S, z], c: k === 0 ? K.pick([0x5f9a40, 0x6aa648]) : k < 3 ? 0x7a5636 : K.pick([0x707078, 0x808088]) });
}
K.instances(new THREE.BoxGeometry(S, S, S), new THREE.MeshStandardMaterial({ roughness: 0.9 }), cubes);
```

## Leaning trunk with branches (cubes along curves)
```js
const wood = [], block = (x, y, z, w) => { for (let i = 0; i < w * 14; i++) wood.push({ p: [x + K.rand(-w, w) / 2, y + K.rand(-0.15, 0.15), z + K.rand(-w, w) / 2], c: K.pick([0x5a4030, 0x68493a]) }); };
for (let y = 0; y <= 5; y += 0.25) block(Math.sin(y * 0.4) * 0.6, y, 0, 1.2 - y * 0.12);
for (let b = 0; b < 8; b++) { const a = b / 8 * 6.283; for (let t = 0; t <= 1; t += 0.08) block(0.5 + Math.cos(a) * t * 3.5, 5 + Math.sin(t * 2.6) * 1.8, Math.sin(a) * t * 3.5, 0.45 - t * 0.25); }
K.instances(new THREE.BoxGeometry(0.34, 0.34, 0.34), new THREE.MeshStandardMaterial({ roughness: 0.95 }), wood);
```

## Weeping willow curtain
Strands hang in tufts from a dome: high in the middle, much lower on the outside. Outer strands are the longest. The wind grows towards the tip.
```js
const leaves = [], RD = 5, TOP = 8.5;
for (let b = 0; b < 34; b++) {
  const ba = b * 2.4, br = RD * Math.sqrt((b + 0.5) / 34), long = K.rand(0.75, 1.2);      // one tuft: its angle, its distance, its length
  if (Math.sin(ba) > 0.8 && br > 2.5) continue;                                          // opening in front, to see the trunk
  for (let k = 0; k < 20; k++) {
    const x = Math.cos(ba) * br + K.rand(-0.75, 0.75), z = Math.sin(ba) * br + K.rand(-0.75, 0.75), r = Math.hypot(x, z), y0 = TOP - r * r * 0.13 + K.rand(-0.3, 0.3);
    const n = Math.floor((9 + (r / RD) * 15) * long * K.rand(0.7, 1.1));
    for (let i = 0; i < n; i++) leaves.push({ p: [x + K.rand(-0.05, 0.05), y0 - i * 0.3, z + K.rand(-0.05, 0.05)], s: [0.14, 0.34, 0.14], c: i > n * 0.7 ? 0xb0b060 : K.pick([0x5a8a4a, 0x6a9a58]), w: 0.011 * i });
  }
}
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial({ emissive: 0x20300c, emissiveIntensity: 0.6 }), leaves);
```

## Leafy crown (dome or ball of leaves)
```js
const crown = [];
for (let i = 0; i < 1800; i++) {
  const a = K.rand(0, 6.283), v = Math.acos(K.rand(-0.2, 1)), q = Math.cbrt(K.rand(0.4, 1));
  crown.push({ p: [Math.sin(v) * Math.cos(a) * 3.4 * q, 7 + Math.cos(v) * 2.2 * q, Math.sin(v) * Math.sin(a) * 3.4 * q], s: K.rand(0.25, 0.45), c: K.pick([0x5a8a4a, 0x6a9a58]), w: 0.04 });
}
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial(), crown);
```

## Field of wheat or grass
Stalk and ear share the same place: build both lists in the same loop.
```js
const stalks = [], ears = [];
for (let i = 0; i < 30000; i++) {
  const x = K.rand(-30, 30), z = K.rand(-45, 15), y = K.rand(1.0, 1.25), rx = K.rand(-0.15, 0.15), rz = K.rand(-0.15, 0.15);
  stalks.push({ p: [x, y / 2, z], s: [1, y, 1], r: [rx, 0, rz], c: K.pick([0x8a7a50, 0x9a8a60]), w: 0.05 });
  ears.push({ p: [x + Math.sin(-rz) * y / 2, y + 0.1, z + Math.sin(rx) * y / 2], r: [rx, 0, rz], c: K.pick([0xc0b080, 0xb0a070]), w: 0.05 });
}
K.instances(new THREE.ConeGeometry(0.018, 1, 4), K.windMaterial(), stalks, false);
K.instances(new THREE.SphereGeometry(0.05, 5, 5).scale(0.8, 3.4, 0.8), K.windMaterial(), ears, false);
```

## Flowers and blades on the ground
```js
const petals = [];
for (let i = 0; i < 500; i++) { const a = K.rand(0, 6.283), r = 6 * Math.sqrt(Math.random()), x = Math.cos(a) * r, z = Math.sin(a) * r;
  petals.push({ p: [x, Math.round(K.noise2(x * 0.2, z * 0.2) * 3) * 0.5 - 0.15, z], s: K.rand(0.12, 0.2), c: K.pick([0xb0a0b0, 0xc0c0a0]), w: 0.02 }); }
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial(), petals);
```

## Forest far away
Three cones per tree, each one higher and smaller.
```js
const cones = [];
for (let i = 0; i < 60; i++) {
  const a = K.rand(3.3, 6.1), r = K.rand(18, 30), x = Math.cos(a) * r, z = Math.sin(a) * r, H = K.rand(5, 9);
  for (let k = 0; k < 3; k++) cones.push({ p: [x, H * (0.22 + k * 0.25), z], s: [H * (0.24 - k * 0.055), H * 0.45, H * (0.24 - k * 0.055)], c: K.pick([0x35454a, 0x3a4a50]) });
}
K.instances(new THREE.ConeGeometry(1, 1, 9), new THREE.MeshStandardMaterial({ roughness: 1 }), cones);
```

## Sea of clouds
```js
const puffs = [];
for (let i = 0; i < 900; i++) { const s = K.rand(2, 6); puffs.push({ p: [K.rand(-90, 90), K.rand(-26, -21), K.rand(-90, 40)], s: [s, s * 0.45, s], c: K.pick([0xd8d0d0, 0xd0c8c8]) }); }
K.instances(new THREE.SphereGeometry(1, 12, 10), new THREE.MeshStandardMaterial({ roughness: 1, emissive: 0x504848 }), puffs, false);
```

## Birds
```js
const wing = new THREE.BufferGeometry(); wing.setAttribute('position', new THREE.Float32BufferAttribute([0, 0, 0, 0.7, 0.28, 0.12, 0.15, 0, 0.3, 0, 0, 0, -0.7, 0.28, 0.12, -0.15, 0, 0.3], 3));
for (let i = 0; i < 9; i++) { const s = i % 2 ? 1 : -1, k = Math.ceil(i / 2); K.mesh(wing, new THREE.MeshBasicMaterial({ color: 0x303030, side: THREE.DoubleSide }), s * k * 1.2, 10 + k * 0.4, -50 - k); }
```

## Planet surface
`vP` is the place on the sphere (length 1), `vN` its direction in the world. Colours are mixed from low to high.
```js
const SUN = 'normalize(vec3(-1.0, 0.4, 0.6))';
const VERT = 'varying vec3 vP, vN; void main(){ vP = normalize(position); vN = normalize(mat3(modelMatrix) * normal); gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }';
const planet = K.mesh(new THREE.SphereGeometry(6, 256, 128), new THREE.ShaderMaterial({ vertexShader: VERT, fragmentShader: K.NOISE + `
varying vec3 vP, vN;
void main(){
  float h = fbm(vP * 2.2 + 3.0), l = max(dot(vN, ${SUN}), 0.0);
  vec3 sea = mix(vec3(0.02, 0.05, 0.12), vec3(0.10, 0.25, 0.32), smoothstep(0.30, 0.50, h));
  vec3 land = mix(vec3(0.40, 0.38, 0.30), vec3(0.15, 0.22, 0.14), smoothstep(0.51, 0.56, h));
  land = mix(land, vec3(0.35, 0.30, 0.26), smoothstep(0.60, 0.66, h));
  land = mix(land, vec3(0.9), max(smoothstep(0.68, 0.72, h), smoothstep(0.80, 0.90, abs(vP.y) + (h - 0.5) * 0.3)));
  float ground = smoothstep(0.495, 0.505, h);
  vec3 col = mix(sea, land, ground) * (0.02 + 1.3 * l);
  col += vec3(1.0, 0.7, 0.3) * ground * smoothstep(0.66, 0.8, noise(vP * 70.0)) * smoothstep(0.45, 0.6, noise(vP * 9.0)) * (1.0 - smoothstep(0.0, 0.12, l));   // cities at night
  gl_FragColor = vec4(col, 1.0);
}` }), 0, 0, 0);
planet.castShadow = planet.receiveShadow = false;
```

## Cloud layer, slightly larger sphere
Same `VERT` and `SUN` as the planet (write them again in the file).
```js
K.mesh(new THREE.SphereGeometry(6.1, 128, 64), new THREE.ShaderMaterial({ transparent: true, depthWrite: false, uniforms: { uTime: K.uTime }, vertexShader: VERT, fragmentShader: K.NOISE + `
varying vec3 vP, vN; uniform float uTime;
void main(){ float l = max(dot(vN, ${SUN}), 0.0), c = smoothstep(0.50, 0.70, fbm(vec3(vP.x * 3.0, vP.y * 5.0, vP.z * 3.0) + uTime * 0.012)); gl_FragColor = vec4(vec3(0.03 + 1.1 * l), c * 0.9); }` }), 0, 0, 0);
```

## Atmosphere (thin glow around the planet)
```js
K.mesh(new THREE.SphereGeometry(6.7, 96, 48), new THREE.ShaderMaterial({ side: THREE.BackSide, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
  vertexShader: 'varying vec3 vV, vN; void main(){ vN = normalize(normalMatrix * normal); vec4 q = modelViewMatrix * vec4(position, 1.0); vV = normalize(q.xyz); gl_Position = projectionMatrix * q; }',
  fragmentShader: 'varying vec3 vV, vN; void main(){ float k = pow(clamp(dot(vN, vV) * 1.9, 0.0, 1.0), 2.5); gl_FragColor = vec4(vec3(0.5, 0.5, 0.6) * k, 1.0); }' }), 0, 0, 0);
```

## Rings
```js
const ring = K.mesh(new THREE.RingGeometry(8, 13, 256, 2), new THREE.ShaderMaterial({ side: THREE.DoubleSide, transparent: true, depthWrite: false,
  vertexShader: 'varying vec3 vP; void main(){ vP = position; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
  fragmentShader: K.NOISE + `varying vec3 vP; void main(){ float r = length(vP.xy), b = noise(vec3(r * 4.0, 0.0, 0.0)) * 0.6 + noise(vec3(r * 15.0, 3.0, 0.0)) * 0.5;
    float a = smoothstep(8.0, 8.5, r) * smoothstep(13.0, 12.0, r) * smoothstep(0.25, 0.8, b); gl_FragColor = vec4(mix(vec3(0.45), vec3(0.7), b), a); }` }), 0, 0, 0);
ring.rotation.x = -Math.PI / 2 + 0.35; ring.castShadow = ring.receiveShadow = false;
```

## Stars
```js
const pts = []; for (let i = 0; i < 5000; i++) { const v = new THREE.Vector3().randomDirection().multiplyScalar(600); pts.push(v.x, v.y, v.z); }
const sg = new THREE.BufferGeometry(); sg.setAttribute('position', new THREE.Float32BufferAttribute(pts, 3));
K.scene.add(new THREE.Points(sg, new THREE.PointsMaterial({ color: 0xffffff, size: 1.6, sizeAttenuation: false })));
```
