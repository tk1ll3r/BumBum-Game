-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LNetGetMyRankInfoOK = class("LNetGetMyRankInfoOK", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetMyRankInfoOK)


local m = LNetGetMyRankInfoOK  

-- 定义变量
m.bFreeTimes = 0;
m.bHasReward = false;
m.iMyRank = 0;
m.iMyScore = 0;
m.bRankLevel = 0;
m.iHit = 0;
m.iMyPveCoin = 0;
m.iMyRankAll = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_QUALIFYING
m.iSubType = QUALIFYING_MyRankInfoOk 

--获取玩家竞技币
function LNetGetMyRankInfoOK:lGetMyPveCoin()
    return self.iMyPveCoin;
end

--获取玩家排行榜
function LNetGetMyRankInfoOK:lGetMyRankAll()
    return self.iMyRankAll;
end

--获取玩家积分
function LNetGetMyRankInfoOK:lGetMyScore()
    return self.iMyScore;
end

--获取玩家是否有奖品
function LNetGetMyRankInfoOK:lGetHasReward()
    return self.bHasReward;
end

-- 接受协议处理
function LNetGetMyRankInfoOK:lOnRecvBuf(buf)
    self.bFreeTimes = readByte(buf);
    self.bHasReward = readBool(buf);
    self.iMyRank = readInt(buf);
    self.iMyScore = readInt(buf);
    self.bRankLevel = readByte(buf);
    self.iHit = readInt(buf);
    self.iMyPveCoin = readShort(buf);
    self.iMyRankAll = readInt(buf);
end

-- 发送协议处理
function LNetGetMyRankInfoOK:lOnSendBuf(buf)
end


-- endregion
