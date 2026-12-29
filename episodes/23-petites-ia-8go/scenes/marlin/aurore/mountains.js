import * as THREE from 'three';
import * as K from './kit.js';

const WIDTH = 340, DEPTH = 70, PEAK = 34, SNOW_FROM = 8, CENTER_Z = -100;
const snow = new THREE.Color(0xcfe2f5), rock = new THREE.Color(0x2c3a52);
const g = new THREE.PlaneGeometry(WIDTH, DEPTH, 240, 60).rotateX(-Math.PI / 2), pos = g.attributes.position, colors = [], c = new THREE.Color();
for (let i = 0; i < pos.count; i++) {
  const x = pos.getX(i), z = pos.getZ(i), edge = Math.sin((z / DEPTH + 0.5) * Math.PI);
  const h = (PEAK * Math.pow(K.noise2(x * 0.04 + 20, z * 0.05 + 9), 1.7) * 1.8 + 7 * K.noise2(x * 0.17 + 5, z * 0.17)) * edge;
  pos.setY(i, h); c.copy(rock).lerp(snow, THREE.MathUtils.smoothstep(h + K.rand(-1.5, 1.5), SNOW_FROM - 4, SNOW_FROM + 3)); colors.push(c.r, c.g, c.b);
}
g.setAttribute('color', new THREE.Float32BufferAttribute(colors, 3)); g.computeVertexNormals();
const mountains = new THREE.Mesh(g, new THREE.MeshStandardMaterial({ vertexColors: true, flatShading: true, roughness: 0.9 }));
mountains.position.set(0, -1, CENTER_Z); K.scene.add(mountains);
