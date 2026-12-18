#pragma once

#include "../Core/GameServices.hpp"
#include "../Core/NetworkTransport.hpp"
#include "../Core/PlatformBridge.hpp"

#include <memory>

namespace bumchiu {
std::shared_ptr<PlatformBridge> makeIOSPlatformBridge();
std::shared_ptr<AuthProvider> makeIOSAuthProvider();
std::shared_ptr<PaymentProvider> makeIOSPaymentProvider();
std::shared_ptr<AnalyticsProvider> makeIOSAnalyticsProvider();
std::shared_ptr<NetworkTransport> makeIOSNetworkTransport();
}
