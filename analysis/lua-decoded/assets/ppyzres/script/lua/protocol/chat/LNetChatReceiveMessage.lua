-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetChatReceiveMessage = class("LNetChatReceiveMessage", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetChatReceiveMessage)

local m = LNetChatReceiveMessage  

-- 定义变量
-- 存在附件的邮件数量
m.iChannel = 0;
m.iSendId = 0;
m.sSenderName = "";
m.iReceiveId = 0;
m.sReceiveName = "";
m.sMessage = "";
m.sTime = "";
m.iState = 0;


-- 定义主协议和子协议
m.iMainType = MAIN_CHAT
m.iSubType = CHAT_ReceiveMessage 

-- 接受协议处理
function LNetChatReceiveMessage:lOnRecvBuf(buf)
    self.iChannel = readByte(buf);
    self.iSendId = readInt(buf);
    self.sSenderName = readString(buf);
    self.iReceiveId = readInt(buf);
    self.sReceiveName = readString(buf);
    self.sMessage = readString(buf);
    self.iTime = readString(buf);
    self.iState = readByte(buf);

    if (self.iChannel == 5 or self.iChannel == 0) and self.iState == 1 then
        self.sSenderName = g_lglobal:lParseErrorCause(self.sSenderName)
        self.sMessage = g_lglobal:lParseErrorCause(self.sMessage)
    end
end

-- 发送协议处理
function LNetChatReceiveMessage:lOnSendBuf(buf)
end

-- endregion