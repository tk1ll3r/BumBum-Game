-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/14
-- 此文件由[BabeLua]插件自动生成
LNetClear = class("LNetClear", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetClear)


local m = LNetClear 

-- 定义变量

-- 定义主协议和子协议
m.iMainType = MAIN_PLAYER
m.iSubType = PLAYER_Clear

-- 接受协议处理
function LNetClear:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetClear:lOnSendBuf(buf)

end


-- endregion
