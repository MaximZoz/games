#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform float uDark;
uniform vec4 uTint;

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / max(uSize, vec2(1.0));
  float travel = fract(uTime);
  float band = uv.x * 0.82 + uv.y * 0.28;
  float dist = abs(band - mix(-0.25, 1.35, travel));
  float shine = smoothstep(0.20, 0.0, dist);
  float edge = smoothstep(0.0, 0.10, uv.x) * smoothstep(0.0, 0.10, 1.0 - uv.x);
  float alpha = shine * edge * mix(0.22, 0.12, step(0.5, uDark));
  vec3 light = mix(uTint.rgb, uTint.rgb * 0.85, step(0.5, uDark));
  // Flutter ждёт премультиплицированный цвет, иначе белый RGB закрывает подпись.
  fragColor = vec4(light * alpha, alpha);
}
