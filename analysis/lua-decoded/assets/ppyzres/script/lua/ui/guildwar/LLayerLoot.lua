-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/27
-- 此文件由[BabeLua]插件自动生成

LLayerLoot = class("LLayerLoot", function()
    return DNDScene:create(999)
end )

m = LLayerLoot;
m.pUILayer = nil;
m.pLayout = nil;
m.iTimes = 0;
m.revenge = 0;
m.tMsgUuid = { };

function LLayerLoot:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_GongHuiZhan_7Att.json");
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

    self:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildRobList);
    self:AddNetEventListener(MAIN_GUILD, GUILD_StartGuildRobMatch);
end

function LLayerLoot:lAnimotion()
    local item = self.pUILayer:getWidgetByName('img9tishi');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

function LLayerLoot:lAddMoney()
    local pMoney = self.pUILayer:getWidgetByName('panelPlayerMoney');
    if (pMoney ~= nil) then
        local node = DNDPlayerMoney:create();
        pMoney:addNode(clscast(node, 'CCNode'));
    end
end

function LLayerLoot:lOnEnter()
    self:lInit();
    self:lInitControl();
    self:lRefMyGoodsNum();
    self:lAnimotion();
    self:lAddMoney();
    self:lRefGold();

    if g_lglobal.pGuildLootData ~= nil then
        local s =(g_lglobal.iSysTime - g_lglobal.pGuildLootData.iTime);
        if s > 600 or g_lglobal.pGuildLootData.iRevengeId ~= self.revenge then
            self:lGetLootData();
        else
            self:lRefListView(g_lglobal.pGuildLootData);
        end
    else
        self:lGetLootData();
    end

end

-- 跳到复仇
function LLayerLoot:lGotoRevenge(revenge)

    if g_lglobal:lIsOpenGuildGve() == false then
        return;
    end

    local node = LLayerLoot.new();
    node.revenge = revenge;
    local pLNode = clscast(node, "CCNode")
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
end

-- 跳到抢夺
function LLayerLoot:lGotoLoot(time)

    if g_lglobal:lIsOpenGuildGve() == false then
        return;
    end

    local node = LLayerLoot.new();
    node.revenge = 0;
    node.iTimes = time;
    local pLNode = clscast(node, "CCNode")
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
end

function LLayerLoot:lOnNetRecv(buf)
    if buf.iMainType == MAIN_GUILD then
        if buf.iSubType == GUILD_GetGuildRobList then
            -- 缓存列表
            CC_SAFE_RELEASE(g_lglobal.pGuildLootData);
            g_lglobal.pGuildLootData = buf;
            g_lglobal.pGuildLootData.iRevengeId = self.revenge
            clscast(g_lglobal.pGuildLootData, 'CCObject'):retain();
            self:lRefListView(buf);

            if (self.revenge > 0) then
                self.iTimes = buf.iRevengTime;
                _.getLabelAtlasByName(_.getImageViewByName(self.pLayout, 'imgCishu2'), 'nlbFBcishu'):setStringValue(self.iTimes);
            end

            if #buf.tMapUuid <= 0 then
                self:lOntLoot();
                g_lglobal.pGuildLootData.iRevengeId = -404;
            else
                local pNotIcon = _.getImageViewByName(self.pLayout, 'skill_yanwu');
                pNotIcon:setVisible(false);
            end

        elseif buf.iSubType == GUILD_StartGuildRobMatch then
            g_lglobal.pGuildLootData.iRevengeId = -404;
        end
    end
end

-- 获取数据
function LLayerLoot:lGetLootData()
    local buf = LNetLootMapData.new();
    buf.iRevengeId = self.revenge;
    lSend(buf, self, true);
end

-- 我的资源
function LLayerLoot:lRefMyGoodsNum()
    local count = { };
    table.insert(count, g_lglobal.tConstant.ITME_ID_MT);
    table.insert(count, g_lglobal.tConstant.ITME_ID_HS);
    table.insert(count, g_lglobal.tConstant.ITME_ID_ZS);
    table.insert(count, g_lglobal.tConstant.ITME_ID_LJ);
    table.insert(count, g_lglobal.tConstant.ITME_ID_LL);

    for i = 1, 5 do
        local str = "imgZiyuan" .. i;
        local item = _.getImageViewByName(self.pLayout, str);
        local num = g_lglobal:getAccount():getBagLastNumByItemId(count[i]);
        local var = _.getLabelAtlasByName(item, 'nlbZiyuan');
        var:setStringValue(num);
    end
end

