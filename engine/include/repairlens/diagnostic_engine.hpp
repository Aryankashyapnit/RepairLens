#pragma once

#include <string>

#include "repairlens/types.hpp"

namespace repairlens {

/**
 * Rule-based diagnostic engine interface.
 *
 * Owner: Komal.
 * Implementation is intentionally stubbed during repository initialization.
 */
class DiagnosticEngine {
public:
    explicit DiagnosticEngine(std::string knowledge_base_path = "");

    DiagnosticResult evaluate(const SymptomInput& input) const;

    const std::string& knowledge_base_path() const noexcept;

private:
    std::string knowledge_base_path_;
};

}  // namespace repairlens
