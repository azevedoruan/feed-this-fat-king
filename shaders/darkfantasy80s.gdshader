shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

// Color grading
uniform float contrast : hint_range(0.5, 2.0) = 1.20;
uniform float saturation : hint_range(0.0, 2.0) = 0.78;
uniform float brightness : hint_range(0.5, 1.5) = 0.95;

// Dark fantasy
uniform float shadow_strength : hint_range(0.0, 1.0) = 0.30;
uniform float warm_highlights : hint_range(0.0, 1.0) = 0.18;
uniform float cold_shadows : hint_range(0.0, 1.0) = 0.20;

// Vignette
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.55;
uniform float vignette_size : hint_range(0.0, 2.0) = 0.75;

// Film grain
uniform float grain_strength : hint_range(0.0, 0.2) = 0.035;

// Scanlines
uniform float scanline_strength : hint_range(0.0, 0.2) = 0.025;

// Flicker
uniform float flicker_strength : hint_range(0.0, 0.1) = 0.015;

// Glow
uniform float glow_strength : hint_range(0.0, 1.0) = 0.15;


// ---------------------------------------------------------
// Luminance
// ---------------------------------------------------------

float luminance(vec3 color)
{
    return dot(color, vec3(
        0.2126,
        0.7152,
        0.0722
    ));
}


// ---------------------------------------------------------
// Pseudo random
// ---------------------------------------------------------

float random(vec2 p)
{
    return fract(
        sin(dot(p, vec2(
            12.9898,
            78.233
        ))) * 43758.5453
    );
}


// ---------------------------------------------------------
// Soft glow
// ---------------------------------------------------------

vec3 get_glow(vec2 uv)
{
    vec2 pixel = 1.0 / vec2(textureSize(screen_texture, 0));

    vec3 glow = vec3(0.0);

    glow += texture(
        screen_texture,
        uv + pixel * vec2( 3.0,  0.0)
    ).rgb;

    glow += texture(
        screen_texture,
        uv + pixel * vec2(-3.0,  0.0)
    ).rgb;

    glow += texture(
        screen_texture,
        uv + pixel * vec2( 0.0,  3.0)
    ).rgb;

    glow += texture(
        screen_texture,
        uv + pixel * vec2( 0.0, -3.0)
    ).rgb;

    glow += texture(
        screen_texture,
        uv + pixel * vec2( 2.0,  2.0)
    ).rgb;

    glow += texture(
        screen_texture,
        uv + pixel * vec2(-2.0,  2.0)
    ).rgb;

    glow += texture(
        screen_texture,
        uv + pixel * vec2( 2.0, -2.0)
    ).rgb;

    glow += texture(
        screen_texture,
        uv + pixel * vec2(-2.0, -2.0)
    ).rgb;

    return glow / 8.0;
}


// ---------------------------------------------------------
// Fragment
// ---------------------------------------------------------

void fragment()
{
    vec2 uv = SCREEN_UV;

    vec3 color = texture(
        screen_texture,
        uv
    ).rgb;


    // -----------------------------------------------------
    // Brightness
    // -----------------------------------------------------

    color *= brightness;


    // -----------------------------------------------------
    // Contrast
    // -----------------------------------------------------

    color = (color - 0.5) * contrast + 0.5;


    // -----------------------------------------------------
    // Saturation
    // -----------------------------------------------------

    float gray = luminance(color);

    color = mix(
        vec3(gray),
        color,
        saturation
    );


    // -----------------------------------------------------
    // Dark shadows
    // -----------------------------------------------------

    float lum = luminance(color);

    float shadows = 1.0 - smoothstep(
        0.05,
        0.55,
        lum
    );

    color *= 1.0 - shadows * shadow_strength;


    // -----------------------------------------------------
    // Cold shadows
    // Azul/ciano muito discreto
    // -----------------------------------------------------

    color = mix(
        color,
        color * vec3(
            0.88,
            0.94,
            1.08
        ),
        shadows * cold_shadows
    );


    // -----------------------------------------------------
    // Warm highlights
    // -----------------------------------------------------

    float highlights = smoothstep(
        0.55,
        1.0,
        lum
    );

    color = mix(
        color,
        color * vec3(
            1.08,
            1.02,
            0.90
        ),
        highlights * warm_highlights
    );


    // -----------------------------------------------------
    // Glow
    // -----------------------------------------------------

    vec3 glow = get_glow(uv);

    float glow_mask = smoothstep(
        0.60,
        1.0,
        luminance(color)
    );

    color += glow *
        glow_mask *
        glow_strength;


    // -----------------------------------------------------
    // Film grain
    // -----------------------------------------------------

    float noise = random(
        uv * vec2(1920.0, 1080.0)
        + TIME
    );

    noise = noise * 2.0 - 1.0;

    color += noise * grain_strength;


    // -----------------------------------------------------
    // Scanlines
    // -----------------------------------------------------

    float scanline = sin(
        uv.y * 900.0
    );

    scanline = scanline * 0.5 + 0.5;

    color *= 1.0 -
        scanline *
        scanline_strength;


    // -----------------------------------------------------
    // VHS / Film flicker
    // -----------------------------------------------------

    float flicker = sin(
        TIME * 8.0
    ) * flicker_strength;

    color += flicker;


    // -----------------------------------------------------
    // Vignette
    // -----------------------------------------------------

    vec2 centered = uv - vec2(0.5);

    float distance_from_center =
        length(centered);

    float vignette = smoothstep(
        vignette_size,
        0.15,
        distance_from_center
    );

    color *= mix(
        1.0 - vignette_strength,
        1.0,
        vignette
    );


    // -----------------------------------------------------
    // Final
    // -----------------------------------------------------

    COLOR = vec4(
        clamp(color, 0.0, 1.0),
        1.0
    );
}