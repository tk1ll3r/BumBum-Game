-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/15
-- 此文件由[BabeLua]插件自动生成

LNetGetTTRankListOK = class("LNetGetTTRankListOK", function()
    return AbstractData:create();
end );

local m = LNetGetTTRankListOK;

-- 定义变量
m.tPlayerId = { };
m.tRankings = { }; --排名
m.tNames = { };  --名称
m.bPageNo = 0;
m.bTotalpage = 0;
m.tFaces = { }; --头像
m.tScores = { };   --积分
m.iMyWinCount = 0;  --我的胜场
m.iMyRank = 0;  --我的排名

-- 定义主协议和子协议
m.iMainType = MAIN_QUALIFYING;
m.iSubType = QUALIFYING_GetTTRankList;

table.insert(LProtocol, LNetGetTTRankListOK)

-- 接受协议处理
function LNetGetTTRankListOK:lOnRecvBuf(buf)
    self.tPlayerId = readInts(buf);
    self.tRankings = readInts(buf);
    self.tNames = readStrings(buf);
    self.bPageNo = readByte(buf);
    self.bTotalpage = readByte(buf);
    self.tFaces = readShorts(buf);
    self.tScores = readInts(buf);
    self.iMyWinCount = readInt(buf);
    self.iMyRank = readInt(buf);
end

-- 发送协议处理
function LNetGetTTRankListOK:lOnSendBuf(buf)
end


-- endregion



-- endregion
