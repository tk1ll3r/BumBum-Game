-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetGetGuildZhuShouListOK = class("LNetGetGuildZhuShouListOK", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetGuildZhuShouListOK)


local m = LNetGetGuildZhuShouListOK  

-- 定义变量
--[[private short   ]]   m.itemId = 0;        --[[// 可以获取物品id           ]]
--[[private int     ]]   m.itemNum = 0;       --[[// 可获取道具数量           ]]
--[[private short   ]]   m.mapId = 0;         --[[// 地图id                   ]]
--[[private short   ]]   m.subMapId = 0;      --[[// 子地图id                 ]]
--[[private short[] ]]   m.tPretendId ={};    --[[// 驻守英雄头像id           ]]
--[[private short[] ]]   m.tMyPretendId = {}; --[[// 我自己已经驻守的英雄id   ]]
                         m.iShieldLeftTime = 0

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GetGuildZhuShouList

-- 接受协议处理
function LNetGetGuildZhuShouListOK:lOnRecvBuf(buf)
    self.itemId = readShort(buf);      
    self.itemNum = readInt(buf);     
    self.mapId = readShort(buf);       
    self.subMapId = readShort(buf);    
    self.tPretendId =readShorts(buf);  
    self.tMyPretendId = readShorts(buf)
    self.iShieldLeftTime = readShort(buf)
end

-- 发送协议处理
function LNetGetGuildZhuShouListOK:lOnSendBuf(buf)
end
-- endregion
