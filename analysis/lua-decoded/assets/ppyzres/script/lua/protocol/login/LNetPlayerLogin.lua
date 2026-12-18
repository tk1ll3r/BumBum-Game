LNetPlayerLogin = class("LNetPlayerLogin", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPlayerLogin)


local m = LNetPlayerLogin;
m.strAccount = nil;
m.strPwd = nil;
m.iState = -1;

-- 定义主协议和子协议
m.iMainType = MAIN_ACCOUNT
m.iSubType = ACCOUNT_PlayerLogin

-- 接受协议处理
function LNetPlayerLogin:lOnRecvBuf(buf)
    self.iState = readByte(buf);
end

-- 发送协议处理
function LNetPlayerLogin:lOnSendBuf(buf)
    writeBytes(buf, self.strAccount);
    writeBytes(buf, self.strPwd);
end