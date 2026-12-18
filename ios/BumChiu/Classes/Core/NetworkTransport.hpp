#pragma once

#include <cstdint>
#include <functional>
#include <string>
#include <utility>
#include <vector>

namespace bumchiu {

class NetworkTransport {
public:
    using ConnectCallback = std::function<void(bool, const std::string&)>;
    using PacketCallback = std::function<void(const std::vector<std::uint8_t>&)>;

    virtual ~NetworkTransport() = default;
    virtual void connect(const std::string& host, std::uint16_t port,
                         ConnectCallback callback) = 0;
    virtual void send(const std::vector<std::uint8_t>& packet) = 0;
    virtual void close() = 0;
    virtual bool isConnected() const = 0;
    void setPacketCallback(PacketCallback callback) { packetCallback_ = std::move(callback); }

protected:
    PacketCallback packetCallback_;
};

}  // namespace bumchiu
