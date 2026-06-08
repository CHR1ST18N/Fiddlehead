shader_type canvas_item;
uniform float fade : hint_range(0.0, 1.0) = 0.0;
void fragment() {
    COLOR = vec4(0.7,0.9,1, fade);
}