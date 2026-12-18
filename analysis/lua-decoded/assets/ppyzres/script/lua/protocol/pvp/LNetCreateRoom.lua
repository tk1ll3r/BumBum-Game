-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成

LNetCreateRoom = class("LNetCreateRoom", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetCreateRoom);

local m = LNetCreateRoom;

m.sRoomName = '';
m.sPassWord = '';
m.iModeId = 0;
m.iMapId = 0;

m.tPretendId = { };
m.tPetId = { };
m.tPetLevel = { };
m.isPvp = true

-- 定义主协议和子协议
m.iMainType = MAIN_ROOM
m.iSubType = ROOM_CreateRoom

-- 接受协议处理
function LNetCreateRoom:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetCreateRoom:lOnSendBuf(buf)
    writeString(buf, self.sRoomName);
    writeString(buf, self.sPassWord);
    writeShort(buf, self.iModeId);
    writeInt(buf, self.iMapId);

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

