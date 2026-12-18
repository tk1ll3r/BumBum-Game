LNetPlayerRegister = class("LNetPlayerRegister", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPlayerRegister)


local m = LNetPlayerRegister;
m.strAccount = nil;-- 账号（加密后的字符串）
m.strPwd = nil;-- 密码（加密后的字符串）
m.strVersion = "";-- 版本
m.strModel = "";-- 操作系统版本
m.iChannel = -1;-- 渠道号
m.strUDID = "";-- 设备ID，如果是绑定需要发送设备ID，如果是注册就发送一个空字符串
m.iState = -1;

-- 定义主协议和子协议
m.iMainType = MAIN_ACCOUNT
m.iSubType = ACCOUNT_PlayerRegister 

-- 接受协议处理
function LNetPlayerRegister:lOnRecvBuf(buf)
    self.iState = readByte(buf);
end

-- 发送协议处理
function LNetPlayerRegister:lOnSendBuf(buf)
    writeBytes(buf, self.strAccount);
    writeBytes(buf, self.strPwd);
    writeString(buf, self.strVersion);
    writeString(buf, self.strModel);
    writeInt(buf, self.iChannel);
    writeString(buf, self.strUDID);
end