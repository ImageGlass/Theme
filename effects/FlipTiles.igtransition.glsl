// a grid of tiles flips over one by one, sweeping in from the navigation side
uniform float columns; // = 8.0

const float PI = 3.14159265;

vec4 transition(vec2 uv) {
  vec2 grid = vec2(columns, max(1.0, floor(columns / ratio + 0.5)));
  vec2 cell = floor(uv * grid);
  vec2 local = fract(uv * grid);

  // the tiles on the side the new photo comes from flip first, top row first
  float lead = navigationDirection < 0.0 ? cell.x : grid.x - 1.0 - cell.x;
  float order = (lead + grid.y - 1.0 - cell.y) / max(1.0, grid.x + grid.y - 2.0);
  float t = clamp((progress - order * 0.5) / 0.5, 0.0, 1.0);

  // a tile narrows to an edge, then widens again showing its back
  float width = abs(cos(t * PI));
  float x = (local.x - 0.5) / max(width, 0.0001) + 0.5;
  if (x < 0.0 || x > 1.0) return vec4(0.0);

  vec2 tileUv = (cell + vec2(x, local.y)) / grid;
  vec4 color = t < 0.5 ? getFromColor(tileUv) : getToColor(tileUv);
  color.rgb *= mix(0.5, 1.0, width);
  return color;
}
