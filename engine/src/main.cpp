#include <iostream>
#include <sstream>
#include <string>

#include "repairlens/diagnostic_engine.hpp"
#include "repairlens/json_protocol.hpp"

int main(int argc, char* argv[]) {
    std::string kb_path;
    bool json_mode = false;
    std::string query_text;

    for (int i = 1; i < argc; ++i) {
        const std::string arg = argv[i];
        if (arg == "--json") {
            json_mode = true;
        } else if (arg == "--kb" && i + 1 < argc) {
            kb_path = argv[++i];
        } else if (arg == "--query" && i + 1 < argc) {
            query_text = argv[++i];
        }
    }

    repairlens::DiagnosticEngine engine(kb_path);

    if (json_mode) {
        // Strict v1.0.0 contract mode: stdin JSON -> stdout JSON (no debug logs on stdout)
        std::ostringstream buffer;
        buffer << std::cin.rdbuf();
        repairlens::SymptomInput input;
        std::string parse_err;
        if (!repairlens::JsonProtocol::parseSymptomInput(buffer.str(), &input, &parse_err)) {
            repairlens::DiagnosticResult err_res;
            err_res.status = "error";
            err_res.message = parse_err;
            std::cout << repairlens::JsonProtocol::serializeResult(err_res) << "\n";
            return 2;
        }
        const auto result = engine.evaluate(input);
        std::cout << repairlens::JsonProtocol::serializeResult(result) << "\n";
        return 0;
    }

    if (!query_text.empty()) {
        repairlens::SymptomInput input;
        input.free_text = query_text;
        const auto result = engine.evaluate(input);
        std::cout << repairlens::JsonProtocol::serializeResult(result) << "\n";
        return 0;
    }

    // Default stdin mode behaves identically to --json for SubprocessEngineBridge compatibility
    std::ostringstream buffer;
    buffer << std::cin.rdbuf();
    const std::string raw = buffer.str();
    if (!raw.empty()) {
        repairlens::SymptomInput input;
        std::string parse_err;
        if (!repairlens::JsonProtocol::parseSymptomInput(raw, &input, &parse_err)) {
            repairlens::DiagnosticResult err_res;
            err_res.status = "error";
            err_res.message = parse_err;
            std::cout << repairlens::JsonProtocol::serializeResult(err_res) << "\n";
            return 2;
        }
        const auto result = engine.evaluate(input);
        std::cout << repairlens::JsonProtocol::serializeResult(result) << "\n";
        return 0;
    }

    repairlens::DiagnosticResult status_res;
    status_res.status = engine.isLoaded() ? "ok" : "unavailable";
    status_res.message = engine.isLoaded()
                             ? "RepairLens diagnostic engine ready."
                             : engine.lastError();
    std::cout << repairlens::JsonProtocol::serializeResult(status_res) << "\n";
    return engine.isLoaded() ? 0 : 1;
}
