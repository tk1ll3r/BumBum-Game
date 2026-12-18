-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/2
-- 此文件由[BabeLua]插件自动生成
LEquiHint = class('LEquiHint', function() return { }; end);

local m = LEquiHint;
m.tItemId = { };
m.tUniqId = { };
m.tBodyUniqId = { };
m.iIndex = 0;
m.DressOkEffect = nil;

function LEquiHint:lEquiHint(object, iType)

    if (g_lglobal.bIsShowHint == true) then
        return;
    end
    local pDNDAccount = g_lglobal:getAccount();
    local bagInfo = pDNDAccount:getBagBaseInfo();
    if (bagInfo == nil) then return; end

    self.tItemId = { 0, 0, 0, 0, 0, 0 };
    self.tUniqId = { 0, 0, 0, 0, 0, 0 };
    self.tBodyUniqId = { 0, 0, 0, 0, 0, 0 };
    self.iIndex = 0;
    -- 身装备上的唯一 id 和品质
    local tBodyEquiQ = { 0, 0, 0, 0, 0, 0 };
    local tBodyUniqId = { 0, 0, 0, 0, 0, 0 };
    -- 可以穿 最好装备的id 和 品质
    local tNewEquiItemId = { 0, 0, 0, 0, 0, 0 };
    local tNewEquiQ = { 0, 0, 0, 0, 0, 0 };
    local tNewUniqId = { 0, 0, 0, 0, 0, 0 };
    ------
    local bagInfo = pDNDAccount:getBagBaseInfo();
    for i = 0, bagInfo.vItemId:size() -1 do
        local goods = g_lglobal:getOriginalGoodsById(bagInfo.vItemId[i]);
        local iEquipLev = goods.level;
        local iPlayerLev = pDNDAccount:getPlayer():getPlayerCurLevel();
        if (bagInfo.vIsPutOn[i] < 255) then
            local place = bagInfo.vIsPutOn[i];
            local index = 0;
            -- 4.武器，1衣服，7 左边戒指 ，2 、项链， 0、头饰，3、右边的戒指 （网络）
            if (place == 4) then
                index = 1;
            elseif (place == 1) then
                index = 2;
            elseif (place == 7) then
                index = 3;
            elseif (place == 2) then
                index = 4;
            elseif (place == 0) then
                index = 5;
            elseif (place == 3) then
                index = 6;
            end
            tBodyEquiQ[index] = goods.quality;
            self.tBodyUniqId[index] = bagInfo.vUniqId[i];
        else
            local goodsType = goods.type;
            if (goodsType < 7) then
                if (goodsType ~= 4) then
                    local index = 0;
                    if (goodsType == 3) then
                        index = 1;
                    elseif (goodsType == 2) then
                        index = 2;
                    elseif (goodsType == 6) then
                        index = 4;
                    elseif (goodsType == 1) then
                        index = 5;

                    end
                    if (goods.quality > tNewEquiQ[index]) and(iEquipLev <= iPlayerLev) then
                        -- 武器，男女不限，只限职业
                        if (index == 1) then
                            if (pDNDAccount:getPlayer():getJobType() == goods.role) then
                                tNewEquiItemId[index] = bagInfo.vItemId[i];
                                tNewEquiQ[index] = goods.quality;
                                tNewUniqId[index] = bagInfo.vUniqId[i];
                            end
                        elseif (pDNDAccount:getPlayer():getJobType() == goods.role) then
                            if (pDNDAccount:getPlayer():getPlayerSex() == goods.sex) then
                                tNewEquiItemId[index] = bagInfo.vItemId[i];
                                tNewEquiQ[index] = goods.quality;
                                tNewUniqId[index] = bagInfo.vUniqId[i];
                            end
                        elseif (index == 4) then
                            -- 项链 不做限制
                            tNewEquiItemId[index] = bagInfo.vItemId[i];
                            tNewEquiQ[index] = goods.quality;
                            tNewUniqId[index] = bagInfo.vUniqId[i];
                        end
                    end
                else
                    if (goods.quality > tNewEquiQ[3]) and(iEquipLev <= iPlayerLev) then
                        -- 确保三是最大的
                        tNewEquiItemId[6] = tNewEquiItemId[3];
                        tNewEquiQ[6] = tNewEquiQ[3];
                        tNewUniqId[6] = tNewUniqId[3];
                        --
                        tNewEquiItemId[3] = bagInfo.vItemId[i];
                        tNewEquiQ[3] = goods.quality;
                        tNewUniqId[3] = bagInfo.vUniqId[i];
                        --
                    elseif (goods.quality > tNewEquiQ[6]) and(iEquipLev <= iPlayerLev) then
                        tNewEquiItemId[6] = bagInfo.vItemId[i];
                        tNewEquiQ[6] = goods.quality;
                        tNewUniqId[6] = bagInfo.vUniqId[i]
                    end

                end
            end
        end
    end
    ---------------
    -- 对戒指特殊处理---

    if (tBodyEquiQ[6] == 0) and(tBodyEquiQ[3] > 0) or(tBodyEquiQ[6] < tBodyEquiQ[3]) then
        if (tNewEquiQ[3] > tBodyEquiQ[6]) then
            self.tItemId[6] = tNewEquiItemId[3];
            self.tUniqId[6] = tNewUniqId[3];
        end
        if (tNewEquiQ[6] > tBodyEquiQ[3]) then
            self.tItemId[3] = tNewEquiItemId[6];
            self.tUniqId[3] = tNewUniqId[6];
        end
    else
        if (tNewEquiQ[3] > tBodyEquiQ[3]) then
            --
            self.tItemId[3] = tNewEquiItemId[3];
            self.tUniqId[3] = tNewUniqId[3];
            --
            if (tNewEquiQ[6] > tBodyEquiQ[6]) then
                self.tItemId[6] = tNewEquiItemId[6];
                self.tUniqId[6] = tNewUniqId[6];
            end
        elseif (tNewEquiQ[3] > tBodyEquiQ[6]) then
            --
            self.tItemId[6] = tNewEquiItemId[3];
            self.tUniqId[6] = tNewUniqId[3];
        end
    end

    ----------
    for i = 1, 6 do
        if (i ~= 3) and(i ~= 6) then
            if (tNewEquiQ[i] > tBodyEquiQ[i]) then
                self.tItemId[i] = tNewEquiItemId[i];
                self.tUniqId[i] = tNewUniqId[i];
            end
        end
    end

    if (g_lglobal.bIsShowHint == true) then
        return;
    end

    for i = 1, 6 do
        if (self.tItemId[i] > 0) then
            self.iIndex = i;
            g_lglobal.bIsShowHint = true;
            self:lAddEquiHint(self.tItemId[i], object, iType);
            break;
        end
    end



