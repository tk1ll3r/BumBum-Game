--region LNetStartGuildMatch.lua
--Author : czd
--Date   : 2015/12/31
--工会报名协议

LNetStartGuildMatch = class("LNetStartGuildMatch", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetStartGuildMatch)

local m = LNetStartGuildMatch
-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType  = GUILD_StartGuildMatch
--接收时使用的属性
m.bDifficulty   = 1  --难度(从1开始)

--公会战当前难度
m.bGuildWarCurLevel = 0;

--公会报名的难度(未报名是0, 其他是难度)
m.bGuildWardApplyLevel = 0;


-- 接受协议处理
function LNetStartGuildMatch:lOnRecvBuf(buf)
    self.bGuildWarCurLevel = readByte(buf);
    self.bGuildWardApplyLevel = readByte(buf);
end

-- 发送协议处理
function LNetStartGuildMatch:lOnSendBuf(buf)
	writeByte(buf, self.bDifficulty);
end

--endregion
