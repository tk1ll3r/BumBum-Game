-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成

LNetQuickGame = class("LNetQuickGame", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetQuickGame);

local m = LNetQuickGame;

m.isCrateRoom = false;
m.battleModeId = 0;
m.isOpenCpu = false;

m.tPretendId = { };
m.tPetId = { };
m.tPetLevel = { };

m.isPvp = true

-- 定义主协议和子协议
m.iMainType = MAIN_ROOM;
m.iSubType = ROOM_QuickGame;

-- 接受协议处理
function LNetQuickGame:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetQuickGame:lOnSendBuf(buf)
    writeBool(buf, self.isCrateRoom);
    writeShort(buf, self.battleModeId);
    writeBool(buf, self.isOpenCpu);
    writeBool(buf, false);

    if self.isPvp == true then
        self.tPretendId = g_lglobal:lGetGuildFightTeamIds();
        local t1, t2 = g_lglobal:lGetGuildFightPetIdsAndPetLevels();
        self.tPetId = t1;
        self.tPetLevel = t2;
    end

    writeShorts(buf, self.tPretendId);
    writeShorts(buf, self.tPetId);
    writeBytes(buf, self.tPetLevel);
end




-- endregion