end


function LEquiHint:lAddEquiHint(iItemId, object, iType)
    -- 回调
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(object, 'CCNode'):removeChildByTag(198, true);
            for i = self.iIndex + 1, 6 do
                self.iIndex = i;
                if (self.tItemId[i] > 0) then
                    self:lAddEquiHint(self.tItemId[i], object, iType);
                    break;
                end
            end
            if (self.iIndex == 6) then
                g_lglobal.bIsShowHint = false;
            end
        end
    end

    local onBtnOK = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            --
            local pDNDAccount = g_lglobal:getAccount();
            if (pDNDAccount == nil) then return; end
            local pData = LNetPlayerTakeOnEequipment.new();
            local goodsType = g_lglobal:getOriginalGoodsById(self.tItemId[self.iIndex]).type;
            if (self.iIndex == 6) then
                pData.iItemMainType = 5;
            else
                pData.iItemMainType = goodsType;
            end
            pData.iItemId = self.tUniqId[self.iIndex];
            pData.shopItemId = self.tItemId[self.iIndex];
            cclog("发送9");
            lSend(pData, object, false);
            cclog("特效10");
            self:lDressSucceedEffect(object);
            -- 设置英雄身上的装备
            cclog("设置英雄身上的装备");
            if (self.iIndex == 1) then
                pDNDAccount:getPlayer():setSuitWeapon(self.tItemId[self.iIndex]);
            elseif (self.iIndex == 2) then
                pDNDAccount:getPlayer():setSuitBody(self.tItemId[self.iIndex]);
            elseif (self.iIndex == 5) then
                pDNDAccount:getPlayer():setSuitHead(self.tItemId[self.iIndex]);
            elseif (self.iIndex == 3) then
                pDNDAccount:getPlayer():setLRingId(self.tItemId[self.iIndex]);
            elseif (self.iIndex == 6) then
                pDNDAccount:getPlayer():setRRingId(self.tItemId[self.iIndex]);
            elseif (self.iIndex == 4) then
                pDNDAccount:getPlayer():setNecklaceId(self.tItemId[self.iIndex]);
            end

            if (self.iIndex ~= 6) and(self.iIndex ~= 3) and(iType == 0) then
                object:refreshPlayer(self.tItemId[self.iIndex]);
            end

            -- 刷新读入获取的数据
            cclog("刷新读入获取的数据");
            local tIndex = 0;
            if (table.getn(g_lglobal.tUnqiId) > 0) then
                for i = 1, table.getn(g_lglobal.tUnqiId) do
                    if (g_lglobal.tUnqiId[i] == self.tUniqId[self.iIndex]) then
                        tIndex = i;
                    end
                end
            end
            if tIndex > 0 then
                table.remove(g_lglobal.tUnqiId, tIndex);
                if (tIndex < table.getn(g_lglobal.tItemId)) then
                    table.remove(g_lglobal.tItemId, tIndex);
                end
            end
            -- 刷新背包数据
            cclog("刷新背包数据");
            if (pDNDAccount:getIsAllBagData() == true) then
                local tBodySize = #self.tBodyUniqId;
                if (tBodySize > 0) then
                    pDNDAccount:refreshBagData(self.tBodyUniqId[self.iIndex], self.tUniqId[self.iIndex], self.iIndex);
                end
            end

            clscast(object, 'CCNode'):removeChildByTag(198, true);
            for i = self.iIndex + 1, 6 do
                self.iIndex = i;
                if (self.tItemId[i] > 0) then
                    self:lAddEquiHint(self.tItemId[i], object, iType);
                    break;
                end
            end
            if (self.iIndex == 6) then
                g_lglobal.bIsShowHint = false;
            end

            -- 装备战力提升检测
            g_lglobal:checkPlayerFightEquip();

            -- 刷新铁匠铺 红点 及 相关红点
            if (iType == 0) then
                object:lRefreshRedDotShow(false);
            end

            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_REFLASHISLANDICON);

        end

    end

    local pUILayer = TouchGroup:create();
    pUILayer:setTouchPriority(-102);
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_tishilan_equi.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
    end

    local pBtnClose = pUILayer:getWidgetByName('btnX_0');
    if (pBtnClose ~= nil) then
        pBtnClose:setTouchEnabled(true);
        pBtnClose:addTouchEventListener(onBtnClose);
    end

    local pBtnOk = pUILayer:getWidgetByName('btnZhuanbei');
    if (pBtnOk ~= nil) then
        pBtnClose:setTouchEnabled(true);
        pBtnOk:addTouchEventListener(onBtnOK);
    end

    local pStart = ActionManager:shareManager():getActionByName('UI_tishilan_equi.json', 'in');
    pStart:play();
    local pUpHint = ActionManager:shareManager():getActionByName('UI_tishilan_equi.json', 'jiantou');
    pUpHint:play();

    local goodsIcon = DNDGoods:create(iItemId, false);
    local pItem = pUILayer:getWidgetByName('imgItme_1');
    clscast(pItem, 'ImageView'):addNode(clscast(goodsIcon, 'CCNode'));

    cclog("__________________%f", DNDUtil:getXEdgeCut());

    if (iType == 0) then
        pUILayer:setPosition(CCPoint(680 + DNDUtil:getXEdgeCut(), 115 - DNDUtil:getYEdgeCut()));
    elseif (iType == 1) then
        pUILayer:setPosition(CCPoint(755 + DNDUtil:getXEdgeCut(), 50 - DNDUtil:getYEdgeCut()));
    end
    clscast(object, 'CCNode'):addChild(pUILayer, 101, 198);

