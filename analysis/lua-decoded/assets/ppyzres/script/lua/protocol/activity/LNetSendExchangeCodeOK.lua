-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/11/30
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetSendExchangeCodeOK = class("LNetSendExchangeCodeOK ", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetSendExchangeCodeOK);


local m = LNetSendExchangeCodeOK;

m.iStatus = 0;
m.tShopId = 0;
m.tCount = 0;



-- 定义主协议和子协议
m.iMainType = MAIN_EXCHANGECODE;
m.iSubType = EXCHANGECODE_SendExchangeCodeOk;

-- 接受协议处理
function LNetSendExchangeCodeOK:lOnRecvBuf(buf)
    self.iStatus = readByte(buf);
    self.tShopId = readShorts(buf);
    self.tCount = readInts(buf);
end

-- 发送协议处理
function LNetSendExchangeCodeOK:lOnSendBuf(buf)
end
-- endregion
