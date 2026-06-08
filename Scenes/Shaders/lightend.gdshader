shader_type canvas_item;

uniform vec4 light_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec2 center = vec2(0.5, 0.0);
uniform float radius = 0.5;
uniform float edge_softness = 0.5;
uniform float intensity = 1.4;
uniform float collect = 0.0;
uniform bool white_mode = false;

void fragment() {
    float d = distance(UV, center);
    float ring = 1.0 - smoothstep(radius - edge_softness, radius + edge_softness, d);
    ring = pow(clamp(ring, 0.0, 1.0), 1.6) * intensity;

    float a_ring = clamp(ring, 0.0, 1.0);
    float a_collect = clamp(collect, 0.0, 1.0);

    vec4 ring_col = vec4(light_color.rgb * ring, a_ring);
    vec4 collect_col = vec4(1.0, 1.0, 1.0, a_collect);

    vec4 outc = mix(ring_col, collect_col, a_collect);
    outc = mix(outc, vec4(1.0), float(white_mode));

    COLOR = outc;
} 