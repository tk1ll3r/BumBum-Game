-- region LSceneGuildSelectHero.lua
-- Author : GS
-- Date   : 2015/8/7
LSceneGuildSelectHero = class("LSceneGuildSelectHero", function()
    return DNDScene:create();
end
);

local m = LSceneGuildSelectHero;
m.pUILayer = nil;
m.pItemTemplate = nil;  -- 外装列表中的ITEM
m.pItmeTemplatePet = nil; -- 宠物列表用的Item
m.pItemTemplateSpace = nil; -- 空
m.pPanTempLast = nil;
m.pPageView = nil;  -- 外装列表
m.pPageViewPet = nil; -- 宠物列表
m.pRightBtn = nil;
m.pLiftBtn = nil;
m.pFaceItemTemp = nil;  -- 选中外装的头像框
m.pFaceItemPetTemp = nil; -- 选择宠物的头像框
m.pFightPowerLabel = nil; -- 战力文本
m.pCaptainContainer = nil; -- 队长框

m.TAG_FIGHT_ITEM = -1;
m.NAME_ITEM_DI = 'imgWaidi';
m.MAX_ITEM_SELECT = 3;  -- 最多可以选择的外装数量
m.MAX_ITME_PET_SELECT = 3; -- 最多可以选择的宠物数量

m.iCurrSelectNum = 0;   -- 当前选中的外装数量
m.PagItemNum = 12;
m.iDataLen = 0; -- 外装数据长度
m.iPetDataLen = 0; -- 宠物数据长度
m.tData = { };  -- 外装数据
m.tPetData = { }; -- 宠物数据
m.isLoad = { }; --  是否加载外装
m.isLoadPet = { }; -- 是否加在宠物
m.tMsgUuid = { };
m.tPretendItems = { };   -- 出战外装ITEM    
m.tFightPetItems = { }; -- 出战宠物ITEM

m.tItems = { };         -- 外装列表ITEM，被点击过就记录下来
m.tPetItems = { };      -- 宠物item

m.tTab = { };
m.isLoadPretendUI = false;
m.isLoadPetUI = false;

m.tPretendItme = { };
m.tPetItme = { };

m.pPretendLockTem = nil;
m.pPetLockTem = nil;

m.tPetPos = { };

m.startPrentend = { };
m.startPetId = { };

m.mUuId = 0;

m.isSendData = false;-- 是否发送战队数据
m.isCloseSelf = false;


-- 新手相关
m.iTeachSetp = 0;
m.pTeachVector = nil;
m.pTeachItem = nil;

m.pSelectItem = nil;
m.pSelectItemIndex = 0;
m.pBuyPropLayer = nil;

-- 技能等级
m.iSkillOpenLeve = 2;

m.isUpata = false;

m.isCountFight = false;

m.iSwitchSetp = -1;
m.isSwitch = false;
m.isPvp = false

function LSceneGuildSelectHero:lInit()

    -- 购买道具成功
    self:AddNetEventListener(MAIN_TRATE, TRATE_BuyItemsOk)

    local pLNode = clscast(self, "CCNode");
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    return false;
end

function LSceneGuildSelectHero:lInitUI()
    self.iTeachStep = 0
    self.tTeachItemCache = { }
    self.isSwitch = false;
    self.iSwitchSetp = -1;

    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_Zhandui_Zhenxing.json");

    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end

    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    self.pLayout = pLayout
end

function LSceneGuildSelectHero:lOnEnter()
    self:lInitUI();
    self.pItemTemplate = self.pUILayer:getWidgetByName('item');
    self.pItmeTemplatePet = self.pUILayer:getWidgetByName('item2');
    self.pItemTemplateSpace = self.pUILayer:getWidgetByName('itemdi');
    self.pFaceItemPetTemp = self.pUILayer:getWidgetByName('Panel_pet');
    self.pFaceItemTemp = self.pUILayer:getWidgetByName('Panel_Touxiang');
    self.pFightPowerLabel = clscast(self.pUILayer:getWidgetByName('nlbZhanli'), 'LabelAtlas');
    self.pCaptainContainer = self.pUILayer:getWidgetByName('imgKuang02');
    self.pPretendLockTem = self.pUILayer:getWidgetByName('imgKuang_lock2');
    self.pPetLockTem = self.pUILayer:getWidgetByName('imgKuang_lock');

    local params = g_lglobal:getGotoSceneParams();
    if (params ~= nil) then
        if (params.taskId == 1) then
            self.isSendData = true;
        end

        if (params.paramC == 1) then
            self.isCloseSelf = true;
        end

        if (params.paramC == -102) then
            self.isCloseSelf = true
            self.iPvpType = params.paramA
            self.iRoomId = params.paramB
            self.isPvp = true
        else
            self.isPvp = false
        end
    end


    self:lTouchBtn();

    local cla = function()
        g_lglobal.pSysMessge:unsubscribe(self.mUuId);
        local run = function()
            g_lglobal.pSysMessge:unsubscribe(self.mUuId);

            local dressInfo = g_lglobal:getMyDressData();
            local callback = function()
                g_lglobal.pSysMessge:unsubscribe(self.mUuId);
                -- 校验一下是否初始化
                g_lglobal:initTeamHeroFight();
                self:lOnEnterSon();
                self:linitTabBtn();
                self:lInitMaxNum();
                self:lInitFightPet();
                self:lInitFightHeros();
                self:lTabCheck(0);

                -- 确定按钮
                if self.isSwitch == false then
                    self.pBtnOk:setTouchEnabled(true);
                    self.pBtnOk:setBright(true);
                end
            end

            if (dressInfo ~= nil) then
                callback();
            else
                -- 监听消息
                self.mUuId = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GETMYDRESSOK, callback);
                table.insert(self.tMsgUuid, self.mUuId);
            end
        end

        -- 监听消息
        self.mUuId = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_ALLBAGDATA, run);
        table.insert(self.tMsgUuid, self.mUuId);
        g_lglobal:getAccount():getBagData();
    end

    -- 监听消息
    self.mUuId = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GETPETDATA, cla);
    table.insert(self.tMsgUuid, self.mUuId);
    g_lglobal:getAccount():getPetData();
end

function LSceneGuildSelectHero:lOnExit()
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end

    -- 结束教学
    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION and g_lglobal:getOptionsTeachStep() == 2) then
        if self.iTeachSetp > 0 then
            self:lUpdateNewTeachSetp();
        end
    end

    -- 是否更新了战队
    if self.isUpata == true then
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_UPDATA_TEAMS);
    end

    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyItemsOk);

end

function LSceneGuildSelectHero:lTouchBtn()
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then

            local tTeamIds = { };

            if #self.tPretendItems > 0 then
                for i = 1, 3 do
                    if (i <= self.MAX_ITEM_SELECT) then
                        table.insert(tTeamIds, self.tPretendItems[i]:getTag());
                    else
                        table.insert(tTeamIds, -1);
                    end
                end
            else
                clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
                return;
            end

            local isHave = false;
            for k, v in pairs(tTeamIds) do
                if v >= 0 then
                    isHave = true;
                    break;
                end
            end

            if (isHave == false) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_SELECT_HERO"));
                return;
            end;

            self:lCheckPetDataAndPretendData();
            self:lSetBodyBDYId();
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_CHOOSEDRESSCLOSE);
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end

    local onBtnOk = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            -- 引导
            if (self:needGuide() == true) then
                self:nextGuide();
            end

            if self:lIsSwitchHero(3, 0) == false then
                return;
            end

            if self.isSwitch == true then
                self:lUpdateSwitchTeachSetp();
            end

            local tTeamIds = { };

            for i = 1, 3 do
                if (i <= self.MAX_ITEM_SELECT) then
                    table.insert(tTeamIds, self.tPretendItems[i]:getTag());
                else
                    table.insert(tTeamIds, -1);
                end
            end

            local isHave = false;
            for k, v in pairs(tTeamIds) do
                if v >= 0 then
                    isHave = true;
                    break;
                end
            end

            if (isHave == false) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_SELECT_HERO"));
                return;
            end;

            self:lSetBodyBDYId();

            local layer = nil;
            local iType = 0;
            iType, layer = self:lParentTypeAndParentClass();
            --            if (iType == 0) then
            --                cclog("err.....not lua run");
            --                clscast(self, "CCNode"):removeFromParentAndCleanup(true);
            --                return;
            --            end

            local run = function()
                if (iType == 1) then
                    layer:onChallengeClick(pSender);
                elseif (iType == 2) then
                    layer:intoRoom();
                elseif (iType == 3) then
                    -- 副本
                    layer:onSendCreateRoom(pSender);
                    self.isSendData = true;
                elseif (iType == 4) then
                    -- 试炼
                    pSender:setTag(self.trialPretenId);
                    layer:onSendChallenge(pSender);
                elseif (iType == 5) then
                    -- 召唤BOSS
                    if layer:isOpenCallPanel() then
                        self.isCloseSelf = true;
                        layer:onSendCallMyBoss(pSender);
                        -- 自己的
                    else
                        layer:onSendFightOtherBoss(pSender);
                        -- 助战好友
                    end
                end

                -- 回调c++
                g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_INTOBATTLE);
            end
            pSender:setTouchEnabled(false);
            pSender:setBright(false);

            if self.isPvp == true then
                local params = clscast(g_lglobal.pSysMessge, 'DNDSysMessage'):getParamsTpl()
                params.iParamA = self.iPvpType
                params.iParamB = self.iRoomId
                g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SELECT_HERO, params)
            else
                run();
            end

            if (self.isSendData == true) then
                self:lCheckPetDataAndPretendData()
            end

            if (self.isCloseSelf == true) then
                clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
            end
        end
    end

    -- 关闭按钮
    local btnClose = self.pUILayer:getWidgetByName("btnClose");
    btnClose:addTouchEventListener(onBtnClose);
    -- 确定按钮
    self.pBtnOk = self.pUILayer:getWidgetByName('btnQueding');
    self.pBtnOk:addTouchEventListener(onBtnOk);
    self.pBtnOk:setTouchEnabled(false);
    self.pBtnOk:setBright(false);
end

