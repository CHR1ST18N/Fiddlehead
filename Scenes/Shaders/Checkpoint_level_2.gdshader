shader_type canvas_item;
render_mode blend_add, unshaded;

uniform vec4 light_color : source_color = vec4(1.0, 0.95, 0.7, 0.5);
uniform float radius : hint_range(0.0, 1.5) = 0.4;
uniform vec2 center = vec2(0.5, 0.5);
uniform float speed : hint_range(0.1, 10.0) = 1.0;

void fragment() {
    float t = TIME * speed;
    float softness = 0.5 + (sin(t) * 0.5 + 0.5) * 0.5;

    vec2 uv = UV;
    float dist = distance(uv, center);
    float intensity = 1.0 - smoothstep(radius - softness, radius, dist);
    intensity = max(intensity, 0.0);

    COLOR = vec4(light_color.rgb * intensity, light_color.a * intensity);
}