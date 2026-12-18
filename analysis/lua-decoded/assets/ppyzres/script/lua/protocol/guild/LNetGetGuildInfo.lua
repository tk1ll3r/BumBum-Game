-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetGetGuildInfo = class("LNetGetGuildInfo", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetGuildInfo)


local m = LNetGetGuildInfo
m.isInGuildInfo = false;

-- 定义变量



-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GetGuildInfo 

-- 接受协议处理
function LNetGetGuildInfo:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetGetGuildInfo:lOnSendBuf(buf)
    writeBool(buf, self.isInGuildInfo)
end




-- endregion
