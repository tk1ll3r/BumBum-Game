--region LNetPVPBackToRoom.lua
--Author : sheng
--Date   : 2016/3/8
--返回到房间列表

LNetPVPBackToRoom = class("LNetPVPBackToRoom", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPVPBackToRoom)


local m = LNetPVPBackToRoom

-- 定义变量
m.iRoomId = 0

-- 定义主协议和子协议
m.iMainType = MAIN_BATTLE
m.iSubType = BATTLE_BackToRoom

-- 接受协议处理
function LNetPVPBackToRoom:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetPVPBackToRoom:lOnSendBuf(buf)
    writeInt(buf, self.iRoomId)
end

--endregion
