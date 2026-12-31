shader_type spatial;

uniform sampler2D albedo_texture : source_color;

uniform float texture_scale = 1.0;
uniform float noise_scale = 4.0;
uniform float noise_strength : hint_range(0.0, 1.0) = 0.15;
uniform float saturation_boost : hint_range(0.0, 2.0) = 0.8;

uniform vec4 albedo_color : source_color = vec4(0.57, 0.47, 0.42, 1.0);

varying vec3 local_position;
varying vec3 local_normal;

// Hash function
float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

// 3D value noise
float noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);

	f = f * f * (3.0 - 2.0 * f);

	return mix(
		mix(
			mix(hash(i), hash(i + vec3(1,0,0)), f.x),
			mix(hash(i + vec3(0,1,0)), hash(i + vec3(1,1,0)), f.x),
			f.y
		),
		mix(
			mix(hash(i + vec3(0,0,1)), hash(i + vec3(1,0,1)), f.x),
			mix(hash(i + vec3(0,1,1)), hash(i + vec3(1,1,1)), f.x),
			f.y
		),
		f.z
	);
}

void vertex() {
	local_position = VERTEX;
	local_normal = NORMAL;
}

void fragment() {

	vec3 blend = abs(normalize(local_normal));
	blend /= blend.x + blend.y + blend.z;

	// Triplanar texture sampling
	vec3 tex_color =
		texture(albedo_texture, local_position.yz * texture_scale).rgb * blend.x +
		texture(albedo_texture, local_position.xz * texture_scale).rgb * blend.y +
		texture(albedo_texture, local_position.xy * texture_scale).rgb * blend.z;

	// MULTI-SCALE PROCEDURAL NOISE

// Large-scale variation
float broad_noise = noise(local_position * noise_scale);

// Medium-scale variation
float medium_noise = noise(local_position * noise_scale * 3.0);

// Fine-scale variation
float fine_noise = noise(local_position * noise_scale * 9.0);

// Combine noise layers
float combined_noise =
	broad_noise * 0.25 +
	medium_noise * 0.45 +
	fine_noise * 0.30;

// Subtle brightness variation
float variation = 1.0 + (combined_noise - 0.5) * noise_strength * 2.0;

// Original texture colour
vec3 color = tex_color * albedo_color.rgb;

// Slight saturation variation
float luminance = dot(color, vec3(0.299, 0.587, 0.114));

float dark_mask = 1.0 - smoothstep(0.3, 0.6, combined_noise);

float saturation = 1.0 + dark_mask * saturation_boost;

color = mix(vec3(luminance), color, saturation);

// Final colour
ALBEDO = color * variation;
}