function LSceneGuildSelectHero:lCheckPetDataAndPretendData()
    local tPretend = g_lglobal:lGetGuildFightTeamIds();

    local isSendPretend = false;
    local isSendPet = false;

    if #self.startPrentend > 0 then
        for k, v in pairs(tPretend) do
            if (v ~= self.startPrentend[k]) then
                isSendPretend = true;
                break;
            end
        end
    end

    local tPos = self.tPetPos;
    if (#self.startPetId > 0) then
        for k, v in pairs(tPos) do
            if (v ~= self.startPetId[k]) then
                isSendPet = true;
                break;
            end
        end
    end

    if isSendPet == true or isSendPretend == true then
        local pData = LNetPetUpdataPetFight.new();
        lSend(pData, self, false);
        self.isUpata = true;
    end
end

-- 更新战队id
function LSceneGuildSelectHero:lRefFightHero()
    local tIds = { };

    if (#self.tPretendItems ~= self.MAX_ITEM_SELECT) then return; end

    for i = 1, 3 do
        if (i <= self.MAX_ITEM_SELECT) then
            table.insert(tIds, self.tPretendItems[i]:getTag());
        else
            table.insert(tIds, -1);
        end
    end
    g_lglobal:lSetGuildFightTeamIds(tIds);
end

-- 更新宠物位置
function LSceneGuildSelectHero:lRefFightPet(petUUid, pos)
    g_lglobal:getAccount():refPetPosByUuidAndPos(petUUid, pos - 1);
end

function LSceneGuildSelectHero:linitTabBtn()
    for i = 0, 1 do
        local str = 'chbHero' .. i;
        local node = self.pUILayer:getWidgetByName(str);
        node = clscast(node, 'CheckBox');
        node:setTag(i);
        node:addEventListenerCheckBox(self:lOnCheckBox());
        table.insert(self.tTab, node);
        if (i == 0) then
            node:setSelectedState(true);
        else
            if (g_lglobal:getAccount():getPlayer():getPlayerCurLevel() < g_lglobal.tConfig.limitPetLevel) then
                local pLockImag = node:getChildByName('Image_sou');
                pLockImag:setVisible(true);
            end
        end
    end

    for i = 0, 2 do
        local str1 = 'imgKuang0' .. i;
        local str2 = 'imgKuang1' .. i;
        local node1 = self.pUILayer:getWidgetByName(str1);
        local node2 = self.pUILayer:getWidgetByName(str2);
        table.insert(self.tPretendItme, node1);
        table.insert(self.tPetItme, node2);
    end
end

function LSceneGuildSelectHero:lOnCheckBox()
    return function(pSend, iType)
        if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
            clscast(pSend, 'CheckBox'):setSelectedState(true);
            return;
        end

        if (pSend:getTag() ~= 0) then
            if (g_lglobal:getAccount():getPlayer():getPlayerCurLevel() < g_lglobal.tConfig.limitPetLevel) then
                local str = string.format(g_lglobal:getClientText("E_PET_NEED_LEVEL"), g_lglobal.tConfig.limitPetLevel);
                DNDUiHelper:showMessage(str);
                clscast(pSend, 'CheckBox'):setSelectedState(false);
                return;
            end
        end

        for k, v in pairs(self.tTab) do
            local node = clscast(v, 'CheckBox');
            local fntA = _.getLabelBMFontByName(node, 'imgHero');
            local fntB = _.getLabelBMFontByName(node, 'imgHero2');
            if node:getTag() == pSend:getTag() then
                fntB:setVisible(false);
                fntA:setVisible(true);
                node:setSelectedState(true);
            else
                fntB:setVisible(true);
                fntA:setVisible(false);
                node:setSelectedState(false);
            end
        end

        self:lTabCheck(pSend:getTag());
    end
end

function LSceneGuildSelectHero:lTabCheck(iType)
    if iType == 0 then
        self:lLoadPagHero();
    else
        self:lLoadPagPetUI();
    end
    self:lTabItem(iType);
end

function LSceneGuildSelectHero:lOnItemClickPet(pItemView, petUUId)

    -- 选中状态
    local pImage = pItemView:getChildByName(self.NAME_ITEM_DI);
    local pImgGou = pImage:getChildByName('imgGou');

    if pImgGou:isVisible() == false then
        if self:lIsPetMaxSelectd() == false then
            local itemId = self:lGetPetItemIdByUuId(petUUId);
            local goods = g_lglobal:getOriginalGoodsById(itemId);
            local icon = goods.icon;
            for k, v in pairs(self.tPetPos) do
                if v > 0 then
                    itemId = self:lGetPetItemIdByUuId(v);
                    goods = g_lglobal:getOriginalGoodsById(itemId);
                    if (icon == goods.icon) then
                        DNDUiHelper:showMessage(g_lglobal:getClientText("E_PET_NOT_CZ"));
                        return;
                    end
                end
            end
        end
    end

    if pImgGou:isVisible() == true then
        DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_CLICK_BTN, 0);
        pImgGou:setVisible(false);
    else
        if self:lIsPetMaxSelectd() == true then return end;
        DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_CLICK_BTN, 0);
        pImgGou:setVisible(true);
        -- 被选中后反馈一下
        local ainmation = DNDAnimation:create(clscast(pImage, 'CCNode'));
        ainmation:scaleByAndReverse(nil, 0.05, 1.06);
    end

    self:lUpdataFightPet(petUUId, pImgGou:isVisible(), nil);
end

function LSceneGuildSelectHero:lOnItemClickHandler(pItemView, pretendId)
    -- 引导相关代码
    --    if (self:needGuide()) then
    --        -- 引导时，必需按引导提示操作
    --        if (self.tTeachItemCache[1] ~= nil) then
    --            if (self.tTeachItemCache[1]:getTag() == pItemView:getTag()) then
    --                self:nextGuide();
    --            else
    --                return
    --            end
    --        end
    --    end

    if self:lIsSwitchHero(2, pretendId) == false then
        return;
    end

    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION and g_lglobal:getOptionsTeachStep() == 2) then
        if self.iTeachSetp > 0 then
            self:lUpdateNewTeachSetp();
        end
    end

    -- 选中状态
    local pImage = pItemView:getChildByName(self.NAME_ITEM_DI);
    local pImgGou = pImage:getChildByName('imgGou');
    if pImgGou:isVisible() == true then
        DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_CLICK_BTN, 0);
        pImgGou:setVisible(false);
    else

        if self:lIsMaxSelected() == true then return end;
        DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_CLICK_BTN, 0);
        pImgGou:setVisible(true);
        -- 被选中后反馈一下
        local ainmation = DNDAnimation:create(clscast(pImage, 'CCNode'));
        ainmation:scaleByAndReverse(nil, 0.05, 1.06);
    end
    self:lUpdateFightItem(pretendId, pImgGou:isVisible(), nil);
end

-- 判断是否选择达到上限
function LSceneGuildSelectHero:lIsMaxSelected()
    local iCount = 0;
    local len = #self.tPretendItems;
    for i = 1, len do
        if self.tPretendItems[i]:getTag() >= 0 then iCount = iCount + 1 end
    end
    return iCount >= self.MAX_ITEM_SELECT;
end

function LSceneGuildSelectHero:lIsPetMaxSelectd()
    local iCount = 0;
    local len = #self.tFightPetItems;
    for i = 1, len do
        if self.tFightPetItems[i]:getTag() > 0 then iCount = iCount + 1 end
    end
    return iCount >= self.MAX_ITME_PET_SELECT;
end

-- 判断是否已经添加了外装
function LSceneGuildSelectHero:lHasPretendId(pretendId)
    local len = #self.tPretendItems;
    for i = 1, len do
        if pretendId == self.tPretendItems[i]:getTag() then return true end
    end
    return false;
end
------------------------------------------ STA选中的外装 --------------------------------------
-- 初始化出战英雄
function LSceneGuildSelectHero:lInitFightHeros()
    local tTeamIds = g_lglobal:lGetGuildFightTeamIds();
    self.startPrentend = tTeamIds;
    local pItem = nil;
    local pImgCaptain = nil;
    -- 队长标签
    for i = 1, 3 do
        if (i <= self.MAX_ITEM_SELECT) then
            pItem = self:lCreateFightItem(i);
            table.insert(self.tPretendItems, pItem);
            -- 初始显示已选择的外装
            local pretendId = tonumber(tTeamIds[i]);
            if nil ~= pretendId and pretendId >= 0 then
                self:lUpdateFightItem(pretendId, true, i);
            else
                if (self.tFightPetItems[i]) then
                    self:lIsBright(self.tFightPetItems[i], false);
                end
            end
        else
            pItem = clscast(self.pPretendLockTem:clone(), 'CCNode');
            pItem:setPosition(CCPoint(0, 0));
            local pLevelTxt = _.getLabelBMFontByName(pItem, 'kaiqi');
            local str = string.format(g_lglobal:getClientText("E_BOSS_MAP_OPEN_LEVEL"), g_lglobal.tConfig.tPretendLimeLevel[i]);
            pLevelTxt:setText(str);
            if (self.tFightPetItems[i]) then
                self:lIsBright(self.tFightPetItems[i], false);
            end
        end
        local node = clscast(self.tPretendItme[i], 'CCNode');
        node:addChild(pItem);
    end
end

-- 初始化出战宠物
function LSceneGuildSelectHero:lInitFightPet()
    self.tPetData = self:lGetPetData();
    local tTeamIds = self.tPetPos;
    self.startPetId = { };
    for k, v in pairs(tTeamIds) do
        table.insert(self.startPetId, v);
    end
    local pItem = nil;
    local pImgCaptain = nil;
    for i = 1, 3 do
        if (i <= self.MAX_ITME_PET_SELECT) then
            pItem = self:lCreateFightItemPet(i);
            table.insert(self.tFightPetItems, pItem);
            -- 初始显示宠物
            if (tTeamIds[i] > 0) then
                self:lUpdataFightPet(tTeamIds[i], true, i);
            end
        else
            pItem = clscast(self.pPetLockTem:clone(), 'CCNode');
            pItem:setPosition(CCPoint(0, 0));
            local pLevelTxt = _.getLabelBMFontByName(pItem, 'kaiqi');
            local str = string.format(g_lglobal:getClientText("E_BOSS_MAP_OPEN_LEVEL"), g_lglobal.tConfig.tPetLimeLevel[i]);
            pLevelTxt:setText(str);
        end
        local node = clscast(self.tPetItme[i], 'CCNode');
        node:addChild(pItem);
    end
end

-- 初始化最大值
function LSceneGuildSelectHero:lInitMaxNum()
    local playerLevel = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();
    local n = 0;
    for k, v in pairs(g_lglobal.tConfig.tPetLimeLevel) do
        if (playerLevel >= v) then
            n = n + 1;
        end
    end
    self.MAX_ITEM_SELECT = n;
    n = 0;
    for k, v in pairs(g_lglobal.tConfig.tPretendLimeLevel) do
        if (playerLevel >= v) then
            n = n + 1;
        end
    end
    self.MAX_ITME_PET_SELECT = n;
end

function LSceneGuildSelectHero:lCreateFightItem(index)

    local pItem = self.pFaceItemTemp:clone();
    pItem:setTag(self.TAG_FIGHT_ITEM);

    -- 点击item回调
    local onClickItem = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        if self:lIsSwitchHero(1, pItem:getTag()) == false then
            return;
        end

        DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_CLICK_BTN, 0);
        self:lUpdateFightItem(pItem:getTag(), false, nil);
    end

    pItem:setVisible(false);
    pImgCaptain = pItem:getChildByName('imgDuizhang');
    pImgCaptain:setVisible(index == 1);
    pItem:getChildByName('imgStar0'):setVisible(false);
    pItem:setPosition(CCPoint(0, 0));
    pItem:setTouchEnabled(false);

    if (self:needGuide() == false) or(self:lIsSwitch() == true) then
        pItem:addTouchEventListener(onClickItem);
    end

    return pItem;
end

