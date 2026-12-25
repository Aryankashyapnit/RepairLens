#include "repairlens/knowledge_base.hpp"

#include <cctype>
#include <cstdlib>
#include <fstream>
#include <sstream>
#include <unordered_set>

namespace repairlens {
namespace {

std::string trimCopy(const std::string& s) {
    size_t start = 0;
    while (start < s.size() && std::isspace(static_cast<unsigned char>(s[start]))) ++start;
    size_t end = s.size();
    while (end > start && std::isspace(static_cast<unsigned char>(s[end - 1]))) --end;
    return s.substr(start, end - start);
}

std::string unescapeJson(const std::string& s) {
    std::string out;
    out.reserve(s.size());
    for (size_t i = 0; i < s.size(); ++i) {
        if (s[i] == '\\' && i + 1 < s.size()) {
            const char n = s[i + 1];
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

bool isEscaped(const std::string& s, size_t idx) {
    size_t backslashes = 0;
    while (idx > 0 && s[--idx] == '\\') ++backslashes;
    return (backslashes % 2) == 1;
}

std::string extractStringField(const std::string& obj, const std::string& key) {
    const std::string pattern = "\"" + key + "\"";
    size_t pos = obj.find(pattern);
    if (pos == std::string::npos) return "";
    pos = obj.find(':', pos + pattern.size());
    if (pos == std::string::npos) return "";
    ++pos;
    while (pos < obj.size() && std::isspace(static_cast<unsigned char>(obj[pos]))) ++pos;
    if (pos >= obj.size() || obj[pos] != '"') return "";
    size_t end = pos + 1;
    while (end < obj.size()) {
        if (obj[end] == '"' && !isEscaped(obj, end)) break;
        ++end;
    }
    if (end >= obj.size()) return "";
    return unescapeJson(obj.substr(pos + 1, end - pos - 1));
}

int extractIntField(const std::string& obj, const std::string& key) {
    const std::string pattern = "\"" + key + "\"";
    size_t pos = obj.find(pattern);
    if (pos == std::string::npos) return 0;
    pos = obj.find(':', pos + pattern.size());
    if (pos == std::string::npos) return 0;
    ++pos;
    while (pos < obj.size() && std::isspace(static_cast<unsigned char>(obj[pos]))) ++pos;
    return std::atoi(obj.c_str() + pos);
}

bool extractBoolField(const std::string& obj, const std::string& key) {
    const std::string pattern = "\"" + key + "\"";
    size_t pos = obj.find(pattern);
    if (pos == std::string::npos) return false;
    pos = obj.find(':', pos + pattern.size());
    if (pos == std::string::npos) return false;
    ++pos;
    while (pos < obj.size() && std::isspace(static_cast<unsigned char>(obj[pos]))) ++pos;
    return obj.compare(pos, 4, "true") == 0;
}

std::vector<std::string> extractStringArrayField(const std::string& obj, const std::string& key) {
    std::vector<std::string> result;
    const std::string pattern = "\"" + key + "\"";
    size_t pos = obj.find(pattern);
    if (pos == std::string::npos) return result;
    pos = obj.find('[', pos + pattern.size());
    if (pos == std::string::npos) return result;
    const size_t end = obj.find(']', pos);
    if (end == std::string::npos) return result;

    size_t cur = pos + 1;
    while (cur < end) {
        const size_t q1 = obj.find('"', cur);
        if (q1 == std::string::npos || q1 >= end) break;
        size_t q2 = q1 + 1;
        while (q2 < end) {
            if (obj[q2] == '"' && !isEscaped(obj, q2)) break;
            ++q2;
        }
        if (q2 >= end) break;
        result.push_back(unescapeJson(obj.substr(q1 + 1, q2 - q1 - 1)));
        cur = q2 + 1;
    }
    return result;
}

bool validateBalancedJson(const std::string& text) {
    const std::string trimmed = trimCopy(text);
    if (trimmed.empty() || (trimmed.front() != '{' && trimmed.front() != '[')) {
        return false;
    }
    int brace_depth = 0;
    int bracket_depth = 0;
    bool in_str = false;
    for (size_t i = 0; i < trimmed.size(); ++i) {
        const char c = trimmed[i];
        if (c == '"' && !isEscaped(trimmed, i)) {
            in_str = !in_str;
            continue;
        }
        if (in_str) continue;
        if (c == '{') ++brace_depth;
        else if (c == '}') {
            --brace_depth;
            if (brace_depth < 0) return false;
        } else if (c == '[') ++bracket_depth;
        else if (c == ']') {
            --bracket_depth;
            if (bracket_depth < 0) return false;
        }
    }
    return !in_str && brace_depth == 0 && bracket_depth == 0;
}

}  // namespace

bool KnowledgeBase::loadFromFile(const std::string& path, std::string* error_out) {
    records_.clear();
    return appendFromFile(path, error_out);
}

bool KnowledgeBase::appendFromFile(const std::string& path, std::string* error_out) {
    std::ifstream ifs(path, std::ios::binary);
    if (!ifs) {
        if (error_out) *error_out = "Could not open knowledge base file: " + path;
        return false;
    }
    std::ostringstream oss;
    oss << ifs.rdbuf();
    return appendFromJson(oss.str(), error_out);
}

bool KnowledgeBase::loadFromJson(const std::string& json_text, std::string* error_out) {
    records_.clear();
    return appendFromJson(json_text, error_out);
}

bool KnowledgeBase::appendFromJson(const std::string& json_text, std::string* error_out) {
    if (!validateBalancedJson(json_text)) {
        if (error_out) *error_out = "Knowledge base JSON is malformed or truncated.";
        return false;
    }

    size_t arr_start = json_text.find("\"records\"");
    if (arr_start == std::string::npos) {
        if (error_out) *error_out = "Knowledge base JSON missing 'records' array.";
        return false;
    }
    arr_start = json_text.find('[', arr_start);
    if (arr_start == std::string::npos) {
        if (error_out) *error_out = "Knowledge base 'records' is not an array.";
        return false;
    }

    std::unordered_set<std::string> seen_ids;
    for (const auto& existing : records_) {
        seen_ids.insert(existing.fault_id);
    }
    const size_t initial_size = records_.size();
    size_t cur = arr_start + 1;
    while (cur < json_text.size()) {
        // Stop at closing bracket of records array
        const size_t next_brace = json_text.find('{', cur);
        const size_t next_close = json_text.find(']', cur);
        if (next_brace == std::string::npos || (next_close != std::string::npos && next_close < next_brace)) {
            break;
        }

        int depth = 1;
        size_t obj_end = next_brace + 1;
        bool in_str = false;
        while (obj_end < json_text.size() && depth > 0) {
            const char c = json_text[obj_end];
            if (c == '"' && !isEscaped(json_text, obj_end)) in_str = !in_str;
            if (!in_str) {
                if (c == '{') ++depth;
                else if (c == '}') --depth;
            }
            ++obj_end;
        }
        if (depth != 0) {
            records_.resize(initial_size);
            if (error_out) *error_out = "Unterminated object inside 'records'.";
            return false;
        }

        const std::string obj = json_text.substr(next_brace, obj_end - next_brace);
        FaultRecord r;
        r.fault_id = extractStringField(obj, "fault_id");
        const std::string dev_cat = extractStringField(obj, "device_category");
        r.device_category = dev_cat.empty() ? "smartphones" : dev_cat;
        r.category = extractStringField(obj, "category");
        r.symptoms = extractStringField(obj, "symptoms");
        r.symptom_keywords = extractStringArrayField(obj, "symptom_keywords");
        r.contradictory_signals = extractStringArrayField(obj, "contradictory_signals");
        r.possible_causes = extractStringField(obj, "possible_causes");
        r.diagnostic_questions = extractStringField(obj, "diagnostic_questions");
        r.safe_troubleshooting_steps = extractStringField(obj, "safe_troubleshooting_steps");
        r.approved_action_ids = extractStringArrayField(obj, "approved_action_ids");
        r.risk_tier = extractIntField(obj, "risk_tier");
        r.risk_label = extractStringField(obj, "risk_label");
        r.mandatory_safety_stop = extractBoolField(obj, "mandatory_safety_stop");
        r.professional_referral_conditions =
            extractStringField(obj, "professional_referral_conditions");
        r.verified_source_link = extractStringField(obj, "verified_source_link");
        r.device_applicability = extractStringField(obj, "device_applicability");
        r.content_version = extractStringField(obj, "content_version");
        r.review_status = extractStringField(obj, "review_status");

        if (r.fault_id.empty()) {
            records_.resize(initial_size);
            if (error_out) *error_out = "Encountered fault record with missing fault_id.";
            return false;
        }
        if (!seen_ids.insert(r.fault_id).second) {
            records_.resize(initial_size);
            if (error_out) *error_out = "Duplicate fault_id detected: " + r.fault_id;
            return false;
        }
        records_.push_back(std::move(r));
        cur = obj_end;
    }

    if (records_.size() == initial_size) {
        if (error_out) *error_out = "Knowledge base contains zero fault records.";
        return false;
    }
    return true;
}

const FaultRecord* KnowledgeBase::findById(const std::string& fault_id) const {
    for (const auto& r : records_) {
        if (r.fault_id == fault_id) return &r;
    }
    return nullptr;
}

}  // namespace repairlens
