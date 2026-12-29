---
name: threejs-kit
description: Build a beautiful Three.js scene in a few lines with kit.js, a tested module already in the current directory.
---
# Three.js scenes with kit.js

`kit.js` is already in the current directory and it is tested. It creates the renderer, the scene, the camera, the glow, the sun rays, the mouse control and the resize. **Never create a renderer, a composer, a camera or a loop yourself. Never rewrite kit.js.** You only write what makes the scene: positions, shapes, colours, camera path.

## The page (copy it, then fill YOUR SCENE)

```html
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><title>Scene</title>
<script type="importmap">{"imports":{"three":"https://unpkg.com/three@0.160.0/build/three.module.js","three/addons/":"https://unpkg.com/three@0.160.0/examples/jsm/"}}</script>
</head><body><script type="module">
import * as THREE from 'three';
import * as K from './kit.js';

// YOUR SCENE

K.start({
  path: (a, t) => ({ from: [Math.sin(a) * 26, 8 + Math.sin(a) * 3, Math.cos(a) * 26], to: [0, 2, 0] }),
  loop: 40, exposure: 1.0, bloom: 0.45
});
</script></body></html>
```

## What kit.js gives you

Always write the prefix `K.`. Also available: `K.scene` (add your own objects with `K.scene.add(...)`), `K.camera`, `K.uTime` (`K.uTime.value` is the time in seconds).

- `K.rand(a, b)` random number, `K.pick(list)` random element, `K.noise2(x, z)` smooth noise from 0 to 1 (use small steps: `K.noise2(x * 0.15, z * 0.15)`).
- `K.mesh(geometry, colorOrMaterial, x, y, z)` adds one object with shadows and returns it (you can then set `.rotation`, `.scale`).
- `K.instances(geometry, material, items)` draws thousands of objects in one call. `items` is an array you fill with `items.push({ p: [x, y, z], s: [sx, sy, sz], r: [rx, ry, rz], c: 0xRRGGBB, w: 0.1 })`. `s`, `r` and `w` are optional; `w` is how far the wind moves it (0 to 0.4). Each colour already varies a little. Up to 60000 items.
- `K.windMaterial({ color, emissive, emissiveIntensity })` lit material whose instances follow the wind. Use it for leaves, grass, wheat, hanging branches.
- `K.shiny(color)` metal or glass bauble, ribbon.
- `K.skyDome(sunDirection, horizonColor, middleColor, zenithColor)` sky with clouds and a sun. `sunDirection` is a `new THREE.Vector3(x, y, z)`.
- `K.sunLight(positionVector, color, power)` sun light with shadows, plus soft sky light. Put it in the direction of the sun.
- `K.waterfall(new THREE.Vector3(x, y, z), new THREE.Vector3(dx, 0, dz), width, height)` starts on the edge at the first point, leaves in the second direction (length 1), falls `height`.
- `K.particles({ count, box: [x, y, z], center: [x, y, z], color, size, fall, twinkle, glow })` snow (`fall: 1.2`), petals, pollen and fireflies (`fall: -0.2, twinkle: 1`), glitter (`fall: 0.1, twinkle: 1, glow: 3`). `size` 40 to 160.
- `K.lamps(points, radius, power)` small twinkling lights, `points` is an array of `{ p: [x, y, z], c: 0xRRGGBB }`.
- `K.bokeh(color, count, power)` large soft circles of light in front of the camera.
- `K.fullScreen(glsl)` draws the whole image with your GLSL function `vec3 trace(vec3 ro, vec3 rd)`: `ro` is the camera, `rd` the direction of the pixel, it returns the colour. `uTime`, `hash(vec3)`, `noise(vec3)`, `fbm(vec3)` already exist: do not declare them again.
- `K.start({ path, loop, exposure, bloom, threshold, sun, rays, update })`: call it once, at the end. `path(a, t)` receives an angle from 0 to 2π that loops; return the camera position in `from` and the point it looks at in `to`. Give `sun: sunDirection` to get rays of light from the sun (`rays` 1 to 3). `update(t)` runs every frame.

## Example of each idea

