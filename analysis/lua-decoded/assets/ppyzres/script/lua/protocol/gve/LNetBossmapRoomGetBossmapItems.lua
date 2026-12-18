-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetBossmapRoomGetBossmapItems = class("LNetBossmapRoomGetBossmapItems", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetBossmapRoomGetBossmapItems);


local m = LNetBossmapRoomGetBossmapItems;

-- 定义变量
m.iChapterType = 0;



-- 定义主协议和子协议
m.iMainType = MAIN_BOSSMAPROOM;
m.iSubType = BOSSMAPROOM_GetBossmapItems;

-- 接受协议处理
function LNetBossmapRoomGetBossmapItems:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetBossmapRoomGetBossmapItems:lOnSendBuf(buf)
    writeByte(buf, self.iChapterType);
end



-- endregion
