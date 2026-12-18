-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/24
-- 此文件由[BabeLua]插件自动生成
LLoginDispose = class('LLoginDispose', function() return { }; end);


-- 设置地精商人的离开时间
function LLoginDispose:lSetSpriteShopEndTime()

    -- print(os.date("%H %M %S", os.time()));
    -- 设置地精商店显示时间
    g_lglobal:setSpriteShowTime(3600 * 2);
    local time = g_lglobal.iSysTime;
    -- 今天0点到现在时间的秒数
    local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);

    if (iNowDayTime <=(22 * 3600)) then
        local iTime = 22 * 3600 - iNowDayTime;
        g_lglobal:setSpriteEndTime(iTime);
    else
        local iTime =(24 * 3600 - iNowDayTime) + 22 * 3600;
        g_lglobal:setSpriteEndTime(iTime);
    end
end


-- 计算体力红点时间
function LLoginDispose:lCountTiLiRedDot()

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

    g_lglobal.iChickenTime = g_lglobal.iSysTime + time;

end

-- 设置红点显示的相关数据
function LLoginDispose:LSetRedDotShowData(buf)
    -- 红点是否提示
    g_lglobal.tRedDotHint['iPvp'] = 0;
    g_lglobal.tRedDotHint['iRanking'] = 0;
    g_lglobal.tRedDotHint['iPetRefTime'] = buf.iFreeRefTime;
    -- 红点提示 记录各个功能的状态初始化
    -- pvp  设置是否可以领取  1是重置后可以领 0是一直不可令
    g_lglobal.tRedDotHintFunctionState['iPvpDraw'] = g_lglobal.tRedDotHint['iPvp'];

    -- ranking  设置是否可以领取 1是重置后可以领 0是一直不可令
    g_lglobal.tRedDotHintFunctionState['iRankingDraw'] = g_lglobal.tRedDotHint['iRanking'];

    -- exeecise 设置是否有剩余次数   如果有先设置 随便一个数大于0就ok了
    if (buf.bExerciseTime >= 0) then
        g_lglobal.tRedDotHintFunctionState['iExeriseTime'] = buf.bExerciseTime + g_lglobal.iSysTime;
    else
        g_lglobal.tRedDotHintFunctionState['iExeriseTime'] = -1;
    end
    -- **pet有免费的时间 1普通 2中级 3高级
    -- pet
    g_lglobal.tRedDotHintFunctionState['iPetFree2RefTime'] = g_lglobal.iSysTime + g_lglobal.tRedDotHint['iPetRefTime'];
    g_lglobal.tRedDotHintFunctionState['iPetFree3RefTime'] = g_lglobal.iSysTime + g_lglobal.tRedDotHint['iPetRefTime'];
    -- 设置重置的时间
    g_lglobal.tRedDotHintFunctionState['iResetTime'] = self:lCountRefTimes();


    -- 召唤时间
    if (buf.iCallTime >= 0) then
        g_lglobal.tRedDotHint['iCallTime'] = buf.iCallTime + g_lglobal.iSysTime;
    else
        g_lglobal.tRedDotHint['iCallTime'] = -1;
    end

    -- 秘境
    if (buf.isGve == true) then
        g_lglobal.iMiJingTimes = 1;
    else
        g_lglobal.iMiJingTimes = 0;
    end

    -- 活动
    if (buf.isHasActivity == true) then
        g_lglobal.isHasActivity = true;
    else
        g_lglobal.isHasActivity = false;
    end
end

-- 设置红点显示的相关数据(新方法)
function LLoginDispose:LeftRedShotShowDataNew(buf)
    if buf.iPetSentRefTime ~= -1 then
        -- -1表示所有任务没有派遣
        g_lglobal.tRedDotHint['iPetSentRefTime'] = buf.iPetSentRefTime;
        g_lglobal.tRedDotHintFunctionState['iPetSentRefTotleTime'] = g_lglobal.iSysTime + buf.iPetSentRefTime;
    end
end

-- 计算刷新时间
function LLoginDispose:lCountRefTimes()
    -- 设置系统刷新时间
    local serverRefTime = 4;
    --
    local time = g_lglobal.iSysTime;
    local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
    cclog("%d-%d-%d", os.date("%H", time), os.date("%M", time), os.date("%S", time));
    local refTimes = 0;
    if (iNowDayTime <= serverRefTime * 3600) then
        refTimes =(serverRefTime * 3600 - iNowDayTime) + g_lglobal.iSysTime;
    else
        refTimes =(24 * 3600 - iNowDayTime + serverRefTime * 3600) + g_lglobal.iSysTime;
    end
    return refTimes;
end


