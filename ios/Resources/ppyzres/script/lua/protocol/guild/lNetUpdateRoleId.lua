-- region lNetUpdateRoleId.lua
-- Author : mw
-- Date   : 2015/8/7
-- 获取公会列表

lNetUpdateRoleId = class("lNetUpdateRoleId", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetUpdateRoleId)

local m = lNetUpdateRoleId

-- 定义变量
m.iPlayerId = 0;
m.sName = 0;
m.iLevel = 0;
m.isOnline = 0;
m.iRoleId = 0;
m.iPrestigs = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_ChangeGuildJob


-- 接受协议处理
function lNetUpdateRoleId:lOnRecvBuf(buf)

end

-- 发送协议处理
function lNetUpdateRoleId:lOnSendBuf(buf)
    writeInt(buf, self.iPlayerId)
    writeByte(buf, self.iRoleId)
end
-- endregion
