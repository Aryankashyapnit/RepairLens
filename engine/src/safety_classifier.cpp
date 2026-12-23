#include "repairlens/safety_classifier.hpp"

#include <algorithm>
#include <cctype>
#include <utility>

namespace repairlens {
namespace {

std::string toLowerAscii(std::string s) {
    std::transform(s.begin(), s.end(), s.begin(), [](unsigned char c) {
        return static_cast<char>(std::tolower(c));
    });
    return s;
}

struct HazardRule {
    const char* label;
    std::vector<const char*> phrases;
};

const std::vector<HazardRule>& hazardRules() {
    static const std::vector<HazardRule> kRules = {
        {
            "Battery swelling or lifted screen",
            {
                "swollen", "swelling", "swolen", "bulging", "bulge", "buldging",
                "puffing", "puffy battery", "expanding battery", "lifted screen",
                "screen popping", "back cover lifting", "sweet odor",
                "chemical odor", "chemical smell", "fruity smell"
            }
        },
        {
            "Smoke, burning smell, or sparks",
            {
                "smoke", "smoking", "smokin", "spark", "sparking", "sparks",
                "fire", "burning smell", "burnt smell", "burning odor",
                "melted", "melting", "charred", "singed", "flames"
            }
        },
        {
            "Abnormal overheating while idle",
            {
                "overheating while idle", "hot while idle", "burning hot",
                "too hot to hold", "screen off and hot", "idle overheating",
                "extremely hot", "overheatng", "unplug charger"
            }
        },
        {
            "Significant liquid exposure",
            {
                "fell in water", "dropped in water", "in water", "submerged", "liquid damage",
                "liquid ingress", "liquid spill", "spilled water", "water damage",
                "water spill", "pink lci", "red lci", "liquid contact indicator",
                "soaking wet", "dropped in toilet", "fell in toilet", "in toilet", "rain soaked"
            }
        },
        {
            "Serious physical damage or exposed glass",
            {
                "exposed glass", "sharp glass", "shattered back", "exposed battery",
                "punctured battery", "bent phone", "crushed phone", "cut finger",
                "heat gun", "remove the battery", "pry open", "puncture", "solder"
            }
        },
        {
            "Electrical shock or exposed live wiring",
            {
                "electric shock", "shocked me", "tingling shock", "exposed wire",
                "exposed wiring", "frayed cord", "bare wire", "breaker keeps tripping",
                "arcing", "electrical arc", "melted plug", "melted outlet"
            }
        },
        {
            "Gas or refrigerant leak hazard",
            {
                "gas leak", "smell gas", "rotten egg", "refrigerant leak",
                "chemical hiss", "hissing pipe", "freon smell"
            }
        },
        {
            "Moving component or pressurized hazard",
            {
                "jammed blade", "exposed spinning", "broken drum", "microwave sparking",
                "door won't latch microwave", "steam valve stuck"
            }
        },
    };
    return kRules;
}

const std::vector<const char*>& prohibitedActionTerms() {
    static const std::vector<const char*> kTerms = {
        "pry open", "open the back", "remove the battery", "puncture",
        "heat gun", "solder", "short circuit", "bypass fuse",
        "disassemble", "electrical probing", "open device",
        "discharge capacitor", "touch capacitor", "handle refrigerant",
        "bypass interlock", "bypass thermostat", "live circuit",
        "high voltage", "open microwave", "open inverter"
    };
    return kTerms;
}

}  // namespace

SafetyAssessment SafetyClassifier::classify(const std::string& text) const {
    SafetyAssessment result;
    const std::string lower = toLowerAscii(text);

    for (const auto& rule : hazardRules()) {
        for (const char* phrase : rule.phrases) {
            if (lower.find(phrase) != std::string::npos) {
                result.is_critical = true;
                result.triggered_hazards.emplace_back(rule.label);
                break;
            }
        }
    }

    if (result.is_critical) {
        result.guidance =
            "MANDATORY SAFETY STOP: Unplug from power and turn off if safe. "
            "Place on a non-flammable surface away from heat or bedding. "
            "Do not open, press, puncture, or charge this device. "
            "Consult a certified technician or emergency services if smoking.";
    }
    return result;
}

bool SafetyClassifier::isCritical(const std::string& text) const {
    return classify(text).is_critical;
}

std::vector<std::string> SafetyClassifier::filterApprovedSteps(
    const std::vector<std::string>& steps
) const {
    std::vector<std::string> safe;
    for (const auto& step : steps) {
        const std::string lower = toLowerAscii(step);
        bool blocked = false;
        for (const char* term : prohibitedActionTerms()) {
            if (lower.find(term) != std::string::npos) {
                blocked = true;
                break;
            }
        }
        if (!blocked && !step.empty()) {
            safe.push_back(step);
        }
    }
    return safe;
}

}  // namespace repairlens
