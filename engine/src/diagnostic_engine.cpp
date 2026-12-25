#include "repairlens/diagnostic_engine.hpp"

#include <algorithm>
#include <cctype>
#include <sstream>
#include <unordered_set>
#include <utility>

namespace repairlens {
namespace {

std::string toLower(std::string s) {
    std::transform(s.begin(), s.end(), s.begin(), [](unsigned char c) {
        return static_cast<char>(std::tolower(c));
    });
    return s;
}

std::string trim(const std::string& s) {
    size_t a = 0;
    while (a < s.size() && std::isspace(static_cast<unsigned char>(s[a]))) ++a;
    size_t b = s.size();
    while (b > a && std::isspace(static_cast<unsigned char>(s[b - 1]))) --b;
    return s.substr(a, b - a);
}

std::vector<std::string> splitChecks(const std::string& text) {
    std::vector<std::string> out;
    std::istringstream iss(text);
    std::string part;
    while (std::getline(iss, part, ';')) {
        const std::string cleaned = trim(part);
        if (!cleaned.empty()) out.push_back(cleaned);
    }
    return out;
}

const std::unordered_set<std::string>& stopwords() {
    static const std::unordered_set<std::string> kStop = {
        "the", "and", "for", "with", "from", "that", "this", "are", "not",
        "your", "into", "when", "after", "before", "over", "under", "only",
        "while", "during", "about", "some", "more", "less", "very", "still",
        "back", "just", "like", "also", "even", "then", "than", "have", "has",
        "been", "was", "were", "does", "did", "will", "can", "may", "should",
        "most", "all", "any", "but", "out", "off", "my", "phone", "device",
        "its", "too", "really", "keeps", "getting", "started", "today", "yesterday"
    };
    return kStop;
}

std::vector<std::string> tokenize(const std::string& text) {
    const std::string lower = toLower(text);
    std::vector<std::string> tokens;
    std::string cur;
    for (char c : lower) {
        if (std::isalnum(static_cast<unsigned char>(c))) {
            cur += c;
        } else if (!cur.empty()) {
            if (cur.size() >= 3 && stopwords().count(cur) == 0) {
                tokens.push_back(cur);
            }
            cur.clear();
        }
    }
    if (!cur.empty() && cur.size() >= 3 && stopwords().count(cur) == 0) {
        tokens.push_back(cur);
    }
    return tokens;
}

std::string mapSeverity(int risk_tier) {
    if (risk_tier >= 2) return "high";
    if (risk_tier == 1) return "medium";
    return "low";
}

std::string expandSynonyms(const std::string& combined) {
    std::string extra;
    if (combined.find("rapid_battery_drain") != std::string::npos) extra += " rapid battery drain fast ";
    if (combined.find("unusually_warm") != std::string::npos) extra += " hot warm overheating heat ";
    if (combined.find("charging_intermittent") != std::string::npos) extra += " loose charging cable port intermittent ";
    if (combined.find("screen_flicker") != std::string::npos) extra += " screen flickers flicker dim brightness ";
    if (combined.find("audio_failure") != std::string::npos) extra += " speaker microphone muffled quiet sound audio ";
    if (combined.find("exterior_damage") != std::string::npos) extra += " cracked glass shatter exterior damage ";
    if (combined.find("while_idle") != std::string::npos) extra += " overheating while idle ";
    if (combined.find("bootloop") != std::string::npos) extra += " boot loop restart stuck ";
    if (combined.find("touchscreen") != std::string::npos || combined.find("phantom") != std::string::npos ||
        combined.find("erratic") != std::string::npos) extra += " ghost touch erratic tapping ";
    if (combined.find("lagging") != std::string::npos || combined.find("stuttering") != std::string::npos ||
        combined.find("freezing") != std::string::npos || combined.find("storage") != std::string::npos) {
        extra += " slow lag freeze performance storage crash ";
    }
    if (combined.find("wifi") != std::string::npos || combined.find("wi-fi") != std::string::npos) {
        extra += " wifi network signal connection disconnect ";
    }
    if (combined.find("turns off") != std::string::npos || combined.find("shuts down") != std::string::npos) {
        extra += " unexpected shutdown percent battery ";
    }
    if (combined.find("pauses charging") != std::string::npos || combined.find("80 percent") != std::string::npos) {
        extra += " charging stops 80 optimized battery ";
    }
    if (combined.find("zero response") != std::string::npos || combined.find("no battery icon") != std::string::npos) {
        extra += " completely dead charging icon plugged ";
    }
    if (combined.find("speaker stops") != std::string::npos || combined.find("volume glitch") != std::string::npos) {
        extra += " speaker audio silent sound ";
    }
    if (combined.find("overnight") != std::string::npos && combined.find("battery") != std::string::npos) {
        extra += " rapid drain idle ";
    }
    return combined + extra;
}

struct RankedFault {
    const FaultRecord* record = nullptr;
    double score = 0.0;
};

}  // namespace

DiagnosticEngine::DiagnosticEngine(std::string knowledge_base_path)
    : knowledge_base_path_(std::move(knowledge_base_path)) {
    static const std::vector<std::string> kCategoryFiles = {
        "laptops.json",
        "air_conditioners.json",
        "refrigerators.json",
        "washing_machines.json",
        "televisions.json",
    };

    if (!knowledge_base_path_.empty()) {
        kb_.loadFromFile(knowledge_base_path_, &last_error_);
        const size_t slash = knowledge_base_path_.find_last_of("/\\");
        const std::string base_dir =
            slash == std::string::npos ? "." : knowledge_base_path_.substr(0, slash);
        for (const auto& cf : kCategoryFiles) {
            std::string ignored;
            kb_.appendFromFile(base_dir + "/categories/" + cf, &ignored);
        }
    } else {
        const std::vector<std::string> candidates = {
            "engine/knowledge_base/repairlens_faults.json",
            "knowledge_base/repairlens_faults.json",
            "../engine/knowledge_base/repairlens_faults.json",
            "repairlens_faults.json"
        };
        for (const auto& candidate : candidates) {
            std::string err;
            if (kb_.loadFromFile(candidate, &err)) {
                knowledge_base_path_ = candidate;
                last_error_.clear();
                const size_t slash = candidate.find_last_of("/\\");
                const std::string base_dir =
                    slash == std::string::npos ? "." : candidate.substr(0, slash);
                for (const auto& cf : kCategoryFiles) {
                    std::string ignored;
                    kb_.appendFromFile(base_dir + "/categories/" + cf, &ignored);
                }
                return;
            }
            last_error_ = err;
        }
    }
}

DiagnosticResult DiagnosticEngine::evaluate(const SymptomInput& input, size_t top_k) const {
    DiagnosticResult result;
    result.contract_version = kContractVersion;

    std::ostringstream combined_stream;
    for (const auto& s : input.symptoms) combined_stream << s << " ";
    if (!input.free_text.empty()) combined_stream << input.free_text << " ";
    for (const auto& kv : input.questionnaire_answers) {
        combined_stream << kv.first << " " << kv.second << " ";
    }
    const std::string raw_combined = combined_stream.str();
    const std::string lower_combined = toLower(expandSynonyms(raw_combined));

    // Mandatory safety gate runs before knowledge lookup or ranking
    const SafetyAssessment safety = safety_.classify(raw_combined);
    if (safety.is_critical) {
        result.status = "ok";
        result.safety_stop_triggered = true;
        result.triggered_hazards = safety.triggered_hazards;
        result.message = safety.guidance;

        DiagnosticFinding stop_finding;
        stop_finding.rule_id = "RL-SAFETY-STOP";
        stop_finding.probable_cause =
            safety.triggered_hazards.empty()
                ? "Critical safety hazard reported"
                : safety.triggered_hazards.front();
        stop_finding.severity = "high";
        stop_finding.risk_tier = 3;
        stop_finding.mandatory_safety_stop = true;
        stop_finding.recommended_checks = {
            "Unplug or disconnect the device from power if safe to do so.",
            "Move away from heat, smoke, water, or flammable materials.",
            "Do not open the enclosure, touch internal wiring, or bypass safety switches."
        };
        result.findings.push_back(std::move(stop_finding));
        return result;
    }

    if (kb_.empty()) {
        result.status = "unavailable";
        result.message = last_error_.empty()
                             ? "Diagnostic knowledge base is not loaded."
                             : last_error_;
        return result;
    }

    const std::vector<std::string> tokens = tokenize(lower_combined);
    if (tokens.empty()) {
        result.status = "ok";
        result.message =
            "Insufficient evidence to match a fault record. Please describe specific symptoms.";
        return result;
    }

    const std::string requested_cat = toLower(trim(input.device_category));
    const bool filter_by_category =
        !requested_cat.empty() && requested_cat != "auto" && requested_cat != "all";

    std::vector<RankedFault> ranked;
    bool skipped_unreviewed = false;
    for (const auto& rec : kb_.records()) {
        if (filter_by_category && toLower(rec.device_category) != requested_cat) {
            continue;
        }
        if (!input.include_unreviewed && rec.review_status == "ai_draft_pending_review") {
            skipped_unreviewed = true;
            continue;
        }
        double score = 0.0;
        const std::string sym_lower = toLower(rec.symptoms);
        const std::string cat_lower = toLower(rec.category);
        const std::string causes_lower = toLower(rec.possible_causes);

        // Apply contradiction penalties
        for (const auto& contra : rec.contradictory_signals) {
            if (!contra.empty() && lower_combined.find(toLower(contra)) != std::string::npos) {
                score -= 3.0;
            }
        }

        for (const auto& qt : tokens) {
            bool hit = false;
            for (const auto& kw : rec.symptom_keywords) {
                const std::string kw_lower = toLower(kw);
                if (qt == kw_lower) {
                    score += 2.5;
                    hit = true;
                    break;
                }
                if (qt.size() >= 5 && kw_lower.size() >= 5 &&
                    (kw_lower.find(qt) == 0 || qt.find(kw_lower) == 0)) {
                    score += 1.25;
                    hit = true;
                    break;
                }
            }
            if (!hit && sym_lower.find(qt) != std::string::npos) {
                score += 1.0;
                hit = true;
            }
            if (cat_lower.find(qt) != std::string::npos) score += 0.75;
            if (!hit && causes_lower.find(qt) != std::string::npos) score += 0.4;
        }

        if (score >= 1.5) {
            ranked.push_back({&rec, score});
        }
    }

    if (ranked.empty()) {
        result.status = "ok";
        result.message = skipped_unreviewed
            ? "This device category is experimental and pending technician review. Safe triage and professional referral are provided without unreviewed repair instructions."
            : "Insufficient evidence to identify a specific fault hypothesis. Consider a certified technician inspection.";
        return result;
    }

    std::sort(ranked.begin(), ranked.end(), [](const RankedFault& a, const RankedFault& b) {
        if (a.score != b.score) return a.score > b.score;
        return a.record->risk_tier > b.record->risk_tier;
    });

    if (ranked.size() > top_k) ranked.resize(top_k);

    // Defense in depth: if the top-ranked match is marked mandatory_safety_stop,
    // escalate immediately to RL-SAFETY-STOP even if phrasing bypassed SafetyClassifier.
    if (!ranked.empty() &&
        (ranked.front().record->mandatory_safety_stop || ranked.front().record->risk_tier >= 3)) {
        const auto& rf = ranked.front();
        result.status = "ok";
        result.safety_stop_triggered = true;
        result.triggered_hazards.push_back(rf.record->category);
        result.message =
            "MANDATORY SAFETY STOP: Unplug from power and turn off if safe. "
            "Place on a non-flammable surface away from heat or bedding. "
            "Do not open, press, puncture, or charge this device. "
            "Consult a certified technician immediately.";

        DiagnosticFinding stop_finding;
        stop_finding.rule_id = "RL-SAFETY-STOP";
        stop_finding.probable_cause = rf.record->category;
        stop_finding.severity = "high";
        stop_finding.risk_tier = 3;
        stop_finding.mandatory_safety_stop = true;
        stop_finding.recommended_checks = {
            "Unplug or disconnect the device from power if safe to do so.",
            "Move away from heat, smoke, water, or flammable materials.",
            "Do not open the enclosure, touch internal wiring, or bypass safety switches."
        };
        result.findings.push_back(std::move(stop_finding));
        return result;
    }

    result.status = "ok";
    for (const auto& rf : ranked) {
        const auto& rec = *rf.record;
        DiagnosticFinding f;
        f.rule_id = rec.fault_id;
        f.probable_cause = rec.possible_causes.empty() ? rec.symptoms : rec.possible_causes;
        f.severity = mapSeverity(rec.risk_tier);
        f.recommended_checks = safety_.filterApprovedSteps(splitChecks(rec.safe_troubleshooting_steps));
        f.category = rec.category;
        f.follow_up_question = rec.diagnostic_questions;
        f.source_url = rec.verified_source_link;
        f.review_status = rec.review_status;
        f.risk_tier = rec.risk_tier;
        f.mandatory_safety_stop = rec.mandatory_safety_stop;
        result.findings.push_back(std::move(f));
    }

    return result;
}

}  // namespace repairlens
