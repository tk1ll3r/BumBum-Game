#import <Foundation/Foundation.h>

#include "../Core/NetworkTransport.hpp"
#include <memory>
#include <algorithm>
#include <utility>

namespace bumchiu { class IOSNetworkTransport; }

@interface BumChiuStreamDelegate : NSObject <NSStreamDelegate>
@property(nonatomic, assign) bumchiu::IOSNetworkTransport* owner;
@end

namespace bumchiu {

class IOSNetworkTransport final : public NetworkTransport {
public:
    IOSNetworkTransport() {
        delegate_ = [[BumChiuStreamDelegate alloc] init];
        delegate_.owner = this;
    }

    ~IOSNetworkTransport() override { close(); }

    void connect(const std::string& host, std::uint16_t port,
                 ConnectCallback callback) override {
        close();
        inputOpened_ = false;
        outputOpened_ = false;
        callback_ = std::move(callback);
        NSString* hostString = [NSString stringWithUTF8String:host.c_str()];
        CFReadStreamRef readStream = nullptr;
        CFWriteStreamRef writeStream = nullptr;
        CFStreamCreatePairWithSocketToHost(nullptr, (__bridge CFStringRef)hostString,
                                           port, &readStream, &writeStream);
        input_ = CFBridgingRelease(readStream);
        output_ = CFBridgingRelease(writeStream);
        if (!input_ || !output_) {
            finishConnect(false, "unable to create TCP streams");
            return;
        }
        input_.delegate = delegate_;
        output_.delegate = delegate_;
        [input_ scheduleInRunLoop:[NSRunLoop mainRunLoop] forMode:NSDefaultRunLoopMode];
        [output_ scheduleInRunLoop:[NSRunLoop mainRunLoop] forMode:NSDefaultRunLoopMode];
        [input_ open];
        [output_ open];
    }

    void send(const std::vector<std::uint8_t>& packet) override {
        if (!connected_ || !output_ || packet.empty()) return;
        NSUInteger offset = 0;
        while (offset < packet.size()) {
            NSInteger written = [output_ write:packet.data() + offset
                                      maxLength:packet.size() - offset];
            if (written <= 0) break;
            offset += static_cast<NSUInteger>(written);
        }
    }

    void close() override {
        connected_ = false;
        if (input_) {
            [input_ close];
            [input_ removeFromRunLoop:[NSRunLoop mainRunLoop] forMode:NSDefaultRunLoopMode];
            input_.delegate = nil;
        }
        if (output_) {
            [output_ close];
            [output_ removeFromRunLoop:[NSRunLoop mainRunLoop] forMode:NSDefaultRunLoopMode];
            output_.delegate = nil;
        }
        input_ = nil;
        output_ = nil;
    }

    bool isConnected() const override { return connected_; }

    void streamEvent(NSStream* stream, NSStreamEvent event) {
        if (event == NSStreamEventOpenCompleted) {
            if (stream == input_) inputOpened_ = true;
            if (stream == output_) outputOpened_ = true;
            if (inputOpened_ && outputOpened_) finishConnect(true, "connected");
            return;
        }
        if (event == NSStreamEventHasBytesAvailable && stream == input_) {
            uint8_t bytes[4096];
            NSInteger count = [input_ read:bytes maxLength:sizeof(bytes)];
            if (count > 0 && packetCallback_) {
                packetCallback_(std::vector<std::uint8_t>(bytes, bytes + count));
            }
            return;
        }
        if (event == NSStreamEventErrorOccurred || event == NSStreamEventEndEncountered) {
            finishConnect(false, "TCP stream closed");
            close();
        }
    }

private:
    void finishConnect(bool ok, const std::string& message) {
        connected_ = ok;
        if (callback_) {
            auto callback = std::move(callback_);
            callback(ok, message);
        }
    }

    NSInputStream* input_ = nil;
    NSOutputStream* output_ = nil;
    BumChiuStreamDelegate* delegate_ = nil;
    ConnectCallback callback_;
    bool inputOpened_ = false;
    bool outputOpened_ = false;
    bool connected_ = false;
};

}  // namespace bumchiu

@implementation BumChiuStreamDelegate
- (void)stream:(NSStream*)stream handleEvent:(NSStreamEvent)eventCode {
    if (self.owner) self.owner->streamEvent(stream, eventCode);
}
@end

namespace bumchiu {

std::shared_ptr<NetworkTransport> makeIOSNetworkTransport() {
    return std::make_shared<IOSNetworkTransport>();
}

}  // namespace bumchiu
