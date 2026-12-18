-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetSendChatMessage = class("LNetSendChatMessage", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetSendChatMessage)

local m = LNetSendChatMessage  

-- 定义变量
-- 存在附件的邮件数量
m.iChannel = 0;
m.sSenderName = "";
m.iSendId = 0; --私聊用
m.sMsg = "";



-- 定义主协议和子协议
m.iMainType = MAIN_CHAT
m.iSubType = CHAT_SendMessage 

-- 接受协议处理
function LNetSendChatMessage:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetSendChatMessage:lOnSendBuf(buf)
    writeInt(buf, self.iChannel);
    writeString(buf, self.sSenderName);
    writeString(buf, self.sMsg);
    writeInt(buf, self.iSendId);
end

-- endregion