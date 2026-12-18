-- region LNetHasAddFriend.lua
-- Author : Administrator
-- Date   : 2015/3/2
-- 此文件由[BabeLua]插件自动生成
LNetHasAddFriend = class("LNetHasAddFriend", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetHasAddFriend)


local m = LNetHasAddFriend  

-- 定义变量
m.iCount = 0

-- 定义主协议和子协议
m.iMainType = MAIN_FRIEND
m.iSubType = CMD_HASADDFRIEND 

-- 接受协议处理
function LNetHasAddFriend:lOnRecvBuf(buf)
    self.iCount = readByte(buf)
end

-- 发送协议处理
function LNetHasAddFriend:lOnSendBuf(buf)
end


-- endregion
