#include "repairlens/diagnostic_engine.hpp"

#include <utility>

namespace repairlens {

DiagnosticEngine::DiagnosticEngine(std::string knowledge_base_path)
    : knowledge_base_path_(std::move(knowledge_base_path)) {}

DiagnosticResult DiagnosticEngine::evaluate(const SymptomInput& /*input*/) const {
    DiagnosticResult result;
    result.status = "not_implemented";
    return result;
}

const std::string& DiagnosticEngine::knowledge_base_path() const noexcept {
    return knowledge_base_path_;
}

}  // namespace repairlens
