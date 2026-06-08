shader_type canvas_item;

//i firstly made shader thats is on the color rect behind, wrote cool comments for you there.
// but then i saw that i needed to make a shader i can use in a game so you see an ending of our game now. u_u
uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 u_pixel_size = vec2(0.0005208333, 0.0009259259);
uniform float u_phase : hint_range(0.56, 1.0, 0.001) = 0.56;
uniform float u_white_rise_end  : hint_range(0.05, 0.95, 0.001) = 0.95;
uniform float u_white_hold_end  : hint_range(0.05, 0.99, 0.001) = 0.55;
uniform float u_white_clear_end : hint_range(0.05, 1.00, 0.001) = 1.;
uniform vec3 u_white_color  : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 u_white_yellow : source_color = vec3(1.0, 0.985, 0.84);
uniform float u_exposure_rise : hint_range(0.0, 18.0, 0.01) = 18.;
uniform float u_desat_amount  : hint_range(0.0, 1.0, 0.001) = 0.65;
uniform float u_contrast_drop : hint_range(0.0, 1.0, 0.001) = 1.;
uniform float u_bloom_strength : hint_range(0.0, 10.0, 0.01) = 1.0;
uniform float u_bloom_radius_px : hint_range(0.5, 24.0, 0.1) = 5.5;
uniform vec2  u_sun_uv = vec2(0.5, 0.55);
uniform float u_radius_start : hint_range(0.01, 0.60, 0.001) = 0.15;
uniform float u_radius_end   : hint_range(0.02, 0.60, 0.001) = 0.08;
uniform float u_inner_ratio : hint_range(0.10, 0.98, 0.001) = 0.78;
uniform float u_core_softness : hint_range(0.001, 0.50, 0.001) = 0.20;
uniform float u_edge_softness : hint_range(0.001, 1.00, 0.001) = 0.40;
uniform float u_ring_width : hint_range(0.001, 0.50, 0.001) = 0.375;
uniform float u_ring_soft  : hint_range(0.001, 0.80, 0.001) = 0.44;
uniform float u_disk_strength : hint_range(0.0, 20.0, 0.01) = 1.72;
uniform float u_glow_strength : hint_range(0.0, 20.0, 0.01) = 2.36;
uniform float u_ring_strength : hint_range(0.0, 20.0, 0.01) = 9.5;
uniform float u_ray_strength : hint_range(0.0, 30.0, 0.01) = 0.67;
uniform float u_ray_length   : hint_range(0.10, 5.0, 0.01) = 5.;
uniform float u_ray_count    : hint_range(4.0, 64.0, 1.0) = 34.0;
uniform float u_ray_width    : hint_range(0.8, 10.0, 0.01) = 4.42;
uniform float u_ray_softness : hint_range(0.001, 0.80, 0.001) = 0.8;
uniform float u_ray_wobble   : hint_range(0.0, 1.0, 0.001) = 0.809;
uniform float u_wobble_speed : hint_range(0.0, 6.0, 0.01) = 0.74;
uniform vec3 u_color_core : source_color = vec3(1.0, 0.97, 0.84);
uniform vec3 u_color_edge : source_color = vec3(1.0, 0.78, 0.38);
uniform vec3 u_color_rays : source_color = vec3(1.0, 0.90, 0.62);
uniform float u_corona_noise_scale : hint_range(0.5, 30.0, 0.1) = 4.0;
uniform float u_corona_noise_speed : hint_range(0.0, 3.0, 0.01) = 0.12;
uniform float u_corona_strength : hint_range(0.0, 20.0, 0.01) = 0.62;
uniform float u_fog_height   : hint_range(0.05, 1.0, 0.001) = 0.56;
uniform float u_fog_softness : hint_range(0.01, 1.0, 0.001) = 0.22;
uniform float u_fog_density  : hint_range(0.0, 10.0, 0.01) = 3.2;
uniform float u_fog_noise_scale : hint_range(0.5, 40.0, 0.1) = 6.0;
uniform float u_fog_noise_speed : hint_range(0.0, 3.0, 0.01) = 0.18;
uniform vec3  u_fog_color : source_color = vec3(0.985, 0.985, 0.985);
uniform float u_fog_sun_tint : hint_range(0.0, 2.5, 0.01) = 1.25;
uniform float u_fog_mix_max  : hint_range(0.0, 1.0, 0.001) = 0.70;
uniform float u_sun_fog_lock : hint_range(0.0, 1.0, 0.001) = 0.85;


