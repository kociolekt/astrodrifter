shader_type canvas_item;

uniform float wave_strength = 0.05;
uniform float wave_speed = 3.0;
uniform float wave_frequency = 10.0;

uniform vec4 fume_color : source_color = vec4(1.0, 0.8, 0.3, 1.0); // warm glow
uniform float fade_strength = 2.0;

void fragment() {
    // UV shifting for wave effect
    vec2 uv = UV;
    float offset = sin(uv.y * wave_frequency + TIME * wave_speed) * wave_strength;
    uv.x += offset;

    // Get texture color at distorted UV
    vec4 tex_color = texture(TEXTURE, uv);

    // Fade out from bottom to top (assuming fumes go up)
    float vertical_fade = 1.0 - pow(UV.y, fade_strength);

    // Final color
    COLOR = tex_color * fume_color;
    COLOR.a *= vertical_fade;
}