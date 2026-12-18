#pragma once

#include "AssetProvider.hpp"
#include "BattleEngine.hpp"
#include "GameServices.hpp"
#include "LuaRuntime.hpp"
#include "NetworkTransport.hpp"
#include "PlatformBridge.hpp"

#include <functional>
#include <memory>
#include <string>
#include <utility>

namespace bumchiu {

enum class GameScene {
    Boot,
    Login,
    Main,
    CharacterSelect,
    PveBattle,
    Reward,
};

struct RuntimeStatus {
    GameScene scene = GameScene::Boot;
    bool luaLoaded = false;
    bool authenticated = false;
    std::string selectedCharacter;
    std::string lastError;
};

class GameRuntime {
public:
    explicit GameRuntime(std::shared_ptr<PlatformBridge> platform);

    void setAssetProvider(std::shared_ptr<AssetProvider> assets);
    void setNetwork(std::shared_ptr<NetworkTransport> network);
    void setAuth(std::shared_ptr<AuthProvider> auth);
    void setAnalytics(std::shared_ptr<AnalyticsProvider> analytics);
    void setLuaExecutor(LuaRuntime::Executor executor) { luaExecutor_ = std::move(executor); }

    bool boot(const std::string& resourceRoot);
    void login(std::function<void(bool, const std::string&)> callback);
    bool enterMainScene();
    bool selectCharacter(const std::string& characterId);
    bool startPveBattle(const std::string& stageId);
    bool performAttack(int damage);
    bool performSkill(int damage);
    const BattleState& battleState() const { return battle_.state(); }

    const RuntimeStatus& status() const { return status_; }

private:
    std::shared_ptr<PlatformBridge> platform_;
    std::shared_ptr<AssetProvider> assets_;
    std::shared_ptr<NetworkTransport> network_;
    std::shared_ptr<AuthProvider> auth_;
    std::shared_ptr<AnalyticsProvider> analytics_;
    RuntimeStatus status_;
    std::string resourceRoot_;
    std::unique_ptr<LuaRuntime> luaRuntime_;
    LuaRuntime::Executor luaExecutor_;
    BattleEngine battle_;
};

}  // namespace bumchiu
