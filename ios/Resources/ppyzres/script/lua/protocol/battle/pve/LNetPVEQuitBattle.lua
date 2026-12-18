--region LNetPVEQuitBattle.lua
--Author : sheng
--Date   : 2016/3/7
--PVE退出战斗

LNetPVEQuitBattle = class("LNetPVEQuitBattle", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVEQuitBattle) 


local m = LNetPVEQuitBattle
--定义变量
m.iBattleId = 0
m.iPlayerId = 0


--定义主协议和子协议
m.iMainType = MAIN_BOSSMAPBATTLE 
m.iSubType = BOSSMAPBATTLE_QuitBattle 

--接受协议处理
function LNetPVEQuitBattle:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVEQuitBattle:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeInt(buf, self.iPlayerId)
end

--endregion
