-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/10
-- 此文件由[BabeLua]插件自动生成
LDNDDressUpdate = class("LDNDDressUpdate", function()
    return DNDScene:create();
end );

local m = LDNDDressUpdate;
m.pUILayer = nil;
m.pLayout = nil;

m.pLevel = nil;
m.pLevelUp = nil;

m.pTiem = nil;
m.pTimeUp = nil;

m.pSkill = nil;
m.pSkillUp = nil;
m.pPropIcon = nil;
m.pListView = nil;

m.pTitleMax = nil;
m.pTitleMaxStar = nil;
m.pTitleNot = nil;

m.panelAttrTplA = nil;
m.panelAttrTplB = nil;

m.panelUpInfo = nil;

-- 不能升级
m.STATENOTUP = 0; 
-- 星级不够不能升级
m.STATENSTAEMAX = 1;
-- 最大等级
m.STATEMAX = 2;

-- 最大星级
m.MaxStar = 5;
-- 技能开启等级
m.openSkillLevel = 2;
-- 产出开启等级
m.openTiem = 3;

-- 升级按钮
m.pBtnUpdate = nil;
-- 获取材料按钮
m.pBtnGet = nil;

-- 当前外装id
m.iNowPretendId = 0; -- 18102;

-- 升级用的
m.updateNum = 0;
m.isUpdate = false;
m.cycleTime = 0;

m.iNeedGold = 0;
m.iHaveGold = 0;

-- 用于记录当前是否能升级
m.curCanUpdate = true;

function LDNDDressUpdate:lInit()
    self.iTeachStep = 0;
    self.pUILayer = TouchGroup:create();
    self.pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_wai_shengji.json");
    if (self.pLayout ~= nil) then
        self.pUILayer:addWidget(self.pLayout);
        self.pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        self.pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        self.pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    return false;
end

function LDNDDressUpdate:lAnima()
    -- 动画---
    local pPanlen = self.pUILayer:getWidgetByName('img9tishi');
    local ainmation = DNDAnimation:create(clscast(pPanlen, 'CCNode'));
    ainmation:easebackout();
end

function LDNDDressUpdate:lOnEnter()
    self:lLoadCloseBtn();
    local params = g_lglobal:getGotoSceneParams();
    if (params ~= nil) then
        if (params.paramA > 0) then
            self.iNowPretendId = params.paramA;
        else
            return;
        end
    end

    self.query = clscast(g_lglobal:getQuery(), 'DNDQuery')
    self:AddNetEventListener(MAIN_STAR, STAR_UpgradeMedalOrPretendOk)
    self:lAnima();
    self:lLoadControl();
    self:lLoadIcon(self.iNowPretendId);
    self:lRefUI(self.iNowPretendId);
    self:lRefGold();
    -- 新手引导
    local callback = function()
        self:lUpdateTeachVectorPos();
    end

    self:scheduleOnce(self, callback, 0.3)
    -- self.pUILayer:setTouchPriority(-100)
end

function LDNDDressUpdate:lLoadCloseBtn()

    local onBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            if (self.iTeachStep > 0) then
                self:lUpdateTeachVectorPos();
            end
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end

    local pClose = self.pUILayer:getWidgetByName('btnClose');
    if (pClose ~= nil) then
        pClose:addTouchEventListener(onBtn);
        pClose:setTouchEnabled(true);

    end

end

