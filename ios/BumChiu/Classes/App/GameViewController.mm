#import <UIKit/UIKit.h>

#include "../Core/GameRuntime.hpp"
#include "../Core/IOSAssetProvider.hpp"
#include "../Platform/IOSFactories.hpp"
#include "CocosBootstrap.hpp"

#if defined(BUMCHIU_HAS_COCOS2DX)
#include "scripting/lua-bindings/manual/CCLuaEngine.h"
#endif

@interface BumChiuGameViewController : UIViewController
@end

@implementation BumChiuGameViewController {
    std::shared_ptr<bumchiu::GameRuntime> _runtime;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor blackColor];
    bumchiu::bootstrapCocos2d((__bridge void*)self.view);

    auto platform = bumchiu::makeIOSPlatformBridge();
    _runtime = std::make_shared<bumchiu::GameRuntime>(platform);
#if defined(BUMCHIU_HAS_COCOS2DX)
    _runtime->setLuaExecutor([](const std::string& path) {
        auto* luaEngine = cocos2d::LuaEngine::getInstance();
        if (!luaEngine) return false;
        return luaEngine->executeScriptFile(path.c_str()) == 0;
    });
#endif
    NSString* root = [[NSBundle mainBundle] pathForResource:@"ppyzres" ofType:nil];
    auto assets = std::make_shared<bumchiu::IOSAssetProvider>(
        std::filesystem::path(root.UTF8String ? root.UTF8String : ""));
    _runtime->setAssetProvider(assets);
    _runtime->setAuth(bumchiu::makeIOSAuthProvider());
    _runtime->setNetwork(bumchiu::makeIOSNetworkTransport());
    _runtime->setAnalytics(bumchiu::makeIOSAnalyticsProvider());

    const bool booted = _runtime->boot("ppyzres");
    UILabel* label = [[UILabel alloc] initWithFrame:self.view.bounds];
    label.textAlignment = NSTextAlignmentCenter;
    label.textColor = [UIColor whiteColor];
    label.numberOfLines = 0;
    label.text = booted ? @"Bùm Chíu\nLua and asset runtime ready" : @"Bùm Chíu\nAsset runtime is incomplete";
    [self.view addSubview:label];

    // The Cocos2d-x GL/Metal view is inserted here once the pinned engine is
    // available. The runtime and platform boundaries already compile without
    // Android JNI dependencies.
}

@end
