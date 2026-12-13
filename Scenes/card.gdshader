shader_type canvas_item;

instance uniform bool enabled;

void fragment() {
	if(enabled){	
		vec4 color = texture(TEXTURE, UV);
		float brightness = 0.2126 * color.x + 0.7152 * color.y + 0.0722 * color.z;
		brightness *= 0.35;
		COLOR = vec4(brightness, brightness, brightness , 1.0);
	}
}