function LDNDDressUpdate:lLoadControl()

    self.pLevel = _.getLabelByName(self.pLayout, 'txtDressLevel');
    self.pLevelUp = _.getLabelByName(self.pLayout, 'txtDressLevelup');

    self.pSkill = _.getLabelByName(self.pLayout, 'txtSkillLevel');
    self.pSkillUp = _.getLabelByName(self.pLayout, 'txtSkillLevelup');

    self.pTiem = _.getLabelByName(self.pLayout, 'txtTime');
    self.pTimeUp = _.getLabelByName(self.pLayout, 'txtTimeup');

    self.pPropIcon = _.getImageViewByName(self.pLayout, 'imgSkillIcon');
    self.pPropIcon:setVisible(false);
    self.pPropIcon:setOpacity(0);

    self.pListView = _.getListViewByName(self.pLayout, 'ListViewAttrs');

    self.panelAttrTplA = self.pUILayer:getWidgetByName('PanelAttrTpl');
    self.panelAttrTplB = self.pUILayer:getWidgetByName('PanelAttrTplB');

    self.pTitleMax = self.pUILayer:getWidgetByName('txtTips');
    self.pTitleMaxStar = self.pUILayer:getWidgetByName('txtUpdateTipsUP');
    self.pTitleNot = self.pUILayer:getWidgetByName('txtUpdateTips');

    self.pTitleMax:setVisible(false);
    self.pTitleMaxStar:setVisible(false);
    self.pTitleNot:setVisible(false);

    self.panelUpInfo = self.pUILayer:getWidgetByName('PanelUpInfo');
    self.panelUpInfo:setVisible(false);


    local onBtnUpdata = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        ----玩家等级小于外装等级时不提示不能升级
        -- wm 15.11.5
        local goods = g_lglobal:getOriginalGoodsById(self.iNowPretendId);
        if (goods == nil) then return; end
        local dress = g_lglobal:getMyDressByItemId(goods.id);
        if (dress == nil) then return; end

        local playerLv = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();
        if (playerLv <= dress.level) then
            local str = string.format(g_lglobal:getClientText("E_TXTTPL_26"), dress.level + 1)
            DNDUiHelper:showMessage(str);
            return;
        end

        if (self.iNeedGold > self.iHaveGold) then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_NOGOLD);
            return;
        end
        -----------------------------------------
        pSend:setTouchEnabled(false);
        pSend:setBright(false);
        self:lUpdate(pSend:getTag());

        if (self.iTeachStep > 0) then
            self:lUpdateTeachVectorPos();
        end
    end

    local onBtnGet = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lGet(pSend:getTag());
        if (self.iTeachStep > 0) then
            self:lUpdateTeachVectorPos();
        end
    end

    -- 升级按钮
    self.pBtnUpdate = self.pUILayer:getWidgetByName('btnUpdate');
    self.pBtnUpdate:setTouchEnabled(true);
    self.pBtnUpdate:addTouchEventListener(onBtnUpdata);
    -- 获取材料按钮
    self.pBtnGet = self.pUILayer:getWidgetByName('btnGetMaterial');
    self.pBtnGet:setTouchEnabled(true);
    self.pBtnGet:addTouchEventListener(onBtnGet);


end


function LDNDDressUpdate:lUpdate(id)
    local dress = g_lglobal:getMyDressByItemId(self.iNowPretendId);
    if (dress == nil) then return; end

    local pData = LNetDressUpdate.new();
    pData.iItemId = dress.uniqId;
    table.insert(pData.tMaterialId, g_lglobal:getBagGoodsUniqIdByItemId(id));
    pData.iType = 1;

    lSend(pData, self, false);

    local player = g_lglobal:getAccount():getPlayer();
    if (dress.itemId == player:getSuitPretend()) then
        player:setPretendLevel(dress.level + 1);
    end

    local count = g_lglobal:getAccount():getPlayer():getPlayerGold();
    g_lglobal:getAccount():getPlayer():setPlayerGold(count - self.iNeedGold);

    g_lglobal:getAccount():refreshBagItemByItemId(id, self.updateNum * -1);
    g_lglobal:updateDressLevel(dress.uniqId, dress.level + 1)
    if (self.cycleTime > 0) then
        g_lglobal:updateDressCycleTime(dress.uniqId, self.cycleTime);
    end
    self.isUpdate = true;

end

function LDNDDressUpdate:lGet(id)

    local pGotoParams = DNDGotoSceneParams:create();
    pGotoParams:setParamA(id);
    pGotoParams:setTaskId(1);
    g_lglobal:lGotoScene(g_lglobal.SCENEID_MERGE, pGotoParams);

end


