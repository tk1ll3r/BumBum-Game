-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetPvpChatMessage = class("LNetPvpChatMessage", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPvpChatMessage)

local m = LNetPvpChatMessage  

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
m.iSubType = CHAT_BattleReceiveMessage 

-- 接受协议处理
function LNetPvpChatMessage:lOnRecvBuf(buf)
    self.iChannel = readByte(buf);
    self.iSendId = readInt(buf);
    self.sSenderName = readString(buf);
    self.iReceiveId = readInt(buf);
    self.sReceiveName = readString(buf);
    self.sMessage = readString(buf);
    self.iTime = readString(buf);
    self.iState = readByte(buf);
end

-- 发送协议处理
function LNetPvpChatMessage:lOnSendBuf(buf)
end

-- endregion