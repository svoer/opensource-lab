import * as THREE from 'three';
import * as K from './kit.js';

{
  const geo = new THREE.PlaneGeometry(0.035, 1, 1, 4);
  geo.translate(0, 0.5, 0);

  const mat = new THREE.ShaderMaterial({
    side: THREE.DoubleSide,
    uniforms: { uTime: K.uTime },
    vertexShader: `
      uniform float uTime;
      varying vec3 vColor;
      void main() {
        vec3 p = position;
        float bend = p.y * p.y * (0.55 + 0.35 * sin(uTime * 3.0 + instanceMatrix[3].x * 0.7 + instanceMatrix[3].z * 0.5));
        p.z -= bend;
        p.x += 0.12 * p.y * sin(uTime * 3.0 + instanceMatrix[3].x * 0.7 + instanceMatrix[3].z * 0.5);
        float t = clamp(p.y, 0.0, 1.0);
        vColor = mix(vec3(0.012, 0.014, 0.006), vec3(0.22, 0.13, 0.04), t);
        gl_Position = projectionMatrix * modelViewMatrix * instanceMatrix * vec4(p, 1.0);
      }
    `,
    fragmentShader: `
      varying vec3 vColor;
      void main() {
        gl_FragColor = vec4(vColor, 1.0);
      }
    `
  });

  const items = [];
  for (let i = 0; i < 15000; i++) {
    const x = K.rand(-26, 26);
    const z = K.rand(8, 29);
    const h = K.rand(0.5, 1.2);
    items.push({ p: [x, 0, z], s: [1, h, 1], r: [0, K.rand(0, 6.283), 0] });
  }

  const mesh = new THREE.InstancedMesh(geo, mat, items.length);
  const dummy = new THREE.Object3D();
  const m = new THREE.Matrix4();
  for (let i = 0; i < items.length; i++) {
    dummy.position.set(items[i].p[0], items[i].p[1], items[i].p[2]);
    dummy.rotation.set(items[i].r[0], items[i].r[1], items[i].r[2]);
    dummy.scale.set(items[i].s[0], items[i].s[1], items[i].s[2]);
    dummy.updateMatrix();
    m.copy(dummy.matrix);
    mesh.setMatrixAt(i, m);
  }
  mesh.instanceMatrix.needsUpdate = true;
  mesh.frustumCulled = false;
  mesh.renderOrder = 6;
  K.scene.add(mesh);
}
