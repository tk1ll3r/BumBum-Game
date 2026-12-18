--region LNetBossmapRoomQuitRoom.lua
--Author : sheng
--Date   : 2016/3/8
--PVP退出房间

LNetBossmapRoomQuitRoom = class("LNetBossmapRoomQuitRoom", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetBossmapRoomQuitRoom)


local m = LNetBossmapRoomQuitRoom

-- 定义变量
m.iRoomId = 0
m.iOldSeat = 0
m.iType = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_BOSSMAPROOM
m.iSubType = BOSSMAPROOM_QuitRoom

-- 接受协议处理
function LNetBossmapRoomQuitRoom:lOnRecvBuf(buf)
end

-- 发送协议处理z
function LNetBossmapRoomQuitRoom:lOnSendBuf(buf)
    writeInt(buf, self.iRoomId)
    writeInt(buf, self.iOldSeat)
    writeByte(buf, self.iType)
end

--endregion
