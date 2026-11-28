// the old photo spins away into the distance while the new one comes forward
uniform float turns; // = 1.0

const float PI = 3.14159265;

vec2 rotate(vec2 v, float angle) {
  float c = cos(angle);
  float s = sin(angle);
  return vec2(v.x * c - v.y * s, v.x * s + v.y * c);
}

vec4 transition(vec2 uv) {
  vec2 aspect = vec2(ratio, 1.0);
  vec2 d = (uv - 0.5) * aspect;

  // the new photo comes forward from smaller, fading in
  vec4 newColor = getToColor(d / mix(0.6, 1.0, progress) / aspect + 0.5);
  newColor *= smoothstep(0.0, 0.6, progress);

  // the old photo shrinks away while turning
  float scale = max(1.0 - progress, 0.001);
  vec2 p = rotate(d, -progress * turns * 2.0 * PI * navigationDirection) / scale / aspect + 0.5;
  vec4 oldColor = vec4(0.0);
  if (p.x >= 0.0 && p.x <= 1.0 && p.y >= 0.0 && p.y <= 1.0) oldColor = getFromColor(p);
  oldColor *= 1.0 - smoothstep(0.5, 1.0, progress);

  return oldColor + newColor * (1.0 - oldColor.a);
}
