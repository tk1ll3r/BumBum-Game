#include "IOSAssetProvider.hpp"

#include <utility>

namespace bumchiu {

IOSAssetProvider::IOSAssetProvider(std::filesystem::path root)
    : root_(std::move(root)) {}

AssetPath IOSAssetProvider::resolve(const std::string& logicalPath) const {
    std::string normalized = logicalPath;
    while (normalized.rfind("ppyzres/", 0) == 0) normalized.erase(0, 8);
    const auto direct = root_ / normalized;
    if (std::filesystem::exists(direct)) {
        return {logicalPath, direct.string(), true};
    }
    // Character and effect assets sometimes use a PNG logical name while the
    // package stores JPEG color plus an alpha-mask PNG.
    const auto logical = direct.string();
    if (direct.extension() == ".png") {
        auto jpg = direct;
        jpg.replace_extension(".jpg");
        if (std::filesystem::exists(jpg)) return {logicalPath, jpg.string(), true};
        auto alpha = direct.parent_path() / (direct.stem().string() + "_alpha_mask.png");
        if (std::filesystem::exists(alpha)) return {logicalPath, alpha.string(), true};
    }
    return {logicalPath, logical, false};
}

bool IOSAssetProvider::exists(const std::string& logicalPath) const {
    return resolve(logicalPath).exists;
}

}  // namespace bumchiu
