shader_type spatial;
render_mode unshaded;

void fragment() {
    vec2 p = vec2(UV.x - 0.5, UV.y * 2.05);
    float arch = length(vec2(abs(p.x) + 0.50, max(0.87 - p.y, 0.0)));
    if (arch > 1.0) {
        discard;
    }
    vec2 diamond = vec2(p.x + p.y, p.x - p.y) * 5.0;
    vec2 cell = floor(diamond);
    float tint = fract(sin(dot(cell, vec2(17.3, 31.1))) * 2831.0);
    vec3 glass = mix(vec3(0.025, 0.09, 0.31), vec3(0.08, 0.47, 0.57), tint);
    if (arch > 0.87 || p.y > 1.92) {
        glass = vec3(0.58, 0.08, 0.09);
    }
    if (abs(p.x) < 0.05 || abs(p.y - 0.88) < 0.05) {
        glass = vec3(1.0, 0.59, 0.18);
    }
    vec2 seam = abs(fract(diamond) - 0.5);
    if (max(seam.x, seam.y) > 0.47 || arch > 0.96 || p.y > 2.01) {
        glass = vec3(0.022, 0.016, 0.012);
    }
    ALBEDO = glass;
}
