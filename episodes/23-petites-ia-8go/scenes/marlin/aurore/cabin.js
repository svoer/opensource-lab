import * as THREE from 'three';
import * as K from './kit.js';

const cabin = new THREE.Group();
cabin.position.set(-17, 0.6, -14);
cabin.rotation.y = 0.5;
cabin.scale.set(1.5, 1.5, 1.5);

// Walls
const wall = new THREE.Mesh(new THREE.BoxGeometry(5, 2.6, 4), new THREE.MeshStandardMaterial({ color: 0x5a3a22, roughness: 0.8 }));
wall.position.y = 1.3;
cabin.add(wall);

// Roof
const roof1 = new THREE.Mesh(new THREE.BoxGeometry(5.8, 0.3, 3.1), new THREE.MeshStandardMaterial({ color: 0xe4eef8 }));
roof1.position.set(0, 3.4, 1.15);
roof1.rotation.x = 0.65;
cabin.add(roof1);

const roof2 = new THREE.Mesh(new THREE.BoxGeometry(5.8, 0.3, 3.1), new THREE.MeshStandardMaterial({ color: 0xe4eef8 }));
roof2.position.set(0, 3.4, -1.15);
roof2.rotation.x = -0.65;
cabin.add(roof2);

// Chimney
const chimney = new THREE.Mesh(new THREE.BoxGeometry(0.8, 2.2, 0.8), new THREE.MeshStandardMaterial({ color: 0x4a4040 }));
chimney.position.set(0, 3.4, 1.15);
cabin.add(chimney);

// Windows
const windowGeo = new THREE.PlaneGeometry(1.2, 1.8);
const windowMat = new THREE.MeshBasicMaterial({ color: new THREE.Color(3.0, 1.7, 0.6) });
const win1 = new THREE.Mesh(windowGeo, windowMat);
win1.position.set(0, 1.3, 2.02);
cabin.add(win1);

const win2 = new THREE.Mesh(windowGeo, windowMat);
win2.position.set(0, 1.3, -2.02);
cabin.add(win2);

// Door
const door = new THREE.Mesh(new THREE.BoxGeometry(0.8, 1.8, 0.3), new THREE.MeshStandardMaterial({ color: 0x3a2012 }));
door.position.set(0, 1.3, 2.3);
cabin.add(door);

// Light
const light = new THREE.PointLight(0xffa048, 60, 22);
light.position.set(0, 1.3, 2.5);
cabin.add(light);

K.scene.add(cabin);