-- 加载图标 判断2星和3星的处理
function LDNDDressUpdate:lLoadIcon(pretendId)

    local heroIcon = _.getImageViewByName(self.pLayout, 'imgDressIcon');
    local name = _.getLabelByName(self.pLayout, 'txtDressName');
    local propName = _.getLabelByName(self.pLayout, 'txtSkillName');
    local kuang = _.getImageViewByName(self.pLayout, 'imgKuang');

    local goods = g_lglobal:getOriginalGoodsById(pretendId);
    if (goods == nil) then return; end

    heroIcon:loadTexture(UI_PATH_ICON .. goods.icon);
    kuang:loadTexture(UI_PATH_HUD .. "imgBDJNkuang2" .. ".png");

    _.setText(name, goods.name);

    local propId = goods.ref_item_id;
    local propGoods = g_lglobal:getOriginalGoodsById(propId);
    if (propGoods == nil) then return; end

    _.setText(propName, propGoods.name);

    local dress = g_lglobal:getMyDressByItemId(goods.id);

    if (dress ~= nil) then
        local lock = self.pUILayer:getWidgetByName('imgSuo');
        lock:setVisible(false);
        if (dress.star < self.openSkillLevel) then
            lock:setVisible(true);
            local nodeA = self.pUILayer:getWidgetByName('PanelTime');
            nodeA:setVisible(false);
            local nodeB = self.pUILayer:getWidgetByName('PanelSKill');
            nodeB:setVisible(false);

            self.pTiem:setVisible(false);
            self.pTimeUp:setVisible(false);
            self.pSkill:setVisible(false);
            self.pSkillUp:setVisible(false);

            local title = self.pUILayer:getWidgetByName('skillTitle');
            title:setVisible(true);

            local dressIcon = DNDSkillIcon:create(goods.addition_skill_id, dress.level, true);
            if (dressIcon ~= nil) then
                dressIcon:hideSkillBorder(true);
                self.pPropIcon:addNode(clscast(dressIcon, 'CCNode'));
                self.pPropIcon:setVisible(true);
            end
        elseif (dress.star < self.openTiem) then
            local nodeA = self.pUILayer:getWidgetByName('PanelTime');
            nodeA:setVisible(false);

            self.pTiem:setVisible(false);
            self.pTimeUp:setVisible(false);

            local title = self.pUILayer:getWidgetByName('timeTitle');
            title:setVisible(true);
        end

        local parentNode = self.pUILayer:getWidgetByName('ImageStar');
        local starNode = self.pUILayer:getWidgetByName('imgStar');

        self:lRefStraNum(dress.star, parentNode, starNode);

    end

end


function LDNDDressUpdate:lRefStraNum(star, parentNode, starNode)

    local imgParentStars = clscast(parentNode, 'ImageView');
    imgParentStars:removeAllNodes();
    local imagStar = clscast(starNode, 'ImageView');
    imagStar:setVisible(true);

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
end

-- 刷新界面
function LDNDDressUpdate:lRefUI(pretendId)
    local goods = g_lglobal:getOriginalGoodsById(pretendId);
    if (goods == nil) then return; end

    local dress = g_lglobal:getMyDressByItemId(goods.id);
    if (dress == nil) then return; end

    if (dress.leftTime ~= -1) then
        self:lNotUpdateUI(pretendId, self.STATENOTUP);
        return;
    end

    local updateInfo = g_lglobal:getUpdateStarData(dress.star, goods.quality);
    if (updateInfo == nil) then return; end

    if (dress.level >= updateInfo.iMaxLevel) then
        if (dress.star >= self.MaxStar) then
            self:lNotUpdateUI(pretendId, self.STATEMAX);
        else
            self:lNotUpdateUI(pretendId, self.STATENSTAEMAX);
        end
        return;
    end

    self:lRefUpdateUI(pretendId);

end

