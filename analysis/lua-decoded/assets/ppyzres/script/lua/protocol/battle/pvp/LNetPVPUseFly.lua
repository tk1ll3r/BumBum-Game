--region LNetPVPUseFly.lua
--Author : sheng
--Date   : 2016/4/19
--PVP使用飞行技能

LNetPVPUseFly = class("LNetPVPUseFly", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVPUseFly) 


local m = LNetPVPUseFly
--定义变量
m.iBattleId = -1
m.iPlayerId = -1
m.iCurrentPlayerId = 0


--定义主协议和子协议
m.iMainType = MAIN_BATTLE 
m.iSubType = BATTLE_UseFly 

--接受协议处理
function LNetPVPUseFly:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVPUseFly:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeInt(buf, self.iPlayerId)
    writeInt(buf, self.iCurrentPlayerId)
end

--endregion
