--region lNetCreateGuild.lua
--Author : mw
--Date   : 2015/8/7
--创建公会

lNetCreateGuild = class("lNetCreateGuild", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetCreateGuild)


local m = lNetCreateGuild
m.sSeGuildName = ''
m.sSeGuildNotice = ''

m.iReGuild = 0

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_CreateGuild

-- 接受协议处理
function lNetCreateGuild:lOnRecvBuf(buf)
    self.iReGuild = readInt(buf)
end

-- 发送协议处理
function lNetCreateGuild:lOnSendBuf(buf)
    writeString(buf, self.sSeGuildName )
    writeString(buf, self.sSeGuildNotice )
end

--endregion
