shader_type spatial;
render_mode unshaded;

global uniform vec4 event_tint;
global uniform float event_saturation;

uniform sampler2D noise_tex : source_color, repeat_enable, filter_linear_mipmap;
uniform vec4 color_low : source_color = vec4(0.18, 0.09, 0.32, 1.0);
uniform vec4 color_high : source_color = vec4(0.70, 0.55, 0.88, 1.0);
uniform float tiling = 0.03;
uniform float speed = 0.01;
uniform float detail = 0.35;      // внесок дрібного шуму
uniform float contrast = 1.6;     // жорсткість клубів
uniform float fade_start = 25.0;
uniform float fade_end = 70.0;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = world_pos.xz * tiling;
	float n1 = texture(noise_tex, uv + vec2(TIME * speed, 0.0)).r;
	float n2 = texture(noise_tex, uv * 2.3 - vec2(0.0, TIME * speed * 1.7)).r;
	float n3 = texture(noise_tex, uv * 5.1 + vec2(TIME * speed * 0.6, TIME * speed)).r;
	float n = n1 * (0.9 - detail) + n2 * 0.25 + n3 * detail * 0.5;
	n = clamp((n - 0.5) * contrast + 0.5, 0.0, 1.0);
	n = smoothstep(0.2, 0.85, n);

	vec3 col = mix(color_low.rgb, color_high.rgb, n) * event_tint.rgb;
	float l = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(l), col, event_saturation);
	float k = 1.0 + (1.0 - event_saturation) * 0.5;
	ALBEDO = clamp((col - 0.4) * k + 0.4, 0.0, 1.0);

	float d = distance(world_pos.xz, CAMERA_POSITION_WORLD.xz);
	ALPHA = 1.0 - smoothstep(fade_start, fade_end, d);
}
