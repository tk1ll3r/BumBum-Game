-- region LSceneGuildWarSendHero.lua
-- Author : GS
-- Date   : 2015/8/7
LSceneGuildWarSendHero = class("LSceneGuildWarSendHero", function()
    return DNDScene:create();
end
);

local m = LSceneGuildWarSendHero;
m.pUILayer = nil;
m.pItemTemplate = nil;  -- 外装列表中的ITEM
--m.pItmeTemplatePet = nil; -- 宠物列表用的Item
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
--m.tPretendItems = { };   -- 出战外装ITEM    
--m.tFightPetItems = { }; -- 出战宠物ITEM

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



m.pSelectItem = nil;
m.pSelectItemIndex = 0;
m.pBuyPropLayer = nil;

--英雄槽
m.pHeroSoltTmp = nil;
--空槽列表
m.pHeroSoltList = {};
--当前选中的id
m.tCurSelectHeroIds = {};

-- 技能等级
m.iSkillOpenLeve = 2;

m.iSendCount = 1;

--当前地图id
m.iMapId = 0;

--BOSS宝藏层
m.pGarrisonLayer = nil;

m.iBattleMapId = 0;

--上次驻守的英雄
m.tOldHero = nil;

--已驻守的英雄
m.tAddedHero = {};

function LSceneGuildWarSendHero:lSetMapId(mapId)
    self.iMapId = mapId;
end

function LSceneGuildWarSendHero:lSetBattleMapId(battleMapId)
    self.iBattleMapId = battleMapId;
end

function LSceneGuildWarSendHero:lSetGarrisonLayer(pLayer)
    self.pGarrisonLayer = pLayer;
end

function LSceneGuildWarSendHero:lSetOldHero(heroIds)
    self.tOldHero = heroIds;
end

function LSceneGuildWarSendHero:lSetAddedHeroIds( ids )
     self.tAddedHero = ids
end

function LSceneGuildWarSendHero:lSetSendCount( i )
     self.iSendCount = i
end

--判断是否已经驻守的英雄
function LSceneGuildWarSendHero:lIsAddedHero(heroId)
    for k,v in pairs(self.tAddedHero) do
        --if heroId == v and _.indexOf(self.tOldHero,v) ~= -1 then
        if heroId == v then
            return true;
        end
    end

    return false;
end

function LSceneGuildWarSendHero:lInit()

    --监听助手
    self:AddNetEventListener(MAIN_GUILD, GUILD_AddGuildZhuShou)

    local pLNode = clscast(self, "CCNode");
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    return false;
end

function LSceneGuildWarSendHero:lInitUI()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_Zhandui_Xuanren.json");

    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end

    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    self.pLayout = pLayout

--    ----------------初始化参数-----------------
--    local params = g_lglobal:getGotoSceneParams()
--    self:lSetMapId(params.paramA);

    --替换进来默认是1个
    --if self.tOldHero ~= nil then
    --    self.iSendCount = #self.tOldHero;
--        --默认选中该英雄
--        self:lAddSendHeroIds(self.iOldHero);
--        self:lUpdateTeamHeros();
    --end
end

function LSceneGuildWarSendHero:lOnEnter()
    self:lInitUI();
    self.pItemTemplate = self.pUILayer:getWidgetByName('item');
--    self.pItmeTemplatePet = self.pUILayer:getWidgetByName('item2');
    self.pItemTemplateSpace = self.pUILayer:getWidgetByName('itemdi');
    self.pFaceItemPetTemp = self.pUILayer:getWidgetByName('Panel_pet');
    self.pFaceItemTemp = self.pUILayer:getWidgetByName('Panel_Touxiang');
    self.pFaceItemTemp:setVisible(false);
    self.pFightPowerLabel = clscast(self.pUILayer:getWidgetByName('nlbZhanli'), 'LabelAtlas');
    self.pCaptainContainer = self.pUILayer:getWidgetByName('imgKuang02');
    self.pPretendLockTem = self.pUILayer:getWidgetByName('imgKuang_lock2');
    self.pPetLockTem = self.pUILayer:getWidgetByName('imgKuang_lock');

    --空槽
    self.pHeroSoltTmp = clscast(self.pUILayer:getWidgetByName("Panel_Herodi"), 'Layout');
    self.pHeroSoltTmp:setVisible(false);

    local heroPetSoltTmp = clscast(self.pUILayer:getWidgetByName("Panel_Herodi2"), 'Layout');
    heroPetSoltTmp:setVisible(false);

    local params = g_lglobal:getGotoSceneParams();
    if (params ~= nil) then
        if (params.taskId == 1) then
            self.isSendData = true;
        end

        if (params.paramC == 1) then
            self.isCloseSelf = true;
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
                self:lOnEnterSon();
