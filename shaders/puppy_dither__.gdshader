/*
Shader from Godot Shaders – the free shader library.
godotshaders.com/shader/oklch-posterization-color-palette-shader
+
https://godotshaders.com/shader/simple-ordered-dithering-and-screen-pixelation/

MIT License. Made by Yūgen. Feel free to use, improve and change this shader according to your needs 
and consider sharing the modified result on godotshaders.com.

Inspired by https://gist.github.com/ronniebasak/e5331e54cf9414ab0fec23b4f6a27e2a
And https://www.youtube.com/watch?v=Gjr2CUczDpk

For color palette inspiration, see https://lospec.com/palette-list
*/


shader_type canvas_item;
// https://godotshaders.com/shader/simple-ordered-dithering-and-screen-pixelation/
uniform sampler2D view: hint_screen_texture, filter_nearest, repeat_disable;
uniform float resolution_downsampling: hint_range(1.0, 32.0, 0.1);
uniform float bit_depth: hint_range(0.0, 64.0, 2.0);
const mat4 bayer_matrix_4x4 = mat4(
    vec4(    -0.5,       0.0,  -0.375,   0.125 ),
    vec4(    0.25,   -0.25,   0.375, - 0.125 ),
    vec4( -0.3125,  0.1875, -0.4375,  0.0625 ),
    vec4(  0.4375, -0.0625,  0.3125, -0.1875 )
);
const int bayer_n = 4;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_nearest, repeat_enable;

group_uniforms Color_Palette;
uniform float mix_amount :hint_range(0.0, 1.0, 0.01) = 1.0;
uniform sampler3D color_pallette: repeat_enable;
group_uniforms;

group_uniforms Dither;
uniform float lookupSize = 64.0;
uniform float errorCarry = 0.3;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
group_uniforms;

group_uniforms OKLCH_Values;
uniform bool use_l = true;
uniform bool use_c = true;
uniform bool use_h = true;
uniform float steps_l : hint_range(1.0, 50.0, 1.0) = 25;
uniform float level_c : hint_range(0.01, 15.0) = 5.0;
uniform float level_h : hint_range(0.01, 0.1) = 0.05;
group_uniforms;


vec3 get_nearest_color(vec3 color) {
	vec3 lut_color = texture(color_pallette, color).rgb;
	return lut_color;
}

vec3 rgb_to_oklch(vec3 rgb) {
	// convert srgb to linear rgb
	vec3 linear_rgb;
	linear_rgb.r = (rgb.r <= 0.04045) ? rgb.r / 12.92 : pow((rgb.r + 0.055) / 1.055, 2.4);
	linear_rgb.g = (rgb.g <= 0.04045) ? rgb.g / 12.92 : pow((rgb.g + 0.055) / 1.055, 2.4);
	linear_rgb.b = (rgb.b <= 0.04045) ? rgb.b / 12.92 : pow((rgb.b + 0.055) / 1.055, 2.4);

	// convert linear rgb to xyz (CIE 1931 XYZ color space) primary color space
	float x = linear_rgb.r * 0.4124 + linear_rgb.g * 0.3576 + linear_rgb.b * 0.1805;
	float y = linear_rgb.r * 0.2126 + linear_rgb.g * 0.7152 + linear_rgb.b * 0.0722;
	float z = linear_rgb.r * 0.0193 + linear_rgb.g * 0.1192 + linear_rgb.b * 0.9505;

	// CIE standard illuminant D65 (color temperature of ~6504K) in the xyz color space
	// For reference: https://en.wikipedia.org/wiki/Standard_illuminant
	float xd65 = 0.95047;
	float yd65 = 1.0;
	float zd65 = 1.08883;

	// normalize xyz color values by the natural daylight factor
	float x_norm = x / xd65;
	float y_norm = y / yd65;
	float z_norm = z / zd65;

	// precompute xyz values for oklab conversion later
	float fx = (x_norm > 0.008856) ? pow(x_norm, 1.0 / 3.0) : (7.787 * x_norm + 16.0 / 116.0);
	float fy = (y_norm > 0.008856) ? pow(y_norm, 1.0 / 3.0) : (7.787 * y_norm + 16.0 / 116.0);
	float fz = (z_norm > 0.008856) ? pow(z_norm, 1.0 / 3.0) : (7.787 * z_norm + 16.0 / 116.0);

	// convert from xyz to oklab
	float l_lab = 116.0 * fy - 16.0;
	float a_lab = 500.0 * (fx - fy);
	float b_lab = 200.0 * (fy - fz);

	// convert from oklab to oklch
	float c = sqrt(a_lab * a_lab + b_lab * b_lab);
	float h = degrees(atan(b_lab, a_lab));
	if (h < 0.0) {
		h += 360.0;
	}

	return vec3(l_lab / 100.0, c / 100.0, h);
}


