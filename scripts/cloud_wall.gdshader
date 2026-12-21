shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

global uniform vec4 event_tint;
global uniform float event_saturation;
uniform sampler2D noise_tex : source_color, repeat_enable, filter_linear_mipmap;
uniform vec4 wall_color : source_color = vec4(0.62, 0.45, 0.85, 1.0);
uniform float speed = 0.01;
uniform float base_y = -2.0;
uniform float top_y = 14.0;
uniform float strength = 0.8;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = vec2(UV.x * 6.0 + TIME * speed, world_pos.y * 0.08);
	float n = texture(noise_tex, uv).r;
	float n2 = texture(noise_tex, uv * 2.1 - vec2(TIME * speed * 1.5, 0.0)).r;
	float cloud = smoothstep(0.25, 0.75, n * 0.7 + n2 * 0.3);
	float h = clamp((world_pos.y - base_y) / (top_y - base_y), 0.0, 1.0);
	float fade = smoothstep(0.0, 0.1, h) * (1.0 - smoothstep(0.35, 1.0, h));
	vec3 col = wall_color.rgb * event_tint.rgb;
	float l = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(l), col, event_saturation);
	float k = 1.0 + (1.0 - event_saturation) * 0.8;
	ALBEDO = clamp((col - 0.4) * k + 0.4, 0.0, 1.0);
	ALPHA = fade * mix(0.35, 1.0, cloud) * strength;
}
