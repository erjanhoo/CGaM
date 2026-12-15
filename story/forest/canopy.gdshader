shader_type canvas_item;

// The same CanvasItem also draws doors, cars and clues. Only move the foliage texture.
uniform vec2 foliage_pixels;
uniform bool single_tree;
uniform float motion = 1.0;
uniform float shiver = 0.0;
uniform float source = 0.0;
varying vec2 world_position;
varying vec4 modulation;
void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 0., 1.)).xy;
	modulation = COLOR;
}
void fragment() {
	if (distance(TEXTURE_PIXEL_SIZE * foliage_pixels, vec2(1.)) < .001) {
		float mask = single_tree ? 1. - smoothstep(.32,.6,UV.y) : 1. - smoothstep(.07,.16,UV.y);
		float breeze = sin(world_position.x*.012 + TIME*1.4) + sin(TIME*.84 + world_position.y*.022);
		breeze += 4.0 * shiver * (1.0 - smoothstep(60., 220., abs(world_position.x-source)));
		float width = single_tree ? 154. : 1248.;
		vec2 uv = UV + vec2(round(breeze * mask * motion)*1.4/width,0.);
		COLOR = texture(TEXTURE,clamp(uv, vec2(.001),vec2(.999))) * modulation;
	}
}
