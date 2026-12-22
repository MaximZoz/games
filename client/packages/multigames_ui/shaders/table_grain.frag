#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uDark;
uniform vec4 uTint;

out vec4 fragColor;

float hash(vec2 p) {
  return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void main() {
  vec2 uv = FlutterFragCoord().xy / max(uSize, vec2(1.0));
  vec2 cell = floor(FlutterFragCoord().xy);
  float n = hash(cell);
  float stripe = 0.5 + 0.5 * sin((uv.x + uv.y) * 42.0);
  float grain = mix(n, stripe, 0.35);
  float alpha = mix(0.045, 0.07, step(0.5, uDark)) * grain;
  vec3 color = mix(uTint.rgb, uTint.rgb * 0.55, step(0.5, uDark));
  fragColor = vec4(color * alpha, alpha);
}
