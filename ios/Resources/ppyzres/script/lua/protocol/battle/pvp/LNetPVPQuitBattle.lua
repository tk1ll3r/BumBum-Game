--region LNetPVPQuitBattle.lua
--Author : sheng
--Date   : 2016/3/7
--PVP退出战斗

LNetPVPQuitBattle = class("LNetPVPQuitBattle", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVPQuitBattle) 


local m = LNetPVPQuitBattle
--定义变量
m.iBattleId = 0
m.iPlayerId = 0


--定义主协议和子协议
m.iMainType = MAIN_BATTLE 
m.iSubType = BATTLE_QuitBattle 

--接受协议处理
function LNetPVPQuitBattle:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVPQuitBattle:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeInt(buf, self.iPlayerId)
end

--endregion
