#pragma once

#include <string>
#include <vector>

namespace repairlens {

struct SymptomInput {
    std::string device_model;
    std::vector<std::string> symptoms;
};

struct DiagnosticFinding {
    std::string rule_id;
    std::string probable_cause;
    std::string severity;  // e.g. "low", "medium", "high"
    std::vector<std::string> recommended_checks;
};

struct DiagnosticResult {
    std::string status;  // e.g. "not_implemented", "ok"
    std::vector<DiagnosticFinding> findings;
};

}  // namespace repairlens
