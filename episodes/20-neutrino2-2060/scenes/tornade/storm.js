import * as THREE from 'three';
import * as K from './kit.js';

K.fullScreen(`
vec3 sky(vec3 rd){
  vec3 col = mix(vec3(0.20, 0.25, 0.23), vec3(0.10, 0.13, 0.18), smoothstep(0.0, 0.5, rd.y));
  col += vec3(1.0, 0.55, 0.20) * exp(-max(rd.y, 0.0) * 14.0);
  if (rd.y > 0.02) {
    vec2 u = rd.xz / (rd.y + 0.12);
    float ca = cos(uTime * 0.05), sa = sin(uTime * 0.05);
    u = vec2(u.x * ca - u.y * sa, u.x * sa + u.y * ca);
    float c = fbm(vec3(u * 0.9, uTime * 0.03));
    col = mix(col, vec3(0.035, 0.045, 0.055), smoothstep(0.35, 0.7, c) * smoothstep(0.02, 0.25, rd.y));
  }
  return col;
}
vec2 axis(float y){
  return vec2(sin(y * 0.22 + uTime * 0.5) * 0.10 * y, cos(y * 0.17 + uTime * 0.37) * 0.07 * y);
}
float dens(vec3 p){
  vec2 q = p.xz - axis(p.y);
  float r = length(q);
  float R = 0.55 + 0.022 * p.y * p.y;
  float an = atan(q.y, q.x);
  float sw = fbm(vec3(cos(an + p.y * 0.35 - uTime * 2.6) * 2.2, p.y * 0.55 - uTime * 0.7, sin(an + p.y * 0.35 - uTime * 2.6) * 2.2));
  float wall = smoothstep(R * 1.25, R * 0.55, r + (sw - 0.5) * R * 1.3);
  float dust = smoothstep(5.0, 0.5, r) * smoothstep(3.2, 0.0, p.y) * fbm(vec3(q * 0.9, uTime)) * 0.9;
  return (wall * (0.35 + sw) + dust) * smoothstep(-0.05, 0.3, p.y) * smoothstep(23.0, 17.0, p.y);
}
vec3 trace(vec3 ro, vec3 rd){
  float flash = pow(max(0.0, sin(uTime * 1.3) * sin(uTime * 7.1)), 12.0);
  vec3 col = sky(rd);
  float tg = -1.0;
  if (rd.y < 0.0) {
    tg = -ro.y / rd.y;
    vec3 g = ro + rd * tg;
    vec3 gr = mix(vec3(0.055, 0.060, 0.025), vec3(0.20, 0.15, 0.055), fbm(vec3(g.xz * vec2(0.8, 2.6), 0.0)));
    gr += vec3(0.4, 0.25, 0.1) * 0.2;
    gr = mix(gr, vec3(0.55, 0.33, 0.16), 1.0 - exp(-tg * 0.012));
    col = mix(col, gr, 0.9);
  }
  vec3 acc = vec3(0.0); float accA = 0.0;
  float t = 14.0;
  float tmax = (rd.y < 0.0 && tg > 0.0) ? tg : 50.0;
  float step = (tmax - t) / 90.0;
  for (int i = 0; i < 90; i++) {
    vec3 p = ro + rd * t;
    float d = dens(p);
    if (d > 0.01) {
      float l = clamp(d - dens(p + vec3(-0.7, 0.35, 0.3)), 0.0, 1.0);
      vec3 c = mix(vec3(0.055, 0.060, 0.065), vec3(0.62, 0.42, 0.24), l * 1.3 + 0.12);
      c += vec3(0.55, 0.65, 1.0) * flash * smoothstep(9.0, 20.0, p.y);
      float al = d * 0.42 * (1.0 - accA);
      acc += c * al; accA += al;
    }
    t += step;
    if (t >= tmax) break;
  }
  return col * (1.0 - accA) + acc + vec3(flash * 0.12);
}
`);
