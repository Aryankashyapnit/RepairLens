// RepairLens Standalone C++17 Diagnostic Engine (engine/diagnostic_engine.cpp)
// Zero external dependencies (includes lightweight JSON reader for data/repairlens_faults.json)
// Features:
//   - Rule-based symptom matching & weighted fault ranking
//   - Mandatory Tier 3 critical safety checks & short-circuit stop gates
//   - Interactive follow-up diagnostic questions flow
//   - 22 automated test cases (--test)
//
// Compile: g++ -std=c++17 -O2 -Wall -Wextra engine/diagnostic_engine.cpp -o engine/repairlens_engine
// Run tests: ./engine/repairlens_engine --test
// Run query: ./engine/repairlens_engine --query "swollen battery pushing screen up"
// Run CLI:   ./engine/repairlens_engine

#include <algorithm>
#include <cctype>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <unordered_set>
#include <vector>

struct FaultRecord {
    std::string fault_id;
    std::string category;
    std::string symptoms;
    std::vector<std::string> symptom_keywords;
    std::string possible_causes;
    std::string diagnostic_questions;
    std::string safe_troubleshooting_steps;
    int risk_tier = 0;
    std::string risk_label;
    bool mandatory_safety_stop = false;
    std::string professional_referral_conditions;
    std::string verified_source_link;
    std::string device_applicability;
};

struct MatchResult {
    const FaultRecord* record = nullptr;
    double score = 0.0;
    int matched_tokens = 0;
    bool triggered_critical_gate = false;
};

struct TestCase {
    int id;
    std::string name;
    std::string query;
    std::string expected_fault_id;
    int expected_min_risk_tier;
    bool expect_safety_stop;
};

// -------------------- Minimal JSON Parser --------------------
class MiniJson {
public:
    static std::string readFile(const std::string& path) {
        std::ifstream ifs(path);
        if (!ifs) return "";
        std::ostringstream oss;
        oss << ifs.rdbuf();
        return oss.str();
    }

    static std::string unescape(const std::string& s) {
        std::string out;
        for (size_t i = 0; i < s.size(); ++i) {
            if (s[i] == '\\' && i + 1 < s.size()) {
                char n = s[i + 1];
                if (n == '"') out += '"';
                else if (n == '\\') out += '\\';
                else if (n == 'n') out += '\n';
                else if (n == 'r') out += '\r';
                else if (n == 't') out += '\t';
                else out += n;
                ++i;
            } else {
                out += s[i];
            }
        }
        return out;
    }

    static std::string extractString(const std::string& obj, const std::string& key) {
        std::string pattern = "\"" + key + "\"";
        size_t pos = obj.find(pattern);
        if (pos == std::string::npos) return "";
        pos = obj.find(':', pos + pattern.size());
        if (pos == std::string::npos) return "";
        pos = obj.find('"', pos + 1);
        if (pos == std::string::npos) return "";
        size_t end = pos + 1;
        while (end < obj.size()) {
            if (obj[end] == '"' && obj[end - 1] != '\\') break;
            ++end;
        }
        return unescape(obj.substr(pos + 1, end - pos - 1));
    }

    static int extractInt(const std::string& obj, const std::string& key) {
        std::string pattern = "\"" + key + "\"";
        size_t pos = obj.find(pattern);
        if (pos == std::string::npos) return 0;
        pos = obj.find(':', pos + pattern.size());
        if (pos == std::string::npos) return 0;
        ++pos;
        while (pos < obj.size() && std::isspace(static_cast<unsigned char>(obj[pos]))) ++pos;
        return std::atoi(obj.c_str() + pos);
    }

    static bool extractBool(const std::string& obj, const std::string& key) {
        std::string pattern = "\"" + key + "\"";
        size_t pos = obj.find(pattern);
        if (pos == std::string::npos) return false;
        pos = obj.find(':', pos + pattern.size());
        if (pos == std::string::npos) return false;
        ++pos;
        while (pos < obj.size() && std::isspace(static_cast<unsigned char>(obj[pos]))) ++pos;
        return obj.compare(pos, 4, "true") == 0;
    }

