#version 140
// FluxDev Dissolve fragment shader. UNTESTED until VM boot.
// Window breaks into cells; each cell drifts off like a particle,
// tints purple/magenta, sparkles, and fades out. Opening runs it
// in reverse so the window assembles from particles.
uniform sampler2D sampler;
uniform float uProgress;
uniform float uForOpening;

in vec2 texcoord0;
out vec4 fragColor;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void main() {
    float dissolve = uForOpening > 0.5 ? 1.0 - uProgress : uProgress;

    vec2 grid = vec2(110.0, 64.0);
    vec2 cell = floor(texcoord0 * grid);
    float h = hash(cell);
    float h2 = hash(cell + 19.19);

    // Each particle starts dissolving at its own random moment.
    float start = h * 0.65;
    float local = clamp((dissolve - start) / 0.35, 0.0, 1.0);
    float ease = local * local * (3.0 - 2.0 * local);

    // Particle drift: sideways scatter + float up, accelerating.
    vec2 drift = vec2((h - 0.5) * 0.10, (0.04 + h2 * 0.10)) * ease * ease;
    vec2 uv = texcoord0 - drift;
    vec4 tex = texture(sampler, uv);

    // Tint toward FluxDev purple/magenta as it breaks apart.
    vec3 purple = vec3(0.659, 0.0, 0.973);   // #A800F8
    vec3 magenta = vec3(1.0, 0.302, 1.0);    // #FF4DFF
    vec3 tint = mix(purple, magenta, h2);
    vec3 rgb = mix(tex.rgb, tint, ease * 0.85);

    // Sparkle: bright dot near each cell center while it flies.
    vec2 cellUv = fract(texcoord0 * grid) - 0.5;
    float dotGlow = smoothstep(0.45, 0.0, length(cellUv));
    float sparkle = dotGlow * sin(local * 3.14159) * 0.9;
    rgb += tint * sparkle;

    // Fade the particle out as it leaves; whole window fades too.
    float alpha = tex.a * (1.0 - ease) * (1.0 - dissolve * 0.25);
    alpha += sparkle * tex.a * (1.0 - local);

    fragColor = vec4(rgb, clamp(alpha, 0.0, 1.0));
}
