-- region LNetChallenge.lua
-- Author : yf
-- 此文件由[BabeLua]插件自动生成

LNetChallenge = class("LNetChallenge", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetChallenge)


local m = LNetChallenge 
-- 定义变量
m.iPlayerId = 0
m.tPretendId = { }
m.tPetId = { }
m.tPetLevel = { }

-- 定义主协议和子协议
m.iMainType = MAIN_QUALIFYING
m.iSubType = QUALIFYING_StartPvPRankChallenge

-- 接受协议处理
function LNetChallenge:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetChallenge:lOnSendBuf(buf)
    writeInt(buf, self.iPlayerId);

    self.tPretendId = g_lglobal:lGetGuildFightTeamIds();
    local t1, t2 = g_lglobal:lGetGuildFightPetIdsAndPetLevels();
    self.tPetId = t1;
    self.tPetLevel = t2;

    writeShorts(buf, self.tPretendId);
    writeShorts(buf, self.tPetId);
    writeBytes(buf, self.tPetLevel);
end

-- endregion
