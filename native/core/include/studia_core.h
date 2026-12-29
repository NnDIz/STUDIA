#pragma once

#include <string>

namespace studia::core {

// Stable C++ core API. Keep platform UI and storage concerns outside this layer.
[[nodiscard]] std::string version();
[[nodiscard]] bool is_valid_utf8(const std::string& value);

} // namespace studia::core
