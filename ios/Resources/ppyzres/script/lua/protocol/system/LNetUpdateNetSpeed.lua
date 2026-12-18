--region LNetUpdateNetSpeed.lua
--Author : sheng
--Date   : 2016/6/7
--告知服务器当前网络状态

LNetUpdateNetSpeed = class("LNetUpdateNetSpeed", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetUpdateNetSpeed) 


local m = LNetUpdateNetSpeed 
-- 0,表示网络卡顿；1，表示网络顺畅；
m.iStatus = 1       
m.tPlayerIds = {}
m.tStatus = {}

--定义主协议和子协议
m.iMainType = MAIN_SYSTEM 
m.iSubType = SYSTEM_UpdateNetSpeed 

--接受协议处理
function LNetUpdateNetSpeed:lOnRecvBuf(buf)
    self.tPlayerIds = readInts(buf)
    self.tStatus = readBytes(buf)
end

--发送协议处理
function LNetUpdateNetSpeed:lOnSendBuf(buf)
    writeByte(buf, self.iStatus)
end

--endregion
