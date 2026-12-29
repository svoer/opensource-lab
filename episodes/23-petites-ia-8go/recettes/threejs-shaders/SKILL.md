---
name: threejs-shaders
description: Tested recipes for animated water, curtains of light, thousands of moving objects, real mountains and a soft sea of clouds with kit.js.
---
# Recipes with shaders

Copy the whole recipe, then change ONLY the constants of the first lines (sizes, places, colours). Everything else is tested: keep it as it is. Colours of shaders are written `vec3(red, green, blue)` from 0.0 to 1.0.

## Water with reflections
```js
const DEEP = 'vec3(0.05, 0.05, 0.06)', FAR = 'vec3(0.30, 0.30, 0.30)', LIGHT1 = 'vec3(0.6, 0.6, 0.6)', LIGHT2 = 'vec3(0.4, 0.4, 0.4)', POWER = '0.8', CRACKS = '0.0';
const water = new THREE.Mesh(new THREE.PlaneGeometry(500, 160), new THREE.ShaderMaterial({ uniforms: { uTime: K.uTime },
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
water.rotation.x = -Math.PI / 2; water.position.set(0, 0, 14); K.scene.add(water);
```

## Curtains of light in the sky
```js
const COUNT = 5, LOW = 'vec3(0.6, 0.6, 0.6)', HIGH = 'vec3(0.4, 0.4, 0.4)', POWER = '0.5', HEIGHT = 40, Y = 36, Z = -62;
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
```

## Hundreds of lit objects that rise
```js
const N = 300, BOX = [-60, 60, -40, 25], RISE = '58.0', BOTTOM = 'vec3(0.9, 0.9, 0.9)', TOP = 'vec3(0.4, 0.4, 0.4)', POWER = '1.0';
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
```

## Mountains with snow
```js
const WIDTH = 340, DEPTH = 70, PEAK = 34, SNOW_FROM = 8, CENTER_Z = -100, snow = new THREE.Color(0xd8d8d8), rock = new THREE.Color(0x505050);
const g = new THREE.PlaneGeometry(WIDTH, DEPTH, 240, 60).rotateX(-Math.PI / 2), pos = g.attributes.position, colors = [], c = new THREE.Color();
for (let i = 0; i < pos.count; i++) {
  const x = pos.getX(i), z = pos.getZ(i), edge = Math.sin((z / DEPTH + 0.5) * Math.PI);
  const h = (PEAK * Math.pow(K.noise2(x * 0.04 + 20, z * 0.05 + 9), 1.7) * 1.8 + 7 * K.noise2(x * 0.17 + 5, z * 0.17)) * edge;
  pos.setY(i, h); c.copy(rock).lerp(snow, THREE.MathUtils.smoothstep(h + K.rand(-1.5, 1.5), SNOW_FROM - 4, SNOW_FROM + 3)); colors.push(c.r, c.g, c.b);
}
g.setAttribute('color', new THREE.Float32BufferAttribute(colors, 3)); g.computeVertexNormals();
const mountains = new THREE.Mesh(g, new THREE.MeshStandardMaterial({ vertexColors: true, flatShading: true, roughness: 0.9 }));
mountains.position.set(0, -1, CENTER_Z); K.scene.add(mountains);
```

## Soft sea of clouds
```js
const LOW = 'vec3(0.4, 0.4, 0.4)', HIGH = 'vec3(0.8, 0.8, 0.8)', HORIZON = 'vec3(0.6, 0.6, 0.6)', Y = -20;
const clouds = new THREE.Mesh(new THREE.PlaneGeometry(700, 700, 380, 380).rotateX(-Math.PI / 2), new THREE.ShaderMaterial({ uniforms: { uTime: K.uTime },
  vertexShader: K.NOISE + `uniform float uTime; varying float vH, vD;
void main(){ vec3 p = position; vec2 q = p.xz * 0.045 + uTime * 0.02;
  float a = 1.0 - abs(noise(vec3(q, uTime * 0.02)) * 2.0 - 1.0), b = 1.0 - abs(noise(vec3(q * 2.7, 5.0)) * 2.0 - 1.0), c = noise(vec3(q * 7.0, 9.0));
  vH = a * 0.55 + b * 0.30 + c * 0.15; p.y += vH * 11.0; vD = length(p.xz);
  gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0); }`,
  fragmentShader: `varying float vH, vD;
void main(){ vec3 col = mix(${LOW}, ${HIGH}, smoothstep(0.25, 0.85, vH)); gl_FragColor = vec4(mix(col, ${HORIZON}, smoothstep(60.0, 260.0, vD)), 1.0); }` }));
clouds.position.y = Y; K.scene.add(clouds);
```

## Round crown of blossom
```js
const BALLS = 9, CENTER = [0, 9, 0], PALE = [0xc8c8c8, 0xb0b0b0], STRONG = 0x909090, crown = [];
for (let b = 0; b < BALLS; b++) {
  const t = b * 2.4, R = b ? K.rand(1.9, 2.6) : 3.2, bx = CENTER[0] + (b ? Math.cos(t) * 3.4 : 0), by = CENTER[1] - (b ? K.rand(0.4, 1.8) : 0), bz = CENTER[2] + (b ? Math.sin(t) * 3.4 : 0);
  for (let i = 0; i < 1500; i++) {
    const d = new THREE.Vector3().randomDirection().multiplyScalar(R * Math.cbrt(K.rand(0.3, 1)));
    crown.push({ p: [bx + d.x, by + d.y * 0.8, bz + d.z], s: K.rand(0.2, 0.38), r: [K.rand(0, 3), K.rand(0, 3), 0], c: Math.random() < 0.2 ? STRONG : K.pick(PALE), w: 0.05 });
  }
}
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial({ emissive: 0x303030, emissiveIntensity: 0.45 }), crown, false);
```