function LSceneGuildSelectHero:lCreateFightItemPet(index)
    local pItem = self.pFaceItemPetTemp:clone();
    pItem:setTag(self.TAG_FIGHT_ITEM);
    -- 点击item回调
    local onClickItem = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_CLICK_BTN, 0);
        self:lUpdataFightPet(pItem:getTag(), false, nil);
    end

    pItem:setVisible(false);
    pItem:setPosition(CCPoint(0, 0));
    pItem:setTouchEnabled(false);
    pItem:addTouchEventListener(onClickItem);
    return pItem;
end

function LSceneGuildSelectHero:lRefFightItem()
    local tTeamIds = g_lglobal:lGetGuildFightTeamIds();
    for k, v in pairs(tTeamIds) do
        -- 外装列表显示处理
        local lenList = #self.tItems;
        for n = 1, lenList do
            local pListItem = self.tItems[n];
            if pListItem:getTag() == v then
                -- 选中状态更新
                local pImage = pListItem:getChildByName(self.NAME_ITEM_DI);
                local pImgGou = pImage:getChildByName('imgGou');
                pImgGou:setVisible(true);
            end
        end
    end
end

function LSceneGuildSelectHero:lRefFightPetItem()
    local tTeamIds = self.tPetPos;
    for k, v in pairs(tTeamIds) do
        -- 外装列表显示处理
        local lenList = #self.tPetItems;
        for n = 1, lenList do
            local pListItem = self.tPetItems[n];
            if pListItem:getTag() == v then
                -- 选中状态更新
                local pImage = pListItem:getChildByName(self.NAME_ITEM_DI);
                local pImgGou = pImage:getChildByName('imgGou');
                pImgGou:setVisible(true);
            end
        end
    end
end

function LSceneGuildSelectHero:lUpdataFightPet(petUUid, isSelect, position)

    local data = self:lGetPetDataByUuid(petUUid);

    if (data == nil) then return; end

    local pItem = nil;
    local pos = 1;

    if (position == nil) then
        local lenItems = #self.tFightPetItems;
        for i = 1, lenItems do
            pItem = self.tFightPetItems[i];
            pos = i;
            -- 找一个空位置
            if isSelect == true and pItem:getTag() == self.TAG_FIGHT_ITEM then
                break;
                -- 找指定的位置
            elseif isSelect == false and pItem:getTag() == petUUid then
                break;
            end
        end
    else
        pos = position;
        pItem = self.tFightPetItems[position];
    end
    if isSelect == false then
        self:lRefFightPet(petUUid, 0);
        self.tPetPos[pos] = -1;
        --        local pData = LNetPetPlayd.new()
        --        pData.iPetId = petUUid;
        --        pData.iActionType = 1;
        --        pData.iSlotIndex = 0;
        --        lSend(pData, self, false);
    else
        if (self.tPetPos[pos] ~= petUUid) then
            self.tPetPos[pos] = petUUid;
            self:lRefFightPet(petUUid, pos);
            --            local pData = LNetPetPlayd.new()
            --            pData.iPetId = petUUid;
            --            pData.iActionType = 0;
            --            pData.iSlotIndex = pos;
            --            lSend(pData, self, false);
        end
    end

    -- 显示相关数据信息
    if nil ~= pItem then
        if true == isSelect then
            pItem:setTag(petUUid);
            pItem:setVisible(true);

            -- 头像
            local pIcon = _.getImageViewByName(pItem, 'imgCWlock');
            pIcon:loadTexture(UI_PATH_EQUIP .. data.icon);
            if (isSelect == true) then
                if (self.tPretendItems[pos]) then
                    if (self.tPretendItems[pos]:getTag() == self.TAG_FIGHT_ITEM) then
                        DNDUiHelper:addColorGray(clscast(pIcon, "ImageView"):getVirtualRenderer());
                    end
                end
            end

            -- 等级
            local pLevel = _.getLabelAtlasByName(pItem, 'nlbCWdengji');
            pLevel:setStringValue(data.level);

            -- 星星
            local imagStar = _.getImageViewByName(pItem, 'imgStarBg');
            imagStar:setPosition(CCPoint(-3, -43));

            -- 交互
            local ainmation = DNDAnimation:create(clscast(pItem, 'CCNode'));
            ainmation:easebackout();

            -- 框
            local pKuang = _.getImageViewByName(pItem, 'imgPetkuang');
            self:lSetPetItemBorderColor(pKuang, data.star);

            local width = 0;
            for i = 1, 5 do
                local str = 'imgXing' .. i;
                local node = imagStar:getChildByName(str);
                if (width == 0) then
                    width = node:getSize().width;
                end
                if (i > data.star) then
                    node:setVisible(false);
                else
                    node:setVisible(true);
                end
            end
            local x =(5 - data.star) * width * 0.5;
            imagStar:setPositionX(imagStar:getPositionX() + x);
        else
            pItem:setTag(self.TAG_FIGHT_ITEM);
            pItem:setVisible(false);
        end

        -- 外装列表显示处理
        local lenList = #self.tPetItems;
        for n = 1, lenList do
            local pListItem = self.tPetItems[n];
            if pListItem:getTag() == petUUid then
                -- 选中状态更新
                local pImage = pListItem:getChildByName(self.NAME_ITEM_DI);
                local pImgGou = pImage:getChildByName('imgGou');
                pImgGou:setVisible(isSelect);
                break
            end
        end

        -- 开启或关闭点击事件
        pItem:setTouchEnabled(isSelect);
        -- 战力更新
        self:lUpdateFightPower();
    end
end

function LSceneGuildSelectHero:lIsBright(pItem, isBright)

    -- 头像
    local pIcon = _.getImageViewByName(pItem, 'imgCWlock');
    -- 框
    local pKuang = _.getImageViewByName(pItem, 'imgPetkuang');


    if isBright == false then
        DNDUiHelper:addColorGray(clscast(pIcon, "ImageView"):getVirtualRenderer());
        DNDUiHelper:addColorGray(clscast(pKuang, "ImageView"):getVirtualRenderer());
    else
        DNDUiHelper:removeColorGray(clscast(pIcon, "ImageView"):getVirtualRenderer());
        DNDUiHelper:removeColorGray(clscast(pKuang, "ImageView"):getVirtualRenderer());
    end
    -- 星
    for i = 1, 5 do
        local str = 'imgXing' .. i;
        local node = _.getImageViewByName(pItem, str);
        if (isBright == false) then
            DNDUiHelper:addColorGray(clscast(node, "ImageView"):getVirtualRenderer());
        else
            DNDUiHelper:removeColorGray(clscast(node, "ImageView"):getVirtualRenderer());
        end
    end
end


function LSceneGuildSelectHero:lUpdateFightItem2(pretendId, isSelect, position)
    local pItem = nil;
    local pos = 1;
    if (position == nil) then
        local lenItems = #self.tPretendItems;
        for i = 1, lenItems do
            pos = i;
            pItem = self.tPretendItems[i];
            -- 找一个空位置
            if isSelect == true and pItem:getTag() == self.TAG_FIGHT_ITEM then
                break;
                -- 找指定的位置
            elseif isSelect == false and pItem:getTag() == pretendId then
                break;
            end
        end
    else
        pos = position;
        pItem = self.tPretendItems[position];
    end

    if (self.tFightPetItems[pos]) then
        self:lIsBright(self.tFightPetItems[pos], isSelect);
    end

    -- 显示相关数据信息
    if nil ~= pItem then
        -- 头像框容器
        local pIconContainer = pItem:getChildByName('imgTouxiang');
        pIconContainer:removeAllNodes();
        -- 星星容器
        local pStarContainer = pItem:getChildByName('imgXingdi');
        pStarContainer:removeAllChildren();
        pStarContainer:setVisible(false);
        pStarContainer:removeAllNodes();

        if true == isSelect then
            pItem:setTag(pretendId);
            pItem:setVisible(true);

            -- 头像
            local pPlayer = g_lglobal:getAccount():getPlayer();
            local avatarPath = g_lglobal:getAvatarFileNameById(pPlayer:getSuitHead(), pPlayer:getJobType())
            clscast(pIconContainer, 'ImageView'):loadTexture(avatarPath)

            -- 交互
            local ainmation = DNDAnimation:create(clscast(pItem, 'CCNode'));
            ainmation:easebackout();

            -- 外装等级
            local pImgLevel = _.getImageViewByName(pItem, 'imgDengjidi');
            _.getLabelAtlasByName(pImgLevel, 'nlbDengji'):setStringValue(g_lglobal:getAccount():getPlayer():getPlayerCurLevel());

            -- 星星
            local starNode = pItem:getChildByName('imgStar0');
            starNode:setVisible(false);

            -- 战斗力
            local pZhanDou = _.getImageViewByName(pItem, 'imgZhanli');
            pZhanDou:setVisible(true);
            local pZL = _.getLabelAtlasByName(pZhanDou, 'nlbZhanli');
            pZL:setStringValue(g_lglobal:getAccount():getPlayer():getPlayerFighting());
        else
            pItem:setTag(self.TAG_FIGHT_ITEM);
            pItem:setVisible(false);
        end

        -- 外装列表显示处理
        local lenList = #self.tItems;
        for n = 1, lenList do
            local pListItem = self.tItems[n];
            if pListItem:getTag() == pretendId then
                -- 选中状态更新
                local pImage = pListItem:getChildByName(self.NAME_ITEM_DI);
                local pImgGou = pImage:getChildByName('imgGou');
                pImgGou:setVisible(isSelect);
                break
            end
        end

        -- 开启或关闭点击事件
        pItem:setTouchEnabled(isSelect);
        -- 更新战队
        self:lRefFightHero();
        -- 战力更新
        self:lUpdateFightPower();
    end
end

