shader_type canvas_item;

uniform float treshold_a :hint_range(0.0, 1.0, 0.1);
uniform float treshold_b :hint_range(0.0, 1.0, 0.1);
uniform float speed :hint_range(-1.0, 1.0, 0.01);
uniform sampler2D noise_texture:filter_nearest, repeat_enable;
uniform sampler2D corruption_texture:filter_nearest, repeat_enable;
uniform float debug:hint_range(1.0, 10.0, 0.1);

#include "res://shaders/shadertoy_conversion.gdshaderinc"
float grayscale(vec3 color)
{
    return dot(color, vec3(0.299, 0.587, 0.114));
}

float computeDistance(vec2 uv, vec2 dir, float theshold, int step, int size, sampler2D tex)
{
    float d = 0.;
    for (int i = 1; i < size; i+=step)
    {
		float val = grayscale(texture(tex, vec2(uv) + float(i) * dir).rgb);
        if(val <= theshold) 
            break;
        
        d += 1.0;
    }
    return d * float(step);
}

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
 	vec2 res = 1.0/SCREEN_PIXEL_SIZE;
	vec2 uv = FRAGCOORD.xy / res;
	float texelSize = 1.0 / (1.0/SCREEN_PIXEL_SIZE).y;

    float threshold = mix(treshold_a, treshold_b, abs(sin(TIME * speed)));
    float dy = step(threshold, grayscale(texture(noise_texture, UV).rgb));
    if(dy != 0.0)
    {
        const int step = 1;
        int size = int((1.0/SCREEN_PIXEL_SIZE).y) / 2;
        vec2 dir = vec2(0.0, texelSize);
        float dy1 = computeDistance(uv, dir, threshold, step, size, noise_texture);
        float dy2 = computeDistance(uv, -dir, threshold, step, size, noise_texture);
        
        // also pre-multiply and save the sign
        dy = dy1 < dy2 ? dy1 * dy1 : -dy2 * dy2;
    }
	
    vec2 _uv = FRAGCOORD.xy * texelSize;
	vec2 _texelSize = 1.0 / res;

    int x = int(FRAGCOORD.x);
    vec2 delta;
    float minDist = 1e+10;
	
	for (int i = 0; i < int(res.x); i++){
		float dx = float(x - i);
        float dy2 = texture(TEXTURE, vec2(float(i) * _texelSize.x, uv.y)).r;
		//CHEBYSHEV DISTANCE
		float chebyshev_dist = max(abs(dx), abs(sqrt(abs(dy2))));
		//MANHATTAN DISTANT
		float manhattan_dist = abs(dx) + abs(sqrt(abs(dy2)));
		if(minDist > chebyshev_dist || minDist > manhattan_dist)
        {
            minDist = min(chebyshev_dist, manhattan_dist);
            delta = vec2(dx, dy2);
        }
	}
	delta.x *= -1.0;
    delta.y = sign(delta.y) * sqrt(abs(delta.y));
	
	vec2 sourceUV = uv + delta * _texelSize;
	
	float v = minDist * min(_texelSize.x, _texelSize.y); 
    v = pow(v, 0.5) * 4.0;
    vec3 base = COLOR.rgb;
	vec3 upper = vec3(v);
	
	//COLOR.rgb += vec3(v);
      
    upper *= dy;
    upper += dy;
    upper /= dy;
	if(upper.r > 0.1){
		base *= 2.;
		vec3 corr = texture(corruption_texture, UV).rgb;
		//base -= pow(upper, sqrt(vec3(debug)));
		if(corr.r > 0.0){
			//base = corr;
			base -= pow(corr, sqrt(vec3(debug)));
		} else {
			base -= pow(base, sqrt(vec3(debug)));
		}
	}
	//base /= pow(base, vec3(debug));
	COLOR.rgb = base;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
