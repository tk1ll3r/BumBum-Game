#pragma once

#include "AssetProvider.hpp"

#include <functional>
#include <string>
#include <utility>

namespace bumchiu {

class LuaRuntime {
public:
    using Executor = std::function<bool(const std::string&)>;
    explicit LuaRuntime(const AssetProvider& assets) : assets_(assets) {}

    void setExecutor(Executor executor) { executor_ = std::move(executor); }
    bool prepareEntry(const std::string& logicalPath);
    bool isPrepared() const { return prepared_; }
    const std::string& lastError() const { return lastError_; }

private:
    const AssetProvider& assets_;
    bool prepared_ = false;
    std::string lastError_;
    Executor executor_;
};

}  // namespace bumchiu
