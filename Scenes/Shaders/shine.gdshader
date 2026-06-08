shader_type canvas_item;
render_mode blend_add;

uniform vec4 shine_color : source_color = vec4(1.0, 1.0, 0.5, 1.0);
uniform float max_strength : hint_range(0.0, 2.0) = 1.0;
uniform float radius_x : hint_range(0.1, 4.0) = 0.5;
uniform float radius_y : hint_range(0.1, 4.0) = 4.0;
uniform float edge_softness : hint_range(0.0, 3.0) = 1.5;
uniform float vertical_fade : hint_range(0.0, 1.0) = 0.5;
uniform float pulse_speed : hint_range(0.0, 10.0) = 1.0;
uniform float pulse_amplitude : hint_range(0.0, 1.0) = 0.2;

uniform float beam_count      : hint_range(1.0, 32.0) = 8.0;
uniform float beam_width      : hint_range(0.001, 1) = 0.15;
uniform float beam_intensity  : hint_range(0.0, 2.0) = 0.8;
uniform float beam_speed_rot  : hint_range(-5.0, 5.0) = 1.0;
uniform float beam_speed_flow : hint_range(0.0, 10.0) = 2.0;
uniform float beam_radial_falloff : hint_range(0.0, 4.0) = 1.5;

void fragment() {
    vec2 center = vec2(0.5, 0.0);
    vec2 p = UV - center;
    vec2 p_norm = p;
    p_norm.x /= radius_x;
    p_norm.y /= radius_y;

    float r = length(p_norm);
    float glow = smoothstep(1.0, 0.0, r);
    glow = pow(glow, edge_softness);

    float vfade = 1.0 - smoothstep(0.0, vertical_fade, UV.y);
    float base = glow * vfade;

    float pulse = 1.0 + sin(TIME * pulse_speed) * pulse_amplitude;
    float base_strength = clamp(base * pulse, 0.0, 1.0);

    float angle = atan(p.y, p.x);
    float dist  = length(p);

    float angle_norm = (angle / 3.14159265) * 0.5 + 0.5;
    float pattern = fract(angle_norm * beam_count);
    float beam_core = 1.0 - abs(pattern - 0.5) * 2.0;
    float beam = smoothstep(beam_width, 0.0, 1.0 - beam_core);

    float flow = sin(dist * beam_speed_flow - TIME * beam_speed_rot * 2.0);
    beam *= 0.7 + 0.3 * flow;

    float radial = exp(-dist * beam_radial_falloff);
    float vertical_mask = smoothstep(0.0, 1.0, UV.y);
    beam *= radial * vertical_mask;
    beam *= beam_intensity;

    float strength = clamp(base_strength + beam, 0.0, 1.0) * max_strength;

    COLOR = vec4(shine_color.rgb * strength, strength);
}
