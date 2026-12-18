--region LNetSynBrokenMark.lua
--Author : sheng
--Date   : 2016/6/2
--同步地形

LNetSynBrokenMark = class("LNetSynBrokenMark", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetSynBrokenMark) 


local m = LNetSynBrokenMark 
--定义变量
m.iBattleId = -1
m.tPosX = {}
m.tPosY = {}
m.tRadius = {}
m.tPlayerId = {}

--定义主协议和子协议
m.iMainType = MAIN_BATTLE 
m.iSubType = BATTLE_SynBrokenMark 

--接受协议处理
function LNetSynBrokenMark:lOnRecvBuf(buf) 

end

--发送协议处理
function LNetSynBrokenMark:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeShorts(buf, self.tPosX)
    writeShorts(buf, self.tPosY)
    writeShorts(buf, self.tRadius)
    writeInts(buf, self.tPlayerId)
end

--endregion
