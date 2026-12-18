-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LNetKingPvpAreaRank = class("LNetKingPvpAreaRank", function()
    return AbstractData:create();
end );


local m = LNetKingPvpAreaRank;

-- 定义主协议和子协议
m.iMainType = MAIN_QUALIFYING;
m.iSubType = QUALIFYING_GetTTCountryRankList;

m.tRank = 0;
m.tArea = 0;
m.iPageIndex = 0;
m.iTotalPage = 0;
m.tWin = 0;

table.insert(LProtocol, LNetKingPvpAreaRank)


-- 接受协议处理
function LNetKingPvpAreaRank:lOnRecvBuf(buf)
    self.tRank = readShorts(buf);
    self.tArea = readStrings(buf);
    self.iPageIndex = readByte(buf);
    self.iTotalPage = readByte(buf);
    self.tWin = readInts(buf);
end

-- 发送协议处理
function LNetKingPvpAreaRank:lOnSendBuf(buf)
    writeByte(buf, self.iPageIndex);
end


-- endregion
