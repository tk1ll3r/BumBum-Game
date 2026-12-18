-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/10
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetIosPay = class("LNetIosPay", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetIosPay);


local m = LNetIosPay;

-- 定义变量
m.transationId = 0;
m.authKey = 0;
m.itemId = 0;
m.purchaseData = '';


-- 定义主协议和子协议
m.iMainType = MAIN_PURCHASE;
m.iSubType = PURCHASE_IosPayCallback;

-- 接受协议处理
function LNetIosPay:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetIosPay:lOnSendBuf(buf)
    writeString(buf, self.transationId);
    writeString(buf, self.authKey);
    writeShort(buf, self.itemId);
    writeString(buf, self.purchaseData);
end
-- endregion
