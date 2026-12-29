shader_type spatial;
// Ground after the rain: water gathers in the hollows, darkens what it soaks and mirrors the lights.
uniform sampler2D col : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ao : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pools : hint_default_black, filter_linear_mipmap, repeat_enable;
uniform float tile = 3.0;
uniform float wetness : hint_range(0.0, 1.0) = 0.75;
uniform float shade = 1.0;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = w.xz / tile;
	float big = texture(pools, w.xz / 19.0).r * 0.65 + texture(pools, w.zx / 6.3 + 0.37).r * 0.35;
	float hollow = 1.0 - texture(ao, q).r;
	float water = smoothstep(0.62, 0.40, big - hollow * 0.25 + (1.0 - wetness) * 0.6);
	float damp = clamp(wetness * 1.1 - 0.1 + water, 0.0, 1.0);
	vec3 c = texture(col, q).rgb * shade * mix(0.82, 1.12, texture(pools, w.xz / 43.0).r);
	ALBEDO = c * mix(1.0, 0.42, damp);
	ROUGHNESS = mix(mix(texture(rough, q).r, 0.34, damp * 0.8), 0.03, water);
	SPECULAR = mix(0.5, 0.55, water);
	NORMAL_MAP = texture(nor, q).rgb;
	NORMAL_MAP_DEPTH = mix(1.0, 0.03, water);
	AO = texture(ao, q).r;
}
