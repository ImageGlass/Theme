// a grid of circles grows out from the center until the new photo fills every gap
uniform float rows; // = 10.0

vec4 transition(vec2 uv) {
  vec2 aspect = vec2(ratio, 1.0);
  vec2 q = uv * aspect * rows;
  vec2 cell = floor(q);
  vec2 local = fract(q) - 0.5;

  // circles near the center start first
  vec2 cellCenter = (cell + 0.5) / rows;
  float fromCenter = length(cellCenter - aspect * 0.5) / length(aspect * 0.5);
  float t = clamp((progress - fromCenter * 0.5) / 0.5, 0.0, 1.0);

  // a radius of 0.75 covers the corners of the cell
  float radius = t * 0.75;
  float amount = 1.0 - smoothstep(radius - 0.03, radius, length(local));
  return mix(getFromColor(uv), getToColor(uv), amount);
}
