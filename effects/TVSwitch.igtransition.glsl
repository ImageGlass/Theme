// an old CRT switches off into a glowing line and dot, then switches on to the new photo
const float PI = 3.14159265;

// t = 0 is the full picture, t = 1 is a single glowing dot
vec4 crt(vec2 uv, float t, float useNew) {
  float scaleY = mix(1.0, 0.015, smoothstep(0.0, 0.6, t));
  float scaleX = mix(1.0, 0.01, smoothstep(0.55, 1.0, t));
  vec2 p = (uv - 0.5) / vec2(scaleX, scaleY) + 0.5;
  if (p.x < 0.0 || p.x > 1.0 || p.y < 0.0 || p.y > 1.0) return vec4(0.0);

  vec4 color = useNew > 0.5 ? getToColor(p) : getFromColor(p);

  // the collapsing picture burns white, like the phosphor of an old tube
  float glow = smoothstep(0.25, 0.9, t);
  color.rgb = mix(color.rgb, vec3(color.a), glow);
  return color;
}

vec4 transition(vec2 uv) {
  if (progress < 0.5) return crt(uv, progress * 2.0, 0.0);

  return crt(uv, (1.0 - progress) * 2.0, 1.0);
}