vec3 oklch_to_rgb(vec3 lch) {
	// scale l and h back to values between 0 and 100 and h to radians from degrees
	float l = lch.x * 100.0;
	float c = lch.y * 100.0;
	float h_rad = radians(lch.z);

	// convert c and h to oklab a and b
	float a_lab = cos(h_rad) * c;
	float b_lab = sin(h_rad) * c;

	// precompute oklab values for xyz conversion later
	float fy = (l + 16.0) / 116.0;
	float fx = a_lab / 500.0 + fy;
	float fz = fy - b_lab / 200.0;
	vec3 f = vec3(fx, fy, fz);
	vec3 f_cubed = pow(f, vec3(3.0));

	// inverse oklab (to xyz) conversion
	vec3 mask_xyz = step(vec3(0.008856), f_cubed);
	vec3 xyz = mask_xyz * f_cubed + (1.0 - mask_xyz) * ((f - vec3(16.0/116.0)) / 7.787);
	vec3 d65 = vec3(0.95047, 1.0, 1.08883);
	xyz *= d65;

	// convert from xyz to linear rgb
	float r = xyz.x *  3.2406 + xyz.y * -1.5372 + xyz.z * -0.4986;
	float g = xyz.x * -0.9689 + xyz.y *  1.8758 + xyz.z *  0.0415;
	float b = xyz.x *  0.0557 + xyz.y * -0.2040 + xyz.z *  1.0570;
	vec3 linear_rgb = vec3(r, g, b);

	// gamma correction mask
	vec3 linear_gamma = linear_rgb * 12.92;
	vec3 non_linear_gamma = 1.055 * pow(linear_rgb, vec3(1.0 / 2.4)) - 0.055;

	// linear rgb to srgb
	vec3 mask_rgb = step(linear_rgb, vec3(0.0031308));
	vec3 srgb = mix(non_linear_gamma, linear_gamma, mask_rgb);

	return clamp(srgb, 0.0, 1.0);
}

float getGrayscale(vec2 coords, vec2 iResolution){
	vec2 uv = coords / iResolution.xy;
	uv.y = 1.0-uv.y;
	vec3 sourcePixel = texture(screen_texture, uv).rgb;
	return length(sourcePixel*vec3(0.2126,0.7152,0.0722));
}


// Posterization effect using the oklch (lightness, chroma, hue) color space.
float posterize(float value, float levels) {
	return round(value * levels) / levels;
}

void vertex() {
	// Called for every vertex the material is visible on.
}
vec4 floyd_steinberg_dither(vec2 _SCREEN_PIXEL_SIZE, vec4 _FRAGCOORD){
	vec2 iResolution = 1.0 / _SCREEN_PIXEL_SIZE;
	int topGapY = int(iResolution.y - _FRAGCOORD.y);
	
	int cornerGapX = int((_FRAGCOORD.x < 10.0) ? _FRAGCOORD.x : iResolution.x - _FRAGCOORD.x);
	int cornerGapY = int((_FRAGCOORD.y < 10.0) ? _FRAGCOORD.y : iResolution.y - _FRAGCOORD.y);
	int cornerThreshhold = ((cornerGapX == 0) || (topGapY == 0)) ? 5 : 4;
	// Place fragment code here.
		if (cornerGapX+cornerGapY < cornerThreshhold) {
				
		return vec4(0,0,0,1);
		
	} else if (topGapY < 20) {
			
			if (topGapY == 19) {
				
				return vec4(0,0,0,1);
				
			} else {
		
				return vec4(1,1,1,1);
				
			}
		
	}
	else {
		
		float xError = 0.0;
		for(float xLook=0.0; xLook<lookupSize; xLook++){
			float grayscale = getGrayscale(_FRAGCOORD.xy + vec2(-lookupSize+xLook,0),iResolution);
			grayscale += xError;
			float bit = grayscale >= 0.5 ? 1.0 : 0.0;
			xError = (grayscale - bit)*errorCarry;
		}
		
		float yError = 0.0;
		for(float yLook=0.0; yLook<lookupSize; yLook++){
			float grayscale = getGrayscale(_FRAGCOORD.xy + vec2(0,-lookupSize+yLook),iResolution);
			grayscale += yError;
			float bit = grayscale >= 0.5 ? 1.0 : 0.0;
			yError = (grayscale - bit)*errorCarry;
		}
		
		float finalGrayscale = getGrayscale(_FRAGCOORD.xy,iResolution);
		finalGrayscale += xError*0.5 + yError*0.5;
		float finalBit = finalGrayscale >= 0.5 ? 0.0 : 1.0;
		
		return vec4(finalGrayscale,finalGrayscale,finalGrayscale,1.0);
			
	}
}

void fragment() {
	vec2 UV_new = SCREEN_UV -  mod(SCREEN_UV, SCREEN_PIXEL_SIZE * resolution_downsampling);
	vec3 tex = texture(view, UV_new).rgb;
	//float screen_resize = SCREEN_PIXEL_SIZE.x
	vec2 pix_id = vec2(SCREEN_UV.x / (SCREEN_PIXEL_SIZE.x * resolution_downsampling), SCREEN_UV.y / (SCREEN_PIXEL_SIZE.y * resolution_downsampling));
	
	
	float bayer_shift = bayer_matrix_4x4[int(mod(pix_id.x, 4.0))][int(mod(pix_id.y, 4.0))];
	tex += floyd_steinberg_dither(SCREEN_PIXEL_SIZE, FRAGCOORD).rgb;
	tex += vec3(bayer_shift / bit_depth);
	tex.r *= round(tex.r + bit_depth+1.0) * (bit_depth-10.0);
	tex.g /= round(tex.g * bit_depth-1.0) / (bit_depth-1.0);
	tex.b *= round(tex.b * bit_depth-1.0) / (bit_depth-1.0);
	
	vec3 oklch = rgb_to_oklch(tex.rgb);
	if (use_l)
		oklch.r = posterize(oklch.r, steps_l);
	if (use_c)
		oklch.g = posterize(oklch.g, level_c);
	if (use_h)
		oklch.b = posterize(oklch.b, level_h);

	vec3 posterized_sc = oklch_to_rgb(oklch);

	vec3 nearest_color = get_nearest_color(posterized_sc);

	vec3 final_sc = mix(posterized_sc, nearest_color, mix_amount);
	
	COLOR.rgb = tex.rgb;
	COLOR.a = 1.0;
	
	COLOR = vec4(final_sc, 1.0);
}

















