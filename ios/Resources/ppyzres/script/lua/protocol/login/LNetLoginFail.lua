LNetLoginFail = class("LNetLoginFail", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetLoginFail)


local m = LNetLoginFail;

-- 定义主协议和子协议
m.iMainType = MAIN_ACCOUNT
m.iSubType = ACCOUNT_LoginFail

-- 接受协议处理
function LNetLoginFail:lOnRecvBuf(buf)
        cclog("---------------------------------------------------------------------buf.iMainType == MAIN_ACCOUNT rec");
end

-- 发送协议处理
function LNetLoginFail:lOnSendBuf(buf)
end