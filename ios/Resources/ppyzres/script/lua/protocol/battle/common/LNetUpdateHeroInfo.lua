--region LNetUpdateHeroInfo.lua
--Author : sheng
--Date   : 2016/3/16
--掠夺战多个英雄信息

LNetUpdateHeroInfo = class("LNetUpdateHeroInfo", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetUpdateHeroInfo) 


local m = LNetUpdateHeroInfo 
--定义变量
m.playerId = 0
m.tPretendIds = {}
m.tPlayerName = {}
m.tLevel = {}
m.tHp = {}
m.tAttack = {}
m.tDefend = {}
m.tCrit = {}
m.tCritrate = {}
m.tWingIds = {}
m.tSkinIds = {}


--定义主协议和子协议
m.iMainType = MAIN_BOSSMAPROOM 
m.iSubType = BOSSMAPROOM_UpdateHeroInfo 

--接受协议处理
function LNetUpdateHeroInfo:lOnRecvBuf(buf)
    self.playerId = readInt(buf)
    self.tPretendIds = readShorts(buf)
    self.tPlayerName = readStrings(buf)
    self.tLevel = readBytes(buf)
    self.tHp = readInts(buf)
    self.tAttack = readInts(buf)
    self.tDefend = readInts(buf)
    self.tCrit = readInts(buf)
    self.tCritrate = readInts(buf)
    self.tWingIds = readShorts(buf)
    self.tSkinIds = readShorts(buf)
end

--发送协议处理
function LNetUpdateHeroInfo:lOnSendBuf(buf)
end

--endregion