function LSceneGuildSelectHero:lUpdateFightItem(pretendId, isSelect, position)
    if (pretendId == 0) then
        self:lUpdateFightItem2(pretendId, isSelect, position);
        return;
    end
    -- 如果选择的外装已经存在，就不作处理
    if isSelect and self:lHasPretendId(pretendId) == true then return end

    local goods = g_lglobal:getOriginalGoodsById(pretendId);
    if (goods == nil) then return; end

    local pItem = nil;
    local pos = 1;
    if (position == nil) then
        local lenItems = #self.tPretendItems;
        for i = 1, lenItems do
            pos = i;
            pItem = self.tPretendItems[i];
            -- 找一个空位置
            if isSelect == true and pItem:getTag() == self.TAG_FIGHT_ITEM then
                break;
                -- 找指定的位置
            elseif isSelect == false and pItem:getTag() == pretendId then
                break;
            end
        end
    else
        pos = position;
        pItem = self.tPretendItems[position];
    end

    if (self.tFightPetItems[pos]) then
        self:lIsBright(self.tFightPetItems[pos], isSelect);
    end

    -- 显示相关数据信息
    if nil ~= pItem then
        -- 头像框容器
        local pIconContainer = pItem:getChildByName('imgTouxiang');
        pIconContainer:removeAllNodes();
        -- 星星容器
        local pStarContainer = pItem:getChildByName('imgXingdi');
        pStarContainer:removeAllChildren();
        pStarContainer:setVisible(true);
        pStarContainer:removeAllNodes();

        if true == isSelect then
            pItem:setTag(pretendId);
            pItem:setVisible(true);

            -- 外装头像
            local pGoodIcon = DNDGoods:create(pretendId, false);
            pIconContainer:addNode(clscast(pGoodIcon, 'CCNode'));

            -- 交互
            local ainmation = DNDAnimation:create(clscast(pItem, 'CCNode'));
            ainmation:easebackout();

            -- 外装等级
            local dress = g_lglobal:getMyDressByItemId(pretendId);
            if (dress ~= nil) then
                local pImgLevel = _.getImageViewByName(pItem, 'imgDengjidi');
                _.getLabelAtlasByName(pImgLevel, 'nlbDengji'):setStringValue(dress.level);
            end

            -- 星星
            local starNode = pItem:getChildByName('imgStar0');
            starNode:setVisible(true);
            self:lRefStraNum(goods.id, pStarContainer, starNode);

            -- 战斗力
            local pZhanDou = _.getImageViewByName(pItem, 'imgZhanli');
            pZhanDou:setVisible(true);
            local pZL = _.getLabelAtlasByName(pZhanDou, 'nlbZhanli');
            local iFight = clscast(g_lglobal:getQuery(), 'DNDQuery'):lGetMyHeroFightById(dress.itemId);
            pZL:setStringValue(iFight);
        else
            pItem:setTag(self.TAG_FIGHT_ITEM);
            pItem:setVisible(false);
        end

        -- 外装列表显示处理
        local lenList = #self.tItems;
        for n = 1, lenList do
            local pListItem = self.tItems[n];
            if pListItem:getTag() == pretendId then
                -- 选中状态更新
                local pImage = pListItem:getChildByName(self.NAME_ITEM_DI);
                local pImgGou = pImage:getChildByName('imgGou');
                pImgGou:setVisible(isSelect);
                break
            end
        end

        -- 开启或关闭点击事件
        pItem:setTouchEnabled(isSelect);
        -- 更新战队
        self:lRefFightHero();
        -- 战力更新
        self:lUpdateFightPower();
    end
end

-- 更新显示战斗力
function LSceneGuildSelectHero:lUpdateFightPower()
    g_lglobal:checkTeamHeroFight(self.isCountFight);
    if self.isCountFight == false then
        self.isCountFight = true;
    end
    self.pFightPowerLabel:setStringValue(tostring(g_lglobal:getAccount():getPlayer():getFighting()));
end
------------------------------------------ END选中的外装 --------------------------------------

------------------------------------------ STA外装列表信息 --------------------------------------
function LSceneGuildSelectHero:lOnEnterSon()
    self.isLoad = { };
    self.tData = { };
    self.pPanTempLast = self.pUILayer:getWidgetByName('Panel_Page');
    self.pPageView = self.pUILayer:getWidgetByName('pagetView');
    self.pPageViewPet = self.pUILayer:getWidgetByName('pagetView2');
    local pItemTempLast = self.pUILayer:getWidgetByName('item');
    self.pPageView = clscast(self.pPageView, 'PageView');
    self.pPageViewPet = clscast(self.pPageViewPet, 'PageView');

    self.pRightBtn = self.pUILayer:getWidgetByName('btnZuojian');
    self.pLiftBtn = self.pUILayer:getWidgetByName('btnYoujian');

    -- 右转换回调
    local onRightBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if (self.pPageView:isEnabled() == true) then
                local page = clscast(self.pPageView, 'PageView'):getCurPageIndex() + 1;
                if (page >= self.iDataLen) then return; end
                clscast(self.pPageView, 'PageView'):scrollToPage(page);
            else
                local page = clscast(self.pPageViewPet, 'PageView'):getCurPageIndex() + 1;
                if (page >= self.iPetDataLen) then return; end
                clscast(self.pPageViewPet, 'PageView'):scrollToPage(page);
            end
        end
    end
    -- 左装回调
    local onLeftBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if (self.pPageView:isEnabled() == true) then
                local page = clscast(self.pPageView, 'PageView'):getCurPageIndex() -1;
                if (page < 0) then return; end
                clscast(self.pPageView, 'PageView'):scrollToPage(page);
            else
                local page = clscast(self.pPageViewPet, 'PageView'):getCurPageIndex() -1;
                if (page < 0) then return; end
                clscast(self.pPageViewPet, 'PageView'):scrollToPage(page);
            end
        end
    end

    self.pRightBtn:addTouchEventListener(onRightBtn);
    self.pLiftBtn:addTouchEventListener(onLeftBtn);

end

-- 判断其父类
function LSceneGuildSelectHero:lParentTypeAndParentClass()

    local sene = CCDirector:sharedDirector():getRunningScene();
    local layer;
    local secenTag = sene:getTag();
    if (secenTag == g_lglobal.SCENEID_PVE) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_PVE), "DNDScenePVESelectMap");
        return 1, layer;
    elseif (secenTag == g_lglobal.SCENEID_PVP) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_PVP), "DNDSceneHall");
        return 2, layer;
        -- 副本 3
    elseif (secenTag == g_lglobal.SCENEID_COPY) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_COPY), "DNDSceneSelectBossmap");
        return 3, layer;
        -- 试炼 4
    elseif (secenTag == g_lglobal.SCENEID_EXERCISE) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_EXERCISE), "DNDSceneExercise");
        return 4, layer;
        -- 召唤BOSS 5
    elseif (secenTag == g_lglobal.SCENEID_PKBOSS) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_PKBOSS), "DNDScenePKBoss");
        return 5, layer;
    else
        local params = g_lglobal:getGotoSceneParams();
        if (params == nil) then return; end
        if (params.paramA == g_lglobal.SCENEID_COPY) then
            layer = clscast(clscast(sene, "CCNode"):getChildren():objectAtIndex(0), "DNDSceneSelectBossmap");
            return 3, layer;
        end
    end

    return 0, nil;
end


-- 加载外装
function LSceneGuildSelectHero:lLoadPagHero()

    self.pPageView:setEnabled(true);
    self.pPageViewPet:setEnabled(false);
    self.pPageView:setScale(1);
    self.pPageViewPet:setScale(0);

    if self.isLoadPretendUI == false then
        self.tData = self:lFindBDYData();
        local len = #self.tData;
        self.iDataLen = len;
        if (len == 0) then return; end
        local pageCount = math.ceil(len / self.PagItemNum);
        if pageCount > 0 and self:lIsSwitch() == true then
            pageCount = 1;
        end

        for i = 1, pageCount do
            local node = self.pPanTempLast:clone();
            node:setTag(999);
            self.pPageView:addPage(clscast(node, 'Layout'));
            table.insert(self.isLoad, false);
        end

        -- 当前页
        local nowPage = 1;

        local onEquipPageChange = function(pSend, iType)
            if (iType ~= PAGEVIEW_EVENT_TURNING) then return; end;
            local pageView = clscast(self.pPageView, 'PageView')
            local couPageIndex = pageView:getCurPageIndex();
            if (couPageIndex ~= self.iPage) then
                self:lLoadPageA(couPageIndex + 1, 0);
                self:lIsShowBtn(couPageIndex, 0);
            end
            if (couPageIndex ~= 0 and self:needGuide()) then
                pageView:moveToPage(0)
            end
        end
        clscast(self.pPageView, 'PageView'):addEventListenerPageView(onEquipPageChange);

        self:lLoadPageAnima(nowPage);

        clscast(self.pPageView, 'PageView'):moveToPage(nowPage - 1);
        self.isLoadPretendUI = true;
        self.pPageViewPet:setEnabled(false);
    else
        local pageView = clscast(self.pPageView, 'PageView')
        local couPageIndex = pageView:getCurPageIndex();
        self:lIsShowBtn(couPageIndex, 0);
    end
end

-- 加载宠物
function LSceneGuildSelectHero:lLoadPagPetUI()

    self.pPageView:setEnabled(false);
    self.pPageViewPet:setEnabled(true);
    self.pPageView:setScale(0);
    self.pPageViewPet:setScale(1);

    if self.isLoadPetUI == false then
        local len = #self.tPetData;
        self.iPetDataLen = len;
        if (len <= 0) then len = 1; end
        local pageCount = math.ceil(len / self.PagItemNum);


        for i = 1, pageCount do
            local node = self.pPanTempLast:clone();
            node:setTag(999);
            self.pPageViewPet:addPage(clscast(node, 'Layout'));
            table.insert(self.isLoadPet, false);
        end

        -- 当前页
        local nowPage = 1;

        local onEquipPageChange = function(pSend, iType)
            if (iType ~= PAGEVIEW_EVENT_TURNING) then return; end;
            local pageView = clscast(self.pPageViewPet, 'PageView')
            local couPageIndex = pageView:getCurPageIndex();
            if (couPageIndex ~= self.iPage) then
                self:lLoadPageA(couPageIndex + 1, 1);
                self:lIsShowBtn(couPageIndex, 1);
            end
            if (couPageIndex ~= 0 and self:needGuide()) then
                pageView:moveToPage(0)
            end
        end
        clscast(self.pPageViewPet, 'PageView'):addEventListenerPageView(onEquipPageChange);
        self.isLoadPetUI = true;
        clscast(self.pPageViewPet, 'PageView'):moveToPage(nowPage - 1);
    else
        local pageView = clscast(self.pPageViewPet, 'PageView')
        local couPageIndex = pageView:getCurPageIndex();
        self:lIsShowBtn(couPageIndex, 1);
    end
end

function LSceneGuildSelectHero:lLoadPageAnima(page)
    self.isLoad[page] = true;
    local needGuide = self:needGuide()
    local run = function()
        local pageLayer = clscast(self.pPageView:getPage(page - 1), 'Layout');
        local x = 126;
        local y = 192;

        local n =(page - 1) * self.PagItemNum + 1;
        local len = n + self.PagItemNum - 1;
        local length = self.iDataLen;
        --        if (len > length) then
        --            len = length;
        --        end

        local k = 1;
        for i = n, len do
            local item = nil;
            if (i > length) then
                item = self:lCreateSpace(self.tPetData[i]);
            else
                item = self:lCreateItem(self.tData[i], i);
            end
            pageLayer:addChild(item);
            item = clscast(item, 'CCNode');
            local a = k % 2;
            local b = math.ceil(k / 2);
            if (k == 1) or(k == 4) or(k == 5) or(k == 8) or(k == 9) or(k == 12) then
                self:lPlayAnima(item, false);
            else
                self:lPlayAnima(item, true);
            end
            item:setPosition(CCPoint(x *(b - 1) + 2, y * a - 4));
            k = k + 1;
            -- 引导
            -- 缓存已经开启的前三个

            local isbuy = self.tData[i].isBuy
            local len = table.length(self.tTeachItemCache)
            if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION and g_lglobal:getOptionsTeachStep() == 2) then
                if (page == 1 and isbuy == true and len <= 3) then
                    table.insert(self.tTeachItemCache, item)
                end
            end
        end

    end

    run();
    self:lCheckHasSwich();

    if (needGuide == true) then
        self:nextGuide();
    end
    self:lCheckHasNewTeach();


