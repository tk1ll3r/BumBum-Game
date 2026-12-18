--region lNetUpgradeStarGoddess.lua
--Author : mw
--Date   : 2015/8/14
--女神升级（升星）
lNetUpgradeStarGoddess = class("lNetUpgradeStarGoddess", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetUpgradeStarGoddess)

local m = lNetUpgradeStarGoddess

-- 定义变量
m.iSendNsId          = 0
m.aSendItemIds       = {}
m.iSendType          = 1 --0:升级 1:进阶
-- 定义主协议和子协议
m.iMainType = MAIN_STAR
m.iSubType  = STAR_UpgradeNvShenStar 

-- 接受协议处理
function lNetUpgradeStarGoddess:lOnRecvBuf(buf)
end

-- 发送协议处理
function lNetUpgradeStarGoddess:lOnSendBuf(buf)
    writeInt( buf, self.iSendNsId)
    writeInts( buf, self.aSendItemIds)
    writeByte( buf ,self.iSendType)
end




--endregion
