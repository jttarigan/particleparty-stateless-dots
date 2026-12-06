// post_common.glsl — PPPostParams (ShaderTypes.h) as a push constant block; linear-clamp samplers.
layout(push_constant) uniform Post { float texelX, texelY, strength, exposure, dirX, dirY, vignette, pad0; } Q;
layout(location = 0) in vec2 vUv;
layout(location = 0) out vec4 outColor;
