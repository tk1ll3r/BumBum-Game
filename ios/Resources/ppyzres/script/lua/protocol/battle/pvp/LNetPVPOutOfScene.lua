--region LNetPVPOutOfScene.lua
--Author : sheng
--Date   : 2016/6/2
--此文件由[BabeLua]插件自动生成

LNetPVPOutOfScene = class("LNetPVPOutOfScene", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVPOutOfScene) 


local m = LNetPVPOutOfScene
--定义变量
m.iBattleId = 0
m.iPlayerId = 0
m.iCurrentId = 0
m.iPretendId = 0


--定义主协议和子协议
m.iMainType = MAIN_BATTLE 
m.iSubType = BATTLE_OutOfScene 

--接受协议处理
function LNetPVPOutOfScene:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVPOutOfScene:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeInt(buf, self.iPlayerId)
    writeInt(buf, self.iCurrentId)
    writeShort(buf, self.iPretendId)
end

--endregion
