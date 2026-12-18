--region LNetGetGuildBattleRankListOk.lua
--Author : sheng
--Date   : 2016/3/11
--秘境公会排行

LNetGetGuildBattleRankListOk = class("LNetGetGuildBattleRankListOk", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetGuildBattleRankListOk)

local m = LNetGetGuildBattleRankListOk
-- 当前页数
m.iPageNum = 1
-- 总数量
m.iTotalNum = 0
-- 公会名称
m.tGuildName = {}
-- 公会成员数量
m.tGuildMember = {}
-- 秘境积分
m.tJifen = {}
-- 掠夺积分
m.tRobJifen = {}
-- 工会等级
m.tGuildLevel = {}


-- 定义主协议和子协议
m.iMainType = MAIN_QUALIFYING
m.iSubType  = QUALIFYING_GetGuildBattleRankList


-- 接受协议处理
function LNetGetGuildBattleRankListOk:lOnRecvBuf(buf)
    self.iTotalNum = readInt(buf)
    self.tGuildName = readStrings(buf)
    self.tGuildMember = readBytes(buf)
    self.tJifen = readInts(buf)
    self.tRobJifen = readInts(buf)
    self.tGuildLevel = readBytes(buf)
end

-- 发送协议处理
function LNetGetGuildBattleRankListOk:lOnSendBuf(buf)
	writeByte(buf, self.iPageNum)
end


--endregion
