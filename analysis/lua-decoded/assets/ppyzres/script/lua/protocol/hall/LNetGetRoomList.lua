--region NewFile_1.lua
--Author : Administrator
--Date   : 2014/12/11
--此文件由[BabeLua]插件自动生成
--创建一个网络协议类
LNetGetRoomList = class("LNetGetRoomList", function()
    return AbstractData:create();
end);
--把协议加入消息队列里面
table.insert(LProtocol, LNetGetRoomList);


local m = LNetGetRoomList;

--定义变量
m.sCacheVer=0;
m.bListType = 5;    --5：竞技场(积分场) 1：公会竞技场 2:天梯 3:竞技场(奖杯赛) 4:竞技场入口

--定义主协议和子协议
m.iMainType = MAIN_ROOM;
m.iSubType = ROOM_GetRoomList;



--接受协议处理
function LNetGetRoomList:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetGetRoomList:lOnSendBuf(buf)
    writeShort(buf, self.sCacheVer);
    writeByte(buf, self.bListType);
end



--endregion
