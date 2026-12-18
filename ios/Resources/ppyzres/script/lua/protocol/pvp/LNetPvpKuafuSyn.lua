-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/11/30
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetPvpKuafuSyn = class("LNetPvpKuafuSyn", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPvpKuafuSyn);


local m = LNetPvpKuafuSyn;

-- 定义变量

-- 定义主协议和子协议
m.iMainType = MAIN_ROOM;
m.iSubType = ROOM_KuafuStartPvp;

m.iType = 0;

-- 接受协议处理
function LNetPvpKuafuSyn:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetPvpKuafuSyn:lOnSendBuf(buf)
    writeByte(buf, self.iType);
end

-- endregion


