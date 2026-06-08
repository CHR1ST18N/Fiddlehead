shader_type canvas_item;

uniform float alfa : hint_range(0, 1.0) = 0.0;
uniform float whiteness : hint_range(0.0, 1.0) = 0.0;

uniform bool use_cut = false;
uniform float cut_level : hint_range(0.0, 1.0) = 0.0;
uniform float cut_softness : hint_range(0.0, 0.2) = 0.0;

void fragment() {
    float a = 1.;
    vec4 tex = COLOR;
    vec2 uv = UV;
    vec3 col = mix(tex.rgb, vec3(1.0), whiteness);

    if (tex.a > 0.1){
        if (uv.y > 1. - alfa){
            a = 0.;
        }
    }
    else{
        a = tex.a;
    }

    if (use_cut) {
        float edge = 1.0 - cut_level;
        float m = 1.0;

        if (cut_softness <= 0.0) {
            m = step(uv.y, edge);
        } else {
            m = 1.0 - smoothstep(edge - cut_softness, edge + cut_softness, uv.y);
        }

        a *= m;
    }

    COLOR = vec4(col, a);
}