end

function LSceneGuildSelectHero:lPlayAnima(item, isDelay)
    item:setVisible(false);
    local run = function()
        local ainmation = DNDAnimation:create(clscast(item:getChildByName(self.NAME_ITEM_DI), 'CCNode'));
        item:setVisible(true);
        ainmation:easebackout();
    end

    local pDelayTime = nil;
    if (isDelay == true) then
        pDelayTime = CCDelayTime:create(0.25);
        local pCallFunc = CCCallFunc:create(run);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
    else
        run();
    end
end

function LSceneGuildSelectHero:lLoadPageA(page, iType)

    if (iType == 0) then
        if (self.isLoad[page] == false) then
            self:lLoadPageB(page);
        end

        if (self.isLoad[page + 1] == false) then
            self:lLoadPageB(page + 1);
        end

        if (self.isLoad[page - 1] == false) then
            self:lLoadPageB(page - 1);
        end
    else
        if (self.isLoadPet[page] == false) then
            self:lLoadPagePet(page);
        end

        if (self.isLoadPet[page + 1] == false) then
            self:lLoadPagePet(page + 1);
        end

        if (self.isLoadPet[page - 1] == false) then
            self:lLoadPagePet(page - 1);
        end
    end

end

function LSceneGuildSelectHero:lLoadPagePet(page)
    self.isLoadPet[page] = true;
    local run = function()
        local pageLayer = clscast(self.pPageViewPet:getPage(page - 1), 'Layout');
        if (pageLayer == nil) then
            return
        end
        local x = 126;
        local y = 192;

        local n =(page - 1) * self.PagItemNum + 1;
        local len = n + self.PagItemNum - 1;
        local length = self.iPetDataLen;
        --        if (len > length) then
        --            len = length;
        --        end

        local k = 1;
        for i = n, len do
            local item = nil;
            if (i > length) then
                item = self:lCreateSpace(self.tPetData[i]);
            else
                item = self:lCreateItemPet(self.tPetData[i]);
            end
            _.addChild(pageLayer, item)
            item = clscast(item, 'CCNode');
            local a = k % 2;
            local b = math.ceil(k / 2);
            item:setPosition(CCPoint(x *(b - 1) + 2, y * a - 4));
            k = k + 1;
        end
        self:lRefFightPetItem();

    end
    local pDelayTime = CCDelayTime:create(0.25);
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end


function LSceneGuildSelectHero:lLoadPageB(page)
    self.isLoad[page] = true;
    local run = function()
        local pageLayer = clscast(self.pPageView:getPage(page - 1), 'Layout');
        if (pageLayer == nil) then
            return
        end
        local x = 126;
        local y = 192;

        local n =(page - 1) * self.PagItemNum + 1;
        local len = n + self.PagItemNum - 1;
        local length = self.iDataLen;
        --        if (len > length) then
        --            len = length;
        --        end

        local k = 1;
        for i = n, len do
            local item = nil;
            if (i > length) then
                item = self:lCreateSpace(self.tPetData[i]);
            else
                item = self:lCreateItem(self.tData[i], i);
            end
            _.addChild(pageLayer, item)
            item = clscast(item, 'CCNode');
            local a = k % 2;
            local b = math.ceil(k / 2);
            item:setPosition(CCPoint(x *(b - 1) + 2, y * a - 4));
            k = k + 1;
        end
        self:lRefFightItem();
    end

    local pDelayTime = CCDelayTime:create(0.55);
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end


function LSceneGuildSelectHero:lIsShowBtn(page, iType)

    if (page == 0) then
        self.pLiftBtn:setEnabled(false);
    else
        self.pLiftBtn:setEnabled(true);
    end
    if (iType == 0) then
        local len = math.ceil(self.iDataLen / self.PagItemNum) -1;
        if (page >= len) then
            self.pRightBtn:setEnabled(false);
        else
            self.pRightBtn:setEnabled(true);
        end
    else
        local len = math.ceil(self.iPetDataLen / self.PagItemNum) -1;
        if (page >= len) then
            self.pRightBtn:setEnabled(false);
        else
            self.pRightBtn:setEnabled(true);
        end
    end
end

function LSceneGuildSelectHero:lCreateSpace()
    local item = self.pItemTemplateSpace:clone();
    item:setScale(0.85);
    return item;
end

function LSceneGuildSelectHero:lCreateItemPet(tData)
    local item = self.pItmeTemplatePet:clone();
    table.insert(self.tPetItems, item);
    -- 设置tag,用于查找相应的item
    item:setTag(tData.uuId);
    item:setScale(0.85);
    local pImage = item:getChildByName(self.NAME_ITEM_DI);
    local pGou = pImage:getChildByName('imgGou');
    pGou:setVisible(false);
    -- 宠物框
    local kuang = _.getImageViewByName(item, 'imgPetkuang');
    self:lSetPetItemBorderColor(kuang, tData.star);
    local imagStar = _.getImageViewByName(item, 'imgStarBg');

    -- 头像
    local pIcon = _.getImageViewByName(pImage, 'imgWaix');
    pIcon:loadTexture(UI_PATH_EQUIP .. tData.icon);

    -- 助战
    local pZZ = _.getImageViewByName(item, 'imgDuizhang');
    pZZ:setVisible(false);

    local width = 0;
    for i = 1, 5 do
        local str = 'imgXing' .. i;
        local node = imagStar:getChildByName(str);
        if (width == 0) then
            width = node:getSize().width;
        end
        if (i > tData.star) then
            node:setVisible(false);
        else
            node:setVisible(true);
        end
    end
    local x =(5 - tData.star) * width * 0.5;
    imagStar:setPositionX(imagStar:getPositionX() + x);
    local levle = _.getLabelAtlasByName(kuang, 'nlbCWdengji');
    if (tData.position > 2) then
        item:setTouchEnabled(false);
        DNDUiHelper:addColorGray(clscast(pIcon, "ImageView"):getVirtualRenderer());
        DNDUiHelper:addColorGray(clscast(kuang, "ImageView"):getVirtualRenderer());
        pZZ:setVisible(true);
    else
        item:setTouchEnabled(true);
    end
    levle:setStringValue(tData.level);

    -- 技能
    local pSkillIcon = _.getImageViewByName(pImage, 'imgBDJNkuang2');
    local skillId = 0;
    local skillNode = nil;

    if (tData.skillId2 > 0) then
        skillId = tData.skillId2;
        skillNode = DNDSkillIcon:create(skillId, tData.star, true);
        clscast(skillNode, 'CCNode'):setScale(0.9);
        pSkillIcon:addNode(clscast(skillNode, 'CCNode'));
        pSkillIcon:setTouchEnabled(true);
        if (tData.star < 4) then
            skillNode:setBright(false);
        end
        pSkillIcon:setVisible(true);
    else
        --        skillId = tData.skillId1;
        --        skillNode = DNDSkillIcon:create(skillId, tData.star, false);
        pSkillIcon:setVisible(false);
        local pBg = _.getImageViewByName(pImage, 'imgCWdi');
        local pNot = _.getImageViewByName(pImage, 'not');
        pBg:setOpacity(100);
        pNot:setVisible(true);
    end


    -- item 回调
    local onItem = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lOnItemClickPet(item, tData.uuId);
    end

    item:addTouchEventListener(onItem);


    return item;
end

function LSceneGuildSelectHero:lCreateMyItem()
    local item = self.pItemTemplate:clone();
    item:setTag(0);
    item:setScale(0.85);
    local pImage = item:getChildByName(self.NAME_ITEM_DI);
    local pGou = pImage:getChildByName('imgGou');
    pGou:setVisible(false);

    local pMy = item:getChildByName('imgDuizhang');
    pMy:setVisible(true);

    table.insert(self.tItems, item);
    -- 外装
    local pBDYIcon = pImage:getChildByName('imgWaix');
    local job = g_lglobal:getAccount():getPlayer():getJobType();
    local str = "";
    if (job == 1) then
        str = "Wai_01GJ_ALL.jpg";
    elseif (job == 2) then
        str = "Wai_01SQ_ALL.jpg";
    elseif (job == 3) then
        str = "Wai_01FS_ALL.jpg";
    elseif (job == 4) then
        str = "Wai_01CK_ALL.jpg";
    end
    clscast(pBDYIcon, 'ImageView'):loadTexture(UI_PATH_ICON .. str);
    pBDYIcon:setVisible(true);

    -- 道具
    local pPropIcon = pImage:getChildByName('imgT_R');
    local pKuang = pImage:getChildByName('imgBDJNkuang2');
    local cw1 = pImage:getChildByName('imgCWdi');
    local cw2 = pImage:getChildByName('imgCWdiwen');
    cw1:setVisible(false);
    cw2:setVisible(false);
    pPropIcon:setVisible(false);
    pKuang:setVisible(false);
    -- 数量
    local p9cw = item:getChildByName('img9Cw');
    p9cw:setVisible(false);

    -- item 回调
    local onItem = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lOnItemClickHandler(item, 0);
    end

    pBDYIcon:setTouchEnabled(true);
    pBDYIcon:addTouchEventListener(onItem);

    local parentNode = item:getChildByName('starparent');
    parentNode:setVisible(false);
    local starNode = item:getChildByName('imgStar1');
    starNode:setVisible(false);

    local pImagLv = item:getChildByName('imgLv');
    local lv = _.getLabelAtlasByName(pImagLv, 'nlbShu');
    lv:setStringValue(g_lglobal:getAccount():getPlayer():getPlayerCurLevel());
    pImagLv:setVisible(true);

    -- 资质
    local ImagZz = pImage:getChildByName('Image_ZZ');
    ImagZz:setVisible(false);

    local pZhanDou = _.getImageViewByName(pImage, 'imgZhanli_0');
    pZhanDou:setVisible(true);

    local pZhL = _.getLabelAtlasByName(pZhanDou, 'nlbZhanli');
    local iFight = g_lglobal:getAccount():getPlayer():getPlayerFighting();
    pZhL:setStringValue(iFight);

    return item;
end

