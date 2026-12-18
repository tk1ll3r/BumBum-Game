#pragma once

#include <string>

namespace bumchiu {

class PlatformBridge {
public:
    virtual ~PlatformBridge() = default;
    virtual std::string writablePath() const = 0;
    virtual std::string deviceId() const = 0;
    virtual void openUrl(const std::string& url) = 0;
    virtual void showWebView(const std::string& url) = 0;
    virtual void closeWebView() = 0;
    virtual void onLifecycleEvent(const std::string& event) = 0;
};

}  // namespace bumchiu
