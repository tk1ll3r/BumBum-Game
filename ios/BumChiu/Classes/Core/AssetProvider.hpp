#pragma once

#include <string>

namespace bumchiu {

struct AssetPath {
    std::string logical;
    std::string resolved;
    bool exists = false;
};

class AssetProvider {
public:
    virtual ~AssetProvider() = default;
    virtual AssetPath resolve(const std::string& logicalPath) const = 0;
    virtual bool exists(const std::string& logicalPath) const = 0;
};

}  // namespace bumchiu
