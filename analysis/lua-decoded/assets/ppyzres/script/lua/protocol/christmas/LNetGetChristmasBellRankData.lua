LNetGetChristmasBellRankData = class("LNetGetChristmasBellRankData", function()
    return AbstractData:create();
end );

local m = LNetGetChristmasBellRankData;
m.tPalyerId = {}; --玩家ID
m.tRankings = {}; --玩家排名
m.tNames = {}; --玩家名字
m.iPageNo = {}; --当前页数
m.iTotalPage = 0; --总页数
m.tFace = 0; --玩家头像
m.tScore = {}; --玩家积分
m.iWinTimes = 0; --胜利次数
m.iMyRank = 0; --我的排名

m.iWriteTime = 0; --接收协议时的时间


-- 定义变量

-- 定义主协议和子协议
m.iMainType = MAIN_QUALIFYING;
m.iSubType = QUALIFYING_GetItemRankList;

table.insert(LProtocol, LNetGetChristmasBellRankData)

-- 接受协议处理
function LNetGetChristmasBellRankData:lOnRecvBuf(buf)
    self.tPalyerId = readInts(buf); --玩家ID
    self.tRankings = readInts(buf); --玩家排名
    self.tNames = readStrings(buf); --玩家名字
    self.iPageNo = readByte(buf); --当前页数
    self.iTotalPage = readByte(buf); --总页数
    self.tFace = readShorts(buf); --玩家头像
    self.tScore = readInts(buf); --玩家积分
    self.iMyRank = readInt(buf); --我的排名

    self.iWriteTime = g_lglobal.iSysTime;
end

-- 发送协议处理
function LNetGetChristmasBellRankData:lOnSendBuf(buf)
    writeByte(buf, self.iPageNo);
end