--                self:linitTabBtn();
--                self:lInitMaxNum();
--                self:lInitFightPet();
--                self:lInitFightHeros();
--                self:lTabCheck(0);
                --加载英雄界面
                self:lLoadPagHero();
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

    local pHeroList = clscast(self.pUILayer:getWidgetByName("panelHeroList"), 'Layout');
    --初始化槽
    for i=1, self.iSendCount do
        self.pHeroSoltList[i] = self.pHeroSoltTmp:clone();
        self.pHeroSoltList[i]:setVisible(true);
        self.tCurSelectHeroIds[i] = -1;
        local posX = 269 - (self.iSendCount - i ) * 110;
        if self.iSendCount == 1 then
            posX = posX - (105 / 2);
        end
        self.pHeroSoltList[i]:setTag(-1);
        self.pHeroSoltList[i]:setPosition(ccp(posX, -4));
        pHeroList:addChild(self.pHeroSoltList[i]);

    end

    --替换进来默认是1个
    if self.tOldHero ~= nil then
        --默认选中该英雄
        for k, v in pairs( self.tOldHero  ) do
            self:lUpdateFightItem(v, true);
        end
    end
end

function LSceneGuildWarSendHero:lOnExit()
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end

--    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyItemsOk);

end

function LSceneGuildWarSendHero:lTouchBtn()
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then

            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end

    local onBtnOk = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local tHeros = self:lGetSendHeroIds();

            if #tHeros == 0 and ( self.tOldHero == nil  or (self.tOldHero ~= nil and #self.tOldHero  == 0 ) )then
                --没有选择英雄且不是替换
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_SELECT_HERO"));
                return;
            end

            --没修改不发协议
            if(self.tOldHero ~= nil and #self.tOldHero > 0) then
                local tOldHeros = _.copy(self.tOldHero)
                table.sort(tOldHeros, _.sortAsc)
                table.sort(tHeros, _.sortAsc)
                if( table.concat( tOldHeros,',') == table.concat( tHeros,',')) then
                     return clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
                end
            end
            local tOldHeros = self.tOldHero == nil and {} or self.tOldHero
            local pSendData = LNetAddGuildZhuShou.new();
            pSendData.iBattleMapId = self.iBattleMapId;
            pSendData.iMapId = self.iMapId;
            
            pSendData.tPretendId = tHeros;
            pSendData.tOldPretendId = tOldHeros;
            pSendData.iFighting = self:lGetHeroFighting();
            lSend(pSendData, self, false);

        end
    end

    -- 关闭按钮
    local btnClose = self.pUILayer:getWidgetByName("btnClose");
    btnClose:addTouchEventListener(onBtnClose);
    -- 确定按钮
    local btnOk = self.pUILayer:getWidgetByName('btnQueding');
    btnOk:addTouchEventListener(onBtnOk);


end

function LSceneGuildWarSendHero:lOnItemClickHandler(pItemView, pretendId)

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
    self:lUpdateFightItem(pretendId, pImgGou:isVisible());
end

-- 判断是否选择达到上限
function LSceneGuildWarSendHero:lIsMaxSelected()
    local iCount = 0;
    local tHeros = self:lGetSendHeroIds();
    local len = #tHeros;
    for i = 1, len do
        if tHeros[i] > 0 then iCount = iCount + 1 end
    end
    return iCount >= self.iSendCount;
end

-- 判断是否已经添加了外装
function LSceneGuildWarSendHero:lHasPretendId(pretendId)
    local tHeros = self:lGetSendHeroIds();
    local len = #tHeros;
    for i = 1, len do
        if pretendId == tHeros[i] then return true end
    end
    return false;
end

--获取战斗力
function LSceneGuildWarSendHero:lGetHeroFighting()
    local tFighting = {};
    local tHeros = self:lGetSendHeroIds();

    local pQuery = clscast(g_lglobal:getQuery(), 'DNDQuery');
    for k,v in pairs(tHeros) do
        local fight = pQuery:lGetMyHeroFightById(v);
        table.insert(tFighting, fight);
    end

    return tFighting;
end

--获取移除或替换对应的英雄id
function LSceneGuildWarSendHero:lGetReplateHeroIds()
    local tOldHeroIds = {};
    local tHeros = self:lGetSendHeroIds();
    if self.tOldHero > 0 then
        for k,v in pairs(tHeros) do
            table.insert(tOldHeroIds, self.tOldHero);
        end
    end
    return tOldHeroIds;
end

------------------------------------------ STA选中的外装 --------------------------------------

function LSceneGuildWarSendHero:lCreateFightItem(index)

    local pItem = self.pFaceItemTemp:clone();
    pItem:setVisible(true);
    pItem:setTag(self.TAG_FIGHT_ITEM);

    -- 点击item回调
    local onClickItem = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_CLICK_BTN, 0);
        self:lUpdateFightItem(pItem:getTag(), false);
    end

    pItem:setVisible(false);
    pImgCaptain = pItem:getChildByName('imgDuizhang');
    pImgCaptain:setVisible(index == 1);
    pItem:getChildByName('imgStar0'):setVisible(false);
    pItem:setPosition(CCPoint(0, 0));
    pItem:setTouchEnabled(false);


    return pItem;
