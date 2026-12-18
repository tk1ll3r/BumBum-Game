#pragma once

#include <cstdint>
#include <string>
#include <vector>

namespace bumchiu {

struct ServerProfile {
    int id = 4;
    std::string area = "VN";
    std::string host = "gs1.bumchiu.vn";
    std::uint16_t port = 30001;
    std::string downloadUrl = "http://download.bumchiu.vn:4004/";
    int channelId = 0;
};

class BackendConfig {
public:
    static ServerProfile defaultVietnamProfile();
    static std::string graphBaseUrl(bool sandbox = false);

    static const char* accountPath(const char* operation);
    static const char* billingPath(const char* operation);
};

}  // namespace bumchiu
