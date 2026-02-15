shader_type canvas_item;

uniform float wave_speed : hint_range(0.0, 10.0) = 2.0;
uniform float wave_amplitude : hint_range(0.0, 1.0) = 0.15;
uniform float wave_frequency : hint_range(0.0, 20.0) = 8.0;
uniform int recursion_depth : hint_range(1, 10) = 5;
uniform float recursion_scale : hint_range(0.0, 2.0) = 0.6;
uniform float chromatic_aberration : hint_range(0.0, 0.1) = 0.02;
uniform float rainbow_intensity : hint_range(0.0, 1.0) = 0.3;

void fragment() {
    vec2 uv = UV;
    vec2 original_uv = UV;
    
    // Recursive wave distortion
    for(int i = 0; i < recursion_depth; i++) {
        float depth_factor = pow(recursion_scale, float(i));
        float time_offset = TIME * wave_speed + float(i) * 0.7;
        
        // Create spiral-like motion
        float angle = length(uv - 0.5) * 10.0 * depth_factor;
        uv.x += sin(uv.y * wave_frequency * depth_factor + time_offset + angle) * wave_amplitude * depth_factor;
        uv.y += cos(uv.x * wave_frequency * depth_factor + time_offset * 1.3 - angle) * wave_amplitude * depth_factor;
    }
    
    // Chromatic aberration for extra trippy effect
    float r = texture(TEXTURE, uv + vec2(chromatic_aberration, 0.0)).r;
    float g = texture(TEXTURE, uv).g;
    float b = texture(TEXTURE, uv - vec2(chromatic_aberration, 0.0)).b;
    float a = texture(TEXTURE, uv).a;
    
    vec4 color = vec4(r, g, b, a);
    
    // Add rainbow color shift
    float rainbow = sin(TIME * wave_speed + length(original_uv - 0.5) * 10.0);
    color.rgb = mix(color.rgb, color.rgb * vec3(
        0.5 + 0.5 * sin(rainbow),
        0.5 + 0.5 * sin(rainbow + 2.094),
        0.5 + 0.5 * sin(rainbow + 4.189)
    ), rainbow_intensity);
    
    COLOR = color;
}