-- 不能升级 UI
function LDNDDressUpdate:lNotUpdateUI(pretendId, state)

    self.curCanUpdate = false;

    local goods = g_lglobal:getOriginalGoodsById(pretendId);
    if (goods == nil) then return; end

    local dress = g_lglobal:getMyDressByItemId(goods.id);
    if (dress == nil) then return; end


    self.pSkill:setText(dress.level);
    self.pPropIcon:removeAllNodes();
    local dressIcon = DNDSkillIcon:create(goods.addition_skill_id, dress.level, true);
    if (dressIcon ~= nil) then
        dressIcon:hideSkillBorder(true);
        self.pPropIcon:addNode(clscast(dressIcon, 'CCNode'));
        self.pPropIcon:setVisible(true);
    end


    self.pLevel:setText(dress.level);

    if (dress.star >= self.openTiem) then
        local propGoods = g_lglobal:getOriginalGoodsById(goods.ref_item_id);
        if (propGoods ~= nil) then
            local skillInfo = g_lglobal:getSkillById(propGoods.addition_skill_id);
            if (skillInfo ~= nil) then
                local info = g_lglobal:getSkillByUuidAndLevel(skillInfo.iUniqueId, dress.level);
                if (info ~= nil) then
                    local time = info.gen_item_time / 60;
                    self.pTiem:setText(time);
                end
            end
        end
    end

    local node1 = self.pUILayer:getWidgetByName("imgLevelSplit1");
    local node2 = self.pUILayer:getWidgetByName("imgLevelSplit2");
    local node3 = self.pUILayer:getWidgetByName("imgLevelSplit3");
    node1:setVisible(false);
    node2:setVisible(false);
    node3:setVisible(false);

    self.panelUpInfo:setScale(0);
    self.pSkillUp:setVisible(false);
    self.pSkill:setPositionX(self.pSkill:getPositionX() + 50);
    self.pTimeUp:setVisible(false);
    self.pTiem:setPositionX(self.pTiem:getPositionX() + 50);
    self.pLevelUp:setVisible(false);
    self.pLevel:setPositionX(self.pLevel:getPositionX() + 50);


    if state == self.STATENOTUP then
        self.pTitleNot:setVisible(true);
    elseif state == self.STATENSTAEMAX then
        self.pTitleMaxStar:setVisible(true);
    elseif state == self.STATEMAX then
        self.pTitleMax:setVisible(true);
    end

    self.pListView:removeAllItems();

    local attrInfo = self.query:heroBaseProperties2(goods.id, dress.level);

    if (attrInfo.hp > 0) then
        local node = clscast(self.panelAttrTplB:clone(), 'CCNode');
        if (node ~= nil) then
            local attr = _.getLabelByName(node, 'txt');
            attr:setText(math.floor(attrInfo.hp));
            local name = _.getLabelByName(node, 'txtLabel');
            name:setText(g_lglobal:getClientText('E_FRIENDINFO_HP'));
            self.pListView:pushBackCustomItem(node);
        end
    end

    if (attrInfo.defend > 0) then
        local node = clscast(self.panelAttrTplB:clone(), 'CCNode');
        if (node ~= nil) then
            local attr = _.getLabelByName(node, 'txt');
            attr:setText(math.floor(attrInfo.defend));
            local name = _.getLabelByName(node, 'txtLabel');
            name:setText(g_lglobal:getClientText('E_FRIENDINFO_NEW_DEF'));
            self.pListView:pushBackCustomItem(node);
        end
    end

    if (attrInfo.attack > 0) then
        local node = clscast(self.panelAttrTplB:clone(), 'CCNode');
        if (node ~= nil) then
            local attr = _.getLabelByName(node, 'txt');
            attr:setText(math.floor(attrInfo.attack));
            local name = _.getLabelByName(node, 'txtLabel');
            name:setText(g_lglobal:getClientText('E_FRIENDINFO_NEW_ATK'));
            self.pListView:pushBackCustomItem(node);
        end
    end

    if (attrInfo.crit > 0) then
        local node = clscast(self.panelAttrTplB:clone(), 'CCNode');
        if (node ~= nil) then
            local attr = _.getLabelByName(node, 'txt');
            attr:setText(math.floor(attrInfo.crit));
            local name = _.getLabelByName(node, 'txtLabel');
            name:setText(g_lglobal:getClientText('E_FRIENDINFO_NEW_CRI'));
            self.pListView:pushBackCustomItem(node);
        end
    end

    if (attrInfo.crit_rate > 0) then
        local node = clscast(self.panelAttrTplB:clone(), 'CCNode');
        if (node ~= nil) then
            local attr = _.getLabelByName(node, 'txt');
            attr:setText(math.floor(attrInfo.crit_rate));
            local name = _.getLabelByName(node, 'txtLabel');
            name:setText(g_lglobal:getClientText('E_FRIENDINFO_NEW_LUCK'));
            self.pListView:pushBackCustomItem(node);
        end
    end