function LSceneGuildSelectHero:lCreateItem(tData, index)

    if (tData.iItemId == 0) then
        return self:lCreateMyItem();
    end

    local item = self.pItemTemplate:clone();
    local goods = g_lglobal:getOriginalGoodsById(tData.iItemId);
    if (goods == nil) then return item; end

    table.insert(self.tItems, item);
    -- 设置tag,用于查找相应的item
    item:setTag(tData.iItemId);
    item:setScale(0.85);
    local pImage = item:getChildByName(self.NAME_ITEM_DI);
    local pGou = pImage:getChildByName('imgGou');
    pGou:setVisible(false);

    local pMy = item:getChildByName('imgDuizhang');
    pMy:setVisible(false);
    -- 外装
    local pBDYIcon = pImage:getChildByName('imgWaix');
    clscast(pBDYIcon, 'ImageView'):loadTexture(UI_PATH_ICON .. goods.icon);
    pBDYIcon:setVisible(true);
    -- 道具
    local pPropIcon = pImage:getChildByName('imgT_R');
    local pKuang = pImage:getChildByName('imgBDJNkuang2');
    -- 数量
    local pNumImage = item:getChildByName('img9Cw');
    local pNumLabel = pNumImage:getChildByName('nlbShu');

    -- item 回调
    local onItem = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lOnItemClickHandler(item, goods.id);
    end

    pBDYIcon:addTouchEventListener(onItem);
    pBDYIcon:setTouchEnabled(true);
    pPropIcon:setTouchEnabled(true);

    local dress = g_lglobal:getMyDressByItemId(tData.iItemId);

    -- 道具购买
    local pBtn = item:getChildByName('btnBuyitem');
    pBtn:setVisible(false);
    pBtn:setTouchEnabled(false);

    if (tData.isBuy == true) and(tData.iPropNum == 0) then
        local onBtn = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return; end;
            self:lBuyPropHint(item, index);
        end
        pBtn:addTouchEventListener(onBtn);
        pBtn:setVisible(true);
        pBtn:setTouchEnabled(true);
    end

    local propId = goods.ref_item_id;
    local propGoods = g_lglobal:getOriginalGoodsById(propId);

    if (propGoods ~= nil) then
        local str = propGoods.icon;
        local iLabelIndex = string.find(str, ".jpg");
        local icon = string.sub(str, 1, iLabelIndex - 1);
        clscast(pKuang, 'ImageView'):loadTexture(UI_PATH_HUD .. "imgBDJNkuang2" .. ".png");

        clscast(pNumLabel, 'LabelAtlas'):setStringValue(tData.iPropNum);
        pNumImage:setVisible(true);
        pKuang:setVisible(true);

        clscast(pPropIcon, 'ImageView'):setOpacity(0);
        clscast(pPropIcon, 'ImageView'):removeAllNodes();


        local dressInfo = g_lglobal:getMyDressByItemId(goods.id);
        local level = 1;
        if (dressInfo ~= nil) then
            level = dressInfo.level;
        end

        local dressIcon = DNDSkillIcon:create(goods.addition_skill_id, level, true);

        if (dressIcon ~= nil) then
            dressIcon:hideSkillBorder(true);
            clscast(pPropIcon, 'CCNode'):addNode(clscast(dressIcon, 'CCNode'), 1, 888);

            if (tData.iPropNum <= 0) then
                dressIcon:setBright(false);
                DNDUiHelper:addColorGray(clscast(pKuang, "ImageView"):getVirtualRenderer());
            end
        end
        pPropIcon:setVisible(true);

    end

    -- 装备中,选中
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local pretendId = player:getSuitPretend();

    --[[
    local pSelectImage = pImage:getChildByName('imgXuanzhong');
    if (pretendId == goods.id) then
        pSelectImage:setVisible(true);
        self._pSelectItem = item;
        self._selectImage = pSelectImage;
--        self._selectEffect = self:lAddEffectLoop(node, 999);
    end
    --]]

    local pImagLv = item:getChildByName('imgLv');
    local pImagHeroName = pImage:getChildByName('imgHeroName');

    -- 资质
    local ImagZz = pImage:getChildByName('Image_ZZ');
    ImagZz:setVisible(false);

    if (tData.isBuy == false) then
        DNDUiHelper:addColorGray(clscast(pBDYIcon, "ImageView"):getVirtualRenderer());
        pImagLv:setVisible(false);
        pBDYIcon:setTouchEnabled(false);
    end

    -- 战斗力
    local pZhanDou = _.getImageViewByName(pImage, 'imgZhanli_0');
    pZhanDou:setVisible(false);

    if (dress ~= nil) then
        local pLv = pImagLv:getChildByName('nlbShu');
        clscast(pLv, 'LabelAtlas'):setStringValue(dress.level);
        --        local timeTitle = pImage:getChildByName('titleTime');
        --        if (dress.leftTime > 0) then
        --            local day, h = self:lGetPretendState(dress.leftTime);
        --            if (day > 0) then
        --                str = string.format(g_lglobal:getClientText("E_END_DUE_D"), day);
        --            elseif (h > 0) then
        --                str = string.format(g_lglobal:getClientText("E_END_DUE_H"), h);
        --            else
        --                str = g_lglobal:getClientText("E_END_DUE");
        --            end

        --            local txt = timeTitle:getChildByName('txtShuzi');
        --            clscast(txt, 'Label'):setText(str);
        --            timeTitle:setVisible(true);
        --        else
        --            timeTitle:setVisible(false);
        --        end
        local zz = _.getImageViewByName(ImagZz, 'imgZizhi');
        zz:loadTexture(g_lglobal:lGetQualificationByLevel(dress.iQuailty), UI_TEX_TYPE_PLIST);
        ImagZz:setVisible(true);
        pZhanDou:setVisible(true);
        local pZhL = _.getLabelAtlasByName(pZhanDou, 'nlbZhanli');
        local iFight = clscast(g_lglobal:getQuery(), 'DNDQuery'):lGetMyHeroFightById(dress.itemId);
        pZhL:setStringValue(iFight);
    end

    local parentNode = item:getChildByName('starparent');
    local starNode = item:getChildByName('imgStar1');
    self:lRefStraNum(goods.id, parentNode, starNode);

    return item;
end

-- 刷新英雄的星星
function LSceneGuildSelectHero:lRefStraNum(pretendId, parentNode, starNode)

    local imgParentStars = clscast(parentNode, 'ImageView');
    imgParentStars:removeAllNodes();
    local imagStar = clscast(starNode, 'ImageView');
    imagStar:setVisible(true);
    if (pretendId <= 0) then
        imgParentStars:setVisible(false);
        imagStar:setVisible(false);
        return;
    end

    local star = 0;

    local dress = g_lglobal:getMyDressByItemId(pretendId);

    if (dress ~= nil) then
        star = dress.star;
        if (dress.leftTime > 0) then
            imagStar:loadTexture(UI_NORMAL_PATH .. 'imgXing4.png');
        end
    end

    local width = starNode:getSize().width;
    local tPostX = { };

    if (star == 1) or(star == 3) or(star == 5) then
        table.insert(tPostX, 0);
        if (star >= 3) then
            table.insert(tPostX, 0 - width);
            table.insert(tPostX, 0 + width);
        end
        if (star >= 5) then
            table.insert(tPostX, 0 - width * 2);
            table.insert(tPostX, 0 + width * 2);
        end
    elseif (star == 2) or(star == 4) then
        table.insert(tPostX, 0 + width * 0.5);
        table.insert(tPostX, 0 - width * 0.5);
        if (star >= 4) then
            table.insert(tPostX, 0 + width * 1.5);
            table.insert(tPostX, 0 - width * 1.5);
        end
    end

    for k, v in pairs(tPostX) do
        local node = imagStar:clone();
        node = clscast(node, 'CCNode');
        imgParentStars:addChild(node);
        node:setPosition(CCPoint(v, 0));
    end

    imagStar:setVisible(false);
    if (star == 0) then imgParentStars:setVisible(false); end
end

-- 获取所有外装数据
function LSceneGuildSelectHero:lGetAllPretendData()

    if (self._tPretendData == nil) then
        self._tPretendData = self:lFindBDYData();
    end

    return self._tPretendData;

end


function LSceneGuildSelectHero:lGetPetItemIdByUuId(uuId)
    local petData = g_lglobal:getAccount():getPetBaseInfo();
    local vItemId = petData.vPetShopId;
    local vUuId = petData.vPetUniqId;
    local size = vItemId:size();
    for i = 0, size - 1 do
        if (vUuId[i] == uuId) then return vItemId[i]; end
    end
    return 0;
end

function LSceneGuildSelectHero:lGetPetData()
    self.tPetPos = { - 1, - 1, - 1 };
    local petData = g_lglobal:getAccount():getPetBaseInfo();
    local tData1 = { };
    local tData2 = { };
    local vItemId = petData.vPetShopId;
    local size = vItemId:size();
    for i = 0, size - 1 do
        local goods = g_lglobal:getOriginalGoodsById(vItemId[i]);
        local t = { };
        t.uuId = petData.vPetUniqId[i];
        t.itemId = vItemId[i];
        t.level = petData.vPetLevel[i];
        t.position = petData.vPetPos[i];
        local equInfo = g_lglobal:getEquipmentAttrInfo(t.level, goods.type, goods.quality, goods.role);
        local star = equInfo.advanced_level + equInfo.quality;
        t.star = star;
        t.skillId1 = goods.addition_skill_id;
        t.skillId2 = goods.addition_skill_id2;
        t.icon = goods.icon;

        if (t.skillId2 > 0) then
            table.insert(tData2, t);
        else
            table.insert(tData1, t);
        end

        if (t.position > -1) and(t.position < 3) then
            self.tPetPos[t.position + 1] = t.uuId;
        end
    end

    local cmp = function(a, b)
        local aa;
        return a.star > b.star;
    end

    table.sort(tData1, cmp);
    table.sort(tData2, cmp);

    for k, v in pairs(tData1) do
        table.insert(tData2, v);
    end

    return tData2;
end

function LSceneGuildSelectHero:lSetPetItemBorderColor(node, star)
    node = clscast(node, 'CCNode');
    if (star == 1) then
        node:setColor(ccc3(112, 255, 19));
    elseif (star == 2) then
        node:setColor(ccc3(46, 149, 255));
    elseif (star == 3) then
        node:setColor(ccc3(170, 46, 255));
    elseif (star == 4) then
        node:setColor(ccc3(255, 146, 46));
    elseif (star == 5) then
        node:setColor(ccc3(255, 33, 20));
    end
end

-- 找到外装的数据
function LSceneGuildSelectHero:lFindBDYData()
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local sex = player:getPlayerSex();
    local job = player:getJobType();
    local iType = ITEM_TYPE_PRETEND;

    local tData1 = { };
    local tData2 = { };

    local tMyData = { };
    tMyData.iItemId = 0;
    tMyData.iPropId = 0;
    tMyData.sort = 0;
    tMyData.iPropNum = 0;
    tMyData.isBuy = true;
    tMyData.iUniqId = 0;
    table.insert(tData1, tMyData);

    local star = 0;
    len = g_lglobal:getOriginalNum();
    for i = 0, len - 1 do
        local goods = g_lglobal:getOriginalGoodsIndex(i);
        if (goods ~= nil) then
            if (goods.type == iType) then
                if (goods.role == job) or(goods.role == 0) then
                    if (goods.sex == sex) or(goods.sex == 2) then

                        local t = { };
                        t.iItemId = goods.id;
                        t.pGoods = goods;

                        t.iPropId = goods.ref_item_id;
                        t.pPropData = g_lglobal:getOriginalGoodsById(t.iPropId);

                        t.sort = goods.sort_index;
                        t.iPropNum = pDNDAccount:getBagGoodsNumByShopId(goods.ref_item_id);

                        local dress = g_lglobal:getMyDressByItemId(goods.id);
                        if (dress ~= nil) then
                            if (dress.leftTime ~= 0) then
                                t.isBuy = true;
                                t.iUniqId = dress.uniqId;
                                if (dress.leftTime == -1) then
                                    star = star + dress.star;
                                end
                            else
                                t.isBuy = false;
                                t.iUniqId = dress.uniqId;
                            end
                        else
                            t.isBuy = false;
                            t.iPropNum = pDNDAccount:getBagGoodsNumByShopId(goods.ref_item_id);
                            t.iUniqId = 0;
                        end

                        if (t.isBuy == true) then
                            table.insert(tData1, t);
                        else
                            table.insert(tData2, t);
                        end

                    end
                end
            end
        else
            break;
        end
    end
    self._allStarNum = star;

    local comps = function(a, b)
        return a.sort < b.sort;
    end

    table.sort(tData1, comps)
    table.sort(tData2, comps)

    for k, v in pairs(tData2) do
        table.insert(tData1, v);
    end

    return tData1;
