-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetBossmapRoomGetRoomListOk = class("LNetBossmapRoomGetRoomListOk", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetBossmapRoomGetRoomListOk);


local m = LNetBossmapRoomGetRoomListOk;

-- 定义变量
m.tRoomId = {};
m.tPlayerNum = {};
m.tPlayerName = {};
m.tFighting = {};
m.tDiffculty = {};
m.bIsStart = {}; --是否已开战状态
m.tAreaId = {};
m.tAreaCode = {};


-- 定义主协议和子协议
m.iMainType = MAIN_BOSSMAPROOM;
m.iSubType = BOSSMAPROOM_GetRoomListOk;

-- 接受协议处理
function LNetBossmapRoomGetRoomListOk:lOnRecvBuf(buf)
    self.tRoomId = readInts(buf);
    self.tPlayerNum = readBytes(buf);
    self.tPlayerName = readStrings(buf);
    self.tFighting = readInts(buf);
    self.tDiffculty = readBytes(buf);
    self.bIsStart = readBools(buf);
    self.tAreaCode = readStrings(buf)
    self.tAreaId = readStrings(buf)
end

-- 发送协议处理
function LNetBossmapRoomGetRoomListOk:lOnSendBuf(buf)

end



-- endregion
