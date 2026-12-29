import * as THREE from 'three';
import * as K from './kit.js';

const cabin = new THREE.Group();
cabin.position.set(-17, 0.6, -14);
cabin.rotation.y = 0.5;
cabin.scale.set(1.5, 1.5, 1.5);

// Walls
const wall = new THREE.Mesh(new THREE.BoxGeometry(5, 2.6, 4), new THREE.MeshStandardMaterial({ color: 0x5a3a22 }));
wall.position.y = 1.3;
cabin.add(wall);

// Roof - front
const roofFront = new THREE.Mesh(new THREE.BoxGeometry(5.8, 0.3, 3.1), new THREE.MeshStandardMaterial({ color: 0xe4eef8 }));
roofFront.position.set(0, 3.4, 1.15);
roofFront.rotation.x = 0.65;
cabin.add(roofFront);

// Roof - back
const roofBack = new THREE.Mesh(new THREE.BoxGeometry(5.8, 0.3, 3.1), new THREE.MeshStandardMaterial({ color: 0xe4eef8 }));
roofBack.position.set(0, 3.4, -1.15);
roofBack.rotation.x = -0.65;
cabin.add(roofBack);

// Chimney
const chimney = new THREE.Mesh(new THREE.BoxGeometry(0.6, 2.0, 0.6), new THREE.MeshStandardMaterial({ color: 0x4a4040 }));
chimney.position.set(0, 3.8, 0);
cabin.add(chimney);

// Windows (front, z = 2.02)
const win1 = new THREE.Mesh(new THREE.PlaneGeometry(1.2, 1.2), new THREE.MeshBasicMaterial({ color: new THREE.Color(3.0, 1.7, 0.6) }));
win1.position.set(-0.8, 1.8, 2.02);
cabin.add(win1);

const win2 = new THREE.Mesh(new THREE.PlaneGeometry(1.2, 1.2), new THREE.MeshBasicMaterial({ color: new THREE.Color(3.0, 1.7, 0.6) }));
win2.position.set(0.8, 1.8, 2.02);
cabin.add(win2);

// Door
const door = new THREE.Mesh(new THREE.PlaneGeometry(1.0, 2.0), new THREE.MeshStandardMaterial({ color: 0x3a2a1a }));
door.position.set(0, 1.0, 2.02);
cabin.add(door);

// Light in front of windows
const light = new THREE.PointLight(0xffa048, 60, 22);
light.position.set(0, 1.5, 3.5);
cabin.add(light);

K.scene.add(cabin);
