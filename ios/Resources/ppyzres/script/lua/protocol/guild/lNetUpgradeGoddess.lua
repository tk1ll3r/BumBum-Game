--region lNetUpgradeGoddess.lua
--Author : mw
--Date   : 2015/8/14
--女神祝福
lNetUpgradeGoddess = class("lNetUpgradeGoddess", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetUpgradeGoddess)

local m = lNetUpgradeGoddess

-- 定义变量
m.iSendNsId          = 0
m.aSendItemIds       = {}
m.iSendType          = 0 --0:升级 1:进阶


-- 定义主协议和子协议
m.iMainType = MAIN_STAR
m.iSubType = STAR_UpgradeNvShen

--
m.iSeGuildId = 0

-- 接受协议处理
function lNetUpgradeGoddess:lOnRecvBuf(buf)
end

-- 发送协议处理
function lNetUpgradeGoddess:lOnSendBuf(buf)
    writeInt( buf, self.iSendNsId)
    writeInts( buf, self.aSendItemIds)
    writeShort( buf ,self.iSendType)
end
--endregion
