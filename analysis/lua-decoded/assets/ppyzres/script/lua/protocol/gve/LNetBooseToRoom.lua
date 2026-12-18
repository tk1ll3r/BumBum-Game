-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

---------- 副本退回房间 -------------

-- 创建一个网络协议类
LNetBooseToRoom = class("LNetBooseToRoom", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetBooseToRoom);


local m = LNetBooseToRoom;

-- 定义变量
m.iRoom = 0;


-- 定义主协议和子协议
m.iMainType = MAIN_BOSSMAPBATTLE;
m.iSubType = BOSSMAPBATTLE_BackToRoom;

-- 接受协议处理
function LNetBooseToRoom:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetBooseToRoom:lOnSendBuf(buf)
    writeInt(buf, self.iRoom);
end



-- endregion
