--region lNetUpgradeGoddessOk.lua
--Author : mw
--Date   : 2015/8/20
--女神祝福成功
lNetUpgradeGoddessOk = class("lNetUpgradeGoddessOk", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetUpgradeGoddessOk)

local m = lNetUpgradeGoddessOk

-- 定义变量

-- 定义主协议和子协议
m.iMainType = MAIN_STAR
m.iSubType = STAR_UpgradeNvShenStarOk

--
m.iReUpgradeId = 0
m.iReLevel      = 0
m.iReExp        = 0
m.iReActionType = 0
m.iRePlayerNum = 0

-- 接受协议处理
function lNetUpgradeGoddessOk:lOnRecvBuf(buf)
    self.iReUpgradeId= readInt(buf) 
    self.iReLevel    = readInt(buf) - 1
    self.iReExp      = readInt(buf)
    self.iReActionType= readByte(buf)
    self.iRePlayerNum= readByte(buf)
end

-- 发送协议处理
function lNetUpgradeGoddessOk:lOnSendBuf(buf)
end
--endregion