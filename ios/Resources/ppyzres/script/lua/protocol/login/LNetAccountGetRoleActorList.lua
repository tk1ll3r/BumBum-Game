-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/10
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetAccountGetRoleActorList = class("LNetAccountGetRoleActorList", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetAccountGetRoleActorList);


local m = LNetAccountGetRoleActorList;

-- 定义变量


-- 定义主协议和子协议
m.iMainType = MAIN_ACCOUNT;
m.iSubType = ACCOUNT_GetRoleActorList;

-- 接受协议处理
function LNetAccountGetRoleActorList:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetAccountGetRoleActorList:lOnSendBuf(buf)

end
-- endregion
