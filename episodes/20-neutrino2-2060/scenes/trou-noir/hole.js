import * as THREE from 'three';
import * as K from './kit.js';

K.fullScreen(`
vec3 stars(vec3 d){ vec3 g = d * 140.0, c = floor(g); float s = step(0.985, hash(c)) * exp(-dot(fract(g) - 0.5, fract(g) - 0.5) * 18.0);
  return s * vec3(1.6, 1.7, 2.0) + vec3(0.10, 0.04, 0.16) * pow(fbm(d * 2.5), 2.0); }
vec3 trace(vec3 ro, vec3 rd){
  vec3 p = ro, col = vec3(0.0), L = cross(ro, rd); float h2 = dot(L, L), alpha = 1.0;
  for (int i = 0; i < 200; i++) {
    float r = length(p);
    if (r < 1.0) return col;                    // fell in: black
    if (r > 40.0 && dot(p, rd) > 0.0) break;    // escaped
    float dt = clamp(r * 0.07, 0.03, 0.8);
    rd = normalize(rd - 1.5 * h2 * p / pow(r, 5.0) * dt);
    vec3 q = p + rd * dt;
    if (p.y * q.y < 0.0) {                                  // the ray crosses the plane y = 0 during this step
      vec3 h = mix(p, q, p.y / (p.y - q.y));                 // exact point
      float d = length(h.xz);                                // distance to the centre
      float ang = atan(h.z, h.x) - uTime * 1.5 / pow(d, 1.5);  // matter turns, faster inside
      float dust = fbm(vec3(cos(ang) * d, d * 3.0, sin(ang) * d));   // streaks along the orbit
      float filaments = dust * fbm(vec3(cos(ang) * d * 6.0, d * 9.0, sin(ang) * d * 6.0));
      float edge = smoothstep(2.6, 3.2, d) * smoothstep(9.0, 6.0, d); // from radius 2.6 to 9
      float a = edge * smoothstep(0.12, 0.5, filaments);         // opacity
      vec3 fire = mix(vec3(1.0, 0.95, 0.85), vec3(1.0, 0.45, 0.05), smoothstep(2.6, 5.5, d));
      fire = mix(fire, vec3(0.45, 0.08, 0.02), smoothstep(5.5, 9.0, d));
      float side = (h.x < 0.0) ? 2.2 : 0.5;                    // h.x < 0.0 comes towards us
      col += alpha * a * fire * side * 1.8;
      alpha *= 1.0 - 0.75 * a;
    }
    p = q;
  }
  return col + alpha * stars(rd);
}`);
