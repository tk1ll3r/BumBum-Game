-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/12/1
-- 此文件由[BabeLua]插件自动生成
LSceneRoulette = class("LSceneRoulette", function()
    return clscast(clscast(DNDSceneRoulette:scene(g_lglobal.SCENEID_ROULETTE), "CCNode"):getChildByTag(g_lglobal.SCENEID_ROULETTE), "DNDSceneRoulette");
end );

local m = LSceneRoulette;
m.lhOneRouletteCountDonw = 86400;    -- 灵魂一抽倒计时

m.bIsFristLoad = false; -- 是否是第一次加载
m.pBtnTab = nil;
m.isGotoSend = false;

-- 初始化函数
function LSceneRoulette:lInit()
    self:AddNetEventListener(MAIN_DRAW, DRAW_GetItemListOk);
    self:AddNetEventListener(MAIN_DRAW, DRAW_DrawOk);
    self:AddNetEventListener(MAIN_DRAW, DRAW_GetLogDrawListOK);

    self:AddNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);

    -- 监听英雄转碎片
    self:AddNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetRoulettHeroChipOk);


    self:setLhNeedGoldOne(g_lglobal.lGetPrizeVal('pay_1chou'));
    self:setLhNeedGoldTen(g_lglobal.lGetPrizeVal('pay_10chou'));
    self:setLhNeedCountDown(self.lhOneRouletteCountDonw);

    -- 这里等获取列表成功后设为false
    self:setIsRouletteIng(true);
end

function LSceneRoulette:lSetDrawGetItemListOkData(buf)
    local itemList = self:getItemList();
    itemList.tItemId = table:toShorts(buf.tItemId);
    itemList.tItemNum = table:toShorts(buf.tItemNum);
    itemList.iLeftTime = buf.iLeftTime;
    itemList.bDrawType = buf.bDrawType;
    return itemList;
end

function LSceneRoulette:lSetDrawOkData(buf)
    local drawOk = self:getDrawOk();
    drawOk.vDrawIndex = table:toBytes(buf.tDrawIndex);
    drawOk.vItemsId = table:toShorts(buf.tItemsId);
    drawOk.vItemsNum = table:toInts(buf.tItemsNum);
    drawOk.vPretendItemId = table:toShorts(buf.tPretendItemId);
    drawOk.vPretendLeftTime = table:toInts(buf.tPretendLeftTime);
    drawOk.vPretendAddItem = table:toShorts(buf.tPretendAddItem);
    drawOk.vPretendDays = table:toBytes(buf.tPretendDays);
    return drawOk;
end

function LSceneRoulette:lSetDrawLogListData(buf)
    local drawList = self:getDrawLogList();
    drawList.vItemId = table:toShorts(buf.tItemsId);
    drawList.vItemNum = table:toShorts(buf.tItemsNum);
    drawList.vPlayerName = table:toStrings(buf.tPlayerName);
    return drawList;
end

function LSceneRoulette:lOnNetRecv(buf)
    if buf.iMainType == MAIN_DRAW then
        if buf.iSubType == DRAW_GetItemListOk then
            self:initRouletteItemList(self:lSetDrawGetItemListOkData(buf));
            if self.bIsFristLoad == false then
                self:setIsRouletteIng(false);
                self.bIsFristLoad = true;
            end
            if self.isGotoSend == true then
                self.pBtnTab:setTouchEnabled(true);
                self.isGotoSend = false;
            end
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

function LSceneRoulette:lOnExit()
    local time = self:getFreeCountDown();
    if (time ~= -1) then
        g_lglobal.tRedDotHint['iCallTime'] = time + g_lglobal.iSysTime;
    end

    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);

end 

