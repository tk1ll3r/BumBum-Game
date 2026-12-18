--region LNetPVPBigSkill.lua
--Author : sheng
--Date   : 2015/12/28
--点击使用大招


LNetPVPBigSkill = class("LNetPVPBigSkill", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVPBigSkill) 


local m = LNetPVPBigSkill 
--定义变量
m.iPlayerId = 0
m.iBattleId = 0

--定义主协议和子协议
m.iMainType = MAIN_BATTLE 
m.iSubType = BATTLE_BigSkill 

--接受协议处理
function LNetPVPBigSkill:lOnRecvBuf(buf) 

end

--发送协议处理
function LNetPVPBigSkill:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeInt(buf, self.iPlayerId)
end

--endregion
