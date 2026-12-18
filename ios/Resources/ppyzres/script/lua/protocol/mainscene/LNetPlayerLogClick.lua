-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/20
-- 此文件由[BabeLua]插件自动生成
LNetPlayerLogClick = class("LNetPlayerLogClick", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPlayerLogClick);


local m = LNetPlayerLogClick;
m.tTypeId = { };
m.tClickId = { };
m.tClickNum = { };

-- 定义变量


-- 定义主协议和子协议
m.iMainType = MAIN_PLAYER;
m.iSubType = PLAYER_LogClick;

-- 接受协议处理
function LNetPlayerLogClick:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetPlayerLogClick:lOnSendBuf(buf)
    writeInts(buf, self.tTypeId);
    writeInts(buf, self.tClickId);
    writeInts(buf, self.tClickNum);
end




-- endregion
