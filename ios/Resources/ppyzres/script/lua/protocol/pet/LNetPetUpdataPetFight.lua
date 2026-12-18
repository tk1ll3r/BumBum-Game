-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LNetPetUpdataPetFight = class("LNetPetUpdataPetFight", function()
    return AbstractData:create();
end );

local m = LNetPetUpdataPetFight;

-- 定义变量


-- 定义主协议和子协议
m.iMainType = MAIN_PLAYER;
m.iSubType = PLAYER_UpdateTeamInfo;

m.tPretendId = { };
m.tPetIds = { };
m.tPetLevel = { };

table.insert(LProtocol, LNetPetUpdataPetFight)

-- 接受协议处理
function LNetPetUpdataPetFight:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetPetUpdataPetFight:lOnSendBuf(buf)
    self.tPretendId = g_lglobal:lGetGuildFightTeamIds();
    local t1, t2 = g_lglobal:lGetGuildFightPetIdsAndPetLevels();
    self.tPetId = t1;
    self.tPetLevel = t2;

    writeShorts(buf, self.tPretendId);
    writeShorts(buf, self.tPetId);
    writeBytes(buf, self.tPetLevel);
end


-- endregion
