#pragma once
#include <cstdint>

namespace ds41::tp2_reserve {
// Parse the optional launch setting without accepting signs, whitespace or overflow.
inline bool parse(const char* text, uint64_t& mib) noexcept {
    mib = 0;
    if (!text) return true;
    if (!*text || (*text == '0' && text[1])) return false;
    uint64_t value = 0;
    for (; *text; ++text) {
        if (*text < '0' || *text > '9') return false;
        value = value * 10 + static_cast<unsigned>(*text - '0');
        if (value > 65536) return false;
    }
    mib = value;
    return true;
}
template<class Budget>
inline void apply(Budget& budget, uint64_t extra_mib) noexcept {
    if (!extra_mib) return;
    if (budget.target_headroom_mib < budget.min_free_ram_mib)
        budget.target_headroom_mib = budget.min_free_ram_mib;
    budget.target_headroom_mib += extra_mib;
}
} // namespace ds41::tp2_reserve
