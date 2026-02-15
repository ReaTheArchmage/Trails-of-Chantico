shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest, repeat_disable;
uniform float pixel_size : hint_range(1.0, 64.0) = 1.0;
uniform bool enable_bw = false;

// Glow/Bloom
uniform bool enable_glow = false;
uniform float glow_strength : hint_range(0.0, 1.0) = 0.3;
uniform float glow_radius : hint_range(1.0, 10.0) = 2.0;

// Scanlines
uniform bool enable_scanlines = false;
uniform float scanline_intensity : hint_range(0.0, 1.0) = 0.15;
uniform float scanline_count : hint_range(100.0, 1000.0) = 300.0;

// Dithering
uniform bool enable_dithering = false;
uniform float dither_strength : hint_range(0.0, 0.1) = 0.02;

// Vignette
uniform bool enable_vignette = false;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.3;

// Bayer matrix for dithering
float bayer4x4(vec2 coord) {
    int x = int(mod(coord.x, 4.0));
    int y = int(mod(coord.y, 4.0));
    
    int index = y * 4 + x;
    float bayer[16] = float[](
        0.0/16.0, 8.0/16.0, 2.0/16.0, 10.0/16.0,
        12.0/16.0, 4.0/16.0, 14.0/16.0, 6.0/16.0,
        3.0/16.0, 11.0/16.0, 1.0/16.0, 9.0/16.0,
        15.0/16.0, 7.0/16.0, 13.0/16.0, 5.0/16.0
    );
    
    return bayer[index];
}

void fragment() {
    vec2 resolution = 1.0 / SCREEN_PIXEL_SIZE;
    vec2 uv = SCREEN_UV;
    vec2 pixelated_uv = floor(uv * resolution / pixel_size) * pixel_size / resolution;
    
    vec4 color = texture(screen_texture, pixelated_uv);
    
    // Glow/Bloom effect
    if (enable_glow) {
        vec4 glow_color = vec4(0.0);
        float total_weight = 0.0;
        
        // Simple box blur for glow
        for (float x = -glow_radius; x <= glow_radius; x += 1.0) {
            for (float y = -glow_radius; y <= glow_radius; y += 1.0) {
                vec2 offset = vec2(x, y) * pixel_size / resolution;
                float weight = 1.0 - (length(vec2(x, y)) / (glow_radius * 1.5));
                weight = max(0.0, weight);
                
                vec2 sample_uv = floor((uv + offset) * resolution / pixel_size) * pixel_size / resolution;
                glow_color += texture(screen_texture, sample_uv) * weight;
                total_weight += weight;
            }
        }
        
        glow_color /= total_weight;
        color = mix(color, glow_color, glow_strength);
    }
    
    // Black and white filter
    if (enable_bw) {
        float luminance = dot(color.rgb, vec3(0.299, 0.587, 0.114));
        color.rgb = vec3(luminance);
    }
    
    // Scanlines
    if (enable_scanlines) {
        float scanline = sin(uv.y * resolution.y / (resolution.y / scanline_count) * 3.14159) * 0.5 + 0.5;
        color.rgb *= 1.0 - (scanline * scanline_intensity);
    }
    
    // Dithering
    if (enable_dithering) {
        vec2 pixel_coord = uv * resolution;
        float dither = (bayer4x4(pixel_coord) - 0.5) * dither_strength;
        color.rgb += vec3(dither);
    }
    
    // Vignette
    if (enable_vignette) {
        vec2 center = uv - 0.5;
        float vignette = 1.0 - dot(center, center) * vignette_strength * 2.0;
        color.rgb *= vignette;
    }
    
    COLOR = color;
}