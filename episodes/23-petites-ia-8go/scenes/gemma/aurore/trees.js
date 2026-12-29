import * as THREE from 'three';
import * as K from './kit.js';

const trees = [];
const bank_color = 0xc8d8e8;
const cone_colors = [0x16382e, 0x1d4a3a];

// Generate 170 trees across the specified ranges
for (let i = 0; i < 170; i++) {
  // Distribute trees across the left (-75 to -16) and right (16 to 75) shores
  let x, z, H;
  if (i < 85) { // Left shore
    x = K.rand(-75, -16);
  } else { // Right shore
    x = K.rand(16, 75);
  }
  z = K.rand(-62, -12);
  H = K.rand(4, 10);

  // Three cones per tree
  for (let k = 0; k < 3; k++) {
    const scale = H * (0.24 - k * 0.055);
    const height = H * 0.45;
    const cone_color = K.pick(cone_colors);
    
    // Primary cone
    trees.push({ 
      p: [x, height * (0.22 + k * 0.25), z], 
      s: [scale, height * (0.24 - k * 0.055), scale], 
      c: cone_color 
    });

    // Secondary snowy cone (smaller, higher)
    const secondary_scale = scale * 0.72;
    const secondary_height = height + 0.12 * H;
    trees.push({ 
      p: [x, height * (0.22 + k * 0.25) + 0.12 * H, z], 
      s: [secondary_scale, secondary_height * 0.45, secondary_scale], 
      c: 0xd8e8f5 
    });
  }
}

// Add the trees to the scene
K.instances(new THREE.ConeGeometry(0.045, 0.6, 4), new THREE.MeshStandardMaterial({ roughness: 1 }), trees);

// Snowy banks
const bank_geo = new THREE.SphereGeometry(1, 48, 24);
const bank_mat = new THREE.MeshStandardMaterial({ color: bank_color, roughness: 1 });

// Left bank
const left_bank = K.mesh(bank_geo, bank_mat, -49, -0.6, -38);
left_bank.scale.set(34, 2.2, 32);

// Right bank
const right_bank = K.mesh(bank_geo, bank_mat, 49, -0.6, -38);
right_bank.scale.set(34, 2.2, 32);