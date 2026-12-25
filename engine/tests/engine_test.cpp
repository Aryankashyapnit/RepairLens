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

    // 6. Verify all 182 fault records (32 smartphones + 150 multi-category) load via DiagnosticEngine
    repairlens::DiagnosticEngine engine(REPAIRLENS_KB_PATH);
    assert(engine.isLoaded());
    assert(engine.recordCount() == 182);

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

    // 10. Multi-category knowledge base loaded (32 smartphones + 150 new category records = 182)
    assert(engine.recordCount() == 182);

    // 11. Strict review-status gate blocks ai_draft_pending_review by default
    repairlens::SymptomInput ac_gated;
    ac_gated.device_category = "air_conditioners";
    ac_gated.free_text = "split ac not cooling blowing warm air";
    const auto ac_gated_res = engine.evaluate(ac_gated);
    assert(ac_gated_res.status == "ok");
    assert(ac_gated_res.findings.empty());
    assert(ac_gated_res.message.find("pending technician review") != std::string::npos);

    // 12. Category-specific evaluation when include_unreviewed=true (AC & Washing Machine)
    repairlens::SymptomInput ac_in;
    ac_in.device_category = "air_conditioners";
    ac_in.free_text = "split ac not cooling blowing warm air";
    ac_in.include_unreviewed = true;
    const auto ac_res = engine.evaluate(ac_in);
    assert(ac_res.status == "ok");
    assert(!ac_res.findings.empty());
    assert(ac_res.findings.front().rule_id.rfind("AC-", 0) == 0);

    repairlens::SymptomInput wm_in;
    wm_in.device_category = "washing_machines";
    wm_in.free_text = "washer won't drain standing water";
    wm_in.include_unreviewed = true;
    const auto wm_res = engine.evaluate(wm_in);
    assert(wm_res.status == "ok");
    assert(!wm_res.findings.empty());
    assert(wm_res.findings.front().rule_id.rfind("WM-", 0) == 0);

    // 12. Universal electrical shock & refrigerant leak safety stops
    repairlens::SymptomInput shock_in;
    shock_in.device_category = "refrigerators";
    shock_in.free_text = "I felt an electric shock when touching the fridge door handle";
    const auto shock_res = engine.evaluate(shock_in);
    assert(shock_res.safety_stop_triggered);
    assert(shock_res.findings.front().rule_id == "RL-SAFETY-STOP");

    repairlens::SymptomInput gas_in;
    gas_in.device_category = "air_conditioners";
    gas_in.free_text = "hissing pipe and refrigerant leak smell";
    const auto gas_res = engine.evaluate(gas_in);
    assert(gas_res.safety_stop_triggered);

    // 13. Unsupported category returns empty findings cleanly
    repairlens::SymptomInput unsup_in;
    unsup_in.device_category = "industrial_cnc";
    unsup_in.free_text = "spindle alarm";
    const auto unsup_res = engine.evaluate(unsup_in);
    assert(unsup_res.status == "ok");
    assert(unsup_res.findings.empty());

    std::cout << "ALL engine_test assertions passed (" << covered << "/32 smartphone + 150 multi-category = " << engine.recordCount() << " total).\n";
    return 0;
}