function LSceneRoulette:lOnEnter()
    -- self:selectRouletteType(1);
    local lGetLogList = LNetDrawGetLogList.new();
    lSend(lGetLogList, self, false);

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

    local taskId = 0;
    local params = g_lglobal:getGotoSceneParams();
    if (params ~= nil) then
        taskId = params.taskId;
    end

    if taskId == 1506 then
        self:setIsRouletteIng(false);
        local tab = pUILayer:getWidgetByName('chbZhuanpan0');

        -- 触发触控按钮
        if LSceneRoulette.lLockZh == nil then
            clscast(tab, 'Widget'):setFocused(true);
            clscast(tab, 'Widget'):onTouchEnded(g_lglobal.pTouch, nil);
        else
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_ROULETTE_BTN)
        end

        self.isGotoSend = true;
        self.pBtnTab = pUILayer:getWidgetByName('chbZhuanpan1');
        self.pBtnTab:setTouchEnabled(false);
    end



    local unlockProgress = g_lglobal.tConfig.limitPretendLevel;
    local pveProgress = g_lglobal:getAccount():getPveProgress(1);
    if (pveProgress <(unlockProgress + 1)) then
        self:setIsRouletteIng(false);
        local tab = pUILayer:getWidgetByName('chbZhuanpan0');

        -- 触发触控按钮
        if LSceneRoulette.lLockZh == nil then
            clscast(tab, 'Widget'):setFocused(true);
            clscast(tab, 'Widget'):onTouchEnded(g_lglobal.pTouch, nil);
        else
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_ROULETTE_BTN)
        end

        local tab1 = pUILayer:getWidgetByName('chbZhuanpan1');

        local lock = _.getImageViewByName(tab1, 'imgZJsuo');
        local dot = _.getImageViewByName(tab1, 'Image_red');
        lock:setVisible(true);
        dot:setVisible(false);

        local onBox = function(pSend, iType)
            if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
                clscast(pSend, 'CheckBox'):setSelectedState(true);
                return;
            end
            clscast(pSend, 'CheckBox'):setSelectedState(false);
            local mapChapter = math.floor((unlockProgress - 1) / 10) + 1;
            local mapLevel = unlockProgress % 10;
            if (mapLevel == 0) then
                mapLevel = 10;
            end
            local str = string.format(g_lglobal:getClientText("E_ROULETTE_NEED_LEVEL"), mapChapter, mapLevel);
            DNDUiHelper:showMessage(str);
        end
        clscast(tab1, 'CheckBox'):addEventListenerCheckBox(onBox);
    end

end

--function LSceneRoulette:lIsResetCloseBtn()
--    if g_lglobal.tConfig.isShowPretend == false then
--        local pUILayer = self:getPUILayer();
--        local btn = pUILayer:getWidgetByName("btnBack");
--        local onBtn = function(pSend, iType)
--            if iType == TOUCH_EVENT_ENDED then
--                g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil);
--            end
--        end
--        btn:addTouchEventListener(onBtn);
--    end
--end

-- 判断是否有3星的外装
function LSceneRoulette:lIsHasThreeStartDress()
    local isHas = false;

    local pDNDAccount = g_lglobal:getAccount();

    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();
    -- 本地背包缓存
    if bagInfo == nil then
        return isHas;
    end

    local heroNum = 0;
    -- 星英雄个数
    local len = g_lglobal:getOriginalNum();
    for i = 0, len - 1 do
        local goods = g_lglobal:getOriginalGoodsIndex(i);
        if (goods ~= nil and goods.type == ITEM_TYPE_PRETEND) then
            local star = g_lglobal:getDressStarById(goods.id)
            if star >= 3 then
                heroNum = heroNum + 1;
            end
        end
    end

    local openLimit = 1;

    if pDNDAccount:getPlayer():getVipLevel() >= 1 and g_lglobal.isDrawFristPay == false then
        -- vip需要两个英雄
        openLimit = 2;
    end

    if heroNum >= openLimit then
        isHas = true;
    end

    return isHas;
end

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_ROULETTE] = LSceneRoulette;
-- endregion
