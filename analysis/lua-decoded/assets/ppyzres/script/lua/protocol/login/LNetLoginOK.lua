-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetLoginOK = class("LNetLoginOK", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetLoginOK)


local m = LNetLoginOK  

-- 定义主协议和子协议
m.iMainType = MAIN_ACCOUNT
m.iSubType = ACCOUNT_LoginOk 

-- 接受协议处理
function LNetLoginOK:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetLoginOK:lOnSendBuf(buf)
end

