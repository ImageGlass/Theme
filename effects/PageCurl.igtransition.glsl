// the old photo curls up like a turning page, showing its paper back, and lands on the other side
uniform float radius; // = 0.12

const float PI = 3.14159265;

vec4 transition(vec2 uv) {
  // work as if the page always turns from the right edge, and mirror for the other direction
  bool isMirrored = navigationDirection < 0.0;
  float x = isMirrored ? 1.0 - uv.x : uv.x;

  // the fold line travels from the right edge until the whole page has rolled past the left edge
  float fold = mix(1.0, -radius - 0.01, progress);
  float d = x - fold;

  // the page is the old photo; u is where on the page (in x) this screen point shows
  float u = -1.0;
  float shade = 1.0;
  bool isBack = false;

  // 1. the part of the page that rolled over the top, lying flat and face down
  float topU = fold + PI * radius - d;
  if (d <= 0.0 && topU <= 1.0) {
    u = topU;
    isBack = true;
    shade = 0.85;
  }
  // 2. the back half of the cylinder, also face down
  else if (d >= 0.0 && d <= radius && fold + radius * (PI - asin(d / radius)) <= 1.0) {
    float angle = PI - asin(d / radius);
    u = fold + radius * angle;
    isBack = true;
    shade = mix(0.55, 0.85, -cos(angle));
  }
  // 3. the front half of the cylinder, still face up
  else if (d >= 0.0 && d <= radius) {
    float angle = asin(d / radius);
    u = fold + radius * angle;
    shade = mix(1.0, 0.6, sin(angle));
  }
  // 4. the page still lying flat
  else if (d < 0.0) {
    u = x;
  }

  vec4 newColor = getToColor(uv);

  // the curl casts a soft shadow on the new photo just past it
  float shadowDist = x - (fold + radius);
  newColor.rgb *= 1.0 - 0.5 * exp(-max(shadowDist, 0.0) * 25.0) * step(0.0, shadowDist) * sin(progress * PI);

  if (u < 0.0 || u > 1.0) return newColor;

  vec2 pageUv = vec2(isMirrored ? 1.0 - u : u, uv.y);
  vec4 page = getFromColor(pageUv);

  // the back of the paper is pale, with the photo faintly showing through
  if (isBack) page = vec4(mix(vec3(0.95) * page.a, page.rgb, 0.25), page.a);
  page.rgb *= shade;

  return page + newColor * (1.0 - page.a);
}
