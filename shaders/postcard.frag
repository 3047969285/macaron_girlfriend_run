#include <flutter/runtime_effect.glsl>

uniform vec2 corner;
uniform vec2 stepUV;
uniform vec2 texel;
uniform float development;
uniform sampler2D scene;
out vec4 fragColor;

// 在原画的像素尺度上恢复边缘。限制亮暗差，避免树枝、灯光周边出现白边。
void main() {
  vec2 uv = corner + FlutterFragCoord().xy * stepUV;
  vec3 center = texture(scene, uv).rgb;
  vec3 around = (
    texture(scene, uv + vec2(texel.x, 0.0)).rgb +
    texture(scene, uv - vec2(texel.x, 0.0)).rgb +
    texture(scene, uv + vec2(0.0, texel.y)).rgb +
    texture(scene, uv - vec2(0.0, texel.y)).rgb
  ) * 0.25;
  vec3 detail = clamp((center - around) * 0.82, vec3(-0.052), vec3(0.052));
  // 收集时模拟照片显影，保留背光细节，不做全屏闪白。
  vec3 c = center + detail;
  float luma = dot(c, vec3(0.2126, 0.7152, 0.0722));
  c = mix(vec3(luma), c, 0.84 + 0.19 * development);
  c *= mix(vec3(0.955, 0.977, 1.0), vec3(1.03, 1.01, 0.985), development);
  fragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
}
