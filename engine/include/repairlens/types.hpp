#pragma once

#include <string>
#include <vector>

namespace repairlens {

inline constexpr const char* kContractVersion = "1.0.0";

struct SymptomInput {
    std::string contract_version = kContractVersion;
    std::string device_category = "auto";  // "auto", "smartphones", "laptops", "air_conditioners", etc.
    std::string device_model = "unknown";
    std::vector<std::string> symptoms;
    std::vector<std::pair<std::string, std::string>> questionnaire_answers;
    std::string free_text;
    bool include_unreviewed = false;
};

struct DiagnosticFinding {
    std::string rule_id;
    std::string probable_cause;
    std::string severity;  // "low", "medium", "high"
    std::vector<std::string> recommended_checks;
    // Extended metadata preserved for explainability (ignored by strict v1.0.0 clients)
    std::string category;
    std::string follow_up_question;
    std::string source_url;
    std::string review_status;
    int risk_tier = 0;
    bool mandatory_safety_stop = false;
};

struct DiagnosticResult {
    std::string contract_version = kContractVersion;
    std::string status = "unavailable";  // "ok", "not_implemented", "unavailable", "error"
    std::vector<DiagnosticFinding> findings;
    std::string message;
    bool safety_stop_triggered = false;
    std::vector<std::string> triggered_hazards;
};

struct FaultRecord {
    std::string fault_id;
    std::string device_category = "smartphones";
    std::string category;
    std::string symptoms;
    std::vector<std::string> symptom_keywords;
    std::vector<std::string> contradictory_signals;
    std::string possible_causes;
    std::string diagnostic_questions;
    std::string safe_troubleshooting_steps;
    std::vector<std::string> approved_action_ids;
    int risk_tier = 0;
    std::string risk_label;
    bool mandatory_safety_stop = false;
    std::string professional_referral_conditions;
    std::string verified_source_link;
    std::string device_applicability;
    std::string content_version;
    std::string review_status;
};

struct SafetyAssessment {
    bool is_critical = false;
    std::vector<std::string> triggered_hazards;
    std::string guidance;
};

}  // namespace repairlens
