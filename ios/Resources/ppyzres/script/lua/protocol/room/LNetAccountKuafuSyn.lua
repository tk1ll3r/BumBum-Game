-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成

LNetAccountKuafuSyn = class("LNetAccountKuafuSyn", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetAccountKuafuSyn);

local m = LNetAccountKuafuSyn;


-- 定义主协议和子协议
m.iMainType = MAIN_BOSSMAPROOM;
m.iSubType = BOSSMAPROOM_StartKuafuBossmap;

-- 接受协议处理
function LNetAccountKuafuSyn:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetAccountKuafuSyn:lOnSendBuf(buf)

end


-- endregion