end
------------------------------------------ END外装列表信息 --------------------------------------
-- 是否需要引导
-- mw 15.10.14
function LSceneGuildSelectHero:needGuide()
    local result = false
    local teaching = g_lglobal:getIsNewMustTeach()
    local stepA = g_lglobal:getOptionsTeachStep()
    local stepB = g_lglobal:getNewTeachStep()
    if (teaching == 1 and(
        (stepA == 2 and stepB == g_lglobal.DEF_NEWTEACH_GUIDE_HIGH_LADDER) or
        (stepA == 1 and stepB == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP))) then
        -- 天梯引导进来就行了
        result = true
    end

    return result
end
---- 引导下一步
---- mw 15.10.14
function LSceneGuildSelectHero:nextGuide()
    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP) then

        if self:lIsSwitch() == true then
            return;
        end

        if (self.iTeachStep == 0) then
            local btnOk = self.pUILayer:getWidgetByName('btnQueding')
            if (btnOk) then
                local p = btnOk:getWorldPosition()
                p = self.pLayout:convertToNodeSpace(p)
                self:showTeachVector(self.pLayout, p)
            end
            self.iTeachStep = self.iTeachStep + 1

        elseif (self.iTeachStep == 1) then
            -- g_lglobal:setOptionsTeachStep(self.iTeachStep)
        end
    end
    --    if (self.iTeachStep == 0) then
    --        local len = table.length(self.tTeachItemCache)
    --        if (len == 0) then
    --            local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer")
    --            local lTeachCallBack = function() end
    --            local pCallFunc = CCCallFunc:create(lTeachCallBack);
    --            local isShow = teachLayer:showTeachConversation(g_lglobal.DEF_NEWTEACH_GUIDE_HIGH_LADDER, self.iTeachStep + 1, pCallFunc)
    --            if (isShow) then
    --                clscast(self, "CCNode"):addChild(teachLayer)
    --            end
    --            return g_lglobal:setTeachOver(g_lglobal.DEF_NEWTEACH_GUIDE_HIGH_LADDER)
    --        else
    --            self:showTeachVector(self.tTeachItemCache[1], ccp(70, 100))
    --            self.iTeachStep = self.iTeachStep + 1
    --            -- 禁用关闭按钮
    --            local btnClose = self.pUILayer:getWidgetByName("btnClose");
    --            _.setVisible2(btnClose, false)
    --            -- 禁用确定按钮
    --            local btnOk = self.pUILayer:getWidgetByName('btnQueding')
    --            _.setTouchEnabled(btnOk, false)

    --        end

    --    elseif (self.iTeachStep == 1 or self.iTeachStep == 2 or self.iTeachStep == 3) then
    --        self.tTeachItemCache[1]:removeNodeByTag(9999)
    --        table.remove(self.tTeachItemCache, 1)
    --        local btnOk = self.pUILayer:getWidgetByName('btnQueding')
    --        _.setTouchEnabled(btnOk, true)

    --        local len = table.length(self.tTeachItemCache)
    --        if (len > 0) then
    --            self:showTeachVector(self.tTeachItemCache[1], ccp(70, 100))
    --            self.iTeachStep = self.iTeachStep + 1
    --        else
    --            self.iTeachStep = 4

    --            local btnOk = self.pUILayer:getWidgetByName('btnQueding')
    --            if (btnOk) then
    --                local p = btnOk:getWorldPosition()
    --                p = self.pLayout:convertToNodeSpace(p)
    --                self:showTeachVector(self.pLayout, p)
    --            end
    --        end
    --    end
end

-- 添加引导箭头
-- mw 15.10.14
function LSceneGuildSelectHero:showTeachVector(el, position)
    local pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
    pTeachVector = clscast(pTeachVector, 'DNDSprite')
    pTeachVector:playRepeat()
    pTeachVector:setTag(9999)
    pTeachVector:setScale(0.8)
    if (position ~= nil) then
        pTeachVector:setPosition(position)
    end
    el:addNode(pTeachVector, 9999)
end


m.tPretendItems = { };   -- 出战外装ITEM    
m.tFightPetItems = { }; -- 出战宠物ITEM
function LSceneGuildSelectHero:lTabItem(iType)

    if (iType == 1) then
        for i = 1, 3 do
            local node = clscast(self.tPretendItme[i], 'CCNode');
            local node2 = clscast(self.tPetItme[i], 'CCNode');
            node:setZOrder(0);
            node:setOpacity(200);
            node2:setZOrder(2);
            node2:setOpacity(255);
            local ainmation = DNDAnimation:create(clscast(node2, 'CCNode'));
            ainmation:easebackout();
        end
        for k, v in pairs(self.tPretendItems) do
            if (v:getTag() ~= self.TAG_FIGHT_ITEM) then
                v:setTouchEnabled(false);
            end
        end
        for k, v in pairs(self.tFightPetItems) do
            if (v:getTag() ~= self.TAG_FIGHT_ITEM) then
                v:setTouchEnabled(true);
            end
        end
    else
        for i = 1, 3 do
            local node = clscast(self.tPretendItme[i], 'CCNode');
            local node2 = clscast(self.tPetItme[i], 'CCNode');
            node:setZOrder(2);
            node:setOpacity(255);
            node2:setZOrder(0);
            node2:setOpacity(200);
            local ainmation = DNDAnimation:create(clscast(node, 'CCNode'));
            ainmation:easebackout();
        end

        for k, v in pairs(self.tPretendItems) do
            if (v:getTag() ~= self.TAG_FIGHT_ITEM) then
                v:setTouchEnabled(true);
            end
        end
        for k, v in pairs(self.tFightPetItems) do
            if (v:getTag() ~= self.TAG_FIGHT_ITEM) then
                v:setTouchEnabled(false);
            end
        end
    end
end

function LSceneGuildSelectHero:lGetPetDataByUuid(uuId)
    for k, v in pairs(self.tPetData) do
        if (v.uuId == uuId) then
            return v;
        end
    end

    return nil;
end

-- 设置外装的id
function LSceneGuildSelectHero:lSetBodyBDYId()
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local boyPretendId = player:getSuitPretend();

    local tTeamIds = g_lglobal:lGetGuildFightTeamIds();
    local nowPretendId = tTeamIds[self:lGetCaptainIndex()];

    if (boyPretendId == nowPretendId) then return; end

    local uniqId = 0;
    local id = nowPretendId;

    if (id > 0) then
        local dress = g_lglobal:getMyDressByItemId(nowPretendId);
        uniqId = dress.uniqId;
        player:setSuitPretend(id);
        player:setBattleSpiritsLv(dress.pretendStrengthenLevel);
        player:setAptitudeLv(dress.iQuailty)
        player:setPretendLevel(dress.level);
        player:setSkinId(dress.iSkinId);
        if (dress.iSkinId > 0) then
            player:setAvatarId(dress.iSkinId);
        else
            player:setAvatarId(id);
        end
    else
        player:setSuitPretend(0);
        if (player:getSuitHead() > 0) then
            player:setAvatarId(player:getSuitHead());
        else
            player:setAvatarId(player:getJobType());
        end
        player:setBattleSpiritsLv(0);
        player:setAptitudeLv(0);
        player:setPretendLevel(0);
        uniqId = 0;
    end

    --    local pData = LNetPlayerTakeOnEequipment.new();
    --    pData.iItemId = uniqId;
    --    pData.shopItemId = id;
    --    pData.iItemMainType = ITEM_TYPE_PRETEND;
    --    lSend(pData, self, false);

end

-- 获取外装的队长索引
function LSceneGuildSelectHero:lGetCaptainIndex()
    local tTeamIds = g_lglobal:lGetGuildFightTeamIds();

    for k, v in pairs(tTeamIds) do
        if (v ~= -1) then
            return k;
        end
    end

    return 1;
end

-- 检测新手教学
function LSceneGuildSelectHero:lCheckHasNewTeach()

    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION and g_lglobal:getOptionsTeachStep() == 2) then

        self.iTeachSetp = 1;

        self:lUpdateNewTeachSetp();
    end

end

function LSceneGuildSelectHero:lCheckHasSwich()
    if self:lIsSwitch() == true then
        self:lUpdateSwitchTeachSetp();
    end
end

-- 更新新手教学步骤
function LSceneGuildSelectHero:lUpdateNewTeachSetp()

    if self.iTeachSetp <= 0 or g_lglobal:getNewTeachStep() ~= g_lglobal.DEF_NEWTEACH_GUIDE_FASHION then
        return;
    end

    local lTeachCallBack = function()
        self:lUpdateNewTeachSetp();
        cclog("lTeachCallBack");
    end

    local pCallFunc = CCCallFunc:create(lTeachCallBack);

    local bgPanelImg = clscast(self.pUILayer:getWidgetByName("imgDuiwudi03"), "Layout");

    if self.iTeachSetp == 1 then
        if self.tTeachItemCache[2] ~= nil then
            -- 添加箭头
            self.pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
            self.pTeachVector = clscast(self.pTeachVector, 'DNDSprite')
            self.pTeachVector:playRepeat()
            self.pTeachVector:setTag(9999)

            local pPos = clscast(self.tTeachItemCache[2]:getWorldPosition(), 'CCPoint')
            local newPos = clscast(bgPanelImg:convertToNodeSpace(pPos), 'CCPoint')
            newPos.x = newPos.x + 60;
            newPos.y = newPos.y + 100;
            self.pTeachVector:setPosition(newPos);
            bgPanelImg:addNode(self.pTeachVector, 999);

            self.iTeachSetp = 2;
        else
            -- 结束教学
            g_lglobal:setOptionsTeachStep(1);
            self.iTeachSetp = 0;
        end

    elseif self.iTeachSetp == 2 then

        if self.pTeachVector ~= nil then
            self.pTeachVector:setVisible(true);
            self.pTeachVector:setPosition(ccp(330, -300));
        end
        self.iTeachSetp = 3;

    elseif self.iTeachSetp == 3 then
        if self.pTeachVector ~= nil then
            self.pTeachVector:setVisible(false);
        end
        -- 结束教学
        g_lglobal:setOptionsTeachStep(1);
        self.iTeachSetp = 0;

    end
end

