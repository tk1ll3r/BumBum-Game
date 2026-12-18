-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/5/5
-- 此文件由[BabeLua]插件自动生成
LCountRedDot = class('LCountRedDot', function() return { }; end);

m.tData = { };

-- 累计充值奖
function LCountRedDot:refAddDiam()
    if (g_lglobal.tActivityTaskData == nil) then return; end

    for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
        local taskInfo = g_lglobal:getTaskInfoById(v);
        if (taskInfo ~= nil) then
            if (taskInfo.group == 80) then
                if (g_lglobal.tActivityTaskData.tStatus[k] ~= 3) then
                    if (g_lglobal.iMyAddDiam >= taskInfo.finishNum) then
                        g_lglobal.tActivityTaskData.tStatus[k] = 2;
                    end
                end
            end
        end
    end
end

-- 累计消耗奖
function LCountRedDot:refSubDiam()
    if (g_lglobal.tActivityTaskData == nil) then return; end

    for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
        local taskInfo = g_lglobal:getTaskInfoById(v);
        if (taskInfo ~= nil) then
            if (taskInfo.group == 81) then
                if (g_lglobal.tActivityTaskData.tStatus[k] ~= 3) then
                    if (g_lglobal.iMySubDaim >= taskInfo.finishNum) then
                        g_lglobal.tActivityTaskData.tStatus[k] = 2;
                    end
                end
            end
        end
    end
end

-- 成长基金
function LCountRedDot:refCZJJ()
    if (g_lglobal.tActivityTaskData == nil) then return; end

    if (self:isOpen() == false) then return; end

    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();

    local playerLv = player:getPlayerCurLevel();

    for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
        local taskInfo = g_lglobal:getTaskInfoById(v);
        if (taskInfo ~= nil) then
            if (taskInfo.group == 83) then
                if (g_lglobal.tActivityTaskData.tStatus[k] ~= 3) then
                    if (playerLv >= taskInfo.finishNum) then
                        g_lglobal.tActivityTaskData.tStatus[k] = 2;
                    end
                end
            end
        end
    end
end

function LCountRedDot:lAddJJTaks()
    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == 83) then
                if (data.actionType ~= 75) then
                    table.insert(g_lglobal.tActivityTaskData.tStatus, 1);
                    table.insert(g_lglobal.tActivityTaskData.tIds, data.id);
                    table.insert(g_lglobal.tActivityTaskData.tProgress, 0);
                    table.insert(g_lglobal.tActivityTaskData.tTime, g_lglobal.tActivityTaskData.tActivityTime[83]);
                    table.insert(g_lglobal.tActivityTaskData.tMapId, 0);
                end
            end
        end
    end
    self:refCZJJ();
end

-- 是否开启成长基金
function LCountRedDot:isOpen()
    for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
        local taskInfo = g_lglobal:getTaskInfoById(v);
        if (taskInfo ~= nil) then
            if (taskInfo.group == 83) then
                if (taskInfo.actionType == 75) then
                    if (g_lglobal.tActivityTaskData.tStatus[k] == 1) then
                        return false;
                    end
                end
            end
        end
    end
    return true;
end

-- 升级
function LCountRedDot:refGitsData()
    if (g_lglobal.tActivityTaskData == nil) then return; end
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();

    local playerLv = player:getPlayerCurLevel();

    for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
        local taskInfo = g_lglobal:getTaskInfoById(v);
        if (taskInfo ~= nil) then
            if (taskInfo.group == 63) then
                if (g_lglobal.tActivityTaskData.tStatus[k] ~= 3) then
                    if (playerLv >= taskInfo.finishNum) then
                        g_lglobal.tActivityTaskData.tStatus[k] = 2;
                    end
                end
            end
        end
    end

    self:refAddDiam();
    self:refSubDiam();
    self:refCZJJ();
end

-- 获取鸡腿的数据
function LCountRedDot:getTLData()
    local tData = { };
    local n = 0;
    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == 61) then
                table.insert(tData, data);
                n = n + 1;
                if (n == 3) then break; end
            end
        end
    end
    self.tData = tData;
end

