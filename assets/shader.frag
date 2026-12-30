#version 460

// Texture array from main.cpp (set 0, binding 0). We use the first texture
layout(set = 0, binding = 0) uniform sampler2D textures[];

layout(location = 0) in vec2 fragTexCoord;
layout(location = 1) in vec3 fragWorldPos;
layout(location = 2) in vec3 fragNormal;
layout(location = 3) in float fragHeight;

layout(location = 0) out vec4 outColor;


float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }


void main() {

    vec2 cell = fragTexCoord * 150.0; //hair density
    float hairLength = max(hash(floor(cell)), 0.001);

    float dist = length(fract(cell) - 0.5) * 2.0;
    if (fragHeight > 0.0 && dist > 1.0 - fragHeight / hairLength) discard;

    vec3 normal = normalize(fragNormal);

    vec3 toLight = normalize(vec3(1.0, 0.4, 2.0));
    float diffuse = max(dot(normal, toLight), 0.0);
    float light = 0.25 + 0.75 * diffuse; // 0.25 keeps faces turned away from going black

    vec4 color = texture(textures[0], fragTexCoord) * mix(0.35, 1.0, fragHeight);
    //outColor = vec4(normal * 0.5 + 0.5, 1.0);
    //debug rainbow

    outColor = vec4(color.rgb * light, color.a); 

    //tests
    // outColor = vec4(vec3(fragHeight), 1.0);
    // outColor = vec4(vec3(hash(floor(cell))), 1.0);
}
