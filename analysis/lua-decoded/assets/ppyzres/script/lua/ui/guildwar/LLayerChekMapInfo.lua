-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/27
-- 此文件由[BabeLua]插件自动生成

LLayerChekMapInfo = class("LLayerChekMapInfo", function()
    return DNDScene:create(999)
end )

m = LLayerChekMapInfo;
m.pUILayer = nil;
m.pLayout = nil;
m.tData = { };

function LLayerChekMapInfo:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_GongHuiZhan_CheckHero.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
        self.pLayout = pLayout;
    end

    ----------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
end

-- 添加一个层
function LLayerChekMapInfo:lCheMapInfo(data)
    local node = LLayerChekMapInfo.new();
    node.tData = data;
    local pLNode = clscast(node, "CCNode")
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
end

function LLayerChekMapInfo:lAnimotion()
    local item = self.pUILayer:getWidgetByName('imgDuiwu');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

function LLayerChekMapInfo:lOnEnter()
    self:lInit();
    self:lAnimotion();
    self:lInitUI();
end

function LLayerChekMapInfo:lInitUI()
    local pClose = _.getButtonByName(self.pLayout, 'btnClose');
    local onClose = function(pSend, iType) if (iType ~= TOUCH_EVENT_ENDED) then return; end clscast(self, 'CCNode'):removeFromParentAndCleanup(true); end
    pClose:addTouchEventListener(onClose);
    pClose:setTouchEnabled(true);

    local pListView = _.getListViewByName(self.pLayout, 'ListView');
    local pTemplate = _.getPanelByName(self.pLayout, 'Panel_Wanjia');
    local pLabZZL = _.getLabelByName(self.pLayout, 'nlbZL')
    local zzl = 0
    pListView:removeAllItems();

    for k, v in pairs(self.tData.tHeroId) do
        local item = pTemplate:clone();
        local name = _.getLabelByName(item, 'txt_name');
        local level = _.getLabelAtlasByName(item, 'nlbLv');
        local icon = _.getImageViewByName(item, 'imgWanjia');
        local fight = _.getLabelByName(item, 'nlbZhanli');

        level:setStringValue(self.tData.tHeroLevel[k]);
        fight:setText(self.tData.tHeroFighting[k]);
        zzl = zzl + self.tData.tHeroFighting[k]
        local goods = DNDGoods:createPretendGoods(v, self.tData.tHeroStar[k], false);
        icon:addNode(clscast(goods, 'CCNode'));
        local goodsPretend = g_lglobal:getOriginalGoodsById(v);
        name:setText(goodsPretend.name);

        pListView:pushBackCustomItem(item);
    end
    _.setText(pLabZZL, zzl)
    local bossInfo = g_lglobal:getMapBossGuaiInfo(self.tData.iMapId);
    local bossInfo2 = g_lglobal:getMapBossGuai(self.tData.iMapId);
    local pBossIcon = _.getImageViewByName(self.pLayout, 'imgBoss');
    local pBossLevel = _.getLabelAtlasByName(self.pLayout, 'BossLevel');
    local pBossName = _.getLabelByName(self.pLayout, 'BossName');

    pBossName:setText(bossInfo.name);
    pBossLevel:setStringValue(bossInfo2.level);
    pBossIcon:loadTexture(UI_AVATAR_PATH .. bossInfo.aniName .. '.jpg');

    pTemplate:setScale(0);

    local panelAtt = _.getPanelByName(self.pLayout, 'Panel_att')
    local panelWork = _.getPanelByName(self.pLayout, 'Panel_work')
    self._pPanelWork = panelWork
    _.setVisible( { panelAtt, panelWork }, false)
    if (self.tData.mode == 1) then
        local listView = _.getListViewByName(panelWork, 'ListView_work')
        _.setVisible(panelWork, true)
        local publicPanel = clscast(listView:getItem(0), 'Layout')
        local label = _.getLabelByName(publicPanel, 'nlbJiangli1')
        local prizesIconWarp = _.getImageViewByName(publicPanel, 'imgItem1')
        _.setOpacity(prizesIconWarp, 0)
        local goods = DNDGoods:create(self.tData.prizeId)
        if (goods ~= nil) then
            goods = clscast(goods, 'CCNode')
            goods:setScale(0.8)
            prizesIconWarp:addNode(goods)
        end
        _.setText(label, self.tData.effA)
        label = _.getLabelByName(publicPanel, 'nlbAllGold')
        _.setText(label, self.tData.iAllPrizesCount)
        if (self.tData.effB == 0) then
            listView:removeItem(1)
            listView:setDirection(SCROLLVIEW_DIR_VERTICAL)
            listView:setGravity(LISTVIEW_GRAVITY_CENTER_HORIZONTAL)
            listView:requestRefreshView()
        else
            -- 我的生产效率
            local myPanel = clscast(listView:getItem(1), 'Layout')
            label = _.getLabelByName(myPanel, 'nlbJiangli1')
            _.setText(label, self.tData.effB)

            -- 我的奖品图标
            prizesIconWarp = _.getImageViewByName(myPanel, 'imgItem1')
            _.setOpacity(prizesIconWarp, 0)
            goods = DNDGoods:create(self.tData.prizeId)
            if (goods ~= nil) then
                goods = clscast(goods, 'CCNode')
                goods:setScale(0.8)
                prizesIconWarp:addNode(goods)
            end

            -- 我的生产奖品数量
            label = _.getLabelByName(myPanel, 'nlbAllGold')
            _.setText(label, self.tData.myPrizesCount)


        end
    else
        -- TODO
        _.setVisible(panelAtt, true)

        local tNode = { };
        local tGoods = { };
        for i = 1, 3 do
            local str = 'imgPublic' .. i;
            local node = _.getImageViewByName(panelAtt, str);
            local var = _.getLabelByName(node, 'nlbPercent');
            local item = _.getImageViewByName(node, 'imgItem');
            table.insert(tNode, var);
            table.insert(tGoods, item);
        end
        local mapInfo = g_lglobal.lGetRobPointCountingData(self.tData.iMapId);
        tNode[1]:setText('' .. mapInfo.star1_reward_rate .. '%');
        tNode[2]:setText('' .. mapInfo.star2_reward_rate .. '%');
        tNode[3]:setText('' .. mapInfo.star3_reward_rate .. '%');

        for k, v in pairs(tGoods) do
            local goods = g_lglobal:getOriginalGoodsById(self.tData.iLootGoodsId);
            local phat = goods.icon;
            phat = string.gsub(phat, '.jpg', '.png');
            v:loadTexture(UI_COIN_PATH .. phat);
            v:setScale(0.4);
        end
    end


end

function LLayerChekMapInfo:lOnExit()

end