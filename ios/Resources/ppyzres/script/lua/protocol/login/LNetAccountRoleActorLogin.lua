-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/10
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetAccountRoleActorLogin = class("LNetAccountRoleActorLogin", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetAccountRoleActorLogin);


local m = LNetAccountRoleActorLogin;

-- 定义变量
m.sPlayerName = "";
m.sMacAddr = "";


-- 定义主协议和子协议
m.iMainType = MAIN_ACCOUNT;
m.iSubType = ACCOUNT_RoleActorLogin;

-- 接受协议处理
function LNetAccountRoleActorLogin:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetAccountRoleActorLogin:lOnSendBuf(buf)
    writeString(buf, self.sPlayerName);
    writeString(buf, self.sMacAddr);
end
-- endregion
