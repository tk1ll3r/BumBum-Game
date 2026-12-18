--region LNetPVEOutOfScene.lua
--Author : sheng
--Date   : 2016/3/18
--超出屏幕外协议

LNetPVEOutOfScene = class("LNetPVEOutOfScene", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVEOutOfScene) 


local m = LNetPVEOutOfScene
--定义变量
m.iBattleId = 0
m.iPlayerOrGuai1 = 0
m.iPlayerId = 0
m.iPlayerOrGuai2 = 0
m.iCurrentId = 0
m.iPretendId = 0


--定义主协议和子协议
m.iMainType = MAIN_BOSSMAPBATTLE 
m.iSubType = BOSSMAPBATTLE_OutOfScene 

--接受协议处理
function LNetPVEOutOfScene:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVEOutOfScene:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeInt(buf, self.iPlayerOrGuai1)
    writeInt(buf, self.iPlayerId)
    writeInt(buf, self.iPlayerOrGuai2)
    writeInt(buf, self.iCurrentId)
    writeShort(buf, self.iPretendId)
end

--endregion