end

-- 可升级 UI
function LDNDDressUpdate:lRefUpdateUI(pretendId)
    local goods = g_lglobal:getOriginalGoodsById(pretendId);
    if (goods == nil) then return; end

    local dress = g_lglobal:getMyDressByItemId(goods.id);
    if (dress == nil) then return; end


    self.pLevel:setText(dress.level);
    self.pLevelUp:setText((dress.level + 1));


    self.pSkill:setText(dress.level);
    self.pSkillUp:setText((dress.level + 1));
    self.pPropIcon:removeAllNodes();
    local dressIcon = DNDSkillIcon:create(goods.addition_skill_id, dress.level, true);
    if (dressIcon ~= nil) then
        dressIcon:hideSkillBorder(true);
        self.pPropIcon:addNode(clscast(dressIcon, 'CCNode'));
        self.pPropIcon:setVisible(true);
    end

    if (dress.star >= self.openTiem) then
        local propGoods = g_lglobal:getOriginalGoodsById(goods.ref_item_id);
        if (propGoods ~= nil) then
            local skillInfo = g_lglobal:getSkillById(propGoods.addition_skill_id);
            if (skillInfo ~= nil) then
                local info = g_lglobal:getSkillByUuidAndLevel(skillInfo.iUniqueId, dress.level);
                local info2 = g_lglobal:getSkillByUuidAndLevel(skillInfo.iUniqueId, dress.level + 1);
                if (info ~= nil) and(info2 ~= nil) then
                    local time = info.gen_item_time / 60;
                    self.pTiem:setText(time);
                    local time2 = info2.gen_item_time / 60;
                    self.pTimeUp:setText(time2);
                    cclog(time2);
                    self.cycleTime = info2.gen_item_time;
                end
            end
        end
    end

    self.pListView:removeAllItems();
    local attrInfo = self.query:heroBaseProperties2(pretendId, dress.level);
    local attrInfo2 = self.query:heroBaseProperties2(pretendId, dress.level + 1);


    if (attrInfo.hp > 0) and(attrInfo2.hp > 0) then
        local node = clscast(self.panelAttrTplA:clone(), 'CCNode');
        if (node ~= nil) then
            local attrA = _.getLabelByName(node, 'txtA');
            attrA:setText(math.floor(attrInfo.hp));
            local attrB = _.getLabelByName(node, 'txtB');
            attrB:setText(math.floor(attrInfo2.hp));

            local name = _.getLabelByName(node, 'txtLabel');
            name:setText(g_lglobal:getClientText('E_FRIENDINFO_HP'));
            self.pListView:pushBackCustomItem(node);
        end
    end

    if (attrInfo.defend > 0) and(attrInfo2.defend > 0) then
        local node = clscast(self.panelAttrTplA:clone(), 'CCNode');
        if (node ~= nil) then
            local attrA = _.getLabelByName(node, 'txtA');
            attrA:setText(math.floor(attrInfo.defend));
            local attrB = _.getLabelByName(node, 'txtB');
            attrB:setText(math.floor(attrInfo2.defend));

            local name = _.getLabelByName(node, 'txtLabel');
            name:setText(g_lglobal:getClientText('E_FRIENDINFO_NEW_DEF'));
            self.pListView:pushBackCustomItem(node);
        end
    end

    if (attrInfo.attack > 0) and(attrInfo2.attack > 0) then
        local node = clscast(self.panelAttrTplA:clone(), 'CCNode');
        if (node ~= nil) then
            local attrA = _.getLabelByName(node, 'txtA');
            attrA:setText(math.floor(attrInfo.attack));
            local attrB = _.getLabelByName(node, 'txtB');
            attrB:setText(math.floor(attrInfo2.attack));

            local name = _.getLabelByName(node, 'txtLabel');
            name:setText(g_lglobal:getClientText('E_FRIENDINFO_NEW_ATK'));
            self.pListView:pushBackCustomItem(node);
        end
    end

    if (attrInfo.crit > 0) and(attrInfo2.crit > 0) then
        local node = clscast(self.panelAttrTplA:clone(), 'CCNode');
        if (node ~= nil) then
            local attrA = _.getLabelByName(node, 'txtA');
            attrA:setText(math.floor(attrInfo.crit));
            local attrB = _.getLabelByName(node, 'txtB');
            attrB:setText(math.floor(attrInfo2.crit));

            local name = _.getLabelByName(node, 'txtLabel');
            name:setText(g_lglobal:getClientText('E_FRIENDINFO_NEW_CRI'));
            self.pListView:pushBackCustomItem(node);
        end
    end

    if (attrInfo.crit_rate > 0) and(attrInfo.crit_rate > 0) then
        local node = clscast(self.panelAttrTplA:clone(), 'CCNode');
        if (node ~= nil) then
            local attrA = _.getLabelByName(node, 'txtA');
            attrA:setText(math.floor(attrInfo.crit_rate));
            local attrB = _.getLabelByName(node, 'txtB');
            attrB:setText(math.floor(attrInfo2.crit_rate));

            local name = _.getLabelByName(node, 'txtLabel');
            name:setText(g_lglobal:getClientText('E_FRIENDINFO_NEW_LUCK'));
            self.pListView:pushBackCustomItem(node);
        end
    end

    self:lRefBuyBtn(goods, dress);

