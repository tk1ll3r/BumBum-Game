--region LNetPVEChangePosition.lua
--Author : sheng
--Date   : 2016/6/6
--PVE发送同步位置信息

LNetPVEChangePosition = class("LNetPVEChangePosition", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVEChangePosition) 


local m = LNetPVEChangePosition 
--定义变量
m.iBattleId = 0
m.iPlayerOrGuai = 0
m.iCurrentId = 0
m.tPlayerIds = {}
m.tPosX = {}
m.tPosY = {}
m.tHP = {}
m.tGuaiBattleIds = {}
m.tGuaiPosX = {}
m.tGuaiPoxY = {}
m.tGuaiHP = {}
m.tPretendIds = {}
m.tVersions = {}
m.tRotation = {}

--定义主协议和子协议
m.iMainType = MAIN_BOSSMAPBATTLE 
m.iSubType = BOSSMAPBATTLE_ChangePosition 

--接受协议处理
function LNetPVEChangePosition:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVEChangePosition:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeByte(buf, self.iPlayerOrGuai)
    writeInt(buf, self.iCurrentId)
    writeInts(buf, self.tPlayerIds)
    writeInts(buf, self.tPosX)
    writeInts(buf, self.tPosY)
    writeInts(buf, self.tHP)
    writeInts(buf, self.tGuaiBattleIds)
    writeInts(buf, self.tGuaiPosX)
    writeInts(buf, self.tGuaiPoxY)
    writeInts(buf, self.tGuaiHP)
    writeShorts(buf, self.tPretendIds)
    writeShorts(buf, self.tRotation)
end

--endregion
