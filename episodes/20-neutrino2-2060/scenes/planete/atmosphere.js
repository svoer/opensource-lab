import * as THREE from 'three';
import * as K from './kit.js';

{
  const atmo = K.mesh(
    new THREE.SphereGeometry(11, 96, 48),
    new THREE.ShaderMaterial({
      side: THREE.BackSide,
      transparent: true,
      depthWrite: false,
      blending: THREE.AdditiveBlending,
      vertexShader: 'varying vec3 vV, vN; void main(){ vN = normalize(normalMatrix * normal); vec4 q = modelViewMatrix * vec4(position, 1.0); vV = normalize(q.xyz); gl_Position = projectionMatrix * q; }',
      fragmentShader: 'varying vec3 vV, vN; void main(){ float k = pow(clamp(dot(vN, vV) * 1.9, 0.0, 1.0), 2.5); gl_FragColor = vec4(vec3(0.25, 0.55, 1.0) * k, 1.0); }'
    }),
    0, 0, 0
  );
  atmo.castShadow = atmo.receiveShadow = false;
}