function LSceneGuildSelectHero:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_TRATE) then
        if (buf.iSubType == TRATE_BuyItemsOk) then
            local index = self.pSelectItemIndex;
            self.tData[index].iPropNum = buf.itemNum;
            self:lRefItem(self.pSelectItem);
            --            self:lSetMainPalenShow(true);
            --            clscast(self, 'CCNode'):removeChildByTag(1942, true);
            clscast(self.pBuyPropLayer, 'CCNode'):removeFromParentAndCleanup(true);
            self.pBuyPropLayer = nil;
        end
    end
end

-- 购买道具
function LSceneGuildSelectHero:lBuyPropSend(index)
    local goods = self.tData[index].pPropData;
    if (goods ~= nil) then
        local pData = LNetTimeLimitMallBuyItems.new();
        pData.iCount = 3;
        pData.iTemId = goods.id;
        pData.bShopType = 4;
        lSend(pData, self, true);
    end
end

-- 购买道具提示
function LSceneGuildSelectHero:lBuyPropHint(pSend, index)
    if (self.tData[index].iPropNum < 3) then
        self.pSelectItem = pSend;
        self.pSelectItemIndex = index;
        self:lBuyProp(index);
    end
end

-- 购买成功后刷新item
function LSceneGuildSelectHero:lRefItem(pSend)
    local index = self.pSelectItemIndex;
    local pImage = pSend:getChildByName('imgWaidi');

    -- 道具
    local pPropIcon = pImage:getChildByName('imgT_R');
    local pKuang = pImage:getChildByName('imgBDJNkuang2');

    DNDUiHelper:removeColorGray(clscast(pKuang, "ImageView"):getVirtualRenderer());

    local node = clscast(pPropIcon, "ImageView"):getNodeByTag(888);

    if (node ~= nil) then
        clscast(node, 'DNDSkillIcon'):setBright(true);
    end

    -- 数量
    local pNumImage = pSend:getChildByName('img9Cw');
    local pNumLabel = pNumImage:getChildByName('nlbShu');

    clscast(pNumLabel, 'LabelAtlas'):setStringValue(self.tData[index].iPropNum);


    local pBtn = pSend:getChildByName('btnBuyitem');
    pBtn:setVisible(false);
    pBtn:setTouchEnabled(false);


end

function LSceneGuildSelectHero:lBuyProp(index)
    --    self:lSetMainPalenShow(false);
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_waitishi.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(pUILayer);
    --    pUILayer:setTag(1942);
    self.pBuyPropLayer = pUILayer;

    -- 道具图标
    local pIcon = pUILayer:getWidgetByName('imgT_R');
    local pKuang = pUILayer:getWidgetByName('imgBDJNkuang2');
    clscast(pKuang, 'ImageView'):loadTexture(UI_PATH_HUD .. "imgBDJNkuang2" .. ".png");
    pKuang:setVisible(true);

    -- 道具名字
    local pName = pUILayer:getWidgetByName('txtZi_0');

    -- 道具说明
    local pContent = pUILayer:getWidgetByName('txtZi');

    local goods = self.tData[index].pGoods;
    local propGoods = self.tData[index].pPropData;

    clscast(pIcon, 'ImageView'):setOpacity(0);
    clscast(pIcon, 'ImageView'):removeAllNodes();
    if (propGoods ~= nil) then
        local dressInfo = g_lglobal:getMyDressByItemId(goods.id);

        if (propGoods ~= nil) then
            clscast(pName, 'Label'):setText(propGoods.name);
        end

        local dressIcon = nil;
        if (dressInfo ~= nil) then
            dressIcon = DNDSkillIcon:create(goods.addition_skill_id, dressInfo.level, true);
        else
            dressIcon = DNDSkillIcon:create(goods.addition_skill_id, 1, true);
        end
        if (dressIcon ~= nil) then
            dressIcon:hideSkillBorder(true);
            clscast(pIcon, 'CCNode'):addNode(clscast(dressIcon, 'CCNode'));
        end
        local str = g_lglobal:getClientText("E_PROP") .. propGoods.item_desc;
        clscast(pContent, 'Label'):setText(str);
        pIcon:setVisible(true);
    end

    -- 价格
    local pPriceLabel = pUILayer:getWidgetByName('Label_24');
    local price = 0;
    for k, v in pairs(g_lglobal.tViewPrice) do
        if (v.shopItemId == propGoods.id) and(v.shop_type == 0) then
            price = v.costUseTickets;
            break;
        end
    end
    price = price * 3;
    clscast(pPriceLabel, 'Label'):setText(price);


    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local iMyDiam = player:getTickets();

    -- 动画---
    local pPanlen = pUILayer:getWidgetByName('imgDis');
    local ainmation = DNDAnimation:create(clscast(pPanlen, 'CCNode'));
    ainmation:easebackout();

    -- 回调---
    -- 3个
    local onBuyBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        if (price > iMyDiam) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_BUYPOWER"));
            return;
        end

        pSend:setTouchEnabled(false);
        pSend:setBright(false);
        local diam = iMyDiam - price;
        player:setTickets(diam);
        self:lBuyPropSend(index);

    end
    -- 免费
    local onGetBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setParamA(propGoods.id);
        pGotoParams:setTaskId(1);
        g_lglobal:lGotoScene(g_lglobal.SCENEID_MERGE, pGotoParams);

    end
    -- 关闭
    local onCloseBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        --        self:lSetMainPalenShow(true);
        clscast(self.pBuyPropLayer, 'CCNode'):removeFromParentAndCleanup(true);
        self.pBuyPropLayer = nil;

    end

    -- 按钮---
    -- 3个
    local pBuyBtn = pUILayer:getWidgetByName('btnGoumai');
    if (pBuyBtn ~= nil) then
        pBuyBtn:setTouchEnabled(true);
        pBuyBtn:addTouchEventListener(onBuyBtn);
    end
    -- 免费
    local pGetBtn = pUILayer:getWidgetByName('btnMianfei');
    if (pGetBtn ~= nil) then
        pGetBtn:setTouchEnabled(true);
        pGetBtn:addTouchEventListener(onGetBtn);
    end
    -- close
    local pCloseBtn = pUILayer:getWidgetByName('btnClose');
    if (pCloseBtn ~= nil) then
        pCloseBtn:setName("btnClose");
        pCloseBtn:setTouchEnabled(true);
        pCloseBtn:addTouchEventListener(onCloseBtn);
    end
end


function LSceneGuildSelectHero:lIsSwitchHero(iType, heroId)
    if self.isSwitch == false then
        return true;
    end

    if self.iSwitchSetp < 1 then
        return false;
    end

    if iType == 3 then
        if self.iSwitchSetp > 4 then
            return true;
        else
            return false;
        end
    end

    local tSetp = { 1, 1, 2, 2 };

    local tIndex = -1;
    if self.iSwitchSetp == 1 or self.iSwitchSetp == 4 then
        tIndex = 1;
    elseif self.iSwitchSetp == 2 or self.iSwitchSetp == 3 then
        tIndex = 2;
    end

    if tIndex > 0 and heroId ~= self.startPrentend[tIndex] then
        return false;
    end

    if self.iSwitchSetp < 5 and tSetp[self.iSwitchSetp] == iType then
        self:lUpdateSwitchTeachSetp();
        return true;
    end

    return false;
end

-- 更新新手教学步骤
function LSceneGuildSelectHero:lUpdateSwitchTeachSetp()

    local that = self;
    local lTeachCallBack = function()
        that:lUpdateSwitchTeachSetp();
        cclog("lTeachCallBack");
    end

    local pCallFunc = CCCallFunc:create(lTeachCallBack);

    local bgPanelImg = clscast(self.pUILayer:getWidgetByName("imgDuiwudi03"), "Layout");

    if self.iSwitchSetp == -1 then
        local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer")
        local isShow = teachLayer:showTeachConversation(g_lglobal.DEF_NEWTEACH_GUIDE_HIGH_LADDER, 88, pCallFunc)
        if (isShow) then
            clscast(self, "CCNode"):addChild(teachLayer)
        end
        self.iSwitchSetp = 0;
        self.pBtnOk:setTouchEnabled(false);
        self.pBtnOk:setBright(false);
        self.pRightBtn:setVisible(false);
        self.pRightBtn:setTouchEnabled(false);
    elseif self.iSwitchSetp == 0 then
        -- 添加箭头
        self.pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
        self.pTeachVector = clscast(self.pTeachVector, 'DNDSprite')
        self.pTeachVector:playRepeat()
        self.pTeachVector:setTag(9999)

        bgPanelImg:addNode(self.pTeachVector, 999);
        self.pTeachVector:setPosition(ccp(-257, -261));
        self.iSwitchSetp = 1;
    elseif self.iSwitchSetp == 1 then
        if self.pTeachVector ~= nil then
            self.pTeachVector:setVisible(true);
            self.pTeachVector:setPosition(ccp(-88, -261));
        end
        self.iSwitchSetp = 2;
    elseif self.iSwitchSetp == 2 then

        local lenList = #self.tItems;
        local item = nil;
        for n = 1, lenList do
            local pListItem = self.tItems[n];
            if pListItem:getTag() == self.startPrentend[2] then
                item = pListItem;
                break;
            end
        end

        local pPos = clscast(item:getWorldPosition(), 'CCPoint')
        local newPos = clscast(bgPanelImg:convertToNodeSpace(pPos), 'CCPoint')
        newPos.x = newPos.x + 60;
        newPos.y = newPos.y + 100;
        self.pTeachVector:setPosition(newPos);
        self.iSwitchSetp = 3;
    elseif self.iSwitchSetp == 3 then
        local lenList = #self.tItems;
        local item = nil;
        for n = 1, lenList do
            local pListItem = self.tItems[n];
            if pListItem:getTag() == self.startPrentend[1] then
                item = pListItem;
                break;
            end
        end

        local pPos = clscast(item:getWorldPosition(), 'CCPoint')
        local newPos = clscast(bgPanelImg:convertToNodeSpace(pPos), 'CCPoint')
        newPos.x = newPos.x + 60;
        newPos.y = newPos.y + 100;
        self.pTeachVector:setPosition(newPos);
        self.iSwitchSetp = 4;
    elseif self.iSwitchSetp == 4 then
        if self.pTeachVector ~= nil then
            self.pTeachVector:setVisible(true);
            self.pTeachVector:setPosition(ccp(334, -293));
        end
        self.iSwitchSetp = 5;
        self.pBtnOk:setTouchEnabled(true);
        self.pBtnOk:setBright(true);
    else
        self.pTeachVector:setVisible(false);
    end

end

function LSceneGuildSelectHero:lIsSwitch()
    if g_lglobal:getNewTeachStep() ~= g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP then
        return false;
    end

    if self.isSwitch == true then
        return true;
    end

    local num = 0;
    for k, v in pairs(self.startPrentend) do
        if v ~= -1 then
            num = num + 1;
        end
    end

    if g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP and self.startPrentend[1] == 0 and num == 2 and g_lglobal:getOptionsTeachStep() == 1 then
        self.isSwitch = true;
        return true;
    end
    return false;
end

LSceneList[g_lglobal.SCENEID_GUILD_SELECTHERO] = LSceneGuildSelectHero;

-- endregion
