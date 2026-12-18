-- region lNetUpdateNotice.lua
-- Author : mw
-- Date   : 2015/8/7
-- 获取公会列表

lNetUpdateNotice = class("lNetUpdateNotice", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetUpdateNotice)

local m = lNetUpdateNotice

-- 定义变量
m.sNotice = '';

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_ModifyGuildNotice

--
m.iSeGuildId = 0

-- 接受协议处理
function lNetUpdateNotice:lOnRecvBuf(buf)

end

-- 发送协议处理
function lNetUpdateNotice:lOnSendBuf(buf)
    writeString(buf, self.sNotice)
end
-- endregion
