// the old photo spirals into a black hole, and the new one bursts back out of it
uniform float spin; // = 7.0

const float PI = 3.14159265;

vec2 rotate(vec2 v, float angle) {
  float c = cos(angle);
  float s = sin(angle);
  return vec2(v.x * c - v.y * s, v.x * s + v.y * c);
}

// t = 0 is the photo untouched, t = 1 is the photo swallowed whole
vec4 pull(vec2 uv, float t, float useNew, float direction) {
  vec2 aspect = vec2(ratio, 1.0);
  vec2 d = (uv - 0.5) * aspect;
  float r = length(d);
  float maxR = length(aspect) * 0.5;

  // the pull accelerates and twists the inner part hardest
  float k = t * t;
  float angle = spin * k * (1.0 - min(r / maxR, 1.0)) * direction;
  vec2 p = rotate(d / max(1.0 - k, 0.001), angle) / aspect + 0.5;
  if (p.x < 0.0 || p.x > 1.0 || p.y < 0.0 || p.y > 1.0) return vec4(0.0);

  vec4 color = useNew > 0.5 ? getToColor(p) : getFromColor(p);

  // light near the event horizon dims and turns warm
  float horizon = smoothstep(0.0, 0.25, r / maxR);
  color.rgb *= mix(1.0, horizon, k);
  color.rgb += vec3(1.0, 0.45, 0.1) * color.a * k * (1.0 - horizon) * 0.6;
  return color;
}

vec4 transition(vec2 uv) {
  if (progress < 0.5) return pull(uv, progress * 2.0, 0.0, navigationDirection);

  return pull(uv, (1.0 - progress) * 2.0, 1.0, -navigationDirection);
}
