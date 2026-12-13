shader_type canvas_item;

uniform vec4 glow_color = vec4(1.0, 0.0, 0.0, 1.0);
uniform float intensity = 0.0;
uniform float size = 0.6;
uniform float pulse_speed = 3.0;

void fragment() {
    vec2 normal_uv = UV - 0.5;
    float distance = length(normal_uv) * sqrt(2);
    float edge = smoothstep(1.0 - size, 1.0, distance);
    float pulse = 0.8 + 0.2 * sin(TIME * pulse_speed);
    COLOR = vec4(glow_color.rgb, edge * intensity * pulse);
}
