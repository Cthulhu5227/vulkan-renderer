#version 450

//needs to match UniformBufferObject in app.hpp.
layout(binding = 0) uniform UniformBufferObject {
    mat4 model;
    mat4 view;
    mat4 proj;
} ubo;

//needs to match Vertex in app.hpp.
layout(location = 0) in vec3 inPosition;
layout(location = 1) in vec2 inTexCoord;
layout(location = 2) in vec3 inNormal;

layout(location = 0) out vec2 fragTexCoord;
layout(location = 1) out vec3 fragWorldPos;
layout(location = 2) out vec3 fragNormal;

const float SHELL_COUNT = 8.0;
const float FUR_LENGTH = 0.05;


void main() {
    float height = float(gl_InstanceIndex + 1) / SHELL_COUNT;

    vec3 shellPos = inPosition + inNormal * (height * FUR_LENGTH);

    vec4 worldPos = ubo.model * vec4(shellPos, 1.0);
    gl_Position = ubo.proj * ubo.view * worldPos;
    fragWorldPos = worldPos.xyz;
    fragTexCoord = inTexCoord;
    fragNormal = mat3(ubo.model) * inNormal;
}
