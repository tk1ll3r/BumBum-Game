-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetAuthOk = class("LNetAuthOk", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetAuthOk)


local m = LNetAuthOk  

-- 定义主协议和子协议
m.iMainType = MAIN_ACCOUNT
m.iSubType = ACCOUNT_AuthOk 

m.strAuthCode = "";

-- 接受协议处理
function LNetAuthOk:lOnRecvBuf(buf)
    self.strAuthCode = readString(buf);
end

-- 发送协议处理
function LNetAuthOk:lOnSendBuf(buf)
end

