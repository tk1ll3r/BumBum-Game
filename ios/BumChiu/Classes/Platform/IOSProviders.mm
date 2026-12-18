#import <Foundation/Foundation.h>

#include "../Core/GameServices.hpp"
#include <memory>
#include <utility>

namespace bumchiu {

class IOSAuthProvider final : public AuthProvider {
public:
    void login(Callback callback) override {
#if defined(DEBUG) && defined(BUMCHIU_MOCK_LOGIN)
        // The first MVP uses a deterministic local session. Replace this
        // branch with the account/Apple/Facebook adapter before live release.
        callback(true, "ios-debug-session");
#else
        callback(false, "iOS auth provider is not configured");
#endif
    }

    void fastLogin(Callback callback) override { login(std::move(callback)); }
    void logout(Callback callback) override { callback(true, "logged-out"); }
};

class IOSPaymentProvider final : public PaymentProvider {
public:
    void purchase(const std::string&, Callback callback) override {
        callback(false, "StoreKit adapter is not configured");
    }
    void restorePurchases(Callback callback) override {
        callback(false, "StoreKit adapter is not configured");
    }
};

class IOSAnalyticsProvider final : public AnalyticsProvider {
public:
    void track(const std::string& eventName) override {
        NSLog(@"BumChiu event: %s", eventName.c_str());
    }
};

std::shared_ptr<AuthProvider> makeIOSAuthProvider() {
    return std::make_shared<IOSAuthProvider>();
}

std::shared_ptr<PaymentProvider> makeIOSPaymentProvider() {
    return std::make_shared<IOSPaymentProvider>();
}

std::shared_ptr<AnalyticsProvider> makeIOSAnalyticsProvider() {
    return std::make_shared<IOSAnalyticsProvider>();
}

}  // namespace bumchiu
