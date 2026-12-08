#version 460

// Texture array from main.cpp (set 0, binding 0). We use the first texture
layout(set = 0, binding = 0) uniform sampler2D textures[];

layout(location = 0) in vec2 fragTexCoord;
layout(location = 1) in vec3 fragWorldPos;
layout(location = 2) in vec3 fragNormal;

layout(location = 0) out vec4 outColor;

void main() {
    vec3 normal = normalize(fragNormal);

    vec3 toLight = normalize(vec3(1.0, 0.4, 2.0));
    float diffuse = max(dot(normal, toLight), 0.0);
    float light = 0.25 + 0.75 * diffuse; // 0.25 keeps faces turned away from going black

    vec4 color = texture(textures[0], fragTexCoord);
    //outColor = vec4(normal * 0.5 + 0.5, 1.0);
    //debug rainbow

    outColor = vec4(color.rgb * light, color.a);
}
