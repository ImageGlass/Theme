// the new photo rains down column by column behind glowing green code heads
uniform float columns; // = 40.0
uniform float rows; // = 30.0

const float PI = 3.14159265;

float hash(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

vec4 transition(vec2 uv) {
  float column = floor(uv.x * columns);
  float delay = hash(vec2(column, 1.0)) * 0.4;

  // the head falls from the top edge to past the bottom one, stepping one character row at a time
  float head = max(0.0, (progress - delay) / 0.6) * 1.3;
  float fromTop = floor((1.0 - uv.y) * rows) / rows;

  if (fromTop >= head) {
    vec4 oldColor = getFromColor(uv);

    // the column about to change flickers green
    float flicker = step(0.7, hash(vec2(column, floor(progress * 30.0)))) * step(0.0, progress - delay);
    oldColor.rgb += vec3(0.0, 0.25, 0.08) * oldColor.a * flicker * sin(progress * PI);
    return oldColor;
  }

  // a bright head and a fading green trail above it
  vec4 newColor = getToColor(uv);
  float trail = exp(-(head - fromTop) * 12.0) * sin(progress * PI);
  float glyph = step(0.35, hash(vec2(column, floor(fromTop * rows) + floor(progress * 20.0))));
  newColor.rgb = mix(newColor.rgb, vec3(0.55, 1.0, 0.6) * newColor.a, trail * glyph);
  return newColor;
}
