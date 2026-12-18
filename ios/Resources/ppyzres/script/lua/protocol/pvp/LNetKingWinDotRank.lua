-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LNetKingWinDotRank = class("LNetKingWinDotRank", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面, 此协议用来模拟数据，不用添加监听
-- table.insert(LProtocol, LNetKingWinDotRank);


local m = LNetKingWinDotRank;

-- 定义变量


-- 定义主协议和子协议
m.iMainType = MAIN_QUALIFYING;
m.iSubType = QUALIFYING_GetGlobalTTRankList;

m.tPlayerId = { };
m.tName = { };
m.tGuildName = { };
m.tWinDot = { };
m.tUpRank = { };
m.tAreaId = { };
m.tHeadId = { };
m.iTotalPage = 0;
m.iPageIndex = 0;
m.iType = 0;
m.tRank = { };
m.tAreaCode = { };

table.insert(LProtocol, LNetKingWinDotRank)

-- 接受协议处理
function LNetKingWinDotRank:lOnRecvBuf(buf)
    self.tPlayerId = readInts(buf);
    self.tName = readStrings(buf);
    self.tGuildName = readStrings(buf);
    self.tAreaId = readStrings(buf);
    self.tWinDot = readInts(buf);
    self.tUpRank = readShorts(buf);
    self.tHeadId = readStrings(buf);
    self.iTotalPage = readByte(buf);
    self.iPageIndex = readByte(buf);
    self.iType = readByte(buf);
    self.tAreaCode = readStrings(buf);

    local index =(self.iPageIndex - 1) * 10;
    for k, v in pairs(self.tPlayerId) do
        table.insert(self.tRank, index + k);
    end

end

-- 发送协议处理
function LNetKingWinDotRank:lOnSendBuf(buf)
    writeByte(buf, self.iPageIndex);
    writeByte(buf, self.iType);
end


-- endregion
