import * as THREE from 'three';
import * as K from './kit.js';

const islandCenters = [
  [-19, 5, -16],
  [18, 8, -20],
  [-10, 12, -30]
];
const isletCubes = [];
const S = 0.5;
const R_min = 2.0;
const R_max = 3.0;
const depth_max = 3;

// Function to create a single voxel island
const createIslet = (center) => {
  const [cx, cy, cz] = center;
  const R = K.rand(R_min, R_max);

  for (let x = cx - R - 2; x <= cx + R + 2; x += S) {
    for (let z = cz - R - 2; z <= cz + R + 2; z += S) {
      const d = Math.hypot(x - cx, z - cz) + (K.noise2(x * 0.35 + 9, z * 0.35) - 0.5) * 4;
      if (d >= R) continue;

      // Depth calculation adapted for max depth 3
      const depth = 3 * Math.pow(1 - d / R, 0.7) + K.noise2(x, z) * 1.5;
      const top = Math.round(K.noise2(x * 0.2, z * 0.2) * 3) * S - S;

      for (let k = 0; k * S <= depth; k++) {
        const y = top - k * S;
        let color;
        if (k === 0) color = K.pick([0x5f9a40, 0x6aa648]); // Green grass (top layer)
        else if (k < 3) color = 0x7a5636; // Earth
        else color = K.pick([0x707078, 0x808088]); // Grey rock
        
        isletCubes.push({ p: [x, y, z], c: color });
      }
    }
  }
};

// Create all islands
for (const center of islandCenters) {
  createIslet(center);
}

// Add small cherry trees to each island
const cherryTreeCubes = [];
const trunkHeight = 1.4;
const crownRadius = 1.2;
const crownCubes = 260;

for (const center of islandCenters) {
  const [cx, cy, cz] = center;
  
  // Trunk (Brown box)
  // We use a single cube representation for the trunk for simplicity in the instance array
  // A simple box geometry is used here, centered at half height.
  const trunkCube = { p: [cx, cy + trunkHeight / 2, cz], c: 0x8b4513 }; 
  cherryTreeCubes.push(trunkCube);

  // Crown (Pink cubes)
  for (let i = 0; i < crownCubes; i++) {
    const a = K.rand(0, 6.283), v = Math.acos(K.rand(-0.2, 1));
    const r = K.rand(0.3, 1.2);
    const x = Math.cos(a) * r;
    const z = Math.sin(a) * r;
    // Position is relative to the island center, elevated above the trunk
    const y = cy + trunkHeight + K.rand(-0.3, 0.3); 
    
    cherryTreeCubes.push({ p: [cx + x, y, cz + z], c: 0xffb8d4 });
  }
}

// Combine all cubes for rendering
const allCubes = [...isletCubes, ...cherryTreeCubes];

// Render all objects
K.instances(new THREE.BoxGeometry(0.5, 0.5, 0.5), new THREE.MeshStandardMaterial({ roughness: 0.9 }), allCubes);