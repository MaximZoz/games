#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform float uDark;
uniform vec4 uTint;

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / max(uSize, vec2(1.0));
  vec2 p = uv - vec2(0.5);
  float r = length(p * vec2(1.15, 1.0));
  float pulse = 0.86 + 0.14 * sin(uTime * 6.2831853);
  float glow = smoothstep(0.62, 0.08, r) * pulse;
  float alpha = glow * mix(0.28, 0.18, step(0.5, uDark));
  vec3 color = mix(uTint.rgb, uTint.rgb * 0.82, step(0.5, uDark));
  fragColor = vec4(color * alpha, alpha);
}
