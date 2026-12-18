--region LNetPVEShoot.lua
--Author : sheng
--Date   : 2016/2/19
--射击协议

LNetPVEShoot = class("LNetPVEShoot", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVEShoot) 


local m = LNetPVEShoot 
--定义变量
m.iBattleId = 0
m.iPlayerOrGuai = 0
m.iCurrentId = 0
m.iSpeedX = 0
m.iSpeedY = 0
m.iLeftRight = 0
m.iStartX = 0
m.iStartY = 0
m.iPlayerCount = 0
m.tPlayerIds = {}
m.tCurPositionX = {}
m.tCurPositionY = {}
m.iGuaiCount = 0
m.tGuaiBattleIds = {}
m.tGuaiCurPositionX = {}
m.tGuaiCurPositionY = {}
-- 炮弹数量
m.iAttackDivideNum = 1
-- 射击类型（全屏或者...）
m.iShootType = -1
-- 当前外装ID
m.iPretendId = 0


--定义主协议和子协议
m.iMainType = MAIN_BOSSMAPBATTLE 
m.iSubType = BOSSMAPBATTLE_Shoot 

--接受协议处理
function LNetPVEShoot:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVEShoot:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeInt(buf, self.iPlayerOrGuai)
    writeInt(buf, self.iCurrentId)
    writeInt(buf, self.iSpeedX)
    writeInt(buf, self.iSpeedY)
    writeByte(buf, self.iLeftRight)
    writeInt(buf, self.iStartX)
    writeInt(buf, self.iStartY)
    writeInt(buf, self.iPlayerCount)
    writeInts(buf, self.tPlayerIds)
    writeInts(buf, self.tCurPositionX)
    writeInts(buf, self.tCurPositionY)
    writeInt(buf, self.iGuaiCount)
    writeInts(buf, self.tGuaiBattleIds)
    writeInts(buf, self.tGuaiCurPositionX)
    writeInts(buf, self.tGuaiCurPositionY)
    writeInt(buf, self.iAttackDivideNum)
    writeInt(buf, self.iShootType)
    writeShort(buf, self.iPretendId)
end

--endregion
