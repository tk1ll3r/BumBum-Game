#include "CocosBootstrap.hpp"

#if defined(BUMCHIU_HAS_COCOS2DX)
#include "cocos2d.h"
#include "platform/ios/CCGLViewImpl-ios.h"
#include "scripting/lua-bindings/manual/CCLuaEngine.h"

// The Android binary exposes this generated native binding, while the iOS
// port does not have its implementation yet.  A Darwin weak import lets the
// MVP start without forcing an unresolved linker symbol and still invokes the
// binding automatically when an iOS implementation is added.
extern "C" void tolua_dndInit() __attribute__((weak_import));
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
    if (tolua_dndInit) tolua_dndInit();
#endif
}

}  // namespace bumchiu
