-- region lNetDealGuildApply.lua
-- Author : mw
-- Date   : 2015/8/7
-- 获取公会列表

lNetDealGuildApply = class("lNetDealGuildApply", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetDealGuildApply)

local m = lNetDealGuildApply

-- 定义变量
m.iPlayerId = 0;
m.isAgree = false;
m.sName = "";
m.iPlayerLevel = 0;
m.bIsOnlin = false;
m.iRoleId = 0;
m.iPrestrige = 0;
m.iIsAdd = false;
m.iLineTime = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_DealGuildApply 


-- 接受协议处理
function lNetDealGuildApply:lOnRecvBuf(buf)
    self.iPlayerId = readInt(buf)
    self.sName = readString(buf)
    self.iPlayerLevel = readByte(buf)
    self.bIsOnlin = readBool(buf)
    self.iRoleId = readByte(buf)
    self.iPrestrige = readInt(buf)
    self.iIsAdd = readBool(buf);
    self.iLineTime = readInt(buf)

    self.iLineTime = self.iLineTime + g_lglobal.iLocalTimeZone;
end

-- 发送协议处理
function lNetDealGuildApply:lOnSendBuf(buf)
    writeInt(buf, self.iPlayerId)
    writeBool(buf, self.isAgree)
end
-- endregion
