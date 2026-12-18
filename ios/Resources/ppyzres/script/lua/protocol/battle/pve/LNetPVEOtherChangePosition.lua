--region LNetPVEOtherChangePosition.lua
--Author : sheng
--Date   : 2016/6/4
--PVE同步位置

LNetPVEOtherChangePosition = class("LNetPVEOtherChangePosition", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVEOtherChangePosition) 


local m = LNetPVEOtherChangePosition 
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
m.iSubType = BOSSMAPBATTLE_OtherChangePosition 

--接受协议处理
function LNetPVEOtherChangePosition:lOnRecvBuf(buf) 
    self.iBattleId = readInt(buf)
    self.iPlayerOrGuai = readByte(buf)
    self.iCurrentId = readInt(buf)
    self.tPlayerIds = readInts(buf)
    self.tPosX = readInts(buf)
    self.tPosY = readInts(buf)
    self.tHP = readInts(buf)
    self.tGuaiBattleIds = readInts(buf)
    self.tGuaiPosX = readInts(buf)
    self.tGuaiPoxY = readInts(buf)
    self.tGuaiHP = readInts(buf)
    self.tPretendIds = readShorts(buf)
    self.tVersions = readShorts(buf)
    self.tRotation = readShorts(buf)
end

--发送协议处理
function LNetPVEOtherChangePosition:lOnSendBuf(buf)

end

--endregion