float sat(float x){ return clamp(x,0.0,1.0); }
vec3 sat3(vec3 x){ return clamp(x,vec3(0.0),vec3(1.0)); }
float luma(vec3 c){ return dot(c,vec3(0.2126,0.7152,0.0722)); }

float hash12(vec2 p){
	p=fract(p*vec2(127.1,311.7));
	p+=dot(p,p+34.5);
	return fract(p.x*p.y);
}

float noise2(vec2 p){
	vec2 i=floor(p),f=fract(p);
	float a=hash12(i);
	float b=hash12(i+vec2(1,0));
	float c=hash12(i+vec2(0,1));
	float d=hash12(i+vec2(1,1));
	vec2 u=f*f*(3.0-2.0*f);
	return mix(mix(a,b,u.x),mix(c,d,u.x),u.y);
}

float fbm(vec2 p){
	float v=0.0,a=0.5;
	for(int i=0;i<6;i++){ v+=a*noise2(p); p*=2.0; a*=0.5; }
	return v;
}

float ramp(float x,float a,float b){ return sat((x-a)/max(b-a,1e-6)); }
float smooth01(float x){ return x*x*(3.0-2.0*x); }

vec3 tonemap(vec3 x){ return x/(x+vec3(1.0)); }
vec3 contrast_drop(vec3 c,float k){ return (c-0.5)*(1.0-k)+0.5; }

float aspect_fix_x(){
	return (u_pixel_size.x>1e-9)?(u_pixel_size.y/u_pixel_size.x):1.0;
}

float soft_disk(vec2 p,float r,float f){
	float d=length(p);
	return 1.0-smoothstep(r,r+f,d);
}

float soft_ring(vec2 p,float r0,float r1,float f){
	float d=length(p);
	float a=smoothstep(r0-f,r0,d);
	float b=1.0-smoothstep(r1,r1+f,d);
	return sat(a*b);
}

vec3 bloom9(vec2 uv,float rpx,float thr){
	vec2 px=u_pixel_size*rpx;
	vec2 o[9]=vec2[](
		vec2(0,0),vec2(1,0),vec2(-1,0),vec2(0,1),vec2(0,-1),
		vec2(1,1),vec2(-1,1),vec2(1,-1),vec2(-1,-1)
	);
	float w[9]=float[](0.28,0.12,0.12,0.12,0.12,0.06,0.06,0.06,0.06);
	vec3 s=vec3(0); float ww=0.;
	for(int i=0;i<9;i++){
		vec3 c=texture(screen_tex,uv+o[i]*px).rgb;
		float t=smoothstep(thr,thr+0.2,luma(c));
		s+=c*(w[i]*t); ww+=w[i]*t;
	}
	return (ww>0.0)?(s/ww):vec3(0);
}

float white_amount(float p){
	if (p < u_white_rise_end){
		float t = ramp(p, 0.0, u_white_rise_end);
		return sat(t * t);
	}
	if (p < u_white_hold_end){
		return 1.0;
	}
	if (p < u_white_clear_end){
		float t = ramp(p, u_white_hold_end, u_white_clear_end);
		return sat(1.0 - smooth01(t));
	}
	return 0.0;
}


float sun_reveal(float p){
	if(p<u_white_hold_end) return 0.0;
	return smooth01(ramp(p,u_white_hold_end,u_white_clear_end));
}

float fog_alpha(vec2 uv){
	float by=1.0-u_fog_height;
	float a=smoothstep(by,by+u_fog_softness,uv.y);
	float n=fbm(uv*u_fog_noise_scale+vec2(TIME*u_fog_noise_speed,-TIME*0.77*u_fog_noise_speed));
	n=smoothstep(0.2,0.95,n);
	return sat(a*(0.35+0.65*n)*u_fog_density);
}

