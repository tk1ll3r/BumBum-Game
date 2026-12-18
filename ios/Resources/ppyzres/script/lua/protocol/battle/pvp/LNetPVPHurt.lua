--region LNetPVPHurt.lua
--Author : sheng
--Date   : 2016/1/12
--PVP发送伤害

LNetPVPHurt = class("LNetPVPHurt", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVPHurt) 


local m = LNetPVPHurt 
--定义变量
m.iBattleId = 0
m.iCurrentId = 0
m.tPlayerIds = {}
m.tHurtvalues = {}
m.iHurtToBloodRate = 0
-- 追加伤害，只用于同步显示
m.iAdditionalHurt = 0
-- 打中哪些外装ID
m.tPretendIds = {}
-- 当前攻击的外装ID
m.iCurrentPretendId = 0
--伤害次数
m.iHurtCount = 0;


--定义主协议和子协议
m.iMainType = MAIN_BATTLE 
m.iSubType = BATTLE_Hurt 

--接受协议处理
function LNetPVPHurt:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVPHurt:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeInt(buf, self.iCurrentId)
    writeInts(buf, self.tPlayerIds)
    writeInts(buf, self.tHurtvalues)
    writeInt(buf, self.iHurtToBloodRate)
    writeInt(buf, self.iAdditionalHurt)
    writeShorts(buf, self.tPretendIds)
    writeShort(buf, self.iCurrentPretendId)
    writeShort(buf, self.iHurtCount);
end

--endregion
