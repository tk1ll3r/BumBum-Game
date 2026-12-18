#include "BackendConfig.hpp"

#include <unordered_map>

namespace bumchiu {

ServerProfile BackendConfig::defaultVietnamProfile() {
    return ServerProfile{};
}

std::string BackendConfig::graphBaseUrl(bool sandbox) {
    return sandbox ? "http://sandbox.graph.vtcmobile.vn" : "https://graph.vtcmobile.vn";
}

const char* BackendConfig::accountPath(const char* operation) {
    static const std::unordered_map<std::string, const char*> paths = {
        {"check_device", "/accountapi/server/check_device"},
        {"login", "/accountapi/server/login"},
        {"fast_login", "/accountapi/server/fast_login.aspx"},
        {"register", "/accountapi/server/register"},
        {"logout", "/accountapi/server/logout"},
        {"get_user_info", "/accountapi/server/get_user_info.aspx"},
        {"update_profile", "/accountapi/server/update_profile.aspx"},
        {"channel_login", "/accountapi/server/channel_login.aspx"},
    };
    const auto it = paths.find(operation ? operation : "");
    return it == paths.end() ? nullptr : it->second;
}

const char* BackendConfig::billingPath(const char* operation) {
    static const std::unordered_map<std::string, const char*> paths = {
        {"get_balance", "/billingapi/server/get_balance.aspx"},
        {"get_history", "/billingapi/server/get_history.aspx"},
        {"from_card", "/billingapi/server/from_card.aspx"},
        {"from_inapp", "/billingapi/server/from_inapp.aspx"},
        {"from_scoin", "/billingapi/server/from_scoin.aspx"},
    };
    const auto it = paths.find(operation ? operation : "");
    return it == paths.end() ? nullptr : it->second;
}

}  // namespace bumchiu