end

function LDNDDressUpdate:lRefBuyBtn(goods, dress)

    local info = g_lglobal:getAdvancedInfo2(dress.level + 1, goods.type, goods.quality);

    if (info == nil) then return; end

    self.panelUpInfo:setVisible(true);
    self.panelUpInfo:setScale(1);

    local itemId = info.item_id2;
    local itemNum = info.item_num2;
    local iTnum = g_lglobal:getAccount():getBagGoodsNumByShopId(itemId);
    local iNeedGold = info.need_gold;

    local pTNum = _.getLabelByName(self.panelUpInfo, 'txtEndT');
    local pNum = _.getLabelByName(self.panelUpInfo, 'txtEndN');
    local pGold = _.getLabelByName(self.panelUpInfo, 'txtGold');

    self.iHaveNum = iTnum;
    self.iNeedNum = itemNum;
    self.iHaveGold = g_lglobal:getAccount():getPlayer():getPlayerGold();
    self.iNeedGold = iNeedGold;

    if (itemNum > iTnum) then
        self.pBtnUpdate:setVisible(false);
        self.pBtnUpdate:setTouchEnabled(false);

        self.pBtnGet:setTouchEnabled(true);
        self.pBtnGet:setVisible(true);
        self.pBtnGet:setTag(itemId);
        self.pBtnGet:setScale(1);
        self.pBtnUpdate:setScale(0);
    else
        self.pBtnUpdate:setTag(itemId);
        self.pBtnUpdate:setTouchEnabled(true);
        self.pBtnUpdate:setBright(true);
        self.pBtnUpdate:setVisible(true);

        self.updateNum = itemNum;

        self.pBtnGet:setTouchEnabled(false);
        self.pBtnGet:setVisible(false);

        self.pBtnUpdate:setScale(1);
        self.pBtnGet:setScale(0);
    end

    if (itemNum > iTnum) then
        pNum:setColor(g_lglobal.tConstant.COLOR_RED);
    else
        pNum:setColor(g_lglobal.tConstant.COLOR_WHITE);
    end

    if (self.iNeedGold > self.iHaveGold) then
        pGold:setColor(g_lglobal.tConstant.COLOR_RED);
    else
        pGold:setColor(g_lglobal.tConstant.COLOR_WHITE)
    end

    pTNum:setText(iTnum);
    pNum:setText(itemNum);
    pGold:setText(self.iNeedGold);



end

function LDNDDressUpdate:lRefGold()
    self.tMsgUuid = { };
    local that = self;
    local run = function()
        if (that.iNeedGold > that.iHaveGold) then
            local goods = g_lglobal:getOriginalGoodsById(that.iNowPretendId);
            if (goods == nil) then return; end

            local dress = g_lglobal:getMyDressByItemId(goods.id);
            if (dress == nil) then return; end
            that:lRefBuyBtn(goods, dress);
        end
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_CURRENCYCHANGE, run));
end

