-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LNetWorldFrightRank = class("LNetWorldFrightRank", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面, 此协议用来模拟数据，不用添加监听
-- table.insert(LProtocol, LNetWorldFrightRank);


local m = LNetWorldFrightRank;

-- 定义变量


-- 定义主协议和子协议
m.iMainType = MAIN_QUALIFYING;
m.iSubType = QUALIFYING_GetGlobalFightingRankList;

m.tPlayerId = { };
m.tName = { };
m.tGuildName = { };
m.tWinDot = { };

m.tAreaId = { };
m.tHeadId = { };
m.iTotalPage = 0;
m.iPageIndex = 0;
m.tRank = { };
m.tAreaCode = { };

table.insert(LProtocol, LNetWorldFrightRank)

-- 接受协议处理
function LNetWorldFrightRank:lOnRecvBuf(buf)
    self.tPlayerId = readInts(buf);
    self.tName = readStrings(buf);
    self.tGuildName = readStrings(buf);
    self.tAreaId = readStrings(buf);
    self.tWinDot = readInts(buf);

    self.tHeadId = readStrings(buf);
    self.iTotalPage = readByte(buf);
    self.iPageIndex = readByte(buf);

    self.tAreaCode = readStrings(buf);

    local index =(self.iPageIndex - 1) * 10;
    for k, v in pairs(self.tPlayerId) do
        table.insert(self.tRank, index + k);
    end

end

-- 发送协议处理
function LNetWorldFrightRank:lOnSendBuf(buf)
    writeByte(buf, self.iPageIndex);
end


-- endregion
