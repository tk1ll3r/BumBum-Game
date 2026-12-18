--region lNetApplyList.lua
--Author : mw
--Date   : 2015/8/7
--申请列表

lNetApplyList = class("lNetApplyList", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetApplyList)


local m = lNetApplyList
m.aReGuildIds = { }
m.aReGuildNames = { }
m.aReGuildState = { }

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GetApplyList

-- 接受协议处理
function lNetApplyList:lOnRecvBuf(buf)
    self.aReGuildIds = readInts(buf)
    self.aReGuildNames = readStrings(buf)
    --self.aReGuildState = readByte(buf)
end

-- 发送协议处理
function lNetApplyList:lOnSendBuf(buf)
end

--endregion