end

function LSceneGuildWarSendHero:lRefFightItem()
    local tTeamIds = self:lGetSendHeroIds();

    -- 外装列表显示处理
    local lenList = #self.tItems;
    for n = 1, lenList do
        local pListItem = self.tItems[n];
        -- 选中状态更新
        local pImage = pListItem:getChildByName(self.NAME_ITEM_DI);
        local pImgGou = pImage:getChildByName('imgGou');

        local curHeroId = pListItem:getTag();
        local isSelect = false;
        for k, v in pairs(tTeamIds) do
            if v == curHeroId then
                isSelect = true;
            end
        end

        if isSelect == true then
            pImgGou:setVisible(true);
        else
            pImgGou:setVisible(false);
        end
    end



end

function LSceneGuildWarSendHero:lGetSendHeroIds()
    local tTeamIds = {};
    for k, v in pairs(self.tCurSelectHeroIds) do
        if v ~= -1 then
            table.insert(tTeamIds, v);
        end
    end

    --卸下英雄
    if self.tOldHero ~=nil and #tTeamIds <= 0 then
        table.insert(tTeamIds, 0);
    end

    return tTeamIds;
end

function LSceneGuildWarSendHero:lAddSendHeroIds(pretendId)
    for k, v in pairs(self.tCurSelectHeroIds) do
        if v == -1 then
            self.tCurSelectHeroIds[k] = pretendId;
            break
        end
    end

end

function LSceneGuildWarSendHero:lRemoveSendHeroIds(pretendId)
    for k, v in pairs(self.tCurSelectHeroIds) do
        if v == pretendId then
            self.tCurSelectHeroIds[k] = -1;
        end
    end
end

function LSceneGuildWarSendHero:lUpdateFightItem(pretendId, isSelect)

    -- 如果选择的外装已经存在，就不作处理
    if isSelect and self:lHasPretendId(pretendId) == true then return end

    if isSelect == true then
        self:lAddSendHeroIds(pretendId);
    else
        self:lRemoveSendHeroIds(pretendId);
    end

    self:lUpdateTeamHeros();

    -- 战力更新
    self:lUpdateFightPower();
end

