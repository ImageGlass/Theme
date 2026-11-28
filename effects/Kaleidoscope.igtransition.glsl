// the photos fold into a spinning kaleidoscope and unfold as the new one
uniform float segments; // = 6.0

const float PI = 3.14159265;

vec4 transition(vec2 uv) {
  vec2 aspect = vec2(ratio, 1.0);
  vec2 d = (uv - 0.5) * aspect;
  float radius = length(d);

  // mirror every wedge onto the first one, while the whole pattern spins
  float wedge = 2.0 * PI / segments;
  float angle = atan(d.y, d.x) + progress * PI * navigationDirection;
  float folded = abs(mod(angle, wedge) - wedge * 0.5);
  vec2 k = vec2(cos(folded), sin(folded)) * radius / aspect + 0.5;

  vec4 plain = mix(getFromColor(uv), getToColor(uv), progress);
  vec4 mirrored = mix(getFromColor(k), getToColor(k), smoothstep(0.3, 0.7, progress));
  return mix(plain, mirrored, smoothstep(0.0, 1.0, sin(progress * PI)));
}
