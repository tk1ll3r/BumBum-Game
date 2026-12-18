-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetBossmapRoomSendBossmapItems = class("LNetBossmapRoomSendBossmapItems", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetBossmapRoomSendBossmapItems);


local m = LNetBossmapRoomSendBossmapItems;

-- 定义变量
m.iMapCount = 0;
m.tMapId = { };
m.tHasOpened = { };
m.tStarLevel = { };
m.tMapMode = { };
m.tMapLevel = { };
m.tFreeTimes = { };


-- 定义主协议和子协议
m.iMainType = MAIN_BOSSMAPROOM;
m.iSubType = BOSSMAPROOM_SendBossmapItems;

-- 接受协议处理
function LNetBossmapRoomSendBossmapItems:lOnRecvBuf(buf)
    self.iMapCount = readByte(buf);
    self.tMapId = readShorts(buf);
    self.tHasOpened = readBools(buf);
    self.tStarLevel = readBytes(buf);
    self.tMapMode = readBytes(buf);
    self.tMapLevel = readBytes(buf);
    self.tFreeTimes = readBytes(buf);
end

-- 发送协议处理
function LNetBossmapRoomSendBossmapItems:lOnSendBuf(buf)

end



-- endregion
