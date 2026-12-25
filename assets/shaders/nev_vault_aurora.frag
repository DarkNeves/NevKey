#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform vec3 uBase;
uniform vec3 uNear;
uniform vec3 uMiddle;
uniform vec3 uFar;
uniform float uStrength;
uniform vec4 uAnchors;
uniform vec2 uLastAnchor;
uniform vec2 uBend;

out vec4 fragColor;

float weight(vec2 point, vec2 anchor, vec2 spread) {
  vec2 delta = (point - anchor) * spread;
  return 1.0 - smoothstep(.025, 1.45, dot(delta, delta));
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  vec2 folded = uv + vec2(
    uBend.x * (uv.y - .5) * (1.0 + uv.x),
    uBend.y * (uv.x - .5) * (1.0 + uv.y)
  );
  vec2 crossed = uv + vec2(
    -.15 * (uv.y - .5) * uv.y,
    .19 * (uv.x - .5) * uv.x
  );
  float nearField = .12 + weight(folded, uAnchors.xy, vec2(1.28, 1.05));
  float middleField = .16 + weight(crossed, uAnchors.zw, vec2(1.10, 1.24));
  float farField = .10 + weight(mix(folded, crossed, .44), uLastAnchor, vec2(1.14, 1.18));
  float coverage = nearField + middleField + farField;
  vec3 mesh = (uNear * nearField + uMiddle * middleField + uFar * farField) / coverage;
  float strength = uStrength * (.56 + .44 * smoothstep(.55, 2.45, coverage));
  fragColor = vec4(mix(uBase, mesh, strength), 1.0);
}
