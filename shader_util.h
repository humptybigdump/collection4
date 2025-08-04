//
// Created by Bene on 19/09/2024.
//

#ifndef SHADER_UTIL_H
#define SHADER_UTIL_H

#include <string>
#include <fstream>
#include <sstream>
#include <regex>
#include <filesystem>

std::string loadFileAsString(const std::string& filePath) {
    std::ifstream fileStream(filePath);

    if (!fileStream.is_open()) {
        throw std::runtime_error("Could not open file: " + filePath +
                                 " - is the working directory set to the project root?");
    }

    std::stringstream buffer;
    buffer << fileStream.rdbuf();

    return buffer.str();
}

std::string processIncludes(const std::string& content, const std::filesystem::path& currentDirectory) {
    std::regex includeRegex(R"(^\s*#include\s*\"([^\"]+)\")");
    std::string result = content;

    auto it = std::sregex_iterator(content.begin(), content.end(), includeRegex);
    auto end = std::sregex_iterator();

    for (; it != end; ++it) {
        std::string includeDirective = it->str();
        std::string includeFile = (*it)[1].str();

        // Construct the path relative to the current directory
        std::filesystem::path includePath = currentDirectory / includeFile;

        // Load the included file's content
        std::string includedContent = loadFileAsString(includePath.string());

        // Recursively process includes in the included file
        includedContent = processIncludes(includedContent, includePath.parent_path());

        // Replace the include directive with the actual file content
        result.replace(result.find(includeDirective), includeDirective.length(), includedContent);
    }

    return result;
}

std::string replaceIncludesWithFileContent(const std::string& filePath) {
    std::filesystem::path path(filePath);
    std::string content = loadFileAsString(filePath);

    return processIncludes(content, path.parent_path());
}

#endif //SHADER_UTIL_H
