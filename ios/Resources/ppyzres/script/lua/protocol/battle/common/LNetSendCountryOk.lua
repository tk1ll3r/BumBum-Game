--region LNetSendCountryOk.lua
--Author : sheng
--Date   : 2016/2/29
--天梯赛Loaing时，收到国家国旗信息

LNetSendCountryOk = class("LNetSendCountryOk", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetSendCountryOk) 


local m = LNetSendCountryOk 
--定义变量
m.tCountry = {}
m.tServer = {}
m.tIntegral = {}


--定义主协议和子协议
m.iMainType = MAIN_BATTLE 
m.iSubType = BATTLE_SendCountryOk 

--接受协议处理
function LNetSendCountryOk:lOnRecvBuf(buf)
    self.tCountry = readStrings(buf)
    self.tServer = readShorts(buf)
    self.tIntegral = readInts(buf)
end

--发送协议处理
function LNetSendCountryOk:lOnSendBuf(buf)
end

--endregion
