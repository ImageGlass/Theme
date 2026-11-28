// a water drop ripples out from the center and washes in the new photo
uniform float amplitude; // = 0.03
uniform float frequency; // = 40.0

const float PI = 3.14159265;

// reflect coordinates past an edge back inside, and half a pixel in, so the distortion never samples empty space
vec2 mirror(vec2 p) {
  vec2 inset = 0.5 / resolution;
  return clamp(1.0 - abs(mod(p, 2.0) - 1.0), inset, 1.0 - inset);
}

vec4 transition(vec2 uv) {
  vec2 aspect = vec2(ratio, 1.0);
  vec2 d = (uv - 0.5) * aspect;
  float dist = length(d);

  // the wave front travels from just before the center to just past the corners
  float front = mix(-0.1, length(aspect) * 0.5 + 0.1, progress);
  float wave = sin((dist - front) * frequency) * amplitude * sin(progress * PI);
  wave *= exp(-abs(dist - front) * 6.0);

  vec2 dir = dist > 0.0 ? d / dist : vec2(0.0);
  vec2 p = mirror(uv + dir / aspect * wave);

  float amount = 1.0 - smoothstep(front - 0.05, front + 0.05, dist);
  return mix(getFromColor(p), getToColor(p), amount);
}
