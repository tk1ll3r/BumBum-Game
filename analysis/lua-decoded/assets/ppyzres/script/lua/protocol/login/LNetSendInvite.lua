LNetSendInvite = class("LNetSendInvite", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetSendInvite)


local m = LNetSendInvite;

m.friendId = 0;
m.inviteAreaId = "";

-- 定义主协议和子协议
m.iMainType = MAIN_FRIEND
m.iSubType = FRIEND_FaceBookInviteFriend 

-- 接受协议处理
function LNetSendInvite:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetSendInvite:lOnSendBuf(buf)
    writeInt(buf, self.friendId);
    writeString(buf, self.inviteAreaId);
end