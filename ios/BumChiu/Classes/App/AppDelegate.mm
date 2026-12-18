#import <UIKit/UIKit.h>

#include "../Platform/IOSFactories.hpp"

@interface BumChiuGameViewController : UIViewController
@end

@interface BumChiuAppDelegate : UIResponder <UIApplicationDelegate>
@property(nonatomic, strong) UIWindow* window;
@end

@implementation BumChiuAppDelegate

- (BOOL)application:(UIApplication*)application
    didFinishLaunchingWithOptions:(NSDictionary*)launchOptions {
    (void)application;
    (void)launchOptions;
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    UIViewController* controller = [[BumChiuGameViewController alloc] init];
    self.window.rootViewController = controller;
    [self.window makeKeyAndVisible];
    return YES;
}

- (void)applicationDidEnterBackground:(UIApplication*)application {
    (void)application;
    bumchiu::makeIOSPlatformBridge()->onLifecycleEvent("background");
}

- (void)applicationWillEnterForeground:(UIApplication*)application {
    (void)application;
    bumchiu::makeIOSPlatformBridge()->onLifecycleEvent("foreground");
}

@end
