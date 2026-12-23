shader_type canvas_item;
uniform vec2 tilt = vec2(0.0);
uniform float strength = 0.28;
uniform float glitch_amount = 0.0;
uniform float rainbow_speed = 0.0;

void vertex() {
    VERTEX *= 1.0 + dot(UV - 0.5, tilt) * strength;
}

void fragment() {
    vec2 uv = UV;
    if (glitch_amount > 0.001) {
        float band = step(0.65, fract(sin(floor(uv.y * 16.0) + floor(TIME * 18.0)) * 43758.5453));
        uv.x += (band - 0.5) * 0.08 * glitch_amount;
    }
    vec4 col = texture(TEXTURE, uv);
    if (rainbow_speed > 0.001 && col.a > 0.1) {
        float lum = dot(col.rgb, vec3(0.299, 0.587, 0.114));
        if (lum > 0.35) {
            vec3 rgb = 0.55 + 0.45 * cos(TIME * rainbow_speed + uv.xyx * 6.0 + vec3(0.0, 2.0, 4.0));
            col.rgb = mix(col.rgb, rgb, 0.55);
        }
    }
    COLOR = col * COLOR;
}
