-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成

LNetQuickTianTiGam = class("LNetQuickTianTiGam", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetQuickTianTiGam);

local m = LNetQuickTianTiGam;

m.bIsCreateRoom = false;
m.sModelId = 0;
m.tPretendIds = { };
m.tPetId = { };
m.tPetLevel = { };

-- 定义主协议和子协议
m.iMainType = MAIN_ROOM;
m.iSubType = ROOM_QuickTianTiGame;

-- 接受协议处理
function LNetQuickTianTiGam:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetQuickTianTiGam:lOnSendBuf(buf)
    writeBool(buf, self.bIsCreateRoom);
    writeShort(buf, self.sModelId);

    self.tPretendIds = g_lglobal:lGetGuildFightTeamIds();
    local t1, t2 = g_lglobal:lGetGuildFightPetIdsAndPetLevels();
    self.tPetId = t1;
    self.tPetLevel = t2;

    writeShorts(buf, self.tPretendIds);
    writeShorts(buf, self.tPetId);
    writeBytes(buf, self.tPetLevel);
end

-- endregion
