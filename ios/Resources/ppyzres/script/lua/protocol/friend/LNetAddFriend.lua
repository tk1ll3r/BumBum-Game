--region LNetAddFriend.lua
--Author : M.Wang
--Date   : 2015/4/6
LNetAddFriend = class("LNetAddFriend", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetAddFriend) 


local m = LNetAddFriend 

--定义变量
m.iPlayerId     = 0
m.iAct          = 0 --0，普通加好友 1.同意加好友 2.输入id加好友
m.iMailId       = 0
--定义主协议和子协议
m.iMainType = MAIN_FRIEND 
m.iSubType = FRIEND_AddFriend 

--接受协议处理
function LNetAddFriend:lOnRecvBuf(buf) 

end

--发送协议处理
function LNetAddFriend:lOnSendBuf(buf)
    writeInt( buf, self.iPlayerId )
    writeByte( buf, self.iAct)
    writeInt( buf, self.iMailId)
end



--endregion
