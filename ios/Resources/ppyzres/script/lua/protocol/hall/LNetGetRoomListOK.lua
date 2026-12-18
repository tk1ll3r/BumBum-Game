-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetGetRoomListOK = class("LNetGetRoomListOK", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetRoomListOK);


local m = LNetGetRoomListOK;

-- 定义变量
m.tModelId = { };
m.tOpenTime = { };
m.tOpenDay = { };
m.tDoubleTime = { };
m.tDoubleDay = { };
m.tRewardItemId = { };
m.tTreetimes = {};
m.sCacheVer = 0;


-- 定义主协议和子协议
m.iMainType = MAIN_ROOM;
m.iSubType = ROOM_GetRoomListOk;

-- 接受协议处理
function LNetGetRoomListOK:lOnRecvBuf(buf)
    self.tModelId = readShorts(buf);
    self.tOpenTime = readStrings(buf);
    self.tOpenDay = readStrings(buf);
    self.tDoubleTime = readStrings(buf);
    self.tDoubleDay = readStrings(buf);
    self.tRewardItemId = readShorts(buf);
    self.tTreetimes = readBytes(buf);
    self.sCacheVer = readShort(buf);
end

-- 发送协议处理
function LNetGetRoomListOK:lOnSendBuf(buf)

end



-- endregion
