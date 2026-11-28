// the photos twist into a whirlpool and unwind as the new one
uniform float strength; // = 9.0

const float PI = 3.14159265;

// reflect coordinates past an edge back inside, and half a pixel in, so the distortion never samples empty space
vec2 mirror(vec2 p) {
  vec2 inset = 0.5 / resolution;
  return clamp(1.0 - abs(mod(p, 2.0) - 1.0), inset, 1.0 - inset);
}

vec4 transition(vec2 uv) {
  vec2 aspect = vec2(ratio, 1.0);
  vec2 d = (uv - 0.5) * aspect;
  float falloff = max(0.0, 1.0 - length(d) / (length(aspect) * 0.5));

  float angle = strength * sin(progress * PI) * falloff * falloff * navigationDirection;
  float c = cos(angle);
  float s = sin(angle);
  vec2 p = mirror(vec2(d.x * c - d.y * s, d.x * s + d.y * c) / aspect + 0.5);

  return mix(getFromColor(p), getToColor(p), smoothstep(0.3, 0.7, progress));
}
