#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uPhase;
uniform vec3 uBase;
uniform vec3 uCool;
uniform vec3 uWarm;
uniform vec3 uTint;
uniform float uStrength;

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  float wave = sin(4.0 * uv.x + 2.5 * uv.y + uPhase);
  float fold = uv.x + .24 * wave + .11 * sin(5.8 * uv.y - uPhase);
  float stream = .5 + .5 * sin(5.2 * fold - 3.1 * uv.y + uPhase);
  float shift = .5 + .5 * cos(4.0 * uv.x + 5.0 * uv.y - 2.0 * uPhase);
  vec3 movingColor = mix(mix(uCool, uWarm, stream), uTint, .24 + .43 * shift);
  float envelope = smoothstep(.08, .25, uv.y) * (1.0 - smoothstep(.36, 1.0, uv.y));
  float weight = envelope * (.65 + .35 * stream) * uStrength;
  fragColor = vec4(mix(uBase, movingColor, weight), 1.0);
}
