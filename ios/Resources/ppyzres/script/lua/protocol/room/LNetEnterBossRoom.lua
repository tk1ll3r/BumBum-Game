-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成

LNetEnterBossRoom = class("LNetEnterBossRoom", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetEnterBossRoom);

local m = LNetEnterBossRoom;

m.roomId = 0;
m.roomSeatId = 0;
m.iType = 0;
m.tPretendId = { };
m.tPetId = { };
m.tPetLevel = { };

-- 定义主协议和子协议
m.iMainType = MAIN_BOSSMAPROOM;
m.iSubType = BOSSMAPROOM_EnterRoom;

-- 接受协议处理
function LNetEnterBossRoom:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetEnterBossRoom:lOnSendBuf(buf)
    writeInt(buf, self.roomId);
    writeInt(buf, self.roomSeatId);
    writeByte(buf, self.iType);

    self.tPretendId = g_lglobal:lGetGuildFightTeamIds();
    local t1, t2 = g_lglobal:lGetGuildFightPetIdsAndPetLevels();
    self.tPetId = t1;
    self.tPetLevel = t2;

    writeShorts(buf, self.tPretendId);
    writeShorts(buf, self.tPetId);
    writeBytes(buf, self.tPetLevel);
end




-- endregion
