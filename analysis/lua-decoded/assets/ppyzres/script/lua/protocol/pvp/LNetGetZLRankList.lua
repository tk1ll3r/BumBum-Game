LNetGetZLRankList = class("LNetGetZLRankList", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面, 此协议用来模拟数据，不用添加监听
table.insert(LProtocol, LNetGetZLRankList);


local m = LNetGetZLRankList;

-- 定义变量
m.iPageNo = 1;
-- 定义变量(读取)
m.tPlayerId = { }; --玩家ID
m.tRankings = { }; --玩家排名
m.tNames = { }; --玩家名称
m.bPageNo = 0; --当前页数
m.bTotalpage = 0; --总的页数
m.tFaces = { }; --头像
m.tPower = { }; --玩家战力
m.iMyPower = 0; --我的战力
m.iMyRank = 0; --我的排名

-- 定义主协议和子协议
m.iMainType = MAIN_QUALIFYING;
m.iSubType = QUALIFYING_GetFightingRankList;

-- 接受协议处理
function LNetGetZLRankList:lOnRecvBuf(buf)
    self.tPlayerId = readInts(buf);
    self.tRankings = readInts(buf);
    self.tNames = readStrings(buf);
    self.bPageNo = readByte(buf);
    self.bTotalpage = readByte(buf);
    self.tFaces = readShorts(buf);
    self.tPower = readInts(buf);
    self.iMyPower = readInt(buf);
    self.iMyRank = readInt(buf);
end

-- 发送协议处理
function LNetGetZLRankList:lOnSendBuf(buf)
    writeInt(buf, self.iPageNo);
end


-- endregion