--刷新队伍
function LSceneGuildWarSendHero:lUpdateTeamHeros()

    local pQuery = clscast(g_lglobal:getQuery(), 'DNDQuery');

    for k, v in pairs(self.tCurSelectHeroIds) do
        if self.pHeroSoltList[k] ~= nil then
            --当前槽的id
            local curPretendId = self.pHeroSoltList[k]:getTag();
            
            if v ~= -1 then
                --添加外传icon
                if v ~= curPretendId then

                    local pItem = self.pFaceItemTemp:clone();
                    pItem:setVisible(true);
                    pItem:setTag(997);
                    pItem:setPosition(ccp(52, 72));
                    pItem:setZOrder(10);

                    --是否队长
                    local pImgCaptain = pItem:getChildByName('imgDuizhang');
--                    pImgCaptain:setVisible(k == 1);
                    pImgCaptain:setVisible(false);
                     pItem:setTouchEnabled(false);
                    --英雄图标
                    local heroIconImg = _.getImageViewByName(pItem,'imgTouxiang');
                    heroIconImg:setOpacity(0);
                    --等级
                    local heroLevelLab = _.getLabelAtlasByName(pItem, 'nlbDengji');
                    --战力
                    local fightingLab = _.getLabelAtlasByName(pItem, 'nlbZhanli');

                    local dress = g_lglobal:getMyDressByItemId(v);
                    if dress ~= nil then
                        local pGoods = clscast(DNDGoods:createPretendGoods(v, dress.star, false), 'CCNode');
                        if pGoods ~= nil then
                            heroIconImg:addNode(pGoods);
                        end

                        heroLevelLab:setStringValue(dress.level);
                        --战力
                        local fightingVal = pQuery:lGetMyHeroFightById(v);
                        fightingLab:setStringValue(fightingVal);
                    end

                    --队伍item点击回调
                    local onTeamItemClick = function(pSender, eventType)
                        if (eventType == TOUCH_EVENT_ENDED) then
                            local teamBtn = clscast(pSender, 'Button');
                            local pretendId = v;
                            self:lUpdateFightItem(pretendId, false);
                            self:lRefFightItem();
                        end
                    end

                    pItem:addTouchEventListener(onTeamItemClick);
                    pItem:setTouchEnabled(true);


                    self.pHeroSoltList[k]:addChild(pItem);
                    self.pHeroSoltList[k]:setTag(v);
                end
            else
                self.pHeroSoltList[k]:removeChildByTag(997, true);
                self.pHeroSoltList[k]:setTag(-1);
            end

        end
    end
end

-- 更新显示战斗力
function LSceneGuildWarSendHero:lUpdateFightPower()
    local heroFighting = 0;
    local tHeros = self:lGetSendHeroIds();
    local pQuery = clscast(g_lglobal:getQuery(), 'DNDQuery');
    for k,v in pairs(tHeros) do
        heroFighting = heroFighting + pQuery:lGetMyHeroFightById(v);
    end

    self.pFightPowerLabel:setStringValue(tostring(heroFighting));
end
------------------------------------------ END选中的外装 --------------------------------------

------------------------------------------ STA外装列表信息 --------------------------------------
function LSceneGuildWarSendHero:lOnEnterSon()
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
            end
        end
    end

    self.pRightBtn:addTouchEventListener(onRightBtn);
    self.pLiftBtn:addTouchEventListener(onLeftBtn);

end

-- 判断其父类
function LSceneGuildWarSendHero:lParentTypeAndParentClass()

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
function LSceneGuildWarSendHero:lLoadPagHero()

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
--            if (couPageIndex ~= 0) then
--                pageView:moveToPage(0)
--            end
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

function LSceneGuildWarSendHero:lLoadPageAnima(page)
    self.isLoad[page] = true;
    --    local needGuide = self:needGuide()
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
--                item = self:lCreateSpace(self.tPetData[i]);
            else
                item = self:lCreateItem(self.tData[i], i);
            end
            if item ~= nil then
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
            end
            k = k + 1;

        end
    end

    run();

end

function LSceneGuildWarSendHero:lPlayAnima(item, isDelay)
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

function LSceneGuildWarSendHero:lLoadPageA(page, iType)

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

    end

end


