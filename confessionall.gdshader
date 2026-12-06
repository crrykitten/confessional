shader_type spatial;

uniform vec3 wood_dark : source_color = vec3(0.045, 0.018, 0.009);
uniform vec3 wood_light : source_color = vec3(0.22, 0.085, 0.035);

varying vec3 world_position;

float random_value(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);

    return mix(
        mix(random_value(i), random_value(i + vec2(1.0, 0.0)), f.x),
        mix(random_value(i + vec2(0.0, 1.0)),
            random_value(i + vec2(1.0, 1.0)), f.x),
        f.y
    );
}

void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    // Keep the grain vertical and continuous across the front wall panels.
    vec2 surface = vec2(world_position.x + world_position.z, world_position.y);
    float warp = noise(surface * vec2(3.0, 1.4));
    float across_grain = surface.x + (warp - 0.5) * 0.08;
    float broad_grain = noise(vec2(across_grain * 29.0, surface.y * 2.0));
    float fine_grain = noise(vec2(across_grain * 150.0, surface.y * 8.0));
    float tone = smoothstep(0.15, 0.85, mix(broad_grain, fine_grain, 0.3));

    ALBEDO = mix(wood_dark, wood_light, tone);
    ROUGHNESS = mix(0.86, 0.65, tone);
}
