-- region LNetLootMapData.lua
-- Author : czd
-- Date   : 2015/12/31
-- 获取抢夺的数据

LNetLootMapData = class("LNetLootMapData", function()
    return AbstractData:create()
end )

-- 把协议加入消息队列里面
table.insert(LProtocol, LNetLootMapData)

local m = LNetLootMapData


-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GetGuildRobList

m.tMapUuid = { }; -- 唯一id
m.tMapId = { }; -- 地图id
m.tItemId = { }; -- 物品id
m.tGuildName = { }; -- 公会名字
m.tMaxResource = { }; -- 最大资源
m.tGarrisonNun = { }; -- 驻守人数

-- 英雄
m.tHeroId = { };
m.tPlayerName = { };
m.tHeroLevel = { };
m.tHeroFighting = { };
m.tHeroStar = { };

m.iRevengTime = 0;

m.tFighting = { }; -- 总战斗力
m.iTime = 0;

m.isGold = false;
m.iRevengeId = 0;

-- 接受协议处理
function LNetLootMapData:lOnRecvBuf(buf)
    self.tMapUuid = readInts(buf);
    self.tMapId = readShorts(buf);
    self.tItemId = readShorts(buf);
    self.tGuildName = readStrings(buf);
    self.tMaxResource = readInts(buf);
    self.tGarrisonNun = readBytes(buf);
    self.tHeroId = readShorts(buf);
    self.tPlayerName = readStrings(buf);
    self.tHeroLevel = readBytes(buf);
    self.tHeroFighting = readInts(buf);
    self.tHeroStar = readBytes(buf);
    self.iRevengTime = readByte(buf);

    self.iTime = g_lglobal.iSysTime;

    self:lCountFighting();
    self:lCountMaxResource();
end

function LNetLootMapData:lCountMaxResource()
    local max = g_lglobal.lGetPrizeVal('guild_rob_max') / 10000;
    local tData = { };
    for k, v in pairs(self.tMaxResource) do
        local n = math.floor(v * max);
        table.insert(tData, n);
    end
    self.tMaxResource = tData;
end

function LNetLootMapData:lCountFighting()
    local getData = function()
        local tIndex = { };
        local tNum = { };
        local index = 0;
        for k, v in pairs(self.tMapUuid) do
            table.insert(tIndex, index);
            table.insert(tNum, self.tGarrisonNun[k]);
            index = index + self.tGarrisonNun[k];
        end
        return tIndex, tNum;
    end

    local countFight = function(index, num)
        local fight = 0;
        for k, v in pairs(self.tHeroFighting) do
            if k > index and k <=(index + num) then
                fight = fight + v;
            end
        end
        return fight;
    end

    local tIndex, tNum = getData();

    for k, v in pairs(tIndex) do
        table.insert(self.tFighting, countFight(v, tNum[k]));
    end
end

-- 发送协议处理
function LNetLootMapData:lOnSendBuf(buf)
    writeInt(buf, self.iRevengeId);
    writeBool(buf, self.isGold);
end

-- endregion
