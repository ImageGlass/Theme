// the old photo shatters into tiles that fly apart, spin and fall away
uniform float columns; // = 8.0

float hash(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

vec2 rotate(vec2 v, float angle) {
  float c = cos(angle);
  float s = sin(angle);
  return vec2(v.x * c - v.y * s, v.x * s + v.y * c);
}

vec4 transition(vec2 uv) {
  vec2 aspect = vec2(ratio, 1.0);
  vec2 grid = vec2(min(columns, 10.0), clamp(floor(columns / ratio + 0.5), 1.0, 8.0));

  // the new photo settles in behind the tiles
  vec2 center = vec2(0.5);
  vec4 result = getToColor(center + (uv - center) / mix(1.15, 1.0, progress));
  result *= min(1.0, progress * 8.0);

  // later tiles are drawn over earlier ones
  for (int j = 0; j < 8; j++) {
    for (int i = 0; i < 10; i++) {
      vec2 cell = vec2(float(i), float(j));
      if (cell.x < grid.x && cell.y < grid.y) {
        vec2 tileCenter = (cell + 0.5) / grid;
        float rnd = hash(cell + 1.7);
        float t = clamp(progress * 1.25 - rnd * 0.25, 0.0, 1.0);

        // each tile flies away from the center, tumbling, and falls
        vec2 away = (tileCenter - 0.5) * aspect;
        vec2 offset = away * t * 2.5 + vec2(0.0, -t * t * 0.8);
        float angle = (rnd - 0.5) * 10.0 * t;
        float scale = 1.0 - t * 0.5;

        // map the screen point back onto the tile as it was before it moved
        vec2 q = rotate((uv - tileCenter) * aspect - offset, -angle) / scale / aspect + tileCenter;
        if (floor(q * grid) == cell) {
          vec4 tile = getFromColor(q);
          tile.rgb *= 1.0 - t * 0.4;
          tile *= 1.0 - smoothstep(0.6, 1.0, t);
          result = tile + result * (1.0 - tile.a);
        }
      }
    }
  }

  return result;
}
