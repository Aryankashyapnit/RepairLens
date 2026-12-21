#pragma once

#include <string>

#include "repairlens/types.hpp"

namespace repairlens {

/**
 * Strict UTF-8 JSON protocol codec matching docs/engine-contract-v1.md (v1.0.0).
 * Keeps stdout strictly reserved for valid JSON payloads when invoked with --json.
 */
class JsonProtocol {
public:
    static std::string escape(const std::string& value);
    static bool parseSymptomInput(
        const std::string& json_text,
        SymptomInput* out,
        std::string* error_out = nullptr
    );
    static std::string serializeResult(const DiagnosticResult& result);
};

}  // namespace repairlens
