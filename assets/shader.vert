#version 460
#extension GL_EXT_buffer_reference : require

// Needs to match ShaderData in main.cpp. The C++ passes its address as a push constant
layout(buffer_reference, std430) readonly buffer ShaderData {
    mat4 projection;
    mat4 view;
    mat4 model[3];
    vec4 lightPos;
    uint selected;
};
layout(push_constant) uniform PushConstants {
    ShaderData data;
};

// Needs to match Vertex in main.cpp
layout(location = 0) in vec3 inPosition;
layout(location = 1) in vec3 inNormal;
layout(location = 2) in vec2 inTexCoord;

layout(location = 0) out vec2 fragTexCoord;
layout(location = 1) out vec3 fragWorldPos;
layout(location = 2) out vec3 fragNormal;
layout(location = 3) out float fragHeight;

const float SHELL_COUNT = 32.0; // keep in sync with shellCount in main.cpp
const float FUR_LENGTH = 0.1;

void main() {
    // Each instance is one fur shell, pushed out a bit further along the normal
    float height = float(gl_InstanceIndex)/(SHELL_COUNT-1.0);
    fragHeight = height;
    vec3 shellPos = inPosition + inNormal * (height * FUR_LENGTH);

    mat4 model = data.model[data.selected];
    vec4 worldPos = model * vec4(shellPos, 1.0);
    gl_Position = data.projection * data.view * worldPos;
    fragWorldPos = worldPos.xyz;
    fragTexCoord = inTexCoord;
    fragNormal = mat3(model) * inNormal;
    fragHeight = height;

}
