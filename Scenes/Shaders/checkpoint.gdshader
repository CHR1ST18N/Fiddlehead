shader_type canvas_item;

const int CIRCLE_COUNT = 20;

uniform bool spawn_enabled = true;
uniform float fade_start = 5.0;
uniform float fade_duration : hint_range(0.1, 10.0) = 3.0;

float rand(vec2 co) {
    return fract(sin(dot(co.xy, vec2(12.9898,78.233)))* 43758.5453);
}

float soft_circle(vec2 uv, vec2 center, float radius) {
    float d = length(uv - center);
    return smoothstep(radius, radius - 0.05, d);
}

void fragment() {
    vec2 uv = UV;
    float glow = 0.0;

    float t_global = TIME;
    float fade_phase = spawn_enabled ? 0.0 : clamp((t_global - fade_start) / fade_duration, 0.0, 1.0);
    float alive_fraction = 0.5 - fade_phase;

    for (int i = 0; i < CIRCLE_COUNT; i++) {
        float id = float(i);
        float id_norm = (id + 0.5) / float(CIRCLE_COUNT);
        float alive = step(id_norm, alive_fraction);

        if (alive <= 0.0) {
            continue;
        }

        float base_seed = -2.*id;

        float speed = mix(0.05, 0.2, rand(vec2(base_seed, 0.1)));
        float angle = mix(radians(-45.0), radians(45.0), rand(vec2(base_seed, 0.2)));
        float radius = mix(0.04, 0.08, rand(vec2(base_seed, 0.3)));

        vec2 start = vec2(
            rand(vec2(base_seed, 0.4)),
            1.0
        );

        vec2 dir = vec2(sin(angle), -cos(angle));
        float t = mod(TIME * speed + id * 0.1, 1.0);
        vec2 pos = start + dir * t;
        if (pos.x > 0.9 ||  pos.x < 0.1 ||  pos.y < 0.1){
            alive = 0.;
        }
        glow += soft_circle(uv, pos, radius) * alive;
    }

    glow = clamp(glow, 0.0, 1.0);
    COLOR = vec4(vec3(1.0), glow);
}