function LSceneGuildWarSendHero:lLoadPageB(page)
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
--                item = self:lCreateSpace(self.tPetData[i]);
            else
                item = self:lCreateItem(self.tData[i], i);
            end
            if item ~= nil then
                _.addChild(pageLayer, item)
                item = clscast(item, 'CCNode');
                local a = k % 2;
                local b = math.ceil(k / 2);
                item:setPosition(CCPoint(x *(b - 1) + 2, y * a - 4));
            end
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


function LSceneGuildWarSendHero:lIsShowBtn(page, iType)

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

function LSceneGuildWarSendHero:lCreateItem(tData, index)

--    if (tData.iItemId == 0) then
--        return self:lCreateMyItem();
--    end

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


    local pImagLv = item:getChildByName('imgLv');
    local pImagHeroName = pImage:getChildByName('imgHeroName');

    -- 资质
    local ImagZz = pImage:getChildByName('Image_ZZ');
    ImagZz:setVisible(false);

    if (tData.isBuy == false) or self:lIsAddedHero(tData.iItemId) then
        DNDUiHelper:addColorGray(clscast(pBDYIcon, "ImageView"):getVirtualRenderer());
        pImagLv:setVisible(false);
        pBDYIcon:setTouchEnabled(false);
    end


    if (dress ~= nil) then
        local pLv = pImagLv:getChildByName('nlbShu');
        clscast(pLv, 'LabelAtlas'):setStringValue(dress.level);

        local zz = _.getImageViewByName(ImagZz, 'imgZizhi');
        zz:loadTexture(g_lglobal:lGetQualificationByLevel(dress.iQuailty), UI_TEX_TYPE_PLIST);
        ImagZz:setVisible(true);
    end

    local parentNode = item:getChildByName('starparent');
    local starNode = item:getChildByName('imgStar1');
    self:lRefStraNum(goods.id, parentNode, starNode);

    return item;
end

-- 刷新英雄的星星
function LSceneGuildWarSendHero:lRefStraNum(pretendId, parentNode, starNode)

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
function LSceneGuildWarSendHero:lGetAllPretendData()

    if (self._tPretendData == nil) then
        self._tPretendData = self:lFindBDYData();
    end

    return self._tPretendData;

end

-- 找到外装的数据
function LSceneGuildWarSendHero:lFindBDYData()
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local sex = player:getPlayerSex();
    local job = player:getJobType();
    local iType = ITEM_TYPE_PRETEND;

    local tData1 = { };
    local tData2 = { };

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

-- 获取外装的队长索引
function LSceneGuildWarSendHero:lGetCaptainIndex()
    local tTeamIds = self:lGetSendHeroIds();

    for k, v in pairs(tTeamIds) do
        if (v ~= -1) then
            return k;
        end
    end

    return 1;
end

function LSceneGuildWarSendHero:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_GUILD) then
        if (buf.iSubType == GUILD_AddGuildZhuShou) then
            if self.pGarrisonLayer ~= nil then

                local tHeros = {};

                for k,v in pairs(buf.tPretendId) do
                    local tHeroInfo = {};
                    tHeroInfo.pretendId = buf.tPretendId[k];
                    tHeroInfo.playerName = buf.tPlayerName[k];
                    tHeroInfo.heroLevel = buf.tPretendLevel[k];
                    tHeroInfo.heroFighting = buf.tFighting[k];
                    tHeroInfo.heroStar = buf.tPretendStar[k];
                    table.insert(tHeros, tHeroInfo);
        
                end

                self.pGarrisonLayer:lAddGarrisonHero(buf.sMapId, tHeros);
                --如果是替换自动领奖
                if self.tOldHero ~= nil then
                    self.pGarrisonLayer:lAutoGetReward();
                end
            end

            local removeSelf = function()
                clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
            end

            local pDelayTime = CCDelayTime:create(0.1);
            local pCallFunc = CCCallFunc:create(removeSelf);
            local arr = CCArray:create();
            arr:addObject(pDelayTime);
            arr:addObject(pCallFunc);
            local pSequence = CCSequence:create(arr);
            clscast(self, 'CCNode'):runAction(pSequence);

            
        end
    end
end




LSceneList[g_lglobal.tSceneId.SCENEID_LUA_GUILDWAR_SEND_HERO] = LSceneGuildWarSendHero;

-- endregion
