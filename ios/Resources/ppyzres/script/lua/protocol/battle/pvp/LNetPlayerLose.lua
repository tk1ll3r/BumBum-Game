-- region LNetPlayerLose.lua
-- Author : sheng
-- Date   : 2016/1/8
-- PVP更新血量

LNetPlayerLose = class("LNetPlayerLose", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPlayerLose)


local m = LNetPlayerLose 
-- 定义变量
m.iBattleId = 0
m.iPlayerId = 0
m.iCurrentPlayerId = 0
m.bAutoPlay = 0


-- 定义主协议和子协议
m.iMainType = MAIN_BATTLE
m.iSubType = BATTLE_PlayerLose 

-- 接受协议处理
function LNetPlayerLose:lOnRecvBuf(buf)
    self.iBattleId = readInt(buf)
    self.iPlayerId = readInt(buf);
    self.iCurrentPlayerId = readInt(buf)
    self.bAutoPlay = readBool(buf);
end

-- 发送协议处理
function LNetPlayerLose:lOnSendBuf(buf)

end

-- endregion
