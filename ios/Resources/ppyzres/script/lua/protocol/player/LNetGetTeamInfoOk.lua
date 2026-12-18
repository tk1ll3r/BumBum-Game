--region PLAYER_UpdatePlayerStoreEquipmentOk.lua
--Author : czd
--Date   : 2015/11/12
--获取战队数据

LNetGetTeamInfoOk = class("LNetGetTeamInfoOk", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetGetTeamInfoOk) 


local m = LNetGetTeamInfoOk 

--定义变量
m.tPretendIds = {} 
m.tPetIds = {} 
m.tPetLevel = {} 

--定义主协议和子协议
m.iMainType = MAIN_PLAYER 
m.iSubType = PLAYER_GetTeamInfo 

--接受协议处理
function LNetGetTeamInfoOk:lOnRecvBuf(buf) 
    self.tPretendIds = readShorts(buf)
    self.tPetIds = readShorts(buf)
    self.tPetLevel = readBytes(buf)
end

--发送协议处理
function LNetGetTeamInfoOk:lOnSendBuf(buf)
end

--endregion
