-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/22
-- 此文件由[BabeLua]插件自动生成

LHintClass = class('LHintClass', function() return { }; end);

m = LHintClass;

-- 体力
VIT_NOTIFY = 1;
-- boos
FRIENDBOSS_NOTIFY = 2;
-- 鸡腿
CHICKEND_NOTIFY = 3;
-- 活动
ACTIVITY_NOTIFY = 4;
-- 奖卷
LOTTERY_NOTIFY = 5;
-- 登入
LOGING_NOTIFY = 6;
-- 派遣
DISPATCH_NOTIFY = 7;
-- 领奖
DRAW_NOTIFY = 8;


-- 计算体力
function LHintClass:countPower()
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    if(player == nil) then return nil; end
    local power = player:getPower();
    local maxPower = player:getPowerMax();

    local time = 0;

    if (power >= maxPower) then
        time = 0;
        return nil;
    else
        time =(maxPower - power) * 5 * 60;
    end

    local data = nil;

    for k, v in pairs(g_lglobal.tViewNP) do
        if (v.type == VIT_NOTIFY) then
            data = v;
        end
    end

    if (data == nil) then return nil; end

    local tTime = self:countTime(data.push_time);

    local toTime = self:getToTime(tTime, time);


    local t = { };
    t.id = data.id;
    t.time = toTime;
    t.contents = data.content;
    t.sort = data.sort;
    t.contents2 = data.content2;

    return t;

end

-- 获取推送的时间
function LHintClass:getToTime(tTime, time)
    local toTime = g_lglobal.iSysTime + time;

    local iNowDayTime = os.date("%H", toTime) * 3600 + os.date("%M", toTime) * 60 + os.date("%S", toTime);

    local iNowTime = os.date("%H", g_lglobal.iSysTime) * 3600 + os.date("%M", g_lglobal.iSysTime) * 60 + os.date("%S", g_lglobal.iSysTime);

    local len = #tTime;
    local n = 0;

    for k, v in pairs(tTime) do
        if (iNowDayTime < v.front) then
            toTime =(v.front - iNowDayTime) + toTime;
            break;
        end

        n = n + 1;
        if (iNowDayTime >= v.front) and(iNowDayTime <= v.last) then
            if (iNowTime < v.front) or(iNowTime > v.last) then
                break;
            end
        end

        if (n == len) then
            toTime =(24 * 3600 - iNowDayTime) + tTime[1].front + toTime;
            break;
        end

    end

    return toTime;
end

-- 时间格式转换
function LHintClass:countTime(str)
    local strTemp = str;
    local tTemp = { };
    local len = string.len(str);
    for i = 1, len do
        local iLabelIndex = string.find(strTemp, ";");
        if (iLabelIndex == nil) then
            if (strTemp ~= nil) then
                table.insert(tTemp, strTemp);
            end
            break;
        end
        local s = string.sub(strTemp, 1, iLabelIndex - 1);
        strTemp = string.sub(strTemp, iLabelIndex + 1, string.len(strTemp));
        table.insert(tTemp, s);
    end

    local tTime = { };

    -- local l=table.getn(tTemp);

    for k, v in pairs(tTemp) do
        local iLabelIndex = string.find(v, "-");
        if (iLabelIndex ~= nil) then
            local front =(string.sub(v, 1, iLabelIndex - 1));
            local last =(string.sub(v, iLabelIndex + 1, string.len(v)));

            local index1 = string.find(front, ":");
            local index2 = string.find(last, ":");

            if (index1 ~= nil) and(index2 ~= nil) then
                local t = { };
                local h = tonumber(string.sub(front, 1, index1 - 1));
                local m = tonumber(string.sub(front, index1 + 1, string.len(front)));
                local time = h * 3600 + m * 60;
                t.front = time;

                h = tonumber(string.sub(last, 1, index2 - 1));
                m = tonumber(string.sub(last, index2 + 1, string.len(last)));
                time = h * 3600 + m * 60;
                t.last = time;

                table.insert(tTime, t);

            end
        end
    end
    return tTime;
