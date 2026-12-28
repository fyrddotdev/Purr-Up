shader_type canvas_item;

// This script was made by AI
// I don't know how to code any gdshader hehe so i just told gemini to do that for me

uniform float circle_size : hint_range(0.0, 1.05) = 1.05;
uniform vec2 screen_size = vec2(640.0, 360.0);
uniform float pixel_scale : hint_range(1.0, 16.0) = 1.0;

void fragment() {
	vec2 grid = screen_size / pixel_scale;
	vec2 pixel_uv = (floor(UV * grid) + 0.5) / grid;
	
	float ratio = screen_size.x / screen_size.y;
	vec2 adjusted_uv = vec2(mix(0.5, pixel_uv.x, ratio), pixel_uv.y);
	
	float dist = distance(vec2(0.5, 0.5), adjusted_uv);
	COLOR = vec4(0.0, 0.0, 0.0, step(circle_size, dist));
}
