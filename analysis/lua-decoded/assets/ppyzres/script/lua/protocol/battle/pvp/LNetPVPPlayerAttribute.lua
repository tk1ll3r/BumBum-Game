--region LNetPVPPlayerAttribute.lua
--Author : sheng
--Date   : 2016/4/29
--此文件由[BabeLua]插件自动生成

LNetPVPPlayerAttribute = class("LNetPVPPlayerAttribute", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVPPlayerAttribute) 


local m = LNetPVPPlayerAttribute 
--定义变量
m.iBattleId = 0
m.iPlayerId = 0
m.iHP = 0
m.iPF = 0
m.iAngry = 0
m.iHPMax = 0
m.iPFMax = 0
m.iAngryMax = 0
m.iAttack = 0
m.iDefend = 0
m.iBigSkillAttack = 0


--定义主协议和子协议
m.iMainType = MAIN_BATTLE 
m.iSubType = BATTLE_SendPlayerBattleAttribute 

--接受协议处理
function LNetPVPPlayerAttribute:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVPPlayerAttribute:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeInt(buf, self.iPlayerId)
    writeInt(buf, self.iHP)
    writeInt(buf, self.iPF)
    writeInt(buf, self.iAngry)
    writeInt(buf, self.iHPMax)
    writeInt(buf, self.iPFMax)
    writeInt(buf, self.iAngryMax)
    writeInt(buf, self.iAttack)
    writeInt(buf, self.iDefend)
    writeInt(buf, self.iBigSkillAttack)
end

--endregion
