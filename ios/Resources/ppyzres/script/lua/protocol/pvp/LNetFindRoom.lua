-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成

LNetFindRoom = class("LNetFindRoom", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetFindRoom)

local m = LNetFindRoom

m.iRoomId = 0
m.sPwd = 0

-- 定义主协议和子协议
m.iMainType = MAIN_ROOM
m.iSubType = ROOM_SearchRoom

-- 接受协议处理
function LNetFindRoom:lOnRecvBuf(buf)
    self.sPwd = readString(buf)
    self.iRoomId = readInt(buf)
end

-- 发送协议处理
function LNetFindRoom:lOnSendBuf(buf)
    writeInt(buf, self.iRoomId)
end




-- endregion
