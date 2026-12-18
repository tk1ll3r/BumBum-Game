--region LNetPVEHurt.lua
--Author : sheng
--Date   : 2016/1/12
--PVE发送伤害

LNetPVEHurt = class("LNetPVEHurt", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVEHurt) 


local m = LNetPVEHurt 
--定义变量
m.iBattleId = 0
m.iPlayerOrGuai = 0
m.iCurrentId = 0
m.tPlayerIds = {}
m.tHurtvalues = {}
m.tGuaiBattleIds = {}
m.tGuaiHurtvalues = {}
m.iHurtToBloodRate = 0
-- 追加伤害，只用于同步显示
m.iAdditionalHurt = 0
-- 打中哪些外装ID
m.tPretendIds = {}
-- 当前攻击的外装ID
m.iCurrentPretendId = 0
--伤害数量
m.iHurtCount = 0;


--定义主协议和子协议
m.iMainType = MAIN_BOSSMAPBATTLE 
m.iSubType = BOSSMAPBATTLE_Hurt 

--接受协议处理
function LNetPVEHurt:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVEHurt:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeByte(buf, self.iPlayerOrGuai)
    writeInt(buf, self.iCurrentId)
    writeInts(buf, self.tPlayerIds)
    writeInts(buf, self.tHurtvalues)
    writeInts(buf, self.tGuaiBattleIds)
    writeInts(buf, self.tGuaiHurtvalues)
    writeInt(buf, self.iHurtToBloodRate)
    writeInt(buf, self.iAdditionalHurt)
    writeShorts(buf, self.tPretendIds)
    writeShort(buf, self.iCurrentPretendId)
    writeShort(buf, self.iHurtCount);
end

--endregion
