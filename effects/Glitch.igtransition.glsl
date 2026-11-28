// digital glitch: sliced rows jump sideways and the color channels split apart
uniform float rows; // = 24.0

const float PI = 3.14159265;

float hash(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

vec4 sampleAt(vec2 p, float useNew) {
  return useNew > 0.5 ? getToColor(p) : getFromColor(p);
}

vec4 transition(vec2 uv) {
  float amount = sin(progress * PI);

  // the pattern jumps 12 times over the transition, and only some rows move
  float stage = floor(progress * 12.0);
  float row = floor(uv.y * rows);
  float isMoving = step(0.55, hash(vec2(row + 7.0, stage)));
  float jump = (hash(vec2(row, stage)) - 0.5) * 0.25 * isMoving * amount;

  // the switch flickers around the middle instead of happening on one frame
  float useNew = step(0.5 + (hash(vec2(stage, 3.0)) - 0.5) * 0.3, progress);

  vec2 p = uv + vec2(jump, 0.0);
  vec2 split = vec2(0.02 * amount, 0.0);
  vec4 red = sampleAt(p + split, useNew);
  vec4 green = sampleAt(p, useNew);
  vec4 blue = sampleAt(p - split, useNew);

  return vec4(red.r, green.g, blue.b, max(green.a, max(red.a, blue.a)));
}