-- 体力
function LCountRedDot:refSupplyData()
    if (g_lglobal.tActivityTaskData == nil) then return; end
    local time = g_lglobal.iSysTime;
    local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);


    local tData = self.tData;

    if (tData == nil) then return; end;

    if (#tData < 3) then return; end;

    if (iNowDayTime >= 11 * 3600) and(iNowDayTime <= 14 * 3600) then
        for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
            if (v == tData[1].id) then
                if (g_lglobal.tActivityTaskData.tStatus[k] ~= 3) then
                    g_lglobal.tActivityTaskData.tStatus[k] = 2;
                end
            end
        end
    else
        for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
            if (v == tData[1].id) then
                if (g_lglobal.tActivityTaskData.tStatus[k] ~= 3) then
                    g_lglobal.tActivityTaskData.tStatus[k] = 1;
                end
            end
        end
    end

    if (iNowDayTime >= 17 * 3600) and(iNowDayTime <= 20 * 3600) then
        for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
            if (v == tData[2].id) then
                if (g_lglobal.tActivityTaskData.tStatus[k] ~= 3) then
                    g_lglobal.tActivityTaskData.tStatus[k] = 2;
                end
            end
        end
    else
        for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
            if (v == tData[2].id) then
                if (g_lglobal.tActivityTaskData.tStatus[k] ~= 3) then
                    g_lglobal.tActivityTaskData.tStatus[k] = 1;
                end
            end
        end
    end

    if (iNowDayTime >= 21 * 3600) and(iNowDayTime <= 23 * 3600) then
        for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
            if (v == tData[3].id) then
                if (g_lglobal.tActivityTaskData.tStatus[k] ~= 3) then
                    g_lglobal.tActivityTaskData.tStatus[k] = 2;
                end
            end
        end
    else
        for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
            if (v == tData[3].id) then
                if (g_lglobal.tActivityTaskData.tStatus[k] ~= 3) then
                    g_lglobal.tActivityTaskData.tStatus[k] = 1;
                end
            end
        end
    end

end

-- 是否显示红点
function LCountRedDot:countRewards()
    -- 月卡
    if (self:lIsYKOk() == true) then return true; end

    -- vip宝箱
    if (self:lIsVipBox() == true) then return true; end

    if (g_lglobal.tActivityTaskData == nil) then
        if (g_lglobal.isHasActivity == true) then
            return true;
        end

        if (g_lglobal.iSysTime >= g_lglobal.iChickenTime) and(g_lglobal.iChickenTime ~= 0) then
            g_lglobal.isHasActivity = true;
            g_lglobal.iChickenTime = 0;
            return true;
        end

        return false;
    end
    self:refSupplyData();
    self:countTaskOpenServeDot();
    for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do

        local taskInfo = g_lglobal:getTaskInfoById(v);
        if (taskInfo ~= nil) then
            local group = taskInfo.group;
            if (group ~= 84) and(group ~= 65) and(g_lglobal.tActivityTaskData.tActivity[group] ~= nil) then
                if (g_lglobal.tActivityTaskData.tStatus[k] == 2) then
                    return true;
                end
            end
        end
    end
    return false;
end


-- 是否可以领月卡
function LCountRedDot:lIsYKOk()
    if (g_lglobal.pRechargeData ~= nil) then
        if (g_lglobal.pRechargeData.isDraw == true) and(g_lglobal.pRechargeData.iLastDay > 0) then
            return true;
        end
    end
    return false;
end

-- 是否显示vip宝箱
function LCountRedDot:lIsVipBox()
    if (g_lglobal.pRechargeData ~= nil) then
        if (g_lglobal.pRechargeData.isVipDraw == true) then
            return true;
        end
    end
    return false;
end

-- 重置任务
function LCountRedDot:resetTaks()
    if (g_lglobal.tActivityTaskData == nil) then return; end
    self:resetTaksDr();
    self:resetTaskOpenDay();
    self:resetSupply();
end

-- 重置登入送礼
function LCountRedDot:resetTaksDr()
    if (g_lglobal.tActivityTaskData == nil) then return; end
    for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
        local taskInfo = g_lglobal:getTaskInfoById(v);
        if (taskInfo ~= nil) then
            if (taskInfo.group == 62) then
                g_lglobal.tActivityTaskData.tStatus[k] = 2;
            end
        end
    end
end

-- 重置体力任务 
function LCountRedDot:resetSupply()
    if (g_lglobal.tActivityTaskData == nil) then return; end
    for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
        local taskInfo = g_lglobal:getTaskInfoById(v);
        if (taskInfo ~= nil) then
            if (taskInfo.group == 61) then
                g_lglobal.tActivityTaskData.tStatus[k] = 1;
            end
        end
    end
end

-- 重置开服7天
function LCountRedDot:resetTaskOpenDay()

    if (g_lglobal.tActivityTaskData == nil) then return; end
    local pDNDAccount = g_lglobal:getAccount();
    local count = 0;
    for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
        local taskInfo = g_lglobal:getTaskInfoById(v);
        if (taskInfo ~= nil) then
            if (taskInfo.group == 65) then

                if (g_lglobal.tActivityTaskData.tStatus[k] == 2) then g_lglobal.tActivityTaskData.tStatus[k] = 1 end;

                local day = taskInfo.overTime / 1440;
                if (day == g_lglobal.iRegisterDay) then
                    if (count >= taskInfo.finishNum) then
                        g_lglobal.tActivityTaskData.tStatus[k] = 2;
                    end
                end
            end
        end
    end
end

-- 开服7天 
function LCountRedDot:countTaskOpenServeDot()

    if (g_lglobal.tActivityTaskData == nil) then return; end
    local pDNDAccount = g_lglobal:getAccount();
    local count = pDNDAccount:getBagGoodsNumByShopId(20002);
    for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
        local taskInfo = g_lglobal:getTaskInfoById(v);
        if (taskInfo ~= nil) then
            if (taskInfo.group == 65) then
                local day = taskInfo.overTime / 1440;
                if (day <= g_lglobal.iRegisterDay) then
                    if (g_lglobal.tActivityTaskData.tStatus[k] ~= 3) then

                        if (count >= taskInfo.finishNum) then
                            g_lglobal.tActivityTaskData.tStatus[k] = 2;
                        end

                    end
                else
                    if (g_lglobal.tActivityTaskData.tStatus[k] == 2) then
                        g_lglobal.tActivityTaskData.tStatus[k] = 1;
                    end
                end
            end
        end
    end
end

-- endregion
