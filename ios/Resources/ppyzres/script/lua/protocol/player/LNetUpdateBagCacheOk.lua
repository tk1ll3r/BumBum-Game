--region PLAYER_UpdatePlayerStoreEquipmentOk.lua
--Author : wm
--Date   : 2014/12/8
--全局 背包 增加装备

LNetUpdateBagCacheOk = class("LNetUpdateBagCacheOk", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetUpdateBagCacheOk) 


local m = LNetUpdateBagCacheOk 

--定义变量
m.itemIds       = {} 
m.lastNums      = {} 
m.starlevels    = {} 
m.lastTimeMarks = {} 
m.uniqIds       = {} 
m.totalItemCount= 0 
m.totalItemNum  = 0
--定义主协议和子协议
m.iMainType = CMD_MAIN_PLAYER 
m.iSubType = CMD_PLAYER_UPDATEPLAYERSTOREEQUIPMENTOK 

--接受协议处理
function LNetUpdateBagCacheOk:lOnRecvBuf(buf) 
    self.itemIds        = readShorts(buf)
    self.lastNums       = readInts(buf)
    self.starlevels     = readBytes(buf)
    self.lastTimeMarks  = readInts(buf)
    self.uniqIds        = readInts(buf)
    self.totalItemCount = readShort(buf)
    self.totalItemNum   = readInt(buf)
end

--发送协议处理
function LNetUpdateBagCacheOk:lOnSendBuf(buf)
end

--endregion
