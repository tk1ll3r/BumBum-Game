-- region lNetInvetePlyaerGuild.lua
-- Author : mw
-- Date   : 2015/8/7
-- 获取公会列表

lNetInvetePlyaerGuild = class("lNetInvetePlyaerGuild", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetInvetePlyaerGuild)

local m = lNetInvetePlyaerGuild

-- 定义变量
m.iPlayerId = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_InviteGuildPlyaer


-- 接受协议处理
function lNetInvetePlyaerGuild:lOnRecvBuf(buf)

end

-- 发送协议处理
function lNetInvetePlyaerGuild:lOnSendBuf(buf)
    writeInt(buf, self.iPlayerId)
end
-- endregion
