--region LNetCheckFriendInfo.lua
--Author : M.Wang
--Date   : 2015/4/1
--获取玩家相关属性协议

LNetCheckFriendInfo = class("LNetCheckFriendInfo", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetCheckFriendInfo) 


local m = LNetCheckFriendInfo 

--定义变量
m.iPlayerId       = 0
--定义主协议和子协议
m.iMainType = MAIN_FRIEND 
m.iSubType = FRIEND_CheckFriendInfo 

--接受协议处理
function LNetCheckFriendInfo:lOnRecvBuf(buf) 

end

--发送协议处理
function LNetCheckFriendInfo:lOnSendBuf(buf)
    writeInt( buf, self.iPlayerId )
end

--endregion
