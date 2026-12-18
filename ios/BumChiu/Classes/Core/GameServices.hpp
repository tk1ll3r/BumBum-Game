#pragma once

#include <functional>
#include <string>

namespace bumchiu {

class AuthProvider {
public:
    using Callback = std::function<void(bool, const std::string&)>;
    virtual ~AuthProvider() = default;
    virtual void login(Callback callback) = 0;
    virtual void fastLogin(Callback callback) = 0;
    virtual void logout(Callback callback) = 0;
};

class PaymentProvider {
public:
    using Callback = std::function<void(bool, const std::string&)>;
    virtual ~PaymentProvider() = default;
    virtual void purchase(const std::string& productId, Callback callback) = 0;
    virtual void restorePurchases(Callback callback) = 0;
};

class SocialProvider {
public:
    virtual ~SocialProvider() = default;
    virtual void share(const std::string& text) = 0;
};

class AnalyticsProvider {
public:
    virtual ~AnalyticsProvider() = default;
    virtual void track(const std::string& eventName) = 0;
};

}  // namespace bumchiu
