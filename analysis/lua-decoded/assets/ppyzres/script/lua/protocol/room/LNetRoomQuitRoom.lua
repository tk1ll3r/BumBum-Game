--region LNetRoomQuitRoom.lua
--Author : sheng
--Date   : 2016/3/8
--PVP退出房间

LNetRoomQuitRoom = class("LNetRoomQuitRoom", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetRoomQuitRoom)


local m = LNetRoomQuitRoom

-- 定义变量
m.iRoomId = 0
m.iOldSeat = 0

-- 定义主协议和子协议
m.iMainType = MAIN_ROOM
m.iSubType = ROOM_QuitRoom

-- 接受协议处理
function LNetRoomQuitRoom:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetRoomQuitRoom:lOnSendBuf(buf)
    writeInt(buf, self.iRoomId)
    writeInt(buf, self.iOldSeat)
end

--endregion
