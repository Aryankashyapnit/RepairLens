#pragma once

#include <string>
#include <vector>

#include "repairlens/types.hpp"

namespace repairlens {

/**
 * Loads and strictly validates the RepairLens JSON fault knowledge base.
 * Rejects truncated, malformed, or duplicate-ID JSON files explicitly.
 */
class KnowledgeBase {
public:
    bool loadFromFile(const std::string& path, std::string* error_out = nullptr);
    bool appendFromFile(const std::string& path, std::string* error_out = nullptr);
    bool loadFromJson(const std::string& json_text, std::string* error_out = nullptr);
    bool appendFromJson(const std::string& json_text, std::string* error_out = nullptr);

    const std::vector<FaultRecord>& records() const noexcept { return records_; }
    size_t size() const noexcept { return records_.size(); }
    bool empty() const noexcept { return records_.empty(); }

    const FaultRecord* findById(const std::string& fault_id) const;

private:
    std::vector<FaultRecord> records_;
};

}  // namespace repairlens
