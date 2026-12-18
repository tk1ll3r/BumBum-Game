--region LNetPVPPlayerMove.lua
--Author : sheng
--Date   : 2016/4/19
--PVP玩家移动

LNetPVPPlayerMove = class("LNetPVPPlayerMove", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVPPlayerMove) 


local m = LNetPVPPlayerMove
--定义变量
m.iBattleId = 0
m.iPlayerId = 0
m.iMoveCount = 0
m.iCurPositionX = 0
m.iCurPositionY = 0
m.isUsePF = true
m.tMoveStep = {}


--定义主协议和子协议
m.iMainType = MAIN_BATTLE 
m.iSubType = BATTLE_PlayerMove 

--接受协议处理
function LNetPVPPlayerMove:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVPPlayerMove:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeInt(buf, self.iPlayerId)
    writeByte(buf, self.iMoveCount)
    writeBytes(buf, self.tMoveStep)
    writeInt(buf, self.iCurPositionX)
    writeInt(buf, self.iCurPositionY)
    writeBool(buf, self.isUsePF)
end

--endregion