end

-- 计算宠物是否派遣
function LHintClass:countPetDispatch()
    local time = 0;
    -- 宠物派遣提示
    if (g_lglobal.tRedDotHint['iPetSentRefTime'] ~= -1 and g_lglobal.tRedDotHintFunctionState['iPetSentRefTotleTime'] > g_lglobal.iSysTime) then
        time = g_lglobal.tRedDotHintFunctionState['iPetSentRefTotleTime'] - g_lglobal.iSysTime;
    else
        return nil;
    end

    for k, v in pairs(g_lglobal.tViewNP) do
        if (v.type == DISPATCH_NOTIFY) then
            data = v;
        end
    end

    if (data == nil) then return nil; end

    local tTime = self:countTime(data.push_time);
    local toTime = self:getToTime(tTime, time);
    local t = { };
    t.id = data.id;
    t.time = toTime;
    t.contents = data.content;
    t.sort = data.sort;
    t.contents2 = data.content2;

    return t;
end

-- 计算可以吃鸡
function LHintClass:countChicken()
    local time = 0;
    local systiem = g_lglobal.iSysTime;
    -- 今天0点到现在时间的秒数
    local iNowDayTime = os.date("%H", systiem) * 3600 + os.date("%M", systiem) * 60 + os.date("%S", systiem);

    local lunchTime = 11 * 3600;
    local dinnerTime = 17 * 3600;
    local lateDinnerTime = 21 * 3600;

    if (iNowDayTime < lunchTime) then
        time = lunchTime - iNowDayTime;
    elseif (iNowDayTime < dinnerTime) then
        time = dinnerTime - iNowDayTime;
    elseif (iNowDayTime < lateDinnerTime) then
        time = lateDinnerTime - iNowDayTime;
    elseif (iNowDayTime > lateDinnerTime) then
        time =((24 * 3600) - iNowDayTime) + lunchTime;
    end

    local data = nil;

    for k, v in pairs(g_lglobal.tViewNP) do
        if (v.type == CHICKEND_NOTIFY) then
            data = v;
        end
    end

    if (data == nil) then return nil; end

    local tTime = self:countTime(data.push_time);
    local toTime = self:getToTime(tTime, time);
    local t = { };
    t.id = data.id;
    t.time = toTime;
    t.contents = data.content;
    t.sort = data.sort;
    t.contents2 = data.content2;

    return t;

end

-- 抽奖卷有
function LHintClass:countLottery()
    local count = 0;
    local lotteryId = 926;
    local pDNDAccount = g_lglobal:getAccount();
    local count = pDNDAccount:getBagGoodsNumByShopId(lotteryId);

    if (count == 0) then return nil; end

    local data = nil;

    for k, v in pairs(g_lglobal.tViewNP) do
        if (v.type == JJ) then
            data = v;
        end
    end

    if (data == nil) then return nil; end

    local tTime = self:countTime(data.push_time);
    local toTime = self:getToTime(tTime, 0);
    local t = { };
    t.id = data.id;
    t.time = toTime;
    t.contents = data.content;
    t.sort = data.sort;
    t.contents2 = data.content2;
    return t;
end


-- 没有领奖的任务 
function LHintClass:countReward()
    local count = g_lglobal:getIsReward();
    if (count == 0) then return nil; end

    local data = nil;

    for k, v in pairs(g_lglobal.tViewNP) do
        if (v.type == DRAW_NOTIFY) then
            data = v;
        end
    end

    if (data == nil) then return nil; end

    local tTime = self:countTime(data.push_time);
    local toTime = self:getToTime(tTime, 0);
    local t = { };
    t.id = data.id;
    t.time = toTime;
    t.contents = data.content;
    t.sort = data.sort;
    t.contents2 = data.content2;
    return t;
end

-- endregion
