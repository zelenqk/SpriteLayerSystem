varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform vec2  u_texel;       // (1/tex_width, 1/tex_height)
uniform vec4  u_outline;     // outline colour (r,g,b,a)
uniform float u_width;       // outline thickness in pixels (e.g. 1.0)

void main() {
    vec4 self = texture2D(gm_BaseTexture, v_vTexcoord);

    if (self.a > 0.01) {
        // Inside the sprite — draw normally
        gl_FragColor = self * v_vColour;
    } else {
        // Outside — sample neighbours
        vec2 offset = u_texel * u_width;
        float n = texture2D(gm_BaseTexture, v_vTexcoord + vec2( 0.0,  offset.y)).a
                + texture2D(gm_BaseTexture, v_vTexcoord + vec2( 0.0, -offset.y)).a
                + texture2D(gm_BaseTexture, v_vTexcoord + vec2( offset.x,  0.0)).a
                + texture2D(gm_BaseTexture, v_vTexcoord + vec2(-offset.x,  0.0)).a;

        if (n > 0.01) {
            gl_FragColor = u_outline;
        } else {
            gl_FragColor = vec4(0.0);
        }
    }
}