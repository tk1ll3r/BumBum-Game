--- region LNetDeleteFriendOK.lua
-- Date   : 2015/4/3 M.Wang
LNetDeleteFriendOK = class("LNetDeleteFriendOK", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetDeleteFriendOK)


local m = LNetDeleteFriendOK  

-- 定义变量
m.iPlayerId = 0
-- 定义主协议和子协议
m.iMainType = MAIN_FRIEND
m.iSubType = FRIEND_DeleteFriendOk 

-- 接受协议处理
function LNetDeleteFriendOK:lOnRecvBuf(buf)

	self.iPlayerId      = readInt(buf); 
end

-- 发送协议处理
function LNetDeleteFriendOK:lOnSendBuf(buf)
end
-- endregion
