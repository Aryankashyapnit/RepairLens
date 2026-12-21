#include <cassert>
#include <iostream>
#include <string>
#include <vector>

#include "repairlens/diagnostic_engine.hpp"
#include "repairlens/json_protocol.hpp"
#include "repairlens/knowledge_base.hpp"
#include "repairlens/safety_classifier.hpp"

#ifndef REPAIRLENS_KB_PATH
#define REPAIRLENS_KB_PATH "knowledge_base/repairlens_faults.json"
#endif

int main() {
    // 1. Validate full 32-record knowledge base loads cleanly
    repairlens::KnowledgeBase kb;
    std::string kb_err;
    const bool loaded = kb.loadFromFile(REPAIRLENS_KB_PATH, &kb_err);
    assert(loaded && "Expected valid 32-record knowledge base");
    assert(kb.size() == 32);

    // 2. Reject truncated / malformed JSON explicitly
    repairlens::KnowledgeBase bad_kb;
    std::string bad_err;
    assert(!bad_kb.loadFromJson("{\"records\": [{\"fault_id\": \"X\"", &bad_err));
    assert(!bad_err.empty());

    // 3. Reject duplicate fault IDs
    const std::string dup_json =
        "{\"records\":[{\"fault_id\":\"DUP-1\",\"symptoms\":\"a\"},{\"fault_id\":\"DUP-1\",\"symptoms\":\"b\"}]}";
    assert(!bad_kb.loadFromJson(dup_json, &bad_err));

    // 4. Verify safety classifier catches critical hazards, synonyms & misspellings
    repairlens::SafetyClassifier safety;
    assert(safety.isCritical("battery is swollen and pushing screen up"));
    assert(safety.isCritical("swolen battery smell"));
    assert(safety.isCritical("smoke coming from charging port"));
    assert(safety.isCritical("phone dropped in water"));
    assert(safety.isCritical("overheating while idle"));
    assert(safety.isCritical("exposed glass cutting finger"));
    assert(!safety.isCritical("screen flickers at low brightness"));

    // 5. Verify prohibited DIY terms are filtered out
    const auto filtered = safety.filterApprovedSteps({
        "Back up data safely.",
        "Use a heat gun to pry open the back cover.",
        "Try a certified charging cable."
    });
    assert(filtered.size() == 2);

    // 6. Verify all 32 fault records are searchable via DiagnosticEngine
    repairlens::DiagnosticEngine engine(REPAIRLENS_KB_PATH);
    assert(engine.isLoaded());
    assert(engine.recordCount() == 32);

    int covered = 0;
    for (const auto& rec : kb.records()) {
        repairlens::SymptomInput inp;
        inp.device_model = "Google Pixel 8";
        inp.free_text = rec.symptoms;
        const auto res = engine.evaluate(inp, 3);
        assert(res.status == "ok");
        assert(!res.findings.empty());
        ++covered;
    }
    assert(covered == 32);

    // 7. Unknown / insufficient evidence returns empty findings cleanly
    repairlens::SymptomInput vague;
    vague.free_text = "xyzzy plugh qwerty";
    const auto vague_res = engine.evaluate(vague);
    assert(vague_res.status == "ok");
    assert(vague_res.findings.empty());

    // 8. Critical hazard short-circuits normal ranking
    repairlens::SymptomInput crit;
    crit.free_text = "my phone has a swolen battery pushing the lifted screen";
    const auto crit_res = engine.evaluate(crit);
    assert(crit_res.safety_stop_triggered);
    assert(crit_res.findings.front().rule_id == "RL-SAFETY-STOP");

    // 9. JSON protocol round-trip & malformed input rejection
    repairlens::SymptomInput parsed;
    std::string p_err;
    assert(repairlens::JsonProtocol::parseSymptomInput(
        "{\"contract_version\":\"1.0.0\",\"device_model\":\"unknown\",\"symptoms\":[\"rapid_battery_drain\"],\"questionnaire_answers\":{\"onset\":\"past_week\"}}",
        &parsed,
        &p_err
    ));
    assert(parsed.device_model == "unknown");
    assert(parsed.symptoms.size() == 1);
    assert(parsed.questionnaire_answers.size() == 1);

    const std::string out_json = repairlens::JsonProtocol::serializeResult(vague_res);
    assert(out_json.find("\"contract_version\":\"1.0.0\"") != std::string::npos);
    assert(out_json.find("\"status\":\"ok\"") != std::string::npos);
    assert(!repairlens::JsonProtocol::parseSymptomInput("{bad json", &parsed, &p_err));

    std::cout << "ALL engine_test assertions passed (" << covered << "/32 fault records covered).\n";
    return 0;
}
