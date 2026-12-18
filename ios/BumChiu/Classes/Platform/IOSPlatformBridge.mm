#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

#include "../Core/PlatformBridge.hpp"
#include <memory>

namespace bumchiu {

class IOSPlatformBridge final : public PlatformBridge {
public:
    std::string writablePath() const override {
        NSArray<NSURL*>* urls = [[NSFileManager defaultManager]
            URLsForDirectory:NSApplicationSupportDirectory inDomains:NSUserDomainMask];
        NSURL* url = urls.firstObject;
        [[NSFileManager defaultManager] createDirectoryAtURL:url
                                  withIntermediateDirectories:YES
                                                   attributes:nil
                                                        error:nil];
        return url.path.UTF8String ? url.path.UTF8String : std::string();
    }

    std::string deviceId() const override {
        NSUUID* identifier = [UIDevice currentDevice].identifierForVendor;
        NSString* value = identifier.UUIDString;
        std::string result = value.UTF8String ? value.UTF8String : std::string();
        return result;
    }

    void openUrl(const std::string& url) override {
        NSURL* target = [NSURL URLWithString:[NSString stringWithUTF8String:url.c_str()]];
        if (target) [[UIApplication sharedApplication] openURL:target options:@{} completionHandler:nil];
    }

    void showWebView(const std::string& url) override {
        // The game UI owns the actual web view controller. This bridge keeps
        // the URL boundary platform-neutral for Lua and C++.
        openUrl(url);
    }

    void closeWebView() override {}

    void onLifecycleEvent(const std::string& event) override {
        NSLog(@"BumChiu lifecycle event: %s", event.c_str());
    }
};

std::shared_ptr<PlatformBridge> makeIOSPlatformBridge() {
    return std::make_shared<IOSPlatformBridge>();
}

}  // namespace bumchiu
