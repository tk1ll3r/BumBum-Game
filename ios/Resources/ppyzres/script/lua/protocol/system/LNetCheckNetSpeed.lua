--region LNetCheckNetSpeed.lua
--Author : sheng
--Date   : 2016/6/7
--检测网络信号状态

LNetCheckNetSpeed = class("LNetCheckNetSpeed", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetCheckNetSpeed) 


local m = LNetCheckNetSpeed 


--定义主协议和子协议
m.iMainType = MAIN_SYSTEM 
m.iSubType = SYSTEM_CheckNetSpeed 

--接受协议处理
function LNetCheckNetSpeed:lOnRecvBuf(buf)
end

--发送协议处理
function LNetCheckNetSpeed:lOnSendBuf(buf)
end



--endregion
