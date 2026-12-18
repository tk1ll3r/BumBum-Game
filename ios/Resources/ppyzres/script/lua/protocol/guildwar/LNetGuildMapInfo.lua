--region LNetGuildMapInfo.lua
--Author : mw
--Date   : 2015/12/31
--进会公会关卡界面

LNetGuildMapInfo = class("LNetGuildMapInfo", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGuildMapInfo)

local m = LNetGuildMapInfo
-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType  = GUILD_GetGuildMapInfo
--发送时使用的属性
m.sMapId    = 0
--接收时使用的属性
m.rBossHp   = 0  --int boss血量 血量为0代表已经通关 
m.rZsNum    = 0  --byte 驻守人数
m.rItemId   = {}  --short 产出道具id
m.rItemNum  = {}  --int 已产出道具数量
m.rBosslv   = 0  --byte 
m.rBossExp  = 0  --int 
m.rLeftTimes= 0  --byte 剩余次数
m.rHeroes   = {}
m.rIsGet    = 1  --通关奖励是否领取， 0：已领，1：未领，


-- 接受协议处理
function LNetGuildMapInfo:lOnRecvBuf(buf)
    self.rBossHp   =readInt(buf)
    self.rZsNum    =readByte(buf)
    self.rItemId   =readShorts(buf)
    self.rItemNum  =readInts(buf)
    self.rBosslv   =readByte(buf)
    self.rBossExp  =readInt(buf)
    self.rLeftTimes=readByte(buf)
    self.rHeroes   =readShorts(buf)
    self.rIsGet    =readByte(buf)
end

-- 发送协议处理
function LNetGuildMapInfo:lOnSendBuf(buf)
    writeShort( buf, self.sMapId)
end
--endregion