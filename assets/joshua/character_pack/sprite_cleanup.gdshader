shader_type canvas_item;

void fragment() {
	vec3 source = texture(TEXTURE, UV).rgb;
	// The supplied cutouts leave magenta pixels at the silhouette edges.
	float magenta = smoothstep(0.08, 0.15, min(source.r, source.b) - source.g);
	// Pale, neutral remnants of the source backdrop appear below the coat.
	float brightness = min(source.r, min(source.g, source.b));
	float chroma = max(source.r, max(source.g, source.b)) - brightness;
	float floor_residue = step(0.74, UV.y) * smoothstep(0.33, 0.5, brightness)
			* (1.0 - smoothstep(0.035, 0.09, chroma));
	COLOR.a *= 1.0 - max(magenta, floor_residue);
}
