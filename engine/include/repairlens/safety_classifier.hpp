#pragma once

#include <string>
#include <vector>

#include "repairlens/types.hpp"

namespace repairlens {

/**
 * Deterministic safety hazard classifier.
 * Detects structured and natural-language critical hazards, synonyms, and
 * common misspellings. Fail-closed on ambiguous hazardous input.
 */
class SafetyClassifier {
public:
    SafetyAssessment classify(const std::string& text) const;
    bool isCritical(const std::string& text) const;
    std::vector<std::string> filterApprovedSteps(const std::vector<std::string>& steps) const;
};

}  // namespace repairlens
