-- region lNetGetGuildBattleRank.lua
-- Author : dzb
-- Date   : 2015/8/14
lNetGetGuildBattleRank = class("lNetGetGuildBattleRank", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetGetGuildBattleRank)

local m = lNetGetGuildBattleRank

-- 定义变量
m.tGuildName = { };
m.tGuildProgress = { }; -- 积分
m.iMyRank = 12;

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GetGuildBattleRank

-- 接受协议处理
function lNetGetGuildBattleRank:lOnRecvBuf(buf)
    self.tGuildName = readStrings(buf);
    self.tGuildProgress = readInts(buf);
    self.iMyRank = readInt(buf);
end

-- 发送协议处理
function lNetGetGuildBattleRank:lOnSendBuf(buf)

end

-- endregion
