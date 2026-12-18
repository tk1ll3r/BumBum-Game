-- region LNetGuildJfRankList.lua
-- Author : wm
-- Date   : 2015/12/31
-- 公会积分排行

LNetGuildJfRankList = class("LNetGuildJfRankList", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGuildJfRankList)

local m = LNetGuildJfRankList
-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GetGuildJfRankList
m.iPageNum = 1

-- 接收时使用的属性
m.rJiFen = { }  -- table int 积分
m.rplayerName = { }  -- table String 玩家名称
m.rCount = 0


-- 接受协议处理
function LNetGuildJfRankList:lOnRecvBuf(buf)
    self.rJiFen = readInts(buf)
    self.rplayerName = readStrings(buf)
    self.rCount = readShort(buf)

    local tData = { };
    for k, v in pairs(self.rJiFen) do
        local t = { };
        t.fen = v;
        t.name = self.rplayerName[k];
        table.insert(tData, t);
    end

    local comp = function(a, b)
        return a.fen > b.fen;
    end

    table.sort(tData, comp);
    self.rJiFen = { };
    self.rplayerName = { };

    for k, v in pairs(tData) do
        table.insert(self.rJiFen, v.fen);
        table.insert(self.rplayerName, v.name);
    end


end

-- 发送协议处理
function LNetGuildJfRankList:lOnSendBuf(buf)
    writeByte(buf, self.iPageNum)
end

-- endregion
