--region LNetQuickGuildPve.lua
--Author : Administrator
--Date   : 2015/12/31
--开始战斗

LNetQuickGuildPve = class("LNetQuickGuildPve", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetQuickGuildPve)

local m = LNetQuickGuildPve
-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType  = GUILD_QuickGuildPve
--发送时使用的属性
m.sMapId    = 0
m.tPretendId = { };
m.tPetId = { };
m.tPetLevel = { };


-- 接受协议处理
function LNetQuickGuildPve:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetQuickGuildPve:lOnSendBuf(buf)
     writeShort( buf, self.sMapId)

    self.tPretendId = g_lglobal:lGetGuildFightTeamIds();
    local t1, t2 = g_lglobal:lGetGuildFightPetIdsAndPetLevels();
    self.tPetId = t1;
    self.tPetLevel = t2;

    writeShorts(buf, self.tPretendId);
    writeShorts(buf, self.tPetId);
    writeBytes(buf, self.tPetLevel);
end


--endregion
