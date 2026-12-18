--region LNetGetBodyEquipment.lua
--Author : M.Wang
--Date   : 2015/4/1
--获取玩家身上的装备数据

LNetGetBodyEquipment = class("LNetGetBodyEquipment", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetGetBodyEquipment) 


local m = LNetGetBodyEquipment 

--定义变量
m.iPlayerId       = 0
--定义主协议和子协议
m.iMainType = CMD_MAIN_PLAYER 
m.iSubType = PLAYER_GetPlayerBodyEquipment 

--接受协议处理
function LNetGetBodyEquipment:lOnRecvBuf(buf) 

end

--发送协议处理
function LNetGetBodyEquipment:lOnSendBuf(buf)
    writeInt( buf, self.iPlayerId )
end


--endregion
