--region LNetGetGuildUserJfListOk.lua
--Author : sheng
--Date   : 2016/3/11
--公会成员列表

LNetGetGuildUserJfListOk = class("LNetGetGuildUserJfListOk", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetGuildUserJfListOk)

local m = LNetGetGuildUserJfListOk
-- 当前页数
m.iPageNum = 1
-- 秘境分数
m.tJifen = {}
-- 掠夺分数
m.tRobJifen = {}
-- 助战战斗力
m.tFighting = {}
-- 掠夺胜利
m.tWinTimes = {}
m.playerName = {}
m.playerLevel = {}
m.iTotalNum = 0
-- 最高积分
m.iTopJf = 0
-- 当前积分
m.iCurJf = 0
-- 头像
m.tFace = {}


-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType  = GUILD_GetGuildUserJfList


-- 接受协议处理
function LNetGetGuildUserJfListOk:lOnRecvBuf(buf)
    self.tJifen = readShorts(buf)
    self.tRobJifen = readShorts(buf)
    self.tFighting = readInts(buf)
    self.tWinTimes = readShorts(buf)
    self.playerName = readStrings(buf)
    self.playerLevel = readBytes(buf)
    self.iTotalNum = readShort(buf)
    self.iTopJf = readInt(buf)
    self.iCurJf = readInt(buf)
    self.tFace = readShorts(buf)
end

-- 发送协议处理
function LNetGetGuildUserJfListOk:lOnSendBuf(buf)
	writeByte(buf, self.iPageNum)
end

--endregion
