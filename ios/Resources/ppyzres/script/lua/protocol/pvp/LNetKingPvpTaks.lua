-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LNetKingPvpTaks = class("LNetKingPvpTaks", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面, 此协议用来模拟数据，不用添加监听
-- table.insert(LProtocol, LNetKingPvpTaks);


local m = LNetKingPvpTaks;

-- 定义变量


-- 定义主协议和子协议
m.iMainType = 0;
m.iSubType = 0;

m.tIds = { };
m.tStatus = { };
m.tProgress = { };
m.tMapId = { };

table.insert(LProtocol, LNetKingPvpTaks)

-- 接受协议处理
function LNetKingPvpTaks:lOnRecvBuf(buf)
    self.tIds = readInts(buf);
    self.tStatus = readBytes(buf);
    self.tProgress = readInts(buf);
    self.tMapId = readInts(buf);
end

-- 发送协议处理
function LNetKingPvpTaks:lOnSendBuf(buf)

end


-- endregion
