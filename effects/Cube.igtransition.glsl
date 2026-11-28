// a 3D cube turns to bring the new photo in from the side
uniform float perspective; // = 2.2
uniform float unzoom; // = 0.35

const float PI = 3.14159265;

vec3 rotateY(vec3 v, float angle) {
  float c = cos(angle);
  float s = sin(angle);
  return vec3(v.x * c + v.z * s, v.y, -v.x * s + v.z * c);
}

// the face uv in xy and the ray distance in z, which is negative when the ray misses the face
vec3 hitFace(vec3 origin, vec3 ray, float angle) {
  vec3 center = vec3(0.0, 0.0, 0.5);
  vec3 normal = rotateY(vec3(0.0, 0.0, -1.0), angle);
  float facing = dot(ray, normal);
  if (facing >= 0.0) return vec3(0.0, 0.0, -1.0);

  float dist = dot(center + normal * 0.5 - origin, normal) / facing;
  vec3 local = rotateY(origin + ray * dist - center, -angle);
  vec2 faceUv = local.xy + 0.5;
  if (faceUv.x < 0.0 || faceUv.x > 1.0 || faceUv.y < 0.0 || faceUv.y > 1.0) return vec3(0.0, 0.0, -1.0);

  return vec3(faceUv, dist);
}

vec4 transition(vec2 uv) {
  float zoom = 1.0 + unzoom * sin(progress * PI);
  vec3 origin = vec3(0.0, 0.0, -perspective);
  vec3 ray = vec3((uv - 0.5) * zoom, perspective);

  float fromAngle = navigationDirection * progress * PI * 0.5;
  float toAngle = fromAngle - navigationDirection * PI * 0.5;

  vec3 fromHit = hitFace(origin, ray, fromAngle);
  if (fromHit.z > 0.0) {
    vec4 color = getFromColor(fromHit.xy);
    color.rgb *= mix(0.45, 1.0, cos(fromAngle));
    return color;
  }

  vec3 toHit = hitFace(origin, ray, toAngle);
  if (toHit.z > 0.0) {
    vec4 color = getToColor(toHit.xy);
    color.rgb *= mix(0.45, 1.0, cos(toAngle));
    return color;
  }

  return vec4(0.0);
}
