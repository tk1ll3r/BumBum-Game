--region LNetRoomQuitRoomOK.lua
--Author : sheng
--Date   : 2016/3/8
--PVP退出房间

LNetRoomQuitRoomOK = class("LNetRoomQuitRoomOK", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetRoomQuitRoomOK)


local m = LNetRoomQuitRoomOK

-- 定义变量
m.iRoomId = 0
m.iOldSeat = 0

-- 定义主协议和子协议
m.iMainType = MAIN_ROOM
m.iSubType = ROOM_QuitRoomOK

-- 接受协议处理
function LNetRoomQuitRoomOK:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetRoomQuitRoomOK:lOnSendBuf(buf)

end

--endregion