-- 初始化控件 
function LLayerLoot:lInitControl()
    self.pTemplatePanlen = _.getImageViewByName(self.pLayout, 'imgZSliebiaoTmp');
    self.pCloseBtn = _.getImageViewByName(self.pLayout, 'btnClose');
    self.pRefBtn = _.getImageViewByName(self.pLayout, 'btnChange');
    self.pLootTimes = _.getLabelAtlasByName(_.getImageViewByName(self.pLayout, 'imgCishu2'), 'nlbFBcishu');
    self.addTime = _.getButtonByName(self.pLayout, 'btnJia');
    self.price = _.getLabelAtlasByName(self.pLayout, 'nlbMoney');
    self.pListView = _.getListViewByName(self.pLayout, 'listview_QD');
    self.addTime:setEnabled(false);

    self.pTemplatePanlen:setEnabled(false);

    if (self.revenge <= 0) then
        self.pLootTimes:setStringValue(self.iTimes);
        local gold = g_lglobal.lGetPrizeVal('guild_rob_price');
        if gold == nil then gold = 404; self.pRefBtn:setTouchEnabled(false); self.pRefBtn:setBright(false); end
        if (gold > g_lglobal:getAccount():getPlayer():getPlayerGold()) then
            self.price:setColor(g_lglobal.tConstant.COLOR_RED);
        end
        if gold <= 0 then self.price:setVisible(false); _.getImageViewByName(self.pLayout, 'imgGold'):setVisible(false); end
        self.price:setStringValue(gold);
    else
        self.price:setVisible(false);
        self.pRefBtn:setEnabled(false);
        _.getLabelBMFontByName(self.pLayout, 'fntTZCS'):setText(g_lglobal:getClientText('E_LOOT_FCTIME'));
        _.getImageViewByName(self.pLayout, 'imgGold'):setVisible(false);
    end

    local onCloseBtn = function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return; end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end

    local onRefBtn = function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return; end
        self:lDelayBtn(pSend);
        local gold = g_lglobal.lGetPrizeVal('guild_rob_price');
        if (gold > g_lglobal:getAccount():getPlayer():getPlayerGold()) then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_NOGOLD)
            return;
        end

        local n = g_lglobal:getAccount():getPlayer():getPlayerGold() - gold;
        g_lglobal:getAccount():getPlayer():setPlayerGold(n)

        local pData = LNetLootMapData.new();
        pData.isGold = true;
        lSend(pData, self, true);
    end

    self.pCloseBtn:addTouchEventListener(onCloseBtn);
    self.pRefBtn:addTouchEventListener(onRefBtn);
end


-- 刷新列表
function LLayerLoot:lRefListView(buf)
    self.pListView:removeAllItems();
    for k, v in pairs(buf.tMapUuid) do
        local t = { };
        t.uuid = buf.tMapUuid[k];
        t.iMapId = buf.tMapId[k];
        t.sGuildName = buf.tGuildName[k];
        t.iGarrisonNun = buf.tGarrisonNun[k];
        t.iFighting = buf.tFighting[k];
        t.iItemId = buf.tItemId[k];
        t.iMaxResource = buf.tMaxResource[k];
        local item = self:lCreateItme(t);
        self.pListView:pushBackCustomItem(item);
    end
end


-- 没有抢夺
function LLayerLoot:lOntLoot()
    local pNotIcon = _.getImageViewByName(self.pLayout, 'skill_yanwu');
    pNotIcon:setVisible(true);
    pNotIcon:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png");

    self.pRefBtn:setBright(false);
    self.pRefBtn:setTouchEnabled(false);
end

-- 创建 item
function LLayerLoot:lCreateItme(tData)
    local item = self.pTemplatePanlen:clone();
    item:setEnabled(true);
    --local pGuildName = _.getLabelByName(item, 'txt_GHname');
    local pWjName = _.getLabelByName(item, 'txt_WJname');
    local pTitle = _.getLabelBMFontByName(item, 'Label_Guanka');
    local garrison = _.getLabelAtlasByName(item, 'nlbRenshu1');
    local fighting = _.getLabelAtlasByName(item, 'nlbAllZhanli');
    local resource = _.getLabelAtlasByName(item, 'nlbZiyuan');
    local btnLoot = _.getButtonByName(item, 'btnZhushou');
    local btnLook = _.getButtonByName(item, 'btnChakan');
    local goodsIcon = _.getImageViewByName(item, 'imgZiyuan');
    local icon = _.getImageViewByName(item, 'imgGuanIcon');

    local tImage = { };
    for i = 1, 3 do
        local str = "imgHero1_" .. i;
        local node = _.getImageViewByName(item, str);
        node:setVisible(false);
        table.insert(tImage, node);
    end

    pWjName:setText(self:lGetHerName(tData.uuid));
    local mapInfo = g_lglobal:getMapInfoById(tData.iMapId);
    if mapInfo == nil then
        return;
    end
    pTitle:setText(mapInfo.name);
    garrison:setStringValue(tData.iGarrisonNun);
    fighting:setStringValue(tData.iFighting);
    resource:setStringValue(tData.iMaxResource);
    btnLoot:setTag(tData.uuid);
    btnLook:setTag(tData.uuid);
    local phat = mapInfo.icon;
    phat = string.gsub(phat, '.jpg', '.png');
    icon:loadTexture(phat, UI_TEX_TYPE_PLIST);

    local goods = DNDGoods:create(tData.iItemId);

    if goods then
        clscast(goods, 'CCNode'):setScale(0.9);
        _.addNode(goodsIcon, goods)
    end

    for i = 1, tData.iGarrisonNun do
        tImage[i]:setVisible(true);
    end

    local onLootBtn = function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return; end
        self:lOnLootBtn(pSend:getTag());
        self:lDelayBtn(pSend);
    end

    local onLookBtn = function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return; end
        self:lOnLookBtn(pSend:getTag());
    end

    btnLoot:addTouchEventListener(onLootBtn);
    btnLook:addTouchEventListener(onLookBtn);

    if (self.revenge > 0) then
        local fnt = _.getLabelBMFontByName(btnLoot, 'BitmapLabel_217');
        fnt:setText(g_lglobal:getClientText("E_LOOT_FC"));
    end

    return item;
