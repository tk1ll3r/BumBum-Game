--region LNetPVPOtherChangePosition.lua
--Author : sheng
--Date   : 2016/6/4
--PVP同步位置

LNetPVPOtherChangePosition = class("LNetPVPOtherChangePosition", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVPOtherChangePosition) 


local m = LNetPVPOtherChangePosition 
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
m.iSubType = BATTLE_OtherChangePosition 

--接受协议处理
function LNetPVPOtherChangePosition:lOnRecvBuf(buf) 
    self.iBattleId = readInt(buf)
    self.iCurrentId = readInt(buf)
    self.tPlayerIds = readInts(buf)
    self.tPosX = readInts(buf)
    self.tPosY = readInts(buf)
    self.tHP = readInts(buf)
    self.tPretendIds = readShorts(buf)
    self.tVersions = readShorts(buf)
    self.tRotation = readShorts(buf)
end

--发送协议处理
function LNetPVPOtherChangePosition:lOnSendBuf(buf)

end

--endregion
