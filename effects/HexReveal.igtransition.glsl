// hexagons open one by one in a sweep, each with a glowing edge, to reveal the new photo
uniform float size; // = 9.0

float hash(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

// distance from a hexagon center, where 0.5 is the edge
float hexDistance(vec2 p) {
  p = abs(p);
  return max(dot(p, normalize(vec2(1.0, 1.7320508))), p.x);
}

vec4 transition(vec2 uv) {
  vec2 aspect = vec2(ratio, 1.0);
  vec2 p = uv * aspect * size;

  // the nearest hexagon center, from the two offset rectangular grids that make up a hex grid
  vec2 r = vec2(1.0, 1.7320508);
  vec2 a = mod(p, r) - r * 0.5;
  vec2 b = mod(p - r * 0.5, r) - r * 0.5;
  vec2 local = dot(a, a) < dot(b, b) ? a : b;
  vec2 cellUv = (p - local) / (aspect * size);

  // the sweep starts on the side the new photo comes from, with some randomness per hexagon
  float sweep = navigationDirection < 0.0 ? cellUv.x : 1.0 - cellUv.x;
  float order = clamp(sweep, 0.0, 1.0) * 0.7 + hash(p - local) * 0.3;
  float t = clamp((progress - order * 0.55) / 0.45, 0.0, 1.0);

  float dist = hexDistance(local);
  float opening = t * 0.53;
  if (dist >= opening) return getFromColor(uv);

  // a bright rim runs just inside the opening edge
  vec4 newColor = getToColor(uv);
  float rim = smoothstep(opening - 0.06, opening, dist) * (1.0 - step(1.0, t));
  newColor.rgb = mix(newColor.rgb, vec3(1.0, 0.95, 0.8) * max(newColor.a, rim), rim * 0.8);
  newColor.a = max(newColor.a, rim * 0.8);
  return newColor;
}