end

-- 按钮延迟
function LLayerLoot:lDelayBtn(pSend)
    pSend:setTouchEnabled(false);
    pSend:setBright(false);
    local run = function()
        pSend:setTouchEnabled(true);
        pSend:setBright(true);
    end

    local pDelayTime = CCDelayTime:create(1.5);
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(pSend, 'CCNode'):runAction(pSequence);
end

function LLayerLoot:lOnLootBtn(uuid)
    if (self.iTimes <= 0) then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_LOOT_TIME"));
        return;
    end

    local pData = LNetGotoLoot.new()
    pData.iLootId = uuid;
    if (self.revenge > 0) then
        pData.isRevenge = true;
    end
    lSend(pData, self, true);
end

function LLayerLoot:lOnLookBtn(uuid)
    local data = self:lGetHeroDataByUuid(uuid);
    LLayerChekMapInfo:lCheMapInfo(data);
end


function LLayerLoot:lGetHerName(uuid)
    if g_lglobal.pGuildLootData then
        local heroIndex = 0;
        local index = 0;
        for k, v in pairs(g_lglobal.pGuildLootData.tMapUuid) do
            if v == uuid then
                index = k;
                break;
            else
                heroIndex = heroIndex + g_lglobal.pGuildLootData.tGarrisonNun[k];
            end
        end

        if index == 0 then return nil; end
        local tPlayerName = { };
        local num = g_lglobal.pGuildLootData.tGarrisonNun[index];

        for k, v in pairs(g_lglobal.pGuildLootData.tHeroId) do
            if k > heroIndex and k <=(heroIndex + num) then
                table.insert(tPlayerName, g_lglobal.pGuildLootData.tPlayerName[k]);
            end
        end

        return tPlayerName[1];
    end
    return '';
end

-- 根据mapUuid获取驻守英雄的数据
function LLayerLoot:lGetHeroDataByUuid(uuid)
    if g_lglobal.pGuildLootData then
        local heroIndex = 0;
        local index = 0;
        for k, v in pairs(g_lglobal.pGuildLootData.tMapUuid) do
            if v == uuid then
                index = k;
                break;
            else
                heroIndex = heroIndex + g_lglobal.pGuildLootData.tGarrisonNun[k];
            end
        end

        if index == 0 then return nil; end

        local t = { };
        -- 这个MapId不是章节的 列：1-3章
        t.iMapId = 0;
        t.tHeroId = { };
        t.tHeroLevel = { };
        t.tHeroFighting = { };
        t.tHeroStar = { };
        -- 玩家名字
        t.tPlayerName = { };

        t.iLootGoodsId = g_lglobal.pGuildLootData.tItemId[index];
        local num = g_lglobal.pGuildLootData.tGarrisonNun[index];
        t.iMapId = g_lglobal.pGuildLootData.tMapId[index];

        for k, v in pairs(g_lglobal.pGuildLootData.tHeroId) do
            if k > heroIndex and k <=(heroIndex + num) then
                table.insert(t.tHeroId, v);
                table.insert(t.tHeroLevel, g_lglobal.pGuildLootData.tHeroLevel[k]);
                table.insert(t.tHeroFighting, g_lglobal.pGuildLootData.tHeroFighting[k]);
                table.insert(t.tHeroStar, g_lglobal.pGuildLootData.tHeroStar[k]);
                table.insert(t.tPlayerName, g_lglobal.pGuildLootData.tPlayerName[k]);
            end
        end

        return t;
    end
    return nil;
end

function LLayerLoot:lOnExit()
    self:removeNetEventListener(MAIN_GUILD, GUILD_GetGuildRobList);
    self:removeNetEventListener(MAIN_GUILD, GUILD_StartGuildRobMatch);

    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = { };
end

function LLayerLoot:lRefGold()
    local that = self;
    local run = function()
        local gold = g_lglobal.lGetPrizeVal('guild_rob_price');
        if (gold > g_lglobal:getAccount():getPlayer():getPlayerGold()) then
            that.price:setColor(g_lglobal.tConstant.COLOR_RED);
        else
            that.price:setColor(ccc3(255, 255, 255));
        end
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_CURRENCYCHANGE, run));
end
