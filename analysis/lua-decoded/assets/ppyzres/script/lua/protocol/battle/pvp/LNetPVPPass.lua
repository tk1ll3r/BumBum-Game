--region LNetPVPPass.lua
--Author : sheng
--Date   : 2016/6/16
--此文件由[BabeLua]插件自动生成

LNetPVPPass = class("LNetPVPPass", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVPPass) 


local m = LNetPVPPass
--定义变量
m.iBattleId = -1
m.iPlayerId = -1


--定义主协议和子协议
m.iMainType = MAIN_BATTLE 
m.iSubType = BATTLE_Pass 

--接受协议处理
function LNetPVPPass:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVPPass:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeInt(buf, self.iPlayerId)
end

--endregion