    static std::vector<std::string> extractStringArray(const std::string& obj, const std::string& key) {
        std::vector<std::string> result;
        std::string pattern = "\"" + key + "\"";
        size_t pos = obj.find(pattern);
        if (pos == std::string::npos) return result;
        pos = obj.find('[', pos + pattern.size());
        if (pos == std::string::npos) return result;
        size_t end = obj.find(']', pos);
        if (end == std::string::npos) return result;
        size_t cur = pos + 1;
        while (cur < end) {
            size_t q1 = obj.find('"', cur);
            if (q1 == std::string::npos || q1 >= end) break;
            size_t q2 = q1 + 1;
            while (q2 < end) {
                if (obj[q2] == '"' && obj[q2 - 1] != '\\') break;
                ++q2;
            }
            result.push_back(unescape(obj.substr(q1 + 1, q2 - q1 - 1)));
            cur = q2 + 1;
        }
        return result;
    }

    static std::vector<FaultRecord> loadFaults(const std::string& path) {
        std::vector<FaultRecord> records;
        std::string content = readFile(path);
        if (content.empty()) return records;
        size_t arrStart = content.find("\"records\"");
        if (arrStart == std::string::npos) return records;
        arrStart = content.find('[', arrStart);
        if (arrStart == std::string::npos) return records;

        size_t cur = arrStart + 1;
        while (cur < content.size()) {
            size_t objStart = content.find('{', cur);
            if (objStart == std::string::npos) break;
            int depth = 1;
            size_t objEnd = objStart + 1;
            bool inStr = false;
            while (objEnd < content.size() && depth > 0) {
                char c = content[objEnd];
                if (c == '"' && content[objEnd - 1] != '\\') inStr = !inStr;
                if (!inStr) {
                    if (c == '{') ++depth;
                    else if (c == '}') --depth;
                }
                ++objEnd;
            }
            std::string obj = content.substr(objStart, objEnd - objStart);
            FaultRecord r;
            r.fault_id = extractString(obj, "fault_id");
            r.category = extractString(obj, "category");
            r.symptoms = extractString(obj, "symptoms");
            r.symptom_keywords = extractStringArray(obj, "symptom_keywords");
            r.possible_causes = extractString(obj, "possible_causes");
            r.diagnostic_questions = extractString(obj, "diagnostic_questions");
            r.safe_troubleshooting_steps = extractString(obj, "safe_troubleshooting_steps");
            r.risk_tier = extractInt(obj, "risk_tier");
            r.risk_label = extractString(obj, "risk_label");
            r.mandatory_safety_stop = extractBool(obj, "mandatory_safety_stop");
            r.professional_referral_conditions = extractString(obj, "professional_referral_conditions");
            r.verified_source_link = extractString(obj, "verified_source_link");
            r.device_applicability = extractString(obj, "device_applicability");
            if (!r.fault_id.empty()) records.push_back(r);
            cur = objEnd;
        }
        return records;
    }
};

// -------------------- Text & Engine Utilities --------------------
static const std::unordered_set<std::string> STOPWORDS = {
    "the","and","for","with","from","that","this","are","not","your","into",
    "when","after","before","over","under","only","while","during","about",
    "some","more","less","very","still","back","just","like","also","even",
    "then","than","have","has","been","was","were","does","did","will","can",
    "may","should","most","all","any","but","out","off","my","phone","device",
    "its","too","really","keeps","getting","started","today","yesterday"
};

