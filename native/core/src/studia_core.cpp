#include "studia_core.h"

namespace studia::core {

std::string version() {
    return "0.1.0";
}

bool is_valid_utf8(const std::string& value) {
    const auto* bytes = reinterpret_cast<const unsigned char*>(value.data());
    std::size_t i = 0;

    while (i < value.size()) {
        const unsigned char lead = bytes[i];
        std::size_t count = 0;
        unsigned int codepoint = 0;

        if (lead <= 0x7F) {
            ++i;
            continue;
        } else if ((lead & 0xE0) == 0xC0) {
            count = 1; codepoint = lead & 0x1F;
            if (codepoint < 0x02) return false; // Reject overlong ASCII.
        } else if ((lead & 0xF0) == 0xE0) {
            count = 2; codepoint = lead & 0x0F;
        } else if ((lead & 0xF8) == 0xF0) {
            count = 3; codepoint = lead & 0x07;
        } else {
            return false;
        }

        if (i + count >= value.size()) return false;
        for (std::size_t j = 1; j <= count; ++j) {
            const unsigned char next = bytes[i + j];
            if ((next & 0xC0) != 0x80) return false;
            codepoint = (codepoint << 6) | (next & 0x3F);
        }

        if ((count == 2 && codepoint < 0x800) ||
            (count == 3 && codepoint < 0x10000) ||
            codepoint > 0x10FFFF ||
            (codepoint >= 0xD800 && codepoint <= 0xDFFF)) {
            return false;
        }
        i += count + 1;
    }
    return true;
}

} // namespace studia::core
