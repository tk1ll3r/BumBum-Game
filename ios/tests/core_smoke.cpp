#include "../BumChiu/Classes/Core/GameRuntime.hpp"
#include "../BumChiu/Classes/Core/IOSAssetProvider.hpp"
#include "../BumChiu/Classes/Core/BackendConfig.hpp"

#include <cassert>
#include <filesystem>
#include <iostream>
#include <memory>

using namespace bumchiu;

class TestPlatform final : public PlatformBridge {
public:
    std::string writablePath() const override { return "."; }
    std::string deviceId() const override { return "test-device"; }
    void openUrl(const std::string&) override {}
    void showWebView(const std::string&) override {}
    void closeWebView() override {}
    void onLifecycleEvent(const std::string&) override {}
};

class TestAuth final : public AuthProvider {
public:
    void login(Callback callback) override { callback(true, "test-session"); }
    void fastLogin(Callback callback) override { callback(true, "test-session"); }
    void logout(Callback callback) override { callback(true, "logged-out"); }
};

int main(int argc, char** argv) {
    assert(argc == 2);
    auto platform = std::make_shared<TestPlatform>();
    auto assets = std::make_shared<IOSAssetProvider>(std::filesystem::path(argv[1]));
    GameRuntime runtime(platform);
    runtime.setAssetProvider(assets);
    runtime.setAuth(std::make_shared<TestAuth>());
    assert(runtime.boot("ppyzres"));
    assert(assets->exists("ppyzres/ani/character/C0_B001.xml"));
    assert(assets->exists("ppyzres/ani/character/C0_B001.png"));
    assert(assets->exists("ppyzres/ani/effect/eff_c0_b001_gongji1.ccbi"));
    bool loggedIn = false;
    runtime.login([&](bool ok, const std::string&) { loggedIn = ok; });
    assert(loggedIn);
    assert(runtime.selectCharacter("C0_B001"));
    assert(runtime.startPveBattle("stage_001"));
    assert(runtime.status().scene == GameScene::PveBattle);
    assert(runtime.performAttack(250));
    assert(runtime.battleState().enemyHp == 750);
    assert(BackendConfig::defaultVietnamProfile().port == 30001);
    assert(BackendConfig::accountPath("login") != nullptr);
    assert(BackendConfig::billingPath("from_inapp") != nullptr);
    std::cout << "BumChiu core smoke test passed\n";
    return 0;
}
