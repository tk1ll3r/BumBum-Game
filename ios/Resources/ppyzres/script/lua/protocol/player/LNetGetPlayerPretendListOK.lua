--region PLAYER_UpdatePlayerStoreEquipmentOk.lua
--Author : wm
--Date   : 2014/12/8
--全局 背包 增加装备

LNetGetPlayerPretendListOK = class("LNetGetPlayerPretendListOK", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetGetPlayerPretendListOK) 


local m = LNetGetPlayerPretendListOK 

--定义变量
m.iPretendId       = {} 
m.iShopItemId      = {} 
m.iLevel    = {} 
--定义主协议和子协议
m.iMainType = CMD_MAIN_PLAYER 
m.iSubType = PLAYER_GetPlayerPretendListOk 

--接受协议处理
function LNetGetPlayerPretendListOK:lOnRecvBuf(buf) 
    self.iPretendId       = readInts(buf)
    self.iShopItemId  = readShorts(buf)
    self.iLevel     = readBytes(buf)
end

--发送协议处理
function LNetGetPlayerPretendListOK:lOnSendBuf(buf)
end

--endregion
