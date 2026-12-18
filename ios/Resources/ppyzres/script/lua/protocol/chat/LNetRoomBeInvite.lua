-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetRoomBeInvite = class("LNetRoomBeInvite", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetRoomBeInvite)

local m = LNetRoomBeInvite  

-- 定义变量
-- 存在附件的邮件数量
m.iRoomId = 0;
m.iBattleMode = 1;
m.sPlayerName = "";
m.iSeatNum = 0;
m.iMainId = 0; -- 类型id


-- 定义主协议和子协议
m.iMainType = MAIN_ROOM
m.iSubType = ROOM_BeInvite 

-- 接受协议处理
function LNetRoomBeInvite:lOnRecvBuf(buf)
    self.iRoomId = readInt(buf);
    self.sPlayerName = readString(buf);
    self.iSeatNum = readInt(buf);
    self.iMainId = readShort(buf);
end

-- 发送协议处理
function LNetRoomBeInvite:lOnSendBuf(buf)
end

-- endregion