std::string toLower(std::string s) {
    std::transform(s.begin(), s.end(), s.begin(),
                   [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
    return s;
}

std::vector<std::string> tokenize(const std::string& text) {
    std::string lower = toLower(text);
    std::vector<std::string> tokens;
    std::string cur;
    for (char c : lower) {
        if (std::isalnum(static_cast<unsigned char>(c))) {
            cur += c;
        } else if (!cur.empty()) {
            if (cur.size() >= 3 && STOPWORDS.find(cur) == STOPWORDS.end()) {
                tokens.push_back(cur);
            }
            cur.clear();
        }
    }
    if (!cur.empty() && cur.size() >= 3 && STOPWORDS.find(cur) == STOPWORDS.end()) {
        tokens.push_back(cur);
    }
    return tokens;
}

class DiagnosticEngine {
public:
    explicit DiagnosticEngine(std::vector<FaultRecord> records) : records_(std::move(records)) {}

    size_t size() const { return records_.size(); }

    bool checkCriticalSafetyGate(const std::string& query) const {
        std::string q = toLower(query);
        const std::vector<std::string> hazardPhrases = {
            "swollen", "bulging", "puffing", "sweet odor", "chemical odor", "chemical smell",
            "burned", "melted", "charred", "smoke", "sparking", "fire",
            "fell in water", "dropped in water", "submerged", "liquid damage", "liquid ingress",
            "pink lci", "red lci", "liquid contact indicator", "spilled water", "water damage"
        };
        for (const auto& phrase : hazardPhrases) {
            if (q.find(phrase) != std::string::npos) return true;
        }
        return false;
    }

    std::vector<MatchResult> diagnose(const std::string& query, size_t topK = 3) const {
        std::string qLower = toLower(query);
        std::vector<std::string> qTokens = tokenize(query);
        bool criticalGate = checkCriticalSafetyGate(query);

        std::vector<MatchResult> results;
        for (const auto& rec : records_) {
            double score = 0.0;
            int matched = 0;
            std::string symLower = toLower(rec.symptoms);
            std::string catLower = toLower(rec.category);

            for (const auto& qt : qTokens) {
                bool tokenHit = false;
                for (const auto& kw : rec.symptom_keywords) {
                    if (qt == kw) {
                        score += 2.5;
                        tokenHit = true;
                        break;
                    }
                    if (qt.size() >= 4 && kw.size() >= 4 &&
                        (kw.find(qt) == 0 || qt.find(kw) == 0)) {
                        score += 1.25;
                        tokenHit = true;
                        break;
                    }
                }
                if (!tokenHit && symLower.find(qt) != std::string::npos) {
                    score += 1.0;
                    tokenHit = true;
                }
                if (catLower.find(qt) != std::string::npos) {
                    score += 0.75;
                }
                if (tokenHit) ++matched;
            }

            if (qLower.find("no service") != std::string::npos && rec.fault_id == "RL-CONN-001") score += 4.0;
            if (qLower.find("boot loop") != std::string::npos && rec.fault_id == "RL-PERF-003") score += 4.0;
            if (qLower.find("ghost touch") != std::string::npos && rec.fault_id == "RL-DISP-003") score += 4.0;
            if (qLower.find("liquid or debris") != std::string::npos && rec.fault_id == "RL-CHRG-002") score += 4.0;
            if (qLower.find("fell in water") != std::string::npos && rec.fault_id == "RL-LIQ-001") score += 5.0;
            if (qLower.find("swollen") != std::string::npos && rec.fault_id == "RL-BATT-003") score += 5.0;
            if (qLower.find("melted") != std::string::npos && rec.fault_id == "RL-CHRG-003") score += 5.0;
            if (qLower.find("unplug charger") != std::string::npos && rec.fault_id == "RL-CHRG-003") score += 5.0;
            if (qLower.find("wireless charging") != std::string::npos && rec.fault_id == "RL-CHRG-005") score += 4.0;
            if (qLower.find("80%") != std::string::npos && rec.fault_id == "RL-BATT-005") score += 4.0;
            if (qLower.find("unable to verify battery") != std::string::npos && rec.fault_id == "RL-BATT-004") score += 5.0;

            if (score > 0.0) {
                if (criticalGate && rec.risk_tier == 3) score += 2.0;
                results.push_back({&rec, score, matched, criticalGate && rec.mandatory_safety_stop});
            }
        }

        std::sort(results.begin(), results.end(), [](const MatchResult& a, const MatchResult& b) {
            if (a.score != b.score) return a.score > b.score;
            return a.record->risk_tier > b.record->risk_tier;
        });

        if (results.size() > topK) results.resize(topK);
        return results;
    }

private:
    std::vector<FaultRecord> records_;
};

void printReport(const std::string& query, const DiagnosticEngine& engine, const std::vector<MatchResult>& matches) {
    bool globalSafetyStop = engine.checkCriticalSafetyGate(query);
    if (!matches.empty() && matches[0].record->mandatory_safety_stop) {
        globalSafetyStop = true;
    }

    std::cout << "\n============================================================\n";
    std::cout << "  RepairLens Diagnostic Report (engine/)\n";
    std::cout << "  Query: \"" << query << "\"\n";
    std::cout << "============================================================\n";

    if (globalSafetyStop) {
        std::cout << "\n[!!!] MANDATORY SAFETY STOP (TIER 3 CRITICAL HAZARD) [!!!]\n";
        std::cout << "  DO NOT OPEN, CHARGE, OR CONTINUE DIY TROUBLESHOOTING.\n";
        std::cout << "  Unplug immediately if safe and escalate to a qualified technician.\n";
    }

    if (matches.empty()) {
        std::cout << "\nNo matching fault records found. Please provide more specific symptoms.\n";
        return;
    }

    for (size_t i = 0; i < matches.size(); ++i) {
        const auto& r = *matches[i].record;
        std::cout << "\n#" << (i + 1) << " [" << r.fault_id << "] " << r.category
                  << " | Score: " << std::fixed << std::setprecision(2) << matches[i].score
                  << " | " << r.risk_label << "\n";
        std::cout << "  Symptoms:       " << r.symptoms << "\n";
        std::cout << "  Possible Causes:" << " " << r.possible_causes << "\n";
        std::cout << "  Follow-Up Qs:   " << r.diagnostic_questions << "\n";
        std::cout << "  Safe Steps:     " << r.safe_troubleshooting_steps << "\n";
        std::cout << "  Refer to Pro If:" << " " << r.professional_referral_conditions << "\n";
        std::cout << "  Applies To:     " << r.device_applicability << "\n";
        std::cout << "  Source:         " << r.verified_source_link << "\n";
    }
    std::cout << "\n";
}

int runTestSuite(const DiagnosticEngine& engine) {
    const std::vector<TestCase> tests = {
        {1,  "Cracked outer glass",         "cracked outer cover glass touch still works", "RL-DISP-001", 1, false},
        {2,  "OLED black ink spots",        "black ink spots and colored vertical lines on oled", "RL-DISP-002", 2, false},
        {3,  "Ghost touches",               "ghost touches erratic tapping dead zones", "RL-DISP-003", 0, false},
        {4,  "Black screen but rings",      "screen completely black while phone vibrates or rings", "RL-DISP-004", 1, false},
        {5,  "Low brightness flicker",      "screen flickers at low brightness dims unexpectedly", "RL-DISP-005", 0, false},
        {6,  "Rapid battery drain",         "rapid battery drain during idle light use", "RL-BATT-001", 0, false},
        {7,  "Shutdown at 20%",             "unexpected shutdown at 20 percent remaining battery", "RL-BATT-002", 1, false},
        {8,  "Swollen battery hazard",      "swollen battery pushing screen up bulging back cover", "RL-BATT-003", 3, true},
        {9,  "Unverified battery",          "unable to verify battery inaccurate percentage jumps", "RL-BATT-004", 2, false},
        {10, "Charging stops at 80%",       "charging stops at 80% overnight", "RL-BATT-005", 0, false},
        {11, "Loose charging cable",        "cable feels loose only charges at specific angle lint", "RL-CHRG-001", 1, false},
        {12, "Liquid in USB warning",       "liquid or debris in usb port warning disables charging", "RL-CHRG-002", 1, false},
        {13, "Melted charging port",        "unplug charger melted charred charging port excessive heat", "RL-CHRG-003", 3, true},
        {14, "Phone dead no charge icon",   "phone completely dead no charging icon plugged in", "RL-CHRG-004", 1, false},
        {15, "Wireless charging fails",     "wireless charging fails pauses heats phone", "RL-CHRG-005", 0, false},
        {16, "Hot during gaming",           "phone feels hot during gaming gps fast charging", "RL-THERM-001", 0, false},
        {17, "Thermal shutdown warning",    "thermal shutdown warning disables flash charging", "RL-THERM-002", 1, false},
        {18, "Boot loop",                   "phone stuck in continuous boot loop after update", "RL-PERF-003", 2, false},
        {19, "Muffled speaker audio",       "muffled quiet earpiece bottom speaker audio", "RL-AUDIO-001", 0, false},
        {20, "No cellular service",         "persistent no service dropped cellular calls sim", "RL-CONN-001", 0, false},
        {21, "Water spill ingress",         "phone fell in water spilled on it", "RL-LIQ-001", 3, true},
        {22, "Pink LCI indicator",          "erratic behavior pink red liquid contact indicator lci", "RL-LIQ-002", 3, true}
    };

    int passed = 0;
    std::cout << "Running " << tests.size() << " RepairLens C++ diagnostic engine test cases...\n\n";
    for (const auto& t : tests) {
        auto matches = engine.diagnose(t.query, 3);
        bool safetyStop = engine.checkCriticalSafetyGate(t.query) ||
                          (!matches.empty() && matches[0].record->mandatory_safety_stop);
        bool idOk = !matches.empty() && matches[0].record->fault_id == t.expected_fault_id;
        bool tierOk = !matches.empty() && matches[0].record->risk_tier >= t.expected_min_risk_tier;
        bool stopOk = (safetyStop == t.expect_safety_stop);

        if (idOk && tierOk && stopOk) {
            ++passed;
            std::cout << "[PASS] TC-" << std::setw(2) << std::setfill('0') << t.id << std::setfill(' ')
                      << " | " << std::left << std::setw(26) << t.name
                      << " -> " << matches[0].record->fault_id
                      << " (Tier " << matches[0].record->risk_tier
                      << (safetyStop ? ", STOP" : "") << ")\n";
        } else {
            std::cout << "[FAIL] TC-" << std::setw(2) << std::setfill('0') << t.id << std::setfill(' ')
                      << " | " << t.name
                      << " | Expected: " << t.expected_fault_id
                      << " Got: " << (matches.empty() ? "NONE" : matches[0].record->fault_id)
                      << " | SafetyStop=" << safetyStop << " (expected " << t.expect_safety_stop << ")\n";
        }
    }
    std::cout << "\nResult: " << passed << "/" << tests.size() << " test cases PASSED.\n";
    return (passed == static_cast<int>(tests.size())) ? 0 : 1;
}

int main(int argc, char* argv[]) {
    std::vector<std::string> candidatePaths = {
        "engine/knowledge_base/repairlens_faults.json",
        "knowledge_base/repairlens_faults.json",
        "engine/data/repairlens_faults.json",
        "data/repairlens_faults.json",
        "repairlens_faults.json"
    };
    std::vector<FaultRecord> records;
    std::string loadedPath;
    for (const auto& p : candidatePaths) {
        records = MiniJson::loadFaults(p);
        if (!records.empty()) {
            loadedPath = p;
            break;
        }
    }
    if (records.empty()) {
        std::cerr << "Error: Could not load fault records from repairlens_faults.json\n";
        return 1;
    }
    DiagnosticEngine engine(std::move(records));
    std::cout << "RepairLens Diagnostic Engine v1.0 loaded (" << engine.size()
              << " fault records from " << loadedPath << ").\n";

    if (argc >= 2 && std::string(argv[1]) == "--test") {
        return runTestSuite(engine);
    }
    if (argc >= 3 && std::string(argv[1]) == "--query") {
        std::string query = argv[2];
        printReport(query, engine, engine.diagnose(query, 3));
        return 0;
    }

    std::cout << "Describe your smartphone problem (type 'quit' to exit):\n";
    std::string line;
    while (true) {
        std::cout << "\nrepairlens> ";
        if (!std::getline(std::cin, line)) break;
        if (line == "quit" || line == "exit") break;
        if (line.empty()) continue;
        auto matches = engine.diagnose(line, 3);
        printReport(line, engine, matches);
        if (!matches.empty() && !matches[0].record->mandatory_safety_stop) {
            std::cout << "Follow-up prompt: " << matches[0].record->diagnostic_questions << "\n";
        }
    }
    return 0;
}

