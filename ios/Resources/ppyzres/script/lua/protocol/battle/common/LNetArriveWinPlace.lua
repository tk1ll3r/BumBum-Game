--region LNetArriveWinPlace.lua
--Author : sheng
--Date   : 2016/1/15
--到达胜利的地方

LNetArriveWinPlace = class("LNetArriveWinPlace", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetArriveWinPlace) 


local m = LNetArriveWinPlace 


--定义主协议和子协议
m.iMainType = MAIN_BATTLEPVE 
m.iSubType = BATTLEPVE_ArriveWinPlace 

--接受协议处理
function LNetArriveWinPlace:lOnRecvBuf(buf) 

end

--发送协议处理
function LNetArriveWinPlace:lOnSendBuf(buf)
    
end

--endregion
