--region LNetDeleteFriend.lua
--Author : M.Wang
--Date   : 2015/4/3
--获取玩家相关属性协议

LNetDeleteFriend = class("LNetDeleteFriend", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetDeleteFriend) 


local m = LNetDeleteFriend 

--定义变量
m.iPlayerId = 0
m.iPageNumber = 1
--定义主协议和子协议
m.iMainType = MAIN_FRIEND 
m.iSubType = FRIEND_DeleteFriend 

--接受协议处理
function LNetDeleteFriend:lOnRecvBuf(buf) 

end

--发送协议处理
function LNetDeleteFriend:lOnSendBuf(buf)
    writeInt( buf, self.iPlayerId )
    writeInt( buf, self.iPageNumber)
end

--endregion
