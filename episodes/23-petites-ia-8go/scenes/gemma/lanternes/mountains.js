import * as THREE from 'three';
import * as K from './kit.js';

const rows = [
    { z: -58, base: 1, amp: 13, color: 0x1c2344 },
    { z: -80, base: 5, amp: 22, color: 0x33366a },
    { z: -105, base: 9, amp: 32, color: 0x5a4c86 },
    { z: -135, base: 12, amp: 42, color: 0x8a6296 }
];

for (let row = 0; row < rows.length; row++) {
    const rowData = rows[row];
    const shape = new THREE.Shape();
    const points = [];
    const xStart = -190;
    const xEnd = 190;
    const step = 2;

    // Generate points along the top edge
    for (let x = xStart; x <= xEnd; x += step) {
        const height = rowData.base + rowData.amp * K.noise2(x * 0.022 + row * 31, row * 9) + 3 * K.noise2(x * 0.12, row * 5);
        points.push(new THREE.Vector2(x, height));
    }

    // Close the shape at y = -2
    points.push(new THREE.Vector2(xEnd, -2));
    points.push(new THREE.Vector2(xStart, -2));
    points.push(new THREE.Vector2(xStart, points[0].y));

    shape.generator = new THREE.CubicBezierCurve3(points);
    const geometry = new THREE.ShapeGeometry(shape);
    const material = new THREE.MeshBasicMaterial({ color: rowData.color, side: THREE.DoubleSide });
    const mountain = new THREE.Mesh(geometry, material);
    mountain.position.set(0, 0, rowData.z);
    K.scene.add(mountain);
}