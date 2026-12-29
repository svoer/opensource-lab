---
name: mise-en-scene-3d
description: Art direction for a 3D scene - shapes, composition, colour, light and camera, with sizes that work for islands, fields, planets and space.
---
# Make it look like a film

**Order of work.** 1. Sky and light. 2. The main subject, big and readable. 3. Details in thousands of instances. 4. Particles. 5. Camera.

**Floating voxel island.** Cube size 0.5. For every x, z in a circle of radius 11 (deform the edge with noise): the top is `h = noise * 1.5`; under it the island narrows, depth `= 9 * pow(1 - d / 11, 0.7) + noise * 2`. Only create the cubes that are on the outside, 6000 to 14000 in total. Grass on top, earth for 2 layers, rock below, 3 or 4 shades each. Cherry tree: trunk of cubes following a curve, 5 to 7 branches, crown made of 6 to 9 overlapping spheres of cubes (radius 2 to 3.5) filled at random at 60 %, pinks from #FFE3EE to #E56FA0. Flowers: small cubes 0.15 on the grass. A stream crosses the grass and falls from the edge as a transparent strip, 6 to 9 units high. Petals: 400 points falling. Two or three tiny islands far behind. Camera 24 to 30 units away, height 6 to 10, target (0, 1.5, 0).

**Weeping willow.** Trunk: cubes along a leaning curve, 1.4 wide at the foot, 0.6 at the top, 7 units high, with 5 roots. From the top, 9 to 12 main branches go up and outwards, then bend down. From each branch, 25 to 40 hanging strands start at points spread over a dome of radius 6: a strand is 14 to 30 small cubes (0.16 wide, 0.32 high) going straight down, a little irregular, the outer strands longest. Sway in the vertex shader: offset in x and z = `sin(uTime * 0.8 + aPhase) * 0.05 * aDown * aDown`, with `aDown` the distance from the top of the strand, so the top stays attached. Colour: dark green inside, gold on the outside and at the tips. Sun behind the tree, camera on the other side.

**Wheat field at sunset.** 60000 to 120000 instances. One stalk: thin cone or crossed planes, 1 unit high, with a thicker ear on the last 25 %. Spread them over 60 by 60 units, denser near the camera. Colour from brown #6B4415 at the root to gold #FFC765 at the tip. Sun low, in front of the camera, 6 degrees above the horizon, same direction for sky and light. Fog in the colour of the horizon hides the end of the field. Hills far away, one lonely tree as silhouette. Camera at height 1.1 to 1.5, just above the ears, moving forward slowly and wrapping: when it has moved by one tile, the field repeats. Bokeh circles in front.

**Christmas tree.** Height 8, six cone-shaped layers, radius 3 at the bottom to 0.4 at the top. Fill them with 15000 to 25000 thin needles (InstancedMesh of a small cone) pointing outwards and a little down, dark green inside, lighter outside, white on the tips. String lights: 220 small spheres on a spiral that follows the surface (`r = 3.1 * (1 - h)`, 9 turns), emissive colour multiplied by 3 so that bloom makes them glow, twinkling with `0.6 + 0.4 * sin(uTime * 3.0 + aPhase)`. Baubles: `MeshStandardMaterial` with metalness 0.9, roughness 0.15, plus `scene.environment` made with PMREMGenerator and RoomEnvironment. Gift: a box, two thin crossed ribbons slightly larger than the box, a bow made of two flattened TorusGeometry loops and a small sphere. Four to six coloured PointLights near the tree light the snow.

**Planet.** Radius 10, camera at 26, sun from the side so that a third is in shadow. Sea, coast, forest, desert, snow by height and latitude. Night side with city lights. Clouds as a separate sphere turning a little faster. Thin blue atmosphere. Rings: `RingGeometry(14, 22, 256)` tilted by 0.4, bands by radius. A small moon.

**Colour.** Warm light with cool shadows, or the opposite. Every group of objects has at least 4 shades: `color.offsetHSL(rand * 0.03, rand * 0.1, rand * 0.12)`.

**Light values that work with ACES.** Key DirectionalLight 2.5 to 3.5, HemisphereLight 0.5 to 0.9, exposure 0.9 to 1.1, bloom strength 0.25 to 0.6, threshold 0.8.

**Shadows.** `renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFSoftShadowMap; light.castShadow = true; light.shadow.mapSize.set(2048, 2048);` then set `light.shadow.camera.left/right/top/bottom` to about 16 around the subject, and `castShadow`, `receiveShadow` on the InstancedMesh.

**Camera.** 35 to 45 degrees of view. One slow turn in 40 seconds, a gentle rise and fall, distance changing by 20 %. Look at the subject, a little below its top.
