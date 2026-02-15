shader_type canvas_item;

uniform float rotation_speed : hint_range(0.0, 5.0) = 1.0;
uniform int recursion_depth : hint_range(1, 8) = 4;
uniform float zoom_factor : hint_range(0.5, 2.0) = 0.8;

void fragment() {
    vec2 uv = UV - 0.5; // Center the coordinates
    
    for(int i = 0; i < recursion_depth; i++) {
        float angle = TIME * rotation_speed * float(i + 1) * 0.5;
        
        // Rotate
        mat2 rotation = mat2(
            vec2(cos(angle), -sin(angle)),
            vec2(sin(angle), cos(angle))
        );
        uv = rotation * uv;
        
        // Zoom and wave
        uv *= zoom_factor;
        uv.x += sin(uv.y * 10.0 + TIME) * 0.05;
        uv.y += cos(uv.x * 10.0 + TIME) * 0.05;
    }
    
    uv += 0.5; // Restore coordinates
    
    COLOR = texture(TEXTURE, uv);
}