void fragment(){
	vec2 uv=SCREEN_UV;

	float after_flash = ramp(u_phase, u_white_hold_end, u_white_hold_end + 0.0001);

	vec3 scene = texture(screen_tex,uv).rgb * after_flash;

	float bloom_k = u_bloom_strength * after_flash;
	scene += bloom9(uv,u_bloom_radius_px,0.88) * bloom_k;

	float w = 1.;
	float reveal = sun_reveal(1.);

	vec2 p=uv-u_sun_uv;
	p.x*=aspect_fix_x();

	float radius=mix(u_radius_start,u_radius_end,reveal);
	float innerR=radius*sat(u_inner_ratio);

	float cf=max(radius*u_core_softness,1e-6);
	float ef=max(radius*u_edge_softness,1e-6);

	float core=soft_disk(p,innerR,cf);
	float disk=soft_disk(p,radius,cf);
	float edge=soft_disk(p,radius*1.7,ef);

	float cn=fbm(p*u_corona_noise_scale+vec2(TIME*u_corona_noise_speed,-TIME*0.73*u_corona_noise_speed));
	float corona=soft_disk(p,radius*(1.55+0.16*(cn-0.5)),radius*0.78);

	float ring=soft_ring(
		p,
		radius*(1.0+u_ring_width*0.6),
		radius*(1.0+u_ring_width),
		max(radius*u_ring_soft,1e-6)
	);

	float d=length(p);
	float ang=atan(p.y,p.x);
	float wob=(noise2(vec2(ang*2.0,d*3.2)+TIME*u_wobble_speed)-0.5)*2.0;

	float b0=sin(ang*u_ray_count+wob*(u_ray_wobble*2.2))*0.5+0.5;
	float b1=sin(ang*(u_ray_count*0.5)-wob*(u_ray_wobble*1.2))*0.5+0.5;

	b0=pow(b0,1.0/max(u_ray_width,0.001));
	b1=pow(b1,1.0/max(u_ray_width*0.65,0.001));

	b0=smoothstep(0.25,0.95,b0);
	b1=smoothstep(0.35,1.0,b1);

	float ro=radius*(1.0+u_ray_length*1.35);
	float ri=radius*1.06;

	float rm=(1.0-smoothstep(ri,ro,d))*smoothstep(ri*0.8,ri,d);
	float rf=pow(1.0-smoothstep(radius*1.05,ro,d),0.95);

	float rays=(b0*0.75+b1*0.55)*rm*rf;
	float ck=smoothstep(radius*1.05,radius*2.25,d);
	rays*=0.25+0.75*ck;

	vec3 sunCol=mix(u_color_core,u_color_edge,sat(d/max(radius*1.45,1e-6)));

	vec3 sun=vec3(0);
	sun+=u_color_rays*rays*(u_ray_strength*0.35);
	sun+=sunCol*core*(u_disk_strength*1.);
	sun+=sunCol*disk*(u_disk_strength*0.45);
	sun+=sunCol*edge*(u_glow_strength*0.4);
	sun+=sunCol*corona*(u_corona_strength*(0.25+0.75*reveal));
	sun+=sunCol*ring*(u_ring_strength);
	sun*=reveal;
	
	vec4 comp = vec4(sun,1.)+vec4(0.7,0.9,1.,1.);

	float fa = fog_alpha(uv) * after_flash;

	float bs=smoothstep(u_sun_uv.y+0.02,u_sun_uv.y+0.22,uv.y);
	fa*=mix(1.0,(0.2+0.8*bs),u_sun_fog_lock);
	fa=sat(fa*u_fog_mix_max);

	vec3 fc=mix(u_fog_color,u_white_yellow,sat(reveal*u_fog_sun_tint));
	//comp=mix(comp,vec4(fc,0),fa);
	if (comp.r<0.1 || comp.g<0.1 || comp.b<0.1) {
		comp = vec4(0.7,0.9,1.,0.);
	}
		

	COLOR=vec4(comp);
}
