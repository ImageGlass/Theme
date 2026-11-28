// the old photo rushes toward you in a zoom blur and the new one lands in focus
uniform float strength; // = 0.4

const float PI = 3.14159265;

vec4 transition(vec2 uv) {
  float amount = sin(progress * PI) * strength;
  float blend = smoothstep(0.35, 0.65, progress);
  vec2 center = vec2(0.5);

  vec4 oldSum = vec4(0.0);
  vec4 newSum = vec4(0.0);
  for (int i = 0; i < 16; i++) {
    vec2 p = center + (uv - center) * (1.0 - amount * float(i) / 15.0);
    if (blend < 1.0) oldSum += getFromColor(p);
    if (blend > 0.0) newSum += getToColor(p);
  }

  return mix(oldSum, newSum, blend) / 16.0;
}
