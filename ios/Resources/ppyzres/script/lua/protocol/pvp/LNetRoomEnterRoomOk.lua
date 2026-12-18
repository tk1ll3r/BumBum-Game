--region LNetBossmapRoomEnterRoomOk.lua
--Author : sheng
--Date   : 2016/3/15
--此文件由[BabeLua]插件自动生成

LNetRoomEnterRoomOk = class("LNetRoomEnterRoomOk", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetRoomEnterRoomOk) 


local m = LNetRoomEnterRoomOk 
--定义变量
m.mapId = 0
m.battleMode = 0;
m.roomChannel = 0;
m.playerNumMode = 0;
m.roomid = 0;


--定义主协议和子协议
m.iMainType = MAIN_ROOM 
m.iSubType = ROOM_EnterRoomOk 

--接受协议处理
function LNetRoomEnterRoomOk:lOnRecvBuf(buf) 
    self.roomId = readInt(buf)
    self.battleMode = readByte(buf);
    self.roomChannel = readInt(buf);
    self.playerNumMode = readByte(buf)
    self.mapId = readInt(buf)
end

--发送协议处理
function LNetRoomEnterRoomOk:lOnSendBuf(buf)

end

--endregion
