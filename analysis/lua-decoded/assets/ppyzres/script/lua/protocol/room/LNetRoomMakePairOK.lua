--region NewFile_2.lua
--Author : Administrator
--Date   : 2014/12/12
--此文件由[BabeLua]插件自动生成 LNetRoomMakePairOK
LNetRoomMakePairOK = class("LNetRoomMakePairOK", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetRoomMakePairOK);


local m = LNetRoomMakePairOK;

m.iMainType = MAIN_ROOM;
m.iSubType = ROOM_MakePairOk;

-- 接受协议处理
function LNetRoomMakePairOK:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetRoomMakePairOK:lOnSendBuf(buf)

end



--endregion