A ground of cubes with a ragged edge:
```js
const cubes = [];
for (let x = -11; x <= 11; x += 0.5) for (let z = -11; z <= 11; z += 0.5) {
  const d = Math.hypot(x, z) + K.noise2(x * 0.4, z * 0.4) * 3;
  if (d < 10) cubes.push({ p: [x, K.noise2(x * 0.2, z * 0.2) * 1.2, z], c: K.pick([0x5fa03c, 0x74b84a, 0x4c8a35]) });
}
K.instances(new THREE.BoxGeometry(0.5, 0.5, 0.5), new THREE.MeshStandardMaterial({ roughness: 0.9 }), cubes);
```
Something that hangs and sways (the wind grows towards the tip):
```js
const leaves = [];
for (let k = 0; k < 300; k++) {
  const a = K.rand(0, 6.283), r = K.rand(2, 6), top = 9 - r * 0.35, n = Math.floor(K.rand(14, 30));
  for (let i = 0; i < n; i++) leaves.push({ p: [Math.cos(a) * r, top - i * 0.3, Math.sin(a) * r], s: [0.16, 0.32, 0.16], c: i > n * 0.7 ? 0xd8c860 : 0x5c9a3a, w: 0.012 * i });
}
K.instances(new THREE.BoxGeometry(1, 1, 1), K.windMaterial({ emissive: 0x2a3a08, emissiveIntensity: 0.6 }), leaves);
```
Lights on a spiral around a cone of height 8:
```js
const bulbs = [];
for (let i = 0; i < 240; i++) { const h = i / 240, a = h * 9 * 6.283, r = 3.1 * (1 - h) + 0.1; bulbs.push({ p: [Math.cos(a) * r, 0.6 + h * 8, Math.sin(a) * r], c: K.pick([0xffb040, 0xff3020, 0x3080ff, 0xffe0a0]) }); }
K.lamps(bulbs, 0.07, 4);
```
A full-screen image where gravity bends light around a sphere of radius 1, with a grey disk of dust (camera 14 to 24 units away, height 1 to 4). Everything is inside `trace`: add no other mesh with it.
```js
K.fullScreen(`
vec3 stars(vec3 d){ vec3 g = d * 140.0, c = floor(g); float s = step(0.985, hash(c)) * exp(-dot(fract(g) - 0.5, fract(g) - 0.5) * 18.0);
  return s * vec3(1.6, 1.7, 2.0) + vec3(0.10, 0.04, 0.16) * pow(fbm(d * 2.5), 2.0); }
vec3 trace(vec3 ro, vec3 rd){
  vec3 p = ro, col = vec3(0.0), L = cross(ro, rd); float h2 = dot(L, L), alpha = 1.0;
  for (int i = 0; i < 200; i++) {
    float r = length(p);
    if (r < 1.0) return col;                    // fell in: black
    if (r > 40.0 && dot(p, rd) > 0.0) break;    // escaped
    float dt = clamp(r * 0.07, 0.03, 0.8);
    rd = normalize(rd - 1.5 * h2 * p / pow(r, 5.0) * dt);
    vec3 q = p + rd * dt;
    if (p.y * q.y < 0.0) {                                  // the ray crosses the plane y = 0 during this step
      vec3 h = mix(p, q, p.y / (p.y - q.y));                 // exact point
      float d = length(h.xz);                                // distance to the centre
      float ang = atan(h.z, h.x) - uTime * 1.5 / pow(d, 1.5);  // matter turns, faster inside
      float dust = fbm(vec3(cos(ang) * d, d * 3.0, sin(ang) * d));   // streaks along the orbit
      float edge = smoothstep(2.6, 3.2, d) * smoothstep(9.0, 6.0, d); // from radius 2.6 to 9
      float a = edge * smoothstep(0.25, 0.75, dust);         // opacity
      col += alpha * a * vec3(0.5, 0.6, 0.7);                // YOUR colour: change it with d (hot inside, cooler outside) and with h.x (one side brighter)
      alpha *= 1.0 - 0.75 * a;
    }
    p = q;
  }
  return col + alpha * stars(rd);
}`);
```

## Big scenes: one file per object

A small model works better on one object at a time. index.html then only lists the files, and each file (`light.js`, `ground.js`, `tree.js`…) starts with `import * as THREE from 'three'; import * as K from './kit.js';` and adds its object. The last one, `camera.js`, calls `K.start`.
```html
<script type="module">
for (const part of ['light', 'ground', 'tree', 'camera']) await import(`./${part}.js`);
</script>
```

## Rules

- Keep it simple: a few calls to `K.` with well chosen positions, sizes and colours make a better scene than long code.

- Put each part of the scene (ground, tree, gifts…) in its own block `{ ... }`: names never collide. Use `let` for a value that changes later, `const` for the rest.
- Never type a long list of numbers by hand: use a loop.
- The page always ends with `K.start({ path, ... });` then `</script></body></html>`. Without these last lines, nothing is drawn.
- Use `K.` first; write raw Three.js only for a shape that kit.js does not have.
- Write the page once with the write tool, 60 to 200 lines, then stop. No test, no browser.
- GLSL: every float has a dot (`1.0`), no backtick inside, declare a function before using it, `mix`/`smoothstep`/`clamp` exist, `atan(y, x)` has two arguments.
- A geometry has no position: use `K.mesh(...)` or `K.instances(...)`. `DiscGeometry` does not exist, use `CircleGeometry` or `RingGeometry`.
- The camera never goes inside an object, the subject stays in the image during the whole loop.
- When the page checker reports an error, repair that line with the edit tool.
- If another skill disagrees with this one, this one wins: no other library, no external file, no 3D model.
