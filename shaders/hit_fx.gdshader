shader_type canvas_item;

uniform bool enable = true;
uniform float frequence = 35.0;

void fragment() {
	if (enable) {
		COLOR.rgb += round((sin(TIME * frequence) + 1.0) * 0.5);
	}
}