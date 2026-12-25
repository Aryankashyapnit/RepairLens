#pragma once

#include <cstddef>
#include <string>
#include <vector>

#include "repairlens/knowledge_base.hpp"
#include "repairlens/safety_classifier.hpp"
#include "repairlens/types.hpp"

namespace repairlens {

/**
 * Rule-based smartphone diagnostic engine.
 *
 * Original research, 32-record dataset, and prototype engine by Komal Singh.
 * Modularized and wired to contract v1.0.0 by Aryan Kashyap.
 */
class DiagnosticEngine {
public:
    explicit DiagnosticEngine(std::string knowledge_base_path = "");

    bool isLoaded() const noexcept { return !kb_.empty(); }
    size_t recordCount() const noexcept { return kb_.size(); }
    const std::string& knowledge_base_path() const noexcept { return knowledge_base_path_; }
    const std::string& lastError() const noexcept { return last_error_; }
    const KnowledgeBase& knowledgeBase() const noexcept { return kb_; }
    const SafetyClassifier& safetyClassifier() const noexcept { return safety_; }

    DiagnosticResult evaluate(const SymptomInput& input, size_t top_k = 3) const;

private:
    std::string knowledge_base_path_;
    std::string last_error_;
    KnowledgeBase kb_;
    SafetyClassifier safety_;
};

}  // namespace repairlens
