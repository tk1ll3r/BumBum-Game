-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LNetGetTTRankList = class("LNetGetTTRankList", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面, 此协议用来模拟数据，不用添加监听
table.insert(LProtocol, LNetGetTTRankList);


local m = LNetGetTTRankList;

-- 定义变量
m.iPageNo = 1;
-- 定义变量(读取)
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

-- 接受协议处理
function LNetGetTTRankList:lOnRecvBuf(buf)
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
function LNetGetTTRankList:lOnSendBuf(buf)
    writeInt(buf, self.iPageNo);
end


-- endregion
