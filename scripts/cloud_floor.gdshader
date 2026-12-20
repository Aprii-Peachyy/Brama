shader_type spatial;
render_mode unshaded;

uniform sampler2D noise_tex : source_color, repeat_enable, filter_linear_mipmap;
uniform vec4 color_low : source_color = vec4(0.18, 0.09, 0.32, 1.0);
uniform vec4 color_high : source_color = vec4(0.70, 0.55, 0.88, 1.0);
uniform float tiling = 0.08;
uniform float speed = 0.01;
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
	float n = smoothstep(0.3, 0.8, n1 * 0.65 + n2 * 0.35);
	ALBEDO = mix(color_low.rgb, color_high.rgb, n);
	float d = distance(world_pos.xz, CAMERA_POSITION_WORLD.xz);
	ALPHA = 1.0 - smoothstep(fade_start, fade_end, d);
}
