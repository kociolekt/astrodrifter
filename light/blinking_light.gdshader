shader_type canvas_item;

uniform float blink_period = 1.0;            // seconds for full cycle
uniform float blink_offset = 0.0;            // seconds offset
uniform float sharpness = 1.0;               // fade shape
uniform float min_brightness = 0.2;
uniform float max_brightness = 1.0;
uniform vec4 tint_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
    float t = (TIME + blink_offset) / blink_period * 2.0 * 3.141592;

    float wave = (sin(t) * 0.5) + 0.5;      // oscillate 0..1
    wave = pow(wave, sharpness);

    float brightness = mix(min_brightness, max_brightness, wave);

    vec4 tex_color = texture(TEXTURE, UV);
    vec3 tinted_rgb = tex_color.rgb * tint_color.rgb;
    float final_alpha = tex_color.a * brightness * tint_color.a;

    COLOR = vec4(tinted_rgb * brightness, final_alpha);
}