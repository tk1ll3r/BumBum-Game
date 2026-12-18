LNetGetCFRankList = class("LNetGetCFRankList", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面, 此协议用来模拟数据，不用添加监听
table.insert(LProtocol, LNetGetCFRankList);


local m = LNetGetCFRankList;

-- 定义变量
m.iPageNo = 1;
-- 定义变量(读取)
m.tPlayerId = { }; --玩家ID
m.tRankings = { }; --玩家排名
m.tNames = { }; --玩家名称
m.bPageNo = 0; --当前页数
m.bTotalpage = 0; --总的页数
m.tFaces = { }; --玩家头像
m.tTreasure = { }; --玩家财富
m.iMyTreasure = 0; --我的财富
m.iMyRank = 0; --我的排名

-- 定义主协议和子协议
m.iMainType = MAIN_QUALIFYING;
m.iSubType = QUALIFYING_GetGoldRankList;

-- 接受协议处理
function LNetGetCFRankList:lOnRecvBuf(buf)
    self.tPlayerId = readInts(buf);
    self.tRankings = readInts(buf);
    self.tNames = readStrings(buf);
    self.bPageNo = readByte(buf);
    self.bTotalpage = readByte(buf);
    self.tFaces = readShorts(buf);
    self.tTreasure = readInts(buf);
    self.iMyTreasure = readInt(buf);
    self.iMyRank = readInt(buf);
end

-- 发送协议处理
function LNetGetCFRankList:lOnSendBuf(buf)
    writeInt(buf, self.iPageNo);
end


-- endregion
