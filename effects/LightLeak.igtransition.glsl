// a warm burst of light floods the frame like burning film, and fades out on the new photo
uniform float intensity; // = 1.1

const float PI = 3.14159265;

float hash(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
             mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
  float value = 0.0;
  float amplitude = 0.5;
  for (int i = 0; i < 4; i++) {
    value += amplitude * noise(p);
    p *= 2.0;
    amplitude *= 0.5;
  }
  return value / 0.9375;
}

vec4 transition(vec2 uv) {
  float amount = max(0.0, sin(progress * PI));
  vec4 base = mix(getFromColor(uv), getToColor(uv), smoothstep(0.4, 0.6, progress));

  // drifting blobs of light that swell as the burst peaks, strongest from one corner
  float n = fbm(uv * vec2(ratio, 1.0) * 2.0 + vec2(progress * 2.5, progress));
  float corner = 1.0 - length(uv - vec2(1.0, 0.0)) * 0.6;
  float shape = smoothstep(0.45, 0.95, n + corner * 0.4 + amount * 0.6 - 0.7);
  vec3 light = mix(vec3(1.0, 0.3, 0.05), vec3(1.0, 0.92, 0.7), shape) * shape * amount * intensity;
  light = min(light, vec3(1.0));

  // screen blend, which stays valid on premultiplied pixels
  float lightAlpha = max(light.r, max(light.g, light.b));
  return vec4(base.rgb + light - base.rgb * light, base.a + lightAlpha - base.a * lightAlpha);
}