-- 判断版本好
function LLoginDispose:lSetVrsions(buf)
    --    local hao = buf.iVrsions;
    --    if (hao == 0) then return; end
    --    local key = "BPH";
    --    local virsions = DNDUiHelper:getIntegerForKey(key);
    --    if (hao ~= virsions) then
    --        DNDUiHelper:setIntegerForKey(key, hao);
    --        g_lglobal.isNotice = 60;
    --    end
end


-- 技能红点判断
function LLoginDispose:lTFSkillRedDot()

    local skillList = g_lglobal.iSkillList;
    if (skillList == nil) then return; end;

    local playerLv = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();

    if ((g_lglobal.tConfig['limitSkillGift'] > g_lglobal:getAccount():getPlayer():getPlayerCurLevel())) then return; end

    local num = 0;
    local itemNumsVal = -1;
    local len = #skillList.tGiftId;
    if (len == 4) then
        for k, v in pairs(skillList.tGiftId) do
            -- 当前技能信息
            local curSkillInfo = g_lglobal:getWeaponSkillById(v);
            if curSkillInfo == nil then
                return;
            end
            -- 下一级技能信息
            local nextSkillInfo = g_lglobal:getWeaponSkillByIdAndLevel(v, curSkillInfo.level + 1);
            if nextSkillInfo ~= nil then
                if (nextSkillInfo.need_level <= playerLv) then
                    local n = nextSkillInfo.upgrade_item_num;
                    if (itemNumsVal == -1) then
                        itemNumsVal = g_lglobal:getAccount():getBagGoodsNumByShopId(nextSkillInfo.upgrade_item_id);
                    end
                    if (num == 0) then
                        num = n;
                    else
                        if (n < num) then
                            num = n;
                        end
                    end
                end
            end
        end
    else
        local pDNDAccount = g_lglobal:getAccount();
        local list = pDNDAccount:getJobSkillList();
        if (list ~= nil) then
            local vGiftId = list.vGiftId;
            local length = vGiftId:size();
            for k = 0, length - 1 do
                local v = vGiftId[k];
                local temp = v;
                for a, b in pairs(skillList.tGiftId) do
                    local curSkillInfo1 = g_lglobal:getWeaponSkillById(v);
                    local curSkillInfo2 = g_lglobal:getWeaponSkillById(b);
                    if (curSkillInfo1.uniqId == curSkillInfo2.uniqId) then
                        temp = b;
                        break;
                    end
                end

                if (temp > 0) then
                    -- 当前技能信息
                    local curSkillInfo = g_lglobal:getWeaponSkillById(temp);
                    if curSkillInfo == nil then
                        return;
                    end
                    -- 下一级技能信息
                    local nextSkillInfo = g_lglobal:getWeaponSkillByIdAndLevel(temp, curSkillInfo.level + 1);
                    if nextSkillInfo ~= nil then
                        if (nextSkillInfo.need_level <= playerLv) then

                            local n = nextSkillInfo.upgrade_item_num;
                            if (itemNumsVal == -1) then
                                itemNumsVal = g_lglobal:getAccount():getBagGoodsNumByShopId(nextSkillInfo.upgrade_item_id);
                            end
                            if (num == 0) then
                                num = n;
                            else
                                if (n < num) then
                                    num = n;
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    if (itemNumsVal == -1) then itemNumsVal = 0; end

    if (num <= itemNumsVal) and(num ~= 0) then
        g_lglobal.isTFSkillRedDot = true;
    else
        g_lglobal.isTFSkillRedDot = false;
    end

end

-- 好友邀请数据处理
function LLoginDispose:lInviteDispose(buf)
    local str = "";
    if (buf.iBattleMode == 1) then

        local data = { };

        for k, v in pairs(g_lglobal.tViewPVPModel) do
            if (v.id == buf.iMainId) then
                data = v;
                break;
            end
        end

        if (data.id == nil) then return; end

        str = g_lglobal:getClientText("E_PVP_NAME") .. '[' .. data.desc .. ']';

    elseif (buf.iBattleMode == 6) then

        local mapInfo = g_lglobal:getMapInfoById(buf.iMainId);
        if (mapInfo ~= nil) then
            str = mapInfo.name .. g_lglobal:getClientText("E_BOSSMAP_INSTACE_MODE");
        end

    end

    local dataString = buf.iRoomId .. ',' .. buf.iBattleMode .. ',' .. buf.iSeatNum .. ',' .. buf.iMainId .. ',';
    g_lglobal:getAccount():inviteDispose(buf.sPlayerName, str, dataString);
end

-- 把系统时间传到c++
function LLoginDispose:lSetSysRefTime(object)
    local refTime = 0;
    refTime = self:lCountRefTimes();
    object:setSysRefTime(refTime);
end;

-- endregion
