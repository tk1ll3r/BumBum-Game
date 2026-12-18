-- region LNetBattleLoadingPlayerLose.lua
-- Author : sheng
-- Date   : 2016/1/8
-- PVP更新血量

LNetBattleLoadingPlayerLose = class("LNetBattleLoadingPlayerLose", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetBattleLoadingPlayerLose)


local m = LNetBattleLoadingPlayerLose 

-- 定义主协议和子协议
m.iMainType = MAIN_BATTLE
m.iSubType = BATTLE_LoadingPlayerLose

m.iBattleId = 0
m.iPlayerId = 0
m.iCurrentPlayerId = 0
m.bAutoPlay = 0

-- 接受协议处理
function LNetBattleLoadingPlayerLose:lOnRecvBuf(buf)
    self.iBattleId = readInt(buf)
    self.iPlayerId = readInt(buf);
    self.iCurrentPlayerId = readInt(buf)
    self.bAutoPlay = readBool(buf);
end

-- 发送协议处理
function LNetBattleLoadingPlayerLose:lOnSendBuf(buf)

end

-- endregion
