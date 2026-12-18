#include "CocosBootstrap.hpp"

#if defined(BUMCHIU_HAS_COCOS2DX)
#include "cocos2d.h"
#include "platform/ios/CCGLViewImpl-ios.h"
#include "scripting/lua-bindings/manual/CCLuaEngine.h"

#endif

namespace bumchiu {

void bootstrapCocos2d() {
#if defined(BUMCHIU_HAS_COCOS2DX)
    auto* director = cocos2d::Director::getInstance();
    if (!director->getOpenGLView()) {
        auto* view = cocos2d::GLViewImpl::create("Bùm Chíu");
        director->setOpenGLView(view);
    }
    director->setAnimationInterval(1.0 / 60.0);
    auto* luaEngine = cocos2d::LuaEngine::getInstance();
    cocos2d::ScriptEngineManager::getInstance()->setScriptEngine(luaEngine);
    // The Android binary has a generated tolua_dndInit binding. Its iOS
    // implementation is intentionally deferred until the native gameplay
    // bindings are ported, so the standard Cocos/Lua modules remain usable.
#endif
}

}  // namespace bumchiu
