import * as THREE from 'three';
import * as K from './kit.js';

const papers = [0xb81428, 0x0f7a4a, 0x1c3fb0, 0xf4f0e8, 0x6a2a9a];
const ribbons = [0xe8b030, 0xd01828];

for (let i = 0; i < 12; i++) {
  const h = K.rand(0.7, 1.6);
  const r = K.rand(3.4, 5.4);
  const a = K.rand(0.2, 2.94);
  const x = Math.cos(a) * r;
  const z = Math.sin(a) * r;
  const paper = K.pick(papers);
  const ribbon = K.pick(ribbons.filter(c => c !== paper));
  const g = new THREE.Group();
  const mat = new THREE.MeshStandardMaterial({ color: paper, roughness: 0.4 });
  const m = new THREE.Mesh(new THREE.BoxGeometry(h, h, 0.8), mat);
  m.position.set(0, h / 2, 0);
  g.add(m);
  const rib = K.shiny(ribbon);
  const r1 = new THREE.Mesh(new THREE.BoxGeometry(h * 1.02, h * 1.02, 0.14), rib);
  r1.position.set(0, h / 2, 0);
  g.add(r1);
  const r2 = new THREE.Mesh(new THREE.BoxGeometry(0.14, h * 1.02, 0.8 * 1.02), rib);
  r2.position.set(0, h / 2, 0);
  g.add(r2);
  const loop = new THREE.Mesh(new THREE.TorusGeometry(0.16, 0.05, 8, 20), rib);
  loop.position.set(0.17, h + 0.12, 0);
  loop.scale.set(1.2, 0.7, 1.4);
  loop.rotation.z = 0.5;
  g.add(loop);
  const loop2 = new THREE.Mesh(new THREE.TorusGeometry(0.16, 0.05, 8, 20), rib);
  loop2.position.set(-0.17, h + 0.12, 0);
  loop2.scale.set(1.2, 0.7, 1.4);
  loop2.rotation.z = -0.5;
  g.add(loop2);
  const bow = new THREE.Mesh(new THREE.SphereGeometry(0.08, 12, 10), rib);
  bow.position.set(0, h + 0.1, 0);
  g.add(bow);
  g.position.set(x, 0, z);
  g.rotation.y = K.rand(-0.6, 0.6);
  K.scene.add(g);
}
