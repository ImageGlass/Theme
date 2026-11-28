// the photo breaks into big pixels and resolves into the new one
uniform float maxBlockSize; // = 48.0

const float PI = 3.14159265;

vec4 transition(vec2 uv) {
  float amount = sin(progress * PI);
  vec2 p = uv;

  // block size in logical pixels, square whatever the viewer shape
  if (amount > 0.001) {
    vec2 cell = (1.0 + amount * amount * maxBlockSize) / resolution;
    p = (floor(uv / cell) + 0.5) * cell;
  }

  return mix(getFromColor(p), getToColor(p), smoothstep(0.4, 0.6, progress));
}
