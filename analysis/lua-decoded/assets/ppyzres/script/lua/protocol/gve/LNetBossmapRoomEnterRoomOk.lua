--region LNetBossmapRoomEnterRoomOk.lua
--Author : sheng
--Date   : 2016/3/15
--此文件由[BabeLua]插件自动生成

LNetBossmapRoomEnterRoomOk = class("LNetBossmapRoomEnterRoomOk", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetBossmapRoomEnterRoomOk) 


local m = LNetBossmapRoomEnterRoomOk 
--定义变量
m.roomId = 0
m.playerNumMode = 0
m.mapId = 0
m.ownersId = 0
m.tPlayerId = {}
m.tPlayerName = {}
m.tPlayerLevel = {}
m.tPlayerReady = {}
m.tVipLevel = {}
m.tPlayerTitle = {}
--  副本难度(1=普通,2=困难,3=精英)
m.iDifficulty = 0
m.tIsVip = {}
-- 角色职业类型：1，剑士；2，枪手；
m.tJobTypes = {}
-- 武器
m.tSuitHead = {}
m.tSuitFace = {}
m.tSuitBody = {}
m.tSuitWeapon = {}
m.tSuitWing = {}
m.tSuitPretend = {}
m.tSuitMedal = {}
--  以什么方式进来的
m.from = 0
-- 玩家战斗力
m.tPlayerFight = {}
-- 玩家对应的作为号
m.tSiteNo = {}
-- 玩家是否在房间
m.tIsBackGround = {}
-- 座位是否使用
m.tSeatUsed = {}
-- 座位是否锁定
m.tSiteStatus = {}
-- 剩余多少时间
m.leftTime = 0
-- 英雄战魂等级
m.tBattleSpiritsLv = {}
m.tSkinId = {}

m.tAreaId = {};
m.tAreaCode = {};


--定义主协议和子协议
m.iMainType = MAIN_BOSSMAPROOM 
m.iSubType = BOSSMAPROOM_EnterRoomOk 

--接受协议处理
function LNetBossmapRoomEnterRoomOk:lOnRecvBuf(buf) 
    self.roomId = readInt(buf)
    self.playerNumMode = readByte(buf)
    self.mapId = readInt(buf)
    self.ownersId = readInt(buf)
    self.tPlayerId = readInts(buf)
    self.tPlayerName = readStrings(buf)
    self.tPlayerLevel = readBytes(buf)
    self.tPlayerReady = readBools(buf)
    self.tVipLevel = readBytes(buf)
    self.iDifficulty = readByte(buf)
    self.tIsVip = readBools(buf)
    self.tJobTypes = readBytes(buf)
    self.tSuitHead = readShorts(buf)
    self.tSuitFace = readShorts(buf)
    self.tSuitBody = readShorts(buf)
    self.tSuitWeapon = readShorts(buf)
    self.tSuitWing = readShorts(buf)
    self.tSuitPretend = readShorts(buf)
    self.tSuitMedal = readShorts(buf)
    self.from = readByte(buf)
    self.tPlayerFight = readInts(buf)
    self.tSiteNo = readBytes(buf)
    self.tIsBackGround = readBools(buf)
    self.tSeatUsed = readBools(buf)
    self.tSiteStatus = readBools(buf)
    self.leftTime = readByte(buf)
    self.tBattleSpiritsLv = readBytes(buf)
    self.tSkinId = readShorts(buf)
    self.tAreaCode = readStrings(buf)
    self.tAreaId = readStrings(buf)
end

--发送协议处理
function LNetBossmapRoomEnterRoomOk:lOnSendBuf(buf)

end

--endregion
