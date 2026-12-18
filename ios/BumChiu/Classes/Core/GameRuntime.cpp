#include "GameRuntime.hpp"

#include <utility>

namespace bumchiu {

GameRuntime::GameRuntime(std::shared_ptr<PlatformBridge> platform)
    : platform_(std::move(platform)) {}

void GameRuntime::setAssetProvider(std::shared_ptr<AssetProvider> assets) {
    assets_ = std::move(assets);
}

void GameRuntime::setNetwork(std::shared_ptr<NetworkTransport> network) {
    network_ = std::move(network);
}

void GameRuntime::setAuth(std::shared_ptr<AuthProvider> auth) {
    auth_ = std::move(auth);
}

void GameRuntime::setAnalytics(std::shared_ptr<AnalyticsProvider> analytics) {
    analytics_ = std::move(analytics);
}

bool GameRuntime::boot(const std::string& resourceRoot) {
    resourceRoot_ = resourceRoot;
    if (!platform_ || !assets_) {
        status_.lastError = "platform or asset provider unavailable";
        return false;
    }
    luaRuntime_ = std::make_unique<LuaRuntime>(*assets_);
    luaRuntime_->setExecutor(luaExecutor_);
    if (!luaRuntime_->prepareEntry("ppyzres/script/lua/LMain.lua")) {
        status_.lastError = luaRuntime_->lastError();
        return false;
    }
    status_.luaLoaded = true;
    status_.scene = GameScene::Login;
    if (analytics_) analytics_->track("app_boot");
    return true;
}

void GameRuntime::login(std::function<void(bool, const std::string&)> callback) {
    if (!auth_) {
        status_.lastError = "auth provider unavailable";
        callback(false, status_.lastError);
        return;
    }
    auth_->login([this, callback = std::move(callback)](bool ok, const std::string& value) {
        status_.authenticated = ok;
        if (ok) {
            status_.scene = GameScene::Main;
            status_.lastError.clear();
        } else {
            status_.lastError = value;
        }
        if (analytics_) analytics_->track(ok ? "login_success" : "login_failure");
        callback(ok, value);
    });
}

bool GameRuntime::enterMainScene() {
    if (!status_.authenticated) {
        status_.lastError = "login required";
        return false;
    }
    status_.scene = GameScene::Main;
    return true;
}

bool GameRuntime::selectCharacter(const std::string& characterId) {
    if (status_.scene != GameScene::Main && status_.scene != GameScene::CharacterSelect) {
        status_.lastError = "character selection is unavailable in the current scene";
        return false;
    }
    const std::string path = "ppyzres/ani/character/" + characterId + ".xml";
    if (!assets_ || !assets_->exists(path)) {
        status_.lastError = "character animation missing: " + characterId;
        return false;
    }
    status_.selectedCharacter = characterId;
    status_.scene = GameScene::CharacterSelect;
    return true;
}

bool GameRuntime::startPveBattle(const std::string& stageId) {
    if (!status_.authenticated || status_.selectedCharacter.empty()) {
        status_.lastError = "authenticated character required";
        return false;
    }
    if (stageId.empty()) {
        status_.lastError = "stage id is empty";
        return false;
    }
    status_.scene = GameScene::PveBattle;
    if (!battle_.start(stageId, status_.selectedCharacter)) {
        status_.lastError = "battle initialization failed";
        return false;
    }
    if (analytics_) analytics_->track("pve_start");
    return true;
}

bool GameRuntime::performAttack(int damage) {
    if (status_.scene != GameScene::PveBattle) return false;
    return battle_.attack(damage);
}

bool GameRuntime::performSkill(int damage) {
    if (status_.scene != GameScene::PveBattle) return false;
    return battle_.useSkill(damage);
}

}  // namespace bumchiu
