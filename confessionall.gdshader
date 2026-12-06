shader_type spatial;

uniform vec3 wood_dark : source_color = vec3(0.045, 0.018, 0.009);
uniform vec3 wood_light : source_color = vec3(0.22, 0.085, 0.035);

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
