--region LNetPVPEndCurRound.lua
--Author : sheng
--Date   : 2016/6/16
--此文件由[BabeLua]插件自动生成

LNetPVPEndCurRound = class("LNetPVPEndCurRound", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVPEndCurRound) 


local m = LNetPVPEndCurRound
--定义变量
m.iBattleId = -1
m.iPlayerId = -1
m.iCurrentPlayerId = 0


--定义主协议和子协议
m.iMainType = MAIN_BATTLE 
m.iSubType = BATTLE_EndCurRound 

--接受协议处理
function LNetPVPEndCurRound:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVPEndCurRound:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeInt(buf, self.iPlayerId)
    writeInt(buf, self.iCurrentPlayerId)
end

--endregion
