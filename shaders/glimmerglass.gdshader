shader_type canvas_item;

uniform float diffusion : hint_range(0.0, 1.0) = 0.35;
uniform float glow_strength : hint_range(0.0, 2.0) = 0.45;
uniform float highlight_threshold : hint_range(0.0, 1.0) = 0.65;
uniform float contrast : hint_range(0.0, 2.0) = 0.92;
uniform float saturation : hint_range(0.0, 2.0) = 1.0;

uniform vec2 resolution = vec2(1920.0, 1080.0);

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;


float luminance(vec3 color)
{
    return dot(color, vec3(0.2126, 0.7152, 0.0722));
}


vec3 sample_blur(vec2 uv, vec2 pixel_size)
{
    vec3 color = vec3(0.0);

    // Centro
    color += texture(screen_texture, uv).rgb * 0.20;

    // Primeiro anel
    color += texture(screen_texture, uv + pixel_size * vec2( 1.0,  0.0)).rgb * 0.12;
    color += texture(screen_texture, uv + pixel_size * vec2(-1.0,  0.0)).rgb * 0.12;
    color += texture(screen_texture, uv + pixel_size * vec2( 0.0,  1.0)).rgb * 0.12;
    color += texture(screen_texture, uv + pixel_size * vec2( 0.0, -1.0)).rgb * 0.12;

    // Diagonais
    color += texture(screen_texture, uv + pixel_size * vec2( 1.0,  1.0)).rgb * 0.07;
    color += texture(screen_texture, uv + pixel_size * vec2(-1.0,  1.0)).rgb * 0.07;
    color += texture(screen_texture, uv + pixel_size * vec2( 1.0, -1.0)).rgb * 0.07;
    color += texture(screen_texture, uv + pixel_size * vec2(-1.0, -1.0)).rgb * 0.07;

    return color;
}


void fragment()
{
    vec2 pixel_size = 1.0 / resolution;

    vec3 original = texture(screen_texture, SCREEN_UV).rgb;

    // --------------------------------------------------
    // 1. Difusão
    // --------------------------------------------------

    vec3 blurred = sample_blur(
        SCREEN_UV,
        pixel_size * diffusion * 8.0
    );

    vec3 diffused = mix(
        original,
        blurred,
        diffusion
    );


    // --------------------------------------------------
    // 2. Glow seletivo
    // --------------------------------------------------

    float brightness = luminance(original);

    float highlight = smoothstep(
        highlight_threshold,
        1.0,
        brightness
    );

    // O glow usa a imagem suavizada,
    // mas somente onde existem highlights.
    vec3 glow = blurred * highlight * glow_strength;


    // --------------------------------------------------
    // 3. Mistura do glow
    // --------------------------------------------------

    vec3 result = diffused + glow;


    // --------------------------------------------------
    // 4. Controle de contraste
    // --------------------------------------------------

    result = mix(
        vec3(0.5),
        result,
        contrast
    );


    // --------------------------------------------------
    // 5. Saturação
    // --------------------------------------------------

    float gray = luminance(result);

    result = mix(
        vec3(gray),
        result,
        saturation
    );


    COLOR = vec4(result, 1.0);
}