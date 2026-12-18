-- region lNetGetGuildPveList.lua
-- Author : dzb
-- Date   : 2015/8/14
lNetGetGuildPveList = class("lNetGetGuildPveList", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetGetGuildPveList)

local m = lNetGetGuildPveList

-- 定义变量
m.iMyIntegral = 0; -- 积分
m.iMyGuildIntegral = 0; -- 公会积分
m.iLastTime = 0; -- 到计时
m.iTimes = 0; -- 次数
m.tMapId = { }; -- 地图id
m.tMapProgress = { }; -- 地图进度 
m.tGarrisonState = { }; -- 地图状态0以驻守 1可以驻守 2不可以驻守
m.tGarrisonNum = { }; -- 驻守的人数 
m.tIsReward = { }; -- 红点
m.iDifficulty = 0; -- 难度
m.bIsAward = 0; -- 是否有奖励
m.iLootTimes = 0; -- 抢夺次数
m.iTotalintgral = 0; -- 我的总积分
m.tIsBoosDrew = { };

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GetGuildPveList 

-- 接受协议处理
function lNetGetGuildPveList:lOnRecvBuf(buf)
    self.iMyIntegral = readInt(buf)
    self.iMyGuildIntegral = readInt(buf)
    self.iLastTime = readInt(buf)
    self.iTimes = readByte(buf)

    self.tMapId = readShorts(buf)
    self.tMapProgress = readBytes(buf)
    self.tGarrisonState = readBytes(buf)
    self.tGarrisonNum = readShorts(buf)
    self.tIsReward = readBools(buf)
    self.iDifficulty = readByte(buf)

    self:lDisposeMapData()

    self.bIsAward = readBool(buf);
    self.iLootTimes = readByte(buf);

    self.iTotalintgral = readShort(buf);
    self.tIsBoosDrew = readBools(buf);

    -- -
    self.tMapId = self:lDispose(self.tMapId)
    self.tMapProgress = self:lDispose(self.tMapProgress)
    self.tGarrisonState = self:lDispose(self.tGarrisonState)
    self.tGarrisonNum = self:lDispose(self.tGarrisonNum)
    self.tIsReward = self:lDispose(self.tIsReward)
    self.tIsBoosDrew = self:lDispose2(self.tIsBoosDrew);

end

function lNetGetGuildPveList:lDisposeMapData()
    local tTemp = { }
    local tMapId = { }
    local tMapProgress = { }
    local tGarrisonState = { }
    local tGarrisonNum = { }
    local tIsReward = { }

    for k, v in pairs(self.tMapId) do
        if tTemp[v] == nil then
            tTemp[v] = 1
            table.insert(tMapId, self.tMapId[k])
            table.insert(tMapProgress, self.tMapProgress[k])
            table.insert(tGarrisonState, self.tGarrisonState[k])
            table.insert(tGarrisonNum, self.tGarrisonNum[k])
            table.insert(tIsReward, self.tIsReward[k])
            if tMapProgress[k] < 100 or #tMapId >= 6 then
                break
            end
        end
    end

    self.tMapId = tMapId
    self.tMapProgress = tMapProgress
    self.tGarrisonState = tGarrisonState
    self.tGarrisonNum = tGarrisonNum
    self.tIsReward = tIsReward

end

function lNetGetGuildPveList:lDispose(data)

    if #data >= 6 then return data; end

    local n = 6 - #data;

    for i = 1, n do
        table.insert(data, 0);
    end

    return data;
end

function lNetGetGuildPveList:lDispose2(data)

    if #data >= 6 then return data; end

    local n = 6 - #data;

    for i = 1, n do
        table.insert(data, false);
    end

    return data;
end

-- 发送协议处理
function lNetGetGuildPveList:lOnSendBuf(buf)

end
-- endregion
