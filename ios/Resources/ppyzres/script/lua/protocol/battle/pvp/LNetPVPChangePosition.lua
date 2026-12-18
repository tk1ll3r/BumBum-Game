--region LNetPVPChangePosition.lua
--Author : sheng
--Date   : 2016/6/6
--PVP发送同步位置信息

LNetPVPChangePosition = class("LNetPVPChangePosition", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVPChangePosition) 


local m = LNetPVPChangePosition 
--定义变量
m.iBattleId = 0
m.iCurrentId = 0
m.tPlayerIds = {}
m.tPosX = {}
m.tPosY = {}
m.tHP = {}
m.tPretendIds = {}
m.tVersions = {}
m.tRotation = {}

--定义主协议和子协议
m.iMainType = MAIN_BATTLE 
m.iSubType = BATTLE_ChangePosition 

--接受协议处理
function LNetPVPChangePosition:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVPChangePosition:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeInt(buf, self.iCurrentId)
    writeInts(buf, self.tPlayerIds)
    writeInts(buf, self.tPosX)
    writeInts(buf, self.tPosY)
    writeInts(buf, self.tHP)
    writeShorts(buf, self.tPretendIds)
    writeShorts(buf, self.tRotation)
end

--endregion
