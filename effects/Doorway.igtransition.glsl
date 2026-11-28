// the old photo swings open like double doors while the new one comes forward
uniform float depth; // = 0.6

const float PI = 3.14159265;

// the door texture x (0 at the hinge, 1 at the free edge) under the screen point s, or -1 past the door
float doorU(float s, float angle) {
  float denom = cos(angle) - depth * s * sin(angle);
  if (denom <= 0.0) return -1.0;

  float u = s / denom;
  return u <= 1.0 ? u : -1.0;
}

vec4 transition(vec2 uv) {
  float angle = progress * PI * 0.5;

  // the new photo waits behind the doors, a little smaller and darker
  vec2 center = vec2(0.5);
  vec4 back = getToColor(center + (uv - center) / mix(0.8, 1.0, progress));
  back.rgb *= mix(0.4, 1.0, progress);
  back *= min(1.0, progress * 8.0);

  // each door covers half of the viewer and swings away from you around its outer edge
  bool isLeft = uv.x < 0.5;
  float s = isLeft ? uv.x * 2.0 : (1.0 - uv.x) * 2.0;
  float u = doorU(s, angle);
  if (u < 0.0) return back;

  // the far edge of a door looks shorter
  float y = (uv.y - 0.5) * (1.0 + depth * u * sin(angle)) + 0.5;
  vec4 door = getFromColor(vec2(isLeft ? u * 0.5 : 1.0 - u * 0.5, y));
  door.rgb *= 1.0 - 0.6 * sin(angle) * u;

  return door + back * (1.0 - door.a);
}
