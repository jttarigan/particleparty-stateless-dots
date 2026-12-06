#version 450
// post.vert — fullscreen triangle (Dots.metal: postVertex). The renderer uses a negative-height viewport on every pass,
// so NDC +y is up and uv (0,0) is the top-left texel exactly as in Metal.
layout(location = 0) out vec2 vUv;
void main() {
    int vid = gl_VertexIndex;
    vec2 p = vec2(vid == 1 ? 3.0f : -1.0f, vid == 2 ? 3.0f : -1.0f);
    gl_Position = vec4(p, 0.0f, 1.0f);
    vUv = vec2(p.x * 0.5f + 0.5f, 0.5f - p.y * 0.5f);
}