function LDNDDressUpdate:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_STAR) then
        if (buf.iSubType == STAR_UpgradeMedalOrPretendOk) then
            self:lRefUI(self.iNowPretendId);
            local effect = DNDUiHelper:createCCBEffect('UI_Hero_Shengji.ccbi');
            local heroIcon = _.getImageViewByName(self.pLayout, 'imgDressIcon');
            if (effect ~= nil and heroIcon ~= nil) then
                _.addNode(heroIcon, clscast(effect, 'CCNode'))
            end
        end
    end
end

function LDNDDressUpdate:lOnExit()
    self:removeNetEventListener(MAIN_STAR, STAR_UpgradeMedalOrPretendOk)
    if (self.isUpdate == true) then
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_HERODRESSUPGRADE);
    end

    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = { }
end

function LDNDDressUpdate:lUpdateTeachVectorPos()

    local newTeachStep = g_lglobal:getNewTeachStep()
    if (g_lglobal:getIsNewMustTeach() and
        newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_UPGRADE and
        g_lglobal:getOptionsTeachStep() == 2) then
        if (self.iTeachStep == 0) then
            self.iTeachStep = self.iTeachStep + 1
            if (self.iHaveNum ~= nil and self.iNeedNum ~= nil and self.iHaveNum < self.iNeedNum) then
                local lTeachCallBack = function()
                    self.iTeachStep = self.iTeachStep + 1
                    self:lUpdateTeachVectorPos()
                end
                local pCallFunc = CCCallFunc:create(lTeachCallBack)

                local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer")
                teachLayer:showTeachConversation(g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_UPGRADE, self.iTeachStep, pCallFunc)
                clscast(self, "CCNode"):addChild(teachLayer)
            else
                if self.curCanUpdate then
                    -- 能升级才显示教学
                    self.m_teachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
                    self.m_teachVector = clscast(self.m_teachVector, 'DNDSprite')
                    self.m_teachVector:playRepeat()
                    self.m_teachVector:setTag(9001)
                    local p = clscast(self.pBtnUpdate, 'CCNode'):getWorldPosition()
                    p = self.pLayout:convertToNodeSpace(p)
                    self.m_teachVector:setPosition(p)
                    self.pLayout:addNode(self.m_teachVector, 9999)
                else
                    -- 直接结束教学
                    self.iTeachStep = 3;
                    self:lUpdateTeachVectorPos()
                end
            end
        elseif (self.iTeachStep == 2) then
            self.iTeachStep = self.iTeachStep + 1
            if (self.m_teachVector == nil) then
                self.m_teachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
                self.m_teachVector = clscast(self.m_teachVector, 'DNDSprite')
                self.m_teachVector:playRepeat()
                self.m_teachVector:setTag(9001)
            end
            local p = clscast(self.pBtnUpdate, 'CCNode'):getWorldPosition()
            p = self.pLayout:convertToNodeSpace(p)
            self.m_teachVector:setPosition(p)
            self.pLayout:addNode(self.m_teachVector, 9999)
        elseif (self.iTeachStep == 3) then
            self.iTeachStep = self.iTeachStep + 1
            local pClose = self.pUILayer:getWidgetByName('btnClose');
            local p = clscast(pClose, 'CCNode'):getWorldPosition()
            p = self.pLayout:convertToNodeSpace(p)
            self.m_teachVector:setPosition(p)
            self.m_teachVector:setRotation(-90)
        else
            self.iTeachStep = 0;
            self.pLayout:removeNodeByTag(9001)
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_TEACHNEXT);
        end

    end
end

function LDNDDressUpdate:scheduleOnce(node, callback, delay)
    local arr = CCArray:create()
    local delay = CCDelayTime:create(delay)
    local callfunc = CCCallFunc:create(callback)
    arr:addObject(delay)
    arr:addObject(callfunc)
    local sequence = CCSequence:create(arr);
    clscast(node, "CCNode"):runAction(sequence)
    return action
end

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_DRESSUPDATE] = LDNDDressUpdate;
-- endregion
