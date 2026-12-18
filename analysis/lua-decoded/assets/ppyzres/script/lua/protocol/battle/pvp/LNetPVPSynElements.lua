--region LNetPVPUseFly.lua
--Author : sheng
--Date   : 2016/4/19
--PVP使用飞行技能

LNetPVPSynElements = class("LNetPVPSynElements", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVPSynElements) 


local m = LNetPVPSynElements
--定义变量
m.elementInfo = ""


--定义主协议和子协议
m.iMainType = MAIN_BATTLE 
m.iSubType = BATTLE_SynElements 

--接受协议处理
function LNetPVPSynElements:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetPVPSynElements:lOnSendBuf(buf)
    writeString(buf, self.elementInfo);
end

--endregion
