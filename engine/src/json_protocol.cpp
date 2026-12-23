#include "repairlens/json_protocol.hpp"

#include <cctype>
#include <sstream>

namespace repairlens {
namespace {

bool isEscaped(const std::string& s, size_t idx) {
    size_t backslashes = 0;
    while (idx > 0 && s[--idx] == '\\') ++backslashes;
    return (backslashes % 2) == 1;
}

std::string unescape(const std::string& s) {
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

std::string extractString(const std::string& obj, const std::string& key) {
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
    return unescape(obj.substr(pos + 1, end - pos - 1));
}

std::vector<std::string> extractStringArray(const std::string& obj, const std::string& key) {
    std::vector<std::string> out;
    const std::string pattern = "\"" + key + "\"";
    size_t pos = obj.find(pattern);
    if (pos == std::string::npos) return out;
    pos = obj.find('[', pos + pattern.size());
    if (pos == std::string::npos) return out;
    const size_t end = obj.find(']', pos);
    if (end == std::string::npos) return out;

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
        out.push_back(unescape(obj.substr(q1 + 1, q2 - q1 - 1)));
        cur = q2 + 1;
    }
    return out;
}

bool isBalancedObject(const std::string& text) {
    size_t first = 0;
    while (first < text.size() && std::isspace(static_cast<unsigned char>(text[first]))) ++first;
    if (first >= text.size() || text[first] != '{') return false;
    int depth = 0;
    bool in_str = false;
    for (size_t i = first; i < text.size(); ++i) {
        const char c = text[i];
        if (c == '"' && !isEscaped(text, i)) {
            in_str = !in_str;
            continue;
        }
        if (in_str) continue;
        if (c == '{') ++depth;
        else if (c == '}') {
            --depth;
            if (depth < 0) return false;
        }
    }
    return !in_str && depth == 0;
}

std::string serializeStringArray(const std::vector<std::string>& items) {
    std::ostringstream oss;
    oss << "[";
    for (size_t i = 0; i < items.size(); ++i) {
        if (i > 0) oss << ",";
        oss << "\"" << JsonProtocol::escape(items[i]) << "\"";
    }
    oss << "]";
    return oss.str();
}

}  // namespace

std::string JsonProtocol::escape(const std::string& value) {
    std::string out;
    out.reserve(value.size() + 8);
    for (unsigned char c : value) {
        switch (c) {
            case '"': out += "\\\""; break;
            case '\\': out += "\\\\"; break;
            case '\b': out += "\\b"; break;
            case '\f': out += "\\f"; break;
            case '\n': out += "\\n"; break;
            case '\r': out += "\\r"; break;
            case '\t': out += "\\t"; break;
            default:
                if (c < 0x20) {
                    static constexpr char kHex[] = "0123456789abcdef";
                    out += "\\u00";
                    out += kHex[(c >> 4) & 0x0f];
                    out += kHex[c & 0x0f];
                } else {
                    out += static_cast<char>(c);
                }
                break;
        }
    }
    return out;
}

bool JsonProtocol::parseSymptomInput(
    const std::string& json_text,
    SymptomInput* out,
    std::string* error_out
) {
    if (!out || !isBalancedObject(json_text)) {
        if (error_out) *error_out = "Invalid JSON input payload.";
        return false;
    }

    SymptomInput parsed;
    const std::string version = extractString(json_text, "contract_version");
    parsed.contract_version = version.empty() ? kContractVersion : version;
    const std::string cat = extractString(json_text, "device_category");
    parsed.device_category = cat.empty() ? "auto" : cat;
    const std::string model = extractString(json_text, "device_model");
    parsed.device_model = model.empty() ? "unknown" : model;
    parsed.symptoms = extractStringArray(json_text, "symptoms");
    parsed.free_text = extractString(json_text, "free_text");
    const size_t inc_pos = json_text.find("\"include_unreviewed\"");
    if (inc_pos != std::string::npos) {
        const size_t colon = json_text.find(':', inc_pos);
        if (colon != std::string::npos) {
            size_t v = colon + 1;
            while (v < json_text.size() && std::isspace(static_cast<unsigned char>(json_text[v]))) ++v;
            parsed.include_unreviewed = (json_text.compare(v, 4, "true") == 0);
        }
    }

    // Extract string-to-string pairs inside questionnaire_answers if present
    size_t qa_pos = json_text.find("\"questionnaire_answers\"");
    if (qa_pos != std::string::npos) {
        const size_t obj_start = json_text.find('{', qa_pos);
        const size_t obj_end = obj_start == std::string::npos ? std::string::npos
                                                              : json_text.find('}', obj_start);
        if (obj_start != std::string::npos && obj_end != std::string::npos) {
            const std::string qa_obj = json_text.substr(obj_start + 1, obj_end - obj_start - 1);
            size_t cur = 0;
            while (cur < qa_obj.size()) {
                const size_t k1 = qa_obj.find('"', cur);
                if (k1 == std::string::npos) break;
                size_t k2 = k1 + 1;
                while (k2 < qa_obj.size() && !(qa_obj[k2] == '"' && !isEscaped(qa_obj, k2))) ++k2;
                const size_t colon = qa_obj.find(':', k2 + 1);
                if (colon == std::string::npos) break;
                const size_t v1 = qa_obj.find('"', colon + 1);
                if (v1 == std::string::npos) break;
                size_t v2 = v1 + 1;
                while (v2 < qa_obj.size() && !(qa_obj[v2] == '"' && !isEscaped(qa_obj, v2))) ++v2;
                if (k2 < qa_obj.size() && v2 < qa_obj.size()) {
                    parsed.questionnaire_answers.emplace_back(
                        unescape(qa_obj.substr(k1 + 1, k2 - k1 - 1)),
                        unescape(qa_obj.substr(v1 + 1, v2 - v1 - 1))
                    );
                }
                cur = v2 + 1;
            }
        }
    }

    *out = std::move(parsed);
    return true;
}

std::string JsonProtocol::serializeResult(const DiagnosticResult& result) {
    std::ostringstream oss;
    oss << "{"
        << "\"contract_version\":\"" << escape(result.contract_version) << "\","
        << "\"status\":\"" << escape(result.status) << "\","
        << "\"findings\":[";

    for (size_t i = 0; i < result.findings.size(); ++i) {
        const auto& f = result.findings[i];
        if (i > 0) oss << ",";
        oss << "{"
            << "\"rule_id\":\"" << escape(f.rule_id) << "\","
            << "\"probable_cause\":\"" << escape(f.probable_cause) << "\","
            << "\"severity\":\"" << escape(f.severity) << "\","
            << "\"recommended_checks\":" << serializeStringArray(f.recommended_checks)
            << "}";
    }

    oss << "],\"message\":";
    if (result.message.empty()) {
        oss << "null";
    } else {
        oss << "\"" << escape(result.message) << "\"";
    }
    oss << "}";
    return oss.str();
}

}  // namespace repairlens
