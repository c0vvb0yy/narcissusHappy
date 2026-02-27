shader_type canvas_item;

uniform sampler2D overlay_texture;
uniform float range : hint_range(0.0, 0.999, 0.01) = 0.0;
uniform float speed : hint_range(0.0, 0.999, 0.01) = 0.2;
void vertex() {
	// Called for every vertex the material is visible on.
}

float random_time_based(vec2 uv, float time){
	return fract(sin(dot(uv.xy + vec2(sin(time), cos(time)),
        vec2(12.9898,78.233))) * 43758.5453123);
}

bool implication(float base, float overlay){
	float sine_range = sin(TIME * speed) * 0.5 + 0.5;
	float sawtooth_range = floor(TIME * speed) - TIME * speed + 1.;
	float ran_range = random_time_based(vec2(base, overlay), TIME * speed);
	return (base <= ran_range || overlay >= ran_range);
}

bool converse(float base, float overlay){
	float sine_range = sin(TIME * speed) * 0.5 + 0.5;
	float sawtooth_range = floor(TIME * speed) - TIME * speed + 1.;
	float ran_range = random_time_based(vec2(base, overlay), TIME * speed);
	return (overlay >= sawtooth_range  && base >= sine_range);
}


void fragment() {
	vec2 base = texture(TEXTURE, UV).ga;
	vec2 overlay = texture(overlay_texture, vec2(UV.x + 0.12, UV.y + 0.06)).ra;
	float result = 0.0;
	if(!converse(base.x, overlay.x) ){//|| overlay.r >= 0.0 && overlay.y > 0.0){
		result = random_time_based(base, TIME * 0.00001) * 0.5 - 0.1;
		//result = 1.0;
	}
	if(implication(base.x, overlay.x)){ //|| overlay.r >= 0.0 && overlay.y > 0.0){
		result *= tan(random_time_based(overlay, TIME * 0.00001)) + 5.0;
	}

	float alpha_1 = clamp(result * overlay.y, 0.0, overlay.y);
	float alpha_2 = (base.y / result) / (overlay.y / result);

	COLOR = vec4(vec3(-result), alpha_1);
	//COLOR = texture(TEXTURE, UV);
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
