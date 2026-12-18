-- region lNetQuitGuild.lua
-- Author : mw
-- Date   : 2015/8/7
-- 获取公会列表

lNetQuitGuild = class("lNetQuitGuild", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetQuitGuild)

local m = lNetQuitGuild

-- 定义变量
m.iPlayerId = 0;
m.isKick = false;

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GuildQuit


-- 接受协议处理
function lNetQuitGuild:lOnRecvBuf(buf)
    self.iPlayerId = readInt(buf);
    self.isKick = readBool(buf);
end

-- 发送协议处理
function lNetQuitGuild:lOnSendBuf(buf)
    writeInt(buf, self.iPlayerId)
    writeBool(buf, self.isKick)
end
-- endregion
