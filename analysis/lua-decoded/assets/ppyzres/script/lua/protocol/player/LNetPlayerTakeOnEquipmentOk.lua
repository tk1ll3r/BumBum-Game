--region PLAYER_UpdatePlayerStoreEquipmentOk.lua
--Author : wm
--Date   : 2014/12/8
--全局 背包 增加装备

LNetPlayerTakeOnEquipmentOk = class("LNetPlayerTakeOnEquipmentOk", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPlayerTakeOnEquipmentOk) 


local m = LNetPlayerTakeOnEquipmentOk 

--定义变量
m.iHp = 0;
m.iAttack = 0;
m.iDefend = 0;
m.iCrit = 0;
m.iCritRate = 0;
m.iFighting = 0; 

--定义主协议和子协议
m.iMainType = MAIN_PLAYER 
m.iSubType = PLAYER_TakeOnEquipmentOk 

--接受协议处理
function LNetPlayerTakeOnEquipmentOk:lOnRecvBuf(buf) 
    self.iHp = readInt(buf)
    self.iAttack = readInt(buf)
    self.iDefend = readInt(buf)
    self.iCrit = readInt(buf)
    self.iCritRate = readInt(buf)
    self.iFighting = readInt(buf)
end

--发送协议处理
function LNetPlayerTakeOnEquipmentOk:lOnSendBuf(buf)
end

--endregion
