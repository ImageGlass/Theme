// the old photo burns away with glowing edges to reveal the new one
uniform float edgeWidth; // = 0.1
uniform float scale; // = 4.0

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

// 5 octaves of noise, scaled back to 0-1
float fbm(vec2 p) {
  float value = 0.0;
  float amplitude = 0.5;
  for (int i = 0; i < 5; i++) {
    value += amplitude * noise(p);
    p *= 2.0;
    amplitude *= 0.5;
  }
  return value / 0.96875;
}

vec4 transition(vec2 uv) {
  float n = fbm(uv * vec2(ratio, 1.0) * scale);
  float edge = n - (progress * (1.0 + edgeWidth * 2.0) - edgeWidth);
  if (edge < 0.0) return getToColor(uv);

  vec4 oldColor = getFromColor(uv);
  if (edge >= edgeWidth) return oldColor;

  // a flame at the burning line, then charred paper fading back to the photo
  float k = edge / edgeWidth;
  if (k < 0.4) {
    vec3 flame = mix(vec3(1.0, 0.95, 0.6), vec3(0.95, 0.35, 0.0), k / 0.4);
    return vec4(flame, 1.0);
  }

  vec4 charred = vec4(oldColor.rgb * 0.2, oldColor.a);
  return mix(charred, oldColor, (k - 0.4) / 0.6);
}
