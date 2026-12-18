--region lNetApplyJoinGuild.lua
--Author : mw
--Date   : 2015/8/12
--申请加入公会

lNetApplyJoinGuild = class("lNetApplyJoinGuild", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetApplyJoinGuild)


local m = lNetApplyJoinGuild
m.iSeGuildId = 0

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_ApplyGuild

-- 接受协议处理
function lNetApplyJoinGuild:lOnRecvBuf(buf)
end

-- 发送协议处理
function lNetApplyJoinGuild:lOnSendBuf(buf)
    writeInt( buf ,self.iSeGuildId )
end


--endregion
