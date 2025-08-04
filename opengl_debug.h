//
// Created by Bene on 12/09/2024.
//

#ifndef OPENGL_DEBUG_H
#define OPENGL_DEBUG_H
#include <GL/glew.h>  // or your appropriate OpenGL loader
#include <iostream>

// Debug callback function
void GLAPIENTRY openglDebugCallback(GLenum source, GLenum type, GLuint id, GLenum severity,
                                    GLsizei length, const GLchar* message, const void* userParam) {
    std::cerr << "OpenGL Debug Message: " << message << std::endl;

    // Optional: You can customize this to print more detailed info
    switch (source) {
        case GL_DEBUG_SOURCE_API:
            std::cerr << "Source: API";
            break;
        case GL_DEBUG_SOURCE_WINDOW_SYSTEM:
            std::cerr << "Source: Window System";
            break;
        case GL_DEBUG_SOURCE_SHADER_COMPILER:
            std::cerr << "Source: Shader Compiler";
            break;
        case GL_DEBUG_SOURCE_THIRD_PARTY:
            std::cerr << "Source: Third Party";
            break;
        case GL_DEBUG_SOURCE_APPLICATION:
            std::cerr << "Source: Application";
            break;
        case GL_DEBUG_SOURCE_OTHER:
            std::cerr << "Source: Other";
            break;
    }

    std::cerr << ", Type: ";
    switch (type) {
        case GL_DEBUG_TYPE_ERROR:
            std::cerr << "Error";
            break;
        case GL_DEBUG_TYPE_DEPRECATED_BEHAVIOR:
            std::cerr << "Deprecated Behavior";
            break;
        case GL_DEBUG_TYPE_UNDEFINED_BEHAVIOR:
            std::cerr << "Undefined Behavior";
            break;
        case GL_DEBUG_TYPE_PORTABILITY:
            std::cerr << "Portability Issue";
            break;
        case GL_DEBUG_TYPE_PERFORMANCE:
            std::cerr << "Performance Issue";
            break;
        case GL_DEBUG_TYPE_MARKER:
            std::cerr << "Command Stream Annotation";
            break;
        case GL_DEBUG_TYPE_PUSH_GROUP:
            std::cerr << "Group Pushed";
            break;
        case GL_DEBUG_TYPE_POP_GROUP:
            std::cerr << "Group Popped";
            break;
        case GL_DEBUG_TYPE_OTHER:
            std::cerr << "Other";
            break;
    }

    std::cerr << ", Severity: ";
    switch (severity) {
        case GL_DEBUG_SEVERITY_HIGH:
            std::cerr << "High";
            break;
        case GL_DEBUG_SEVERITY_MEDIUM:
            std::cerr << "Medium";
            break;
        case GL_DEBUG_SEVERITY_LOW:
            std::cerr << "Low";
            break;
        case GL_DEBUG_SEVERITY_NOTIFICATION:
            std::cerr << "Notification";
            break;
    }
    std::cerr << std::endl;
}

// Function to initialize the debug callback
void initializeOpenGLDebugCallback() {
    glEnable(GL_DEBUG_OUTPUT);               // Enable the debug output
    glEnable(GL_DEBUG_OUTPUT_SYNCHRONOUS);   // Make sure the output is synchronous (helps in debugging)
    glDebugMessageCallback(openglDebugCallback, nullptr);  // Register the callback
    glDebugMessageControl(GL_DONT_CARE, GL_DONT_CARE, GL_DONT_CARE, 0, nullptr, GL_TRUE);  // Enable all messages
}

#endif //OPENGL_DEBUG_H
