--region LNetPVEUseFly.lua
--Author : sheng
--Date   : 2016/4/20
--PVE使用飞行技能

LNetPVEUseFly = class("LNetPVEUseFly", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVEUseFly) 


local m = LNetPVEUseFly
--定义变量
m.iBattleId = -1
m.iPlayerId = -1
m.iPlayerOrGuai = 0


--定义主协议和子协议
m.iMainType = MAIN_BOSSMAPBATTLE 
m.iSubType = BOSSMAPBATTLE_UseFly 

--接受协议处理
function LNetPVEUseFly:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVEUseFly:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeInt(buf, self.iPlayerOrGuai)
    writeInt(buf, self.iPlayerId)
end

--endregion
