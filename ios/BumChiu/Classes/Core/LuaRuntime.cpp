#include "LuaRuntime.hpp"

namespace bumchiu {

bool LuaRuntime::prepareEntry(const std::string& logicalPath) {
    const AssetPath entry = assets_.resolve(logicalPath);
    if (!entry.exists) {
        prepared_ = false;
        lastError_ = "Lua entry missing: " + logicalPath;
        return false;
    }
    if (executor_ && !executor_(entry.resolved)) {
        prepared_ = false;
        lastError_ = "Lua execution failed: " + entry.resolved;
        return false;
    }
    prepared_ = true;
    lastError_.clear();
    return true;
}

}  // namespace bumchiu
