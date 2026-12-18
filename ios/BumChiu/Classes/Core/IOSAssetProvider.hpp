#pragma once

#include "AssetProvider.hpp"

#include <filesystem>

namespace bumchiu {

class IOSAssetProvider final : public AssetProvider {
public:
    explicit IOSAssetProvider(std::filesystem::path root);
    AssetPath resolve(const std::string& logicalPath) const override;
    bool exists(const std::string& logicalPath) const override;

private:
    std::filesystem::path root_;
};

}  // namespace bumchiu
