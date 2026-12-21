shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

global uniform vec4 event_tint;
global uniform float event_saturation;

uniform sampler2D noise_tex : source_color, repeat_enable, filter_linear_mipmap;
uniform vec4 mist_color : source_color = vec4(0.55, 0.4, 0.78, 1.0);
uniform float strength = 0.8;
uniform float speed = 0.01;

void fragment() {
	vec2 c = (UV - vec2(0.5)) * 2.0;
	float edge = 1.0 - smoothstep(0.35, 1.0, length(c));
	float n = texture(noise_tex, UV * 2.0 + vec2(TIME * speed, 0.0)).r;
	vec3 col = mist_color.rgb * event_tint.rgb;
	float l = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(l), col, event_saturation);
	ALBEDO = col;
	ALPHA = edge * mix(0.4, 1.0, n) * strength;
}
