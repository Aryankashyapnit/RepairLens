#include <iostream>

#include "repairlens/diagnostic_engine.hpp"

int main() {
    repairlens::DiagnosticEngine engine("knowledge_base/rules.example.json");
    repairlens::SymptomInput input;
    const auto result = engine.evaluate(input);

    std::cout << "{\"service\":\"repairlens-engine\",\"status\":\""
              << result.status << "\"}" << std::endl;
    return 0;
}
