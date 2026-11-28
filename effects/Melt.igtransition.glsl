// the old photo melts and drips down the screen, uncovering the new one
uniform float drips; // = 14.0

float hash(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

float noise(float x) {
  float i = floor(x);
  float f = fract(x);
  return mix(hash(vec2(i, 3.1)), hash(vec2(i + 1.0, 3.1)), f * f * (3.0 - 2.0 * f));
}

vec4 transition(vec2 uv) {
  // every column melts at its own speed, with finer drips riding on the broad ones
  float speed = 0.7 * noise(uv.x * drips) + 0.3 * noise(uv.x * drips * 4.0 + 17.0);
  float offset = progress * progress * mix(1.2, 2.4, speed);

  // melting paint wobbles a little sideways
  float wobble = sin(uv.y * 40.0 + progress * 12.0) * 0.004 * progress;
  vec2 p = vec2(uv.x + wobble, uv.y + offset);

  vec4 back = getToColor(uv);
  back.rgb *= mix(0.5, 1.0, progress);
  back *= min(1.0, progress * 8.0);

  if (p.y > 1.0) return back;

  vec4 paint = getFromColor(p);

  // the stretched paint darkens toward its dripping edge
  float edge = smoothstep(0.0, 0.25, 1.0 - p.y);
  paint.rgb *= mix(1.0, mix(0.55, 1.0, edge), min(1.0, progress * 4.0));

  return paint + back * (1.0 - paint.a);
}
