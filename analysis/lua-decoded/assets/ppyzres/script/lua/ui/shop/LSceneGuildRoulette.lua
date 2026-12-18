-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/12/1
-- 此文件由[BabeLua]插件自动生成
LSceneGuildRoulette = class("LSceneGuildRoulette", function()
    return clscast(clscast(DNDSceneGuildRoulette:scene(g_lglobal.SCENEID_GUILD_ROULETTE), "CCNode"):getChildByTag(g_lglobal.SCENEID_GUILD_ROULETTE), "DNDSceneGuildRoulette");
end );

local m = LSceneGuildRoulette;
m.lhOneRouletteCountDonw = 86400;    -- 灵魂一抽倒计时

-- 初始化函数
function LSceneGuildRoulette:lInit()
    self:AddNetEventListener(MAIN_DRAW, DRAW_GetItemListOk);
    self:AddNetEventListener(MAIN_DRAW, DRAW_DrawOk);
    self:AddNetEventListener(MAIN_DRAW, DRAW_GetLogDrawListOK);

    self:AddNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);

    -- 监听英雄转碎片
    self:AddNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetRoulettHeroChipOk);


    self:setLhNeedGoldOne(g_lglobal.lGetPrizeVal('pay_1chou'));
    self:setLhNeedGoldTen(g_lglobal.lGetPrizeVal('pay_10chou'));
    self:setLhNeedCountDown(self.lhOneRouletteCountDonw);
end

function LSceneGuildRoulette:lSetDrawGetItemListOkData(buf)
    local itemList = self:getItemList();
    itemList.tItemId = table:toShorts(buf.tItemId);
    itemList.tItemNum = table:toShorts(buf.tItemNum);
    itemList.iLeftTime = buf.iLeftTime;
    itemList.bDrawType = buf.bDrawType;
    return itemList;
end

function LSceneGuildRoulette:lSetDrawOkData(buf)
    local drawOk = self:getDrawOk();
    drawOk.vDrawIndex = table:toBytes(buf.tDrawIndex);
    drawOk.vItemsId = table:toShorts(buf.tItemsId);
    drawOk.vItemsNum = table:toInts(buf.tItemsNum);
    drawOk.vPretendItemId = table:toShorts(buf.tPretendItemId);
    drawOk.vPretendLeftTime = table:toInts(buf.tPretendLeftTime);
    drawOk.vPretendAddItem = table:toShorts(buf.tPretendAddItem);
    drawOk.vPretendDays = table:toBytes(buf.tPretendDays);

    self:lUpdateGuildCoinCache(buf.tItemsNum, buf.tItemsId);

    return drawOk;
end

-- 判断是否公会混石并更新缓存
function LSceneGuildRoulette:lUpdateGuildCoinCache(tCount, tShopId)

    for k, v in pairs(tShopId) do
        if v == 29000 then
            if g_lglobal.pMyGuildInfo ~= nil and tCount[k] ~= nil then
                g_lglobal.pMyGuildInfo:lSetSoulStone(tCount[k])
                -- 修改公会币数量
            end
        end

    end
end

function LSceneGuildRoulette:lSetDrawLogListData(buf)
    local drawList = self:getDrawLogList();
    drawList.vItemId = table:toShorts(buf.tItemsId);
    drawList.vItemNum = table:toShorts(buf.tItemsNum);
    drawList.vPlayerName = table:toStrings(buf.tPlayerName);
    return drawList;
end

function LSceneGuildRoulette:lOnNetRecv(buf)
    if buf.iMainType == MAIN_DRAW then
        if buf.iSubType == DRAW_GetItemListOk then
            self:initRouletteItemList(self:lSetDrawGetItemListOkData(buf));
        elseif buf.iSubType == DRAW_DrawOk then
            self:startWheelRoulette(self:lSetDrawOkData(buf));
        end

    elseif (buf.iMainType == MAIN_TRATE) then
        if (buf.iSubType == TRATE_BuyPretendOk) then
            -- 添加一个外装数据
            g_lglobal:addDress(buf.iShopItemId, buf.iLevel, buf.iPretendId, buf.leftTime, buf.toolsItemNum, 0, buf.iStar, buf.iQuailty);
        end

    else
        g_lglobal:lOnReceiveInviteCallback(buf);
    end

end



function LSceneGuildRoulette:lOnExit()
    local time = self:getFreeCountDown();
    if (time ~= -1) then
        g_lglobal.tRedDotHint['iCallTime'] = time + g_lglobal.iSysTime;
    end

    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);

end 

function LSceneGuildRoulette:lOnEnter()
    local lGetLogList = LNetDrawGetLogList.new();
    lSend(lGetLogList, self, true);

    local pUILayer = self:getPUILayer();

    if (pUILayer == nil) then return; end

    local tab = pUILayer:getWidgetByName('chbZhuanpan1');
    -- 召唤红点
    if (tab ~= nil) then
        local pDot = tab:getChildByName('Image_red');
        if (pDot ~= nil) then
            if (g_lglobal.tRedDotHint['iCallTime'] ~= -1) then
                if (g_lglobal.tRedDotHint['iCallTime'] <= g_lglobal.iSysTime) then
                    pDot:setVisible(true);
                end
            end
        end
    end
end

-- 打开奖励面板
function LSceneGuildRoulette:lOpenRewardDialog(taskId)
    local pShowDraw = LLayerSignInDraw.new();
    pShowDraw:lDrawOKShowByTaskId(self, taskId);
end

-- 获取活跃度
function LSceneGuildRoulette:lGetAtivityValue()
    local ativity = 0;
    if g_lglobal.pMyGuildInfo == nil then
        return ativity;
    end

    ativity = g_lglobal.pMyGuildInfo:lGetGuildAtivity();

    return ativity;
end

-- 获取已领取奖品
function LSceneGuildRoulette:lGetAtivityRewards()
    local rewards = 0;
    if g_lglobal.pMyGuildInfo == nil then
        return rewards;
    end

    rewards = g_lglobal.pMyGuildInfo:lGetAtivityReward();

    return rewards;
end

-- 写入已经领取的奖品
function LSceneGuildRoulette:lWriteGetRewardProgress(value)
    g_lglobal.pMyGuildInfo:lSetAtivityReward(value);
end

-- 判断是否是会长和副会长
function LSceneGuildRoulette:lIsAtevent()
    local isAtevent = false;

    local myRoleId = g_lglobal.pMyGuildInfo:lGetMyRoleId();

    if myRoleId == 1 or myRoleId == 2 then
        isAtevent = true;
    end

    return isAtevent;
end

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_GUILD_ROULETTE] = LSceneGuildRoulette;
-- endregion
