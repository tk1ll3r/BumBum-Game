-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/22
-- 此文件由[BabeLua]插件自动生成

LMsgPush = class('LMsgPush', function() return { }; end);

m = LMsgPush;
m.iDayNum = 3;

-- 推送整理
function LMsgPush:lGetpush()

    local tPushData = { };

    local countHint = LHintClass.new();
    local countEvent = LEventClass.new();
    local t = nil;
    -- 体力
    t = countHint:countPower();
    if (t ~= nil) then
        table.insert(tPushData, t);
    end

    -- 宠物
    t = countHint:countPetDispatch();
    if (t ~= nil) then
        table.insert(tPushData, t);
    end

    -- 鸡腿
    t = countHint:countChicken();
    if (t ~= nil) then
        table.insert(tPushData, t);
    end

    -- 抽奖卷
    t = countHint:countLottery();
    if (t ~= nil) then
        table.insert(tPushData, t);
    end

    -- 领奖
    t = countHint:countReward();
    if (t ~= nil) then
        table.insert(tPushData, t);
    end

    -- 登入
    local tT = countEvent:notLoginTime();
    if (tT ~= nil) then
        for k, v in pairs(tT) do
            table.insert(tPushData, v);
        end
    end

    self:lSortMsg(tPushData);
end


--    t.time = toTime;
--    t.contents = "";
--    t.sort = 1;

function LMsgPush:lSortMsg(tPushData)
    local time = g_lglobal.iSysTime;
    local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
    cclog("%d-%d-%d", os.date("%H", time), os.date("%M", time), os.date("%S", time));

    local n = 24 * 3600 - iNowDayTime;

    local nowDayTime = g_lglobal.iSysTime + n;

    local towDayTime = nowDayTime + 24 * 3600;

    local day1 = { };
    local day2 = { };
    local dayN = { };

    for k, v in pairs(tPushData) do
        if (v.time ~= nil) then
            if (v.time <= nowDayTime) then
                table.insert(day1, v);
            elseif (v.time <= towDayTime) then
                table.insert(day2, v);
            else
                table.insert(dayN, v);
            end
        end
    end

    local comps = function(a, b)
        return a.sort > b.sort;
    end

    table.sort(day1, comps)
    table.sort(day2, comps)
    table.sort(dayN, comps)


    local pData = DNDPush:sharePush();
    if (pData == nil) then return; end
    local push = clscast(pData, 'DNDPush');
    push:cancalAllLocalNotifications();

    local pDNDAccount = g_lglobal:getAccount();
    if (pDNDAccount == nil) then return; end
    local player = pDNDAccount:getPlayer();
    if (player == nil) then return; end
    local sPlayerName = player:getPlayerName();

    local key = 'Default_name';
    DNDUiHelper:setStringForKey(key, sPlayerName);

    key = 'Push_time' .. player:getPlayerId();
    local strTime = DNDUiHelper:getStringForKey(key);

    local stv = { };
    local pushOk = 0;
    if (strTime ~= '') then
        local strTemp = strTime;
        local tTemp = { };
        local len = string.len(strTime);
        for i = 1, len do
            local iLabelIndex = string.find(strTemp, "-");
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
        local dayNow = os.date("%d", g_lglobal.iLoginTime);

        for k, v in pairs(tTemp) do
            local day = os.date("%d", v);
            if (day == dayNow) then
                if (g_lglobal.iLoginTime >= tonumber(v)) then
                    pushOk = pushOk + 1;
                    table.insert(stv, v);
                end
            end
        end
    end

    local day1Times = 0;

    if (pushOk >= self.iDayNum) then
        day1Times = 0;
    else
        day1Times = self.iDayNum - pushOk;
    end

    local tMsg = { };

    local n = 0;
    for k, v in pairs(day1) do
        if (day1Times == 0) then break; end
        table.insert(tMsg, v);
        n = n + 1;
        if (n >= day1Times) then break; end
    end

    n = 0;
    for k, v in pairs(day2) do
        table.insert(tMsg, v);
        n = n + 1;
        if (n >= self.iDayNum) then break; end
    end

    n = 0;
    for k, v in pairs(dayN) do
        table.insert(tMsg, v);
        n = n + 1;
        if (n >= self.iDayNum) then break; end
    end

    local str = '';

    for k, v in pairs(tMsg) do
        time = v.time;
        if (str == '') then
            str = string.format('%d', v.time);
        else
            local s = string.format('%d', v.time);
            str = str .. '-' .. s;
        end
        iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
        cclog("%d-%d-%d", os.date("%H", time), os.date("%M", time), os.date("%S", time));
        push:pushNotify(v.id, v.contents, v.contents2, v.time - g_lglobal.iSysTime);
    end

    for k, v in pairs(stv) do
        if (str == '') then
            str = string.format('%d', v);
        else
            local s = string.format('%d', v);
            str = str .. '-' .. s;
        end
    end

    DNDUiHelper:setStringForKey(key, str);
end


function LMsgPush:pusNotify(id)
    local t = nil;
    for k, v in pairs(g_lglobal.tViewNP) do
        if (v.id == id) then
            t = v;
            break;
        end
    end

    if (t == nil) then return; end

    local LHintClass = LHintClass.new();
    local tTime = LHintClass:countTime(t.push_time);

    local time = g_lglobal.iSysTime;
    local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
    local isGoto = false;
    for k, v in pairs(tTime) do
        if (iNowDayTime >= v.front) and(iNowDayTime <= v.last) then
            isGoto = true;
            break;
        end
    end

    if (isGoto == false) then return; end

    if (t.goto_scene == g_lglobal:getNowSceneTag()) then return; end

    g_lglobal.iPushGotoSceneId = t.goto_scene;

    if (t.goto_scene == g_lglobal.SCENEID_ISLAND) then
        g_lglobal.iPushGotoSceneId = -1;
    end
end

function LMsgPush:pusNotifyGoto(id)
    local t = nil;
    for k, v in pairs(g_lglobal.tViewNP) do
        if (v.id == id) then
            t = v;
            break;
        end
    end

    if (t == nil) then return; end

    local LHintClass = LHintClass.new();
    local tTime = LHintClass:countTime(t.push_time);

    local time = g_lglobal.iSysTime;
    local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
    local isGoto = false;
    for k, v in pairs(tTime) do
        if (iNowDayTime >= v.front) and(iNowDayTime <= v.last) then
            isGoto = true;
            break;
        end
    end

    if (isGoto == false) then return; end

    if (t.goto_scene == g_lglobal:getNowSceneTag()) then return; end

    if (t.goto_scene == g_lglobal.SCENEID_ISLAND) then
        g_lglobal.iPushGotoSceneId = -1;
        return;
    end

    g_lglobal:lGotoScene(t.goto_scene, nil);
    g_lglobal.iPushGotoSceneId = -1;
end
-- endregion
