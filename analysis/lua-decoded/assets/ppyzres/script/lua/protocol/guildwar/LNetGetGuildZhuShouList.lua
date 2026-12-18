-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetGetGuildZhuShouList = class("LNetGetGuildZhuShouList", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
--table.insert(LProtocol, LNetGetGuildZhuShouList)


local m = LNetGetGuildZhuShouList
m.iMapId = false;

-- 定义变量



-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GetGuildZhuShouList 

-- 接受协议处理
function LNetGetGuildZhuShouList:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetGetGuildZhuShouList:lOnSendBuf(buf)
    writeShort(buf, self.iMapId)
end




-- endregion
