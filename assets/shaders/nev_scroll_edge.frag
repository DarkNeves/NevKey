#include <flutter/runtime_effect.glsl>

uniform vec2 u_size;
uniform float u_bottom;
uniform sampler2D u_input;
out vec4 frag_color;

void main() {
  vec2 uv = FlutterFragCoord().xy / u_size;
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  float distance_to_content = mix(1.0 - uv.y, uv.y, u_bottom);
  float radius = smoothstep(0.03, 0.92, distance_to_content) * 10.0;
  vec2 d = vec2(radius) / u_size;
  frag_color = texture(u_input, uv) * .28
      + texture(u_input, uv + d * vec2(1, 0)) * .12
      + texture(u_input, uv - d * vec2(1, 0)) * .12
      + texture(u_input, uv + d * vec2(0, 1)) * .12
      + texture(u_input, uv - d * vec2(0, 1)) * .12
      + texture(u_input, uv + d * vec2(1, 1)) * .06
      + texture(u_input, uv - d * vec2(1, 1)) * .06
      + texture(u_input, uv + d * vec2(-1, 1)) * .06
      + texture(u_input, uv + d * vec2(1, -1)) * .06;
}