end

function LEquiHint:lDressSucceedEffect(object)
    -- 等特效效播放完的特效
    cclog("播放特效");
    local that = object;
    local lEndRoundCallback = function()
        clscast(that, 'CCNode'):removeChildByTag(193, true);
    end

    self.DressOkEffect = DNDSprite:create();
    DNDUiHelper:createCCBEffect("UI_chuandaicg.ccbi", self.DressOkEffect);
    self.DressOkEffect:registerEndHandler(lEndRoundCallback);
    clscast(object, 'CCNode'):addChild(self.DressOkEffect, 193, 193);
    self.DressOkEffect:setPosition(CCPoint(DNDUtil:GetWindowSizeInPixels().width * 0.5, DNDUtil:GetWindowSizeInPixels().height * 0.5));
end
--- 登入检测装备
function LEquiHint:lLoginEquiHint(object, iType)

    if (g_lglobal.bIsShowHint == true) then
        return;
    end
    local pDNDAccount = g_lglobal:getAccount();
    self.tItemId = { 0, 0, 0, 0, 0, 0 };
    self.tUniqId = { 0, 0, 0, 0, 0, 0 };
    self.iIndex = 0;

    -- 可以穿 最好装备的id 和 品质
    local tNewEquiItemId = { 0, 0, 0, 0, 0, 0 };
    local tNewEquiQ = { 0, 0, 0, 0, 0, 0 };
    local tNewUniqId = { 0, 0, 0, 0, 0, 0 };
    ------
    for i = 1, table.getn(g_lglobal.tItemId) do
        local goods = g_lglobal:getOriginalGoodsById(g_lglobal.tItemId[i]);
        local iEquipLev = goods.level;
        local iPlayerLev = pDNDAccount:getPlayer():getPlayerCurLevel()
        local goodsType = goods.type;
        local index = 0;
        --
        if (goodsType < 7) then
            if (goodsType ~= 4) then
                local index = 0;
                if (goodsType == 3) then
                    index = 1;
                elseif (goodsType == 2) then
                    index = 2;
                elseif (goodsType == 6) then
                    index = 4;
                elseif (goodsType == 1) then
                    index = 5;
                end
                if (goods.quality > tNewEquiQ[index]) and(iEquipLev <= iPlayerLev) then
                    -- 武器，男女不限，只限职业
                    if (index == 1) then
                        if (pDNDAccount:getPlayer():getJobType() == goods.role) then
                            tNewEquiItemId[index] = g_lglobal.tItemId[i];
                            tNewEquiQ[index] = goods.quality;
                            tNewUniqId[index] = g_lglobal.tUnqiId[i];
                        end
                    elseif (pDNDAccount:getPlayer():getJobType() == goods.role) then
                        if (pDNDAccount:getPlayer():getPlayerSex() == goods.sex) then
                            tNewEquiItemId[index] = g_lglobal.tItemId[i];
                            tNewEquiQ[index] = goods.quality;
                            tNewUniqId[index] = g_lglobal.tUnqiId[i];
                        end
                    elseif (index == 4) then
                        -- 项链 不做限制
                        tNewEquiItemId[index] = g_lglobal.tItemId[i];
                        tNewEquiQ[index] = goods.quality;
                        tNewUniqId[index] = g_lglobal.tUnqiId[i];
                    end
                end
            else
                if (goods.quality > tNewEquiQ[3]) and(iEquipLev <= iPlayerLev) then
                    -- 确保3是最大的
                    tNewEquiItemId[6] = tNewEquiItemId[3];
                    tNewEquiQ[6] = tNewEquiQ[3];
                    tNewUniqId[6] = tNewUniqId[3];
                    --
                    tNewEquiItemId[3] = g_lglobal.tItemId[i];
                    tNewEquiQ[3] = goods.quality;
                    tNewUniqId[3] = g_lglobal.tUnqiId[i];
                    --
                elseif (goods.quality > tNewEquiQ[6]) and(iEquipLev <= iPlayerLev) then
                    tNewEquiItemId[6] = g_lglobal.tItemId[i];
                    tNewEquiQ[6] = goods.quality;
                    tNewUniqId[6] = g_lglobal.tUnqiId[i]
                end
            end
        end
    end

    ---------------
    -- 戒指特殊处理---
    local quiltyL = 0;
    local quiltyR = 0;
    local liftRing = pDNDAccount:getPlayer():getLRingId();
    local rightRing = pDNDAccount:getPlayer():getRRingId();
    if (liftRing > 0) then
        local goodsRingL = g_lglobal:getOriginalGoodsById(liftRing);
        if (goodsRingL ~= nil) then
            quiltyL = goodsRingL.quality;
        end
    end
    if (rightRing > 0) then
        local goodsRingR = g_lglobal:getOriginalGoodsById(rightRing);
        if (goodsRingR ~= nil) then
            quiltyR = goodsRingR.quality;
        end
    end

    if (quiltyR == 0) and(quiltyL > 0) or(quiltyR < quiltyL) then
        if (tNewEquiQ[3] > quiltyR) then
            self.tItemId[6] = tNewEquiItemId[3];
            self.tUniqId[6] = tNewUniqId[3];
        end
        if (tNewEquiQ[6] > quiltyL) then
            self.tItemId[3] = tNewEquiItemId[6];
            self.tUniqId[3] = tNewUniqId[6];

        end
    else

        if (tNewEquiQ[3] > quiltyL) then
            --
            self.tItemId[3] = tNewEquiItemId[3];
            self.tUniqId[3] = tNewUniqId[3];
            --
            if (tNewEquiQ[6] > quiltyR) then
                self.tItemId[6] = tNewEquiItemId[6];
                self.tUniqId[6] = tNewUniqId[6];
            end
        elseif (tNewEquiQ[3] > quiltyR) then
            --
            self.tItemId[6] = tNewEquiItemId[3];
            self.tUniqId[6] = tNewUniqId[3];
        end
    end

    ----------
    for i = 1, 6 do
        if (i ~= 3) and(i ~= 6) then
            local iQuilty = 0;
            local iItemId = 0;
            if (i == 1) then
                iItemId = pDNDAccount:getPlayer():getSuitWeapon();
            elseif (i == 2) then
                iItemId = pDNDAccount:getPlayer():getSuitBody();
            elseif (i == 4) then
                iItemId = pDNDAccount:getPlayer():getNecklaceId();
            elseif (i == 5) then
                iItemId = pDNDAccount:getPlayer():getSuitHead();
            end
            if (iItemId > 0) then
                local goods = g_lglobal:getOriginalGoodsById(iItemId);
                if (goods ~= nil) then
                    iQuilty = goods.quality;
                end
            end
            if (tNewEquiQ[i] > iQuilty) then
                self.tItemId[i] = tNewEquiItemId[i];
                self.tUniqId[i] = tNewUniqId[i];
            end
        end
    end

    if (g_lglobal.bIsShowHint == true) then
        return;
    end

    for i = 1, 6 do
        if (self.tItemId[i] > 0) then
            self.iIndex = i;
            g_lglobal.bIsShowHint = true;
            self:lAddEquiHint(self.tItemId[i], object, iType);
            break;
        end
    end
end
-- endregion
