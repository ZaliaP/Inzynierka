shader_type canvas_item;

uniform sampler2D screen_texture: hint_screen_texture;
uniform sampler2D nois_texture: filter_nearest, repeat_enable;
uniform float distortion = 0.01;
uniform vec2 speed = vec2(0.5, 0.2);
uniform float wave_strength = 0.02;
void vertex(){
	VERTEX.y += sin(TIME);
}

void fragment(){
	vec2 uv = UV + speed * TIME;
	vec2 noise = 2.0 * texture(nois_texture, uv).rg - vec2(1.0);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
