-- region LNetDressUpdateOK.lua
-- Author : wm
-- Date   : 2014/12/23
--

LNetDressUpdateOK = class("LNetDressUpdateOK", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetDressUpdateOK)


local m = LNetDressUpdateOK 

-- 定义变量
m.iReUpgradeId = 0 -- 开启等级最高的物品id
m.iLevel = 0;
m.iExp = 0
m.iReType = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_STAR
m.iSubType = STAR_UpgradeMedalOrPretendOk


-- 接受协议处理
function LNetDressUpdateOK:lOnRecvBuf(buf)
    self.iReUpgradeId = readInt(buf)
    self.iLevel = readInt(buf)
    self.iExp = readInt(buf);
    self.iReType = readByte(buf)
end

-- 发送协议处理
function LNetDressUpdateOK:lOnSendBuf(buf)

end

-- endregion
