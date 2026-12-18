-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/11/30
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetSendExchangeCode = class("LNetSendExchangeCode ", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetSendExchangeCode);


local m = LNetSendExchangeCode;

-- 定义变量
m.msg = "";


-- 定义主协议和子协议
m.iMainType = MAIN_EXCHANGECODE;
m.iSubType = EXCHANGECODE_SendExchangeCode;

-- 接受协议处理
function LNetSendExchangeCode:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetSendExchangeCode:lOnSendBuf(buf)
    writeString(buf, self.msg);
end
-- endregion
