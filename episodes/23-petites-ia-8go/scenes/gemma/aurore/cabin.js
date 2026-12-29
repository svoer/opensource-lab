import * as THREE from 'three';
import * as K from './kit.js';

// Cabin dimensions and colors
const WALL_COLOR = 0x5a3a22;
const SNOW_COLOR = 0xe4eef8;
const CHIMNEY_COLOR = 0x4a4040;
const WINDOW_COLOR = new THREE.Color(3.0, 1.7, 0.6);
const LIGHT_COLOR = 0xffa048;

// Create the main group for the cabin
const cabinGroup = new THREE.Group();

// 1. Walls
const walls = new THREE.Mesh(new THREE.BoxGeometry(5, 2.6, 4), new THREE.MeshStandardMaterial({ color: WALL_COLOR, roughness: 0.4 }));
walls.position.set(0, 1.3, 0); // Center y = 1.3
cabinGroup.add(walls);

// 2. Roof
const roofGeometry = new THREE.BoxGeometry(5.8, 0.3, 3.1);
const roofMaterial = new THREE.MeshStandardMaterial({ color: SNOW_COLOR, roughness: 0.9 });

// Forward leaning roof
const roofFront = new THREE.Mesh(roofGeometry, roofMaterial);
roofFront.position.set(0, 3.4, 1.15);
roofFront.rotation.x = 0.65;
cabinGroup.add(roofFront);

// Backward leaning roof
const roofBack = new THREE.Mesh(roofGeometry, roofMaterial);
roofBack.position.set(0, 3.4, -1.15);
roofBack.rotation.x = -0.65;
cabinGroup.add(roofBack);

// 3. Chimney
const chimney = new THREE.Mesh(new THREE.BoxGeometry(0.3, 0.5, 0.3), new THREE.MeshStandardMaterial({ color: CHIMNEY_COLOR }));
chimney.position.set(0, 3.4 + 0.25, 0.5); // Placed on the roof
cabinGroup.add(chimney);

// 4. Windows and Light (Front face, z = 2.02)
const windowMaterial = new THREE.MeshBasicMaterial({ color: WINDOW_COLOR });
const windowGeometry = new THREE.PlaneGeometry(0.5, 0.5);

// Left Window
const windowL = new THREE.Mesh(windowGeometry, windowMaterial);
windowL.position.set(-1.2, 1.3, 2.02);
cabinGroup.add(windowL);

// Right Window
const windowR = new THREE.Mesh(windowGeometry, windowMaterial);
windowR.position.set(1.2, 1.3, 2.02);
cabinGroup.add(windowR);

// Point Light in front of windows
const light = new THREE.PointLight(LIGHT_COLOR, 60, 22);
light.position.set(0, 1.3, 2.02);
cabinGroup.add(light);

// 5. Apply transformations and add to scene
cabinGroup.position.set(-17, 0.6, -14);
cabinGroup.scale.set(1.5, 1.5, 1.5);
cabinGroup.rotation.y = 0.5;

K.scene.add(cabinGroup);