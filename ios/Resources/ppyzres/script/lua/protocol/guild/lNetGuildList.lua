--region lNetGuildList.lua
--Author : mw
--Date   : 2015/8/7
--获取公会列表

lNetGuildList = class("lNetGuildList", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetGuildList)

local m = lNetGuildList

-- 定义变量
m.aReGuildIds    = {}
m.aReGuildNames  = {}
m.aReGuildOwners = {}
m.aReGuildLevels = {}
m.aReGuildNums   = {}
m.aReStates      = {}
m.iApplyCount    = 0

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GetGuildList

--
m.iSeGuildId = 0

-- 接受协议处理
function lNetGuildList:lOnRecvBuf(buf)
    self.aReGuildIds    = readInts(buf)
    self.aReGuildNames  = readStrings(buf)
    self.aReGuildOwners = readStrings(buf)
    self.aReGuildLevels = readBytes(buf)
    self.aReGuildNums   = readBytes(buf)
    self.aReStates      = readBools(buf)
    self.iApplyCount    = readByte(buf)
    if(self.iApplyCount == 255) then
        self.iApplyCount = 0
    end
end

-- 发送协议处理
function lNetGuildList:lOnSendBuf(buf)
    writeInt( buf, self.iSeGuildId )
end
--endregion
