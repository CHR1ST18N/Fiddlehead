shader_type canvas_item;

uniform vec4 fog_color : source_color = vec4(0.8, 0.8, 0.8, 1.0);
uniform float max_alpha : hint_range(0.0, 1.0) = 0.8;
uniform float start_height : hint_range(0.0, 1.0) = 0.1;
uniform float noise_scale : hint_range(0.1, 20.0) = 3.0;
uniform vec2 scroll_speed = vec2(0.2, -0.05);
uniform float noise_intensity : hint_range(0.0, 2.0) = 1.0;




float trig_noise(vec2 p) {
    float v = 0.0;
    v += sin(p.x) + sin(p.y);
    v += sin(p.x + p.y);
    v += sin(p.x * 2.3 + p.y * 1.7);
    v += sin(p.x * -1.7 + p.y * 2.9);
	v += sin(p.x * -5.7 + p.y);

    v /= 6.0;
    return 0.5 + 0.5 * v;
}


void fragment() {
    vec2 uv = UV;

    float vertical_factor = smoothstep(start_height, 1.0, uv.y);

    vec2 p = uv * noise_scale + scroll_speed * TIME;
    float n = trig_noise(p);
    float noise_factor = mix(1.0, n, noise_intensity);
    float fog_amount = clamp(vertical_factor * noise_factor, 0.0, 1.0);
    float alpha = fog_amount * max_alpha;
    COLOR = vec4(fog_color.rgb, alpha);
}
