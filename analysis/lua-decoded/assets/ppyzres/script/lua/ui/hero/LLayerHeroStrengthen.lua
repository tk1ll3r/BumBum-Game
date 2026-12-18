-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LLayerHeroStrengthen = class("LLayerHeroStrengthen", function()
    return DNDScene:create(999);
end );

local m = LLayerHeroStrengthen;
m.pUILayer = nil;
m.tItems = { };
m.tGoodsItems = { }; -- goods Item
m.pSucceed = nil; -- 成功率
m.pGold = nil; -- 金币
m.pDiam = nil; -- 钻石
m.pStrengthen = nil; -- 强化按钮
m.pItemTemp = nil; -- 水晶模板
m.pStratLv = nil;  -- 开始等级
m.pEndLv = nil; -- 强化后的等级
m.pAttrText = nil; -- 强化后的属性
m.tMsgUuid = { };
m.exp = 0;
m.iStrengthenLevel = 1;
m.iZHId = 0;
m.iPretendId = 0;
m.pTouchPanlen = nil; -- 触控层
m.pCheck = nil; -- 复选
m.dSuccced = 0; -- 成功率
m.iMergeData = { };
m.isSend = false;

m.iTeachSetp = 0;
m.pTeachVector = nil;           -- 教学箭头

-- 初始化函数
function LLayerHeroStrengthen:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_wai_zhanhun_qh.json");

    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end

    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    self:AddNetEventListener(MAIN_STAR, STAR_UpgradeMedalOrPretendOk)
    self:AddNetEventListener(MAIN_STRENGTHEN, STRENGTHEN_MergeOk)
    self:AddNetEventListener(MAIN_STAR, STAR_UpgradePretendZH)

    return false;
end


function LLayerHeroStrengthen:lPlayUp()

    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_ADAMWAR and g_lglobal:getOptionsTeachStep() == 2) then
        if self.iTeachSetp > 0 and self.iTeachSetp ~= 5 then
            -- 如果在教学中不能点击
            return;
        end
    end

    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_ENABLEGOODS);
    local zp = ActionManager:shareManager():getActionByName("UI_wai_zhanhun_qh.json", "a_guan");
    zp:play();
    self.pTouchPanlen:setTouchEnabled(false);

    -- 结束
    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_ADAMWAR and g_lglobal:getOptionsTeachStep() == 2) then
        if self.iTeachSetp == 5 then
            self:lUpdateNewTeachSetp();

            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_ZHANHUN_INFO_TEACH);
        end
    end

end

function LLayerHeroStrengthen:lPlayDown()
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_DISABLEDGOODS);
    local zp = ActionManager:shareManager():getActionByName("UI_wai_zhanhun_qh.json", "a_kai");
    zp:play();
    self.pTouchPanlen:setTouchEnabled(true);

    -- 检测是否有新手教学
    if self.iTeachSetp == 0 then
        self:lCheckHasNewTeach();
    end

end

function LLayerHeroStrengthen:lCallback()

    local callback2 = function()
        self:lInitData();
        self:lClearItems();
        self:lRefNum();
        self:lRefAtrr(self.iStrengthenLevel);
        self:lRefShowData();
        self:lPlayDown();
        self.pCheck:setSelectedState(false);
        self:lShowTitle();

        local pDiam = self.pUILayer:getWidgetByName('txtZuanshi');
        pDiam:setScale(0);
    end

    local callbackBag = function()
        self:lRefNum();
    end

    local callback3 = function()
        local diam = tonumber(self.pDiam:getStringValue());
        if (g_lglobal:getAccount():getPlayer():getTickets() >= diam) then
            self.pDiam:setColor(ccc3(255, 255, 255));
        else
            self.pDiam:setColor(ccc3(255, 0, 4));
        end

        local gold = tonumber(self.pGold:getStringValue());
        if (g_lglobal:getAccount():getPlayer():getPlayerGold() >= gold) then
            self.pGold:setColor(ccc3(255, 255, 255));
        else
            self.pGold:setColor(ccc3(255, 0, 4));
        end
    end

    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_ZHDOWN, callback2));
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_UPDATEBAGCACHE, callbackBag));
    -- 刷新货币
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_CURRENCYCHANGE, callback3));

end

function LLayerHeroStrengthen:lGetStoneData()
    if (#g_lglobal.tCrystalIds > 0) then return; end
    local goodsNum = g_lglobal:getOriginalNum();
    local tData = { };
    for i = 0, goodsNum - 1 do
        local goods = g_lglobal:getOriginalGoodsIndex(i);
        if (goods.type == g_lglobal.tConstant.ITEM_ID_CRY) then
            local t = { };
            t.id = goods.id;
            t.sort = goods.sort_index;
            table.insert(tData, t);
        end
    end
    local cmp = function(a, b)
        return a.sort < b.sort;
    end
    table.sort(tData, cmp);

    for k, v in pairs(tData) do
        table.insert(g_lglobal.tCrystalIds, v.id);
    end
end


function LLayerHeroStrengthen:lMergeGoods()
    self.iMergeData = { };
    for k, v in pairs(g_lglobal.tCrystalIds) do
        local data = g_lglobal:getMergeGoodsBySourceId(v);
        if data then
            self.iMergeData[v] = data.need_num;
        else
            self.iMergeData[v] = -1;
        end
    end
end


function LLayerHeroStrengthen:lonStrengthen()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_ADAMWAR and g_lglobal:getOptionsTeachStep() == 2) then
            if self.iTeachSetp == 4 then
                self:lUpdateNewTeachSetp();
            end
        end

        if self.dSuccced < g_lglobal.tConfig.tZHlv then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_ZH_TITLE2"));
            return;
        end

        local gold = tonumber(self.pGold:getStringValue());
        if (g_lglobal:getAccount():getPlayer():getPlayerGold() < gold) then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_NOGOLD);
            return;
        end

        if self.pCheck:getSelectedState() == true then
            self:lInsurance(tonumber(self.pDiam:getStringValue()));
            return;
        end

        self:lSendData(false);

    end
end

function LLayerHeroStrengthen:lOnCheckBox()
    return function(pSend, iType)
        if (iType == CHECKBOX_STATE_EVENT_SELECTED) then
            local diam = tonumber(self.pDiam:getStringValue());
            if (g_lglobal:getAccount():getPlayer():getTickets() < diam) then
                --                DNDUiHelper:showMessage(g_lglobal:getClientText("E_ZH_TITLE1"));
                g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
                self.pCheck:setSelectedState(false);
                return;
            end
        end

        local pDiam = self.pUILayer:getWidgetByName('txtZuanshi');

        if self.pCheck:getSelectedState() == true then
            pDiam:setScale(1);
        else
            pDiam:setScale(0);
        end

    end
end

function LLayerHeroStrengthen:initUI()
    self.pStrengthen = self.pUILayer:getWidgetByName('btnQh');
    self.pStrengthen:addTouchEventListener(self:lonStrengthen());
    self.pItemTemp = self.pUILayer:getWidgetByName('imgItme2');
    self.pSucceed = clscast(self.pUILayer:getWidgetByName('txtShu'), 'Label');
    local pJp = self.pUILayer:getWidgetByName('txtJinbi');
    self.pGold = _.getLabelByName(pJp, 'txtJinbi2');
    local pZs = self.pUILayer:getWidgetByName('txtZuanshi');
    self.pDiam = _.getLabelByName(pZs, 'txtJinbi2');

    -- 开始等级
    self.pStratLv = clscast(self.pUILayer:getWidgetByName('nlbZhlv_before'), 'LabelBMFont');
    -- 强化后的等级
    self.pEndLv = clscast(self.pUILayer:getWidgetByName('nlbZhlv_after'), 'LabelBMFont');
    -- 强化后的属性
    self.pAttrText = clscast(self.pUILayer:getWidgetByName('Label_Attr'), 'Label');
    -- 战魂图标
    self.pZhTuBiao = clscast(self.pUILayer:getWidgetByName('imgZHicon'), 'ImageView');
    --
    local onTouch = function(pSend, iType) if iType == TOUCH_EVENT_ENDED then self:lPlayUp(); end end
    self.pTouchPanlen = self.pUILayer:getWidgetByName('panel_subWrap');
    self.pTouchPanlen:setTouchEnabled(false);
    self.pTouchPanlen:addTouchEventListener(onTouch);
    local pUp = self.pUILayer:getWidgetByName('Buttonup');
    pUp:addTouchEventListener(onTouch);
    pUp:setTouchEnabled(true);

    -- 保险
    self.pCheck = self.pUILayer:getWidgetByName('ChbSuo');
    self.pCheck = clscast(self.pCheck, 'CheckBox');
    self.pCheck:setSelectedState(false);
    self.pCheck:addEventListenerCheckBox(self:lOnCheckBox());

    -- 层
    --    self.pUILayer:setTouchPriority(-1);

    for i = 1, 16 do
        local str = string.format('imgAn%02d', i);
        local node = self.pUILayer:getWidgetByName(str);
        node = clscast(node, 'CCNode');
        node:removeAllNodes();
        node:setTag(-1);
        table.insert(self.tItems, node);
    end

    local listView = self.pUILayer:getWidgetByName('ListView_Item');
    listView = clscast(listView, 'ListView');

    local pGoodsItemTemp = self.pUILayer:getWidgetByName('imgItme1');

    for k, v in pairs(g_lglobal.tCrystalIds) do
        local goodsIcon = DNDGoods:create(v, false);
        local pItem = clscast(pGoodsItemTemp:clone(), 'CCNode');
        pItem:setTag(v);
        if (goodsIcon) then
            local icon = _.getImageViewByName(pItem, 'imgItem');
            icon:addNode(clscast(goodsIcon, 'CCNode'));
        else
            cclog('Error ... not goods');
        end

        local btn = pItem:getChildByName('btnHe');
        btn:setVisible(false);
        btn:setTouchEnabled(false);
        btn:setTag(v);
        btn:addTouchEventListener(self:lOnMerge());

        table.insert(self.tGoodsItems, pItem);
        listView:pushBackCustomItem(pItem);
        pItem:addTouchEventListener(self:lOnGoodsItem());
        pItem:setTouchEnabled(true);
    end

end

function LLayerHeroStrengthen:lOnMerge()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setParamA(pSend:getTag());
        g_lglobal:lGotoScene(g_lglobal.SCENEID_MERGE, pGotoParams);
    end
end

function LLayerHeroStrengthen:lInitData()
    local iPretend = g_lglobal.iTuPoPretendId;
    self.iStrengthenLevel = g_lglobal:getDressZhLevel(iPretend);
    local data = g_lglobal:getZhInfoByPretnedIdAndLevel(iPretend, self.iStrengthenLevel);
    self.iZHId = data.iZhId;
    self.iPretendId = iPretend;
    self.isSend = false;
end

function LLayerHeroStrengthen:lOnEnter()
    self:lGetStoneData();
    self:lMergeGoods();
    self:lInit();
    self:initUI();
    self:lClearItems();
    self:lCallback();
end

function LLayerHeroStrengthen:lOnGoodsItem()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        if (self.iStrengthenLevel >= 16) then return; end
        if (self.isSend == true) then return; end;

        local node = clscast(pSend, 'CCNode')
        local pNum = _.getLabelAtlasByName(node, 'count');
        local num = tonumber(pNum:getStringValue());

        local dress = g_lglobal:getMyDressByItemId(self.iPretendId);
        local level = self.iStrengthenLevel - 1;
        if (level >= 12) and(dress.star < g_lglobal.tConfig.tZHOpenStar4) then
            return;
        elseif (level >= 8) and(dress.star < g_lglobal.tConfig.tZHOpenStar3) then
            return;
        elseif (level >= 5) and(dress.star < g_lglobal.tConfig.tZHOpenStar2) then
            return;
        end

        if (num <= 0) then
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setParamA(pSend:getTag());
            pGotoParams:setTaskId(1);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_MERGE, pGotoParams);
            return;
        end

        self:lAddItme(pSend:getTag());
        self:lRefNum();
        self:lRefShowData();

        if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_ADAMWAR and g_lglobal:getOptionsTeachStep() == 2) then
            if self.iTeachSetp == 2 then
                self:lUpdateNewTeachSetp();
            end
        end
    end
end

function LLayerHeroStrengthen:lOnItme()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        if self.iTeachSetp > 0 then
            -- 如果在教学中不能点击
            return;
        end

        local node = clscast(pSend, 'CCNode'):getParent();
        node = clscast(node, 'CCNode');
        node:removeAllNodes();
        node:removeAllChildren();
        node:setTag(-1);
        self:lRefNum();
        self:lRefShowData();
    end
end

function LLayerHeroStrengthen:lRefShowData()
    self:lRefShow();

    self.exp = 0;

    for k, v in pairs(self.tItems) do
        local node = clscast(v, 'CCNode');
        if node:getTag() ~= -1 and node:getTag() ~= 0 then
            local goods = g_lglobal:getOriginalGoodsById(node:getTag());
            self.exp = goods.add_exp + self.exp;
        end
    end

    if (self.iZHId == 0) then return; end

    local goods = g_lglobal:getOriginalGoodsById(self.iZHId);

    local equip1 = g_lglobal:getEquipmentAttrInfo(self.iStrengthenLevel, goods.type, goods.quality, 0);
    local price = equip1.need_price;
    local equip2 = g_lglobal:getEquipmentAttrInfo(self.iStrengthenLevel - 1, goods.type, goods.quality, 0);

    local tatalExp = equip1.need_exp - equip2.need_exp;
    if (tatalExp < 0) then tatalExp = 1; end
    local str = string.format("%0.3f", self.exp / tatalExp);
    local n = tonumber(str) * 100;
    if (n >= 100.00) then
        str = '100%';
    elseif n == 0 then
        str = '0';
    else
        str = string.format("%0.1f%%", n);
    end

    if (n >= 100) then
        self.pSucceed:setColor(ccc3(0, 255, 67));
    elseif (n >= g_lglobal.tConfig.tZHlv) then
        self.pSucceed:setColor(ccc3(255, 195, 0));
    else
        self.pSucceed:setColor(ccc3(255, 0, 4));
    end

    local price2 = math.floor(self.exp / tatalExp * price);
    if (price2 > price) then price2 = price; end

    self.pSucceed:setText(str);
    self.pGold:setText(price2);

    if (g_lglobal:getAccount():getPlayer():getPlayerGold() >= price2) then
        self.pGold:setColor(ccc3(255, 255, 255));
    else
        self.pGold:setColor(ccc3(255, 0, 4));
    end

    self.dSuccced = n;

    self.pStrengthen:setBright(true);
    self.pStrengthen:setTouchEnabled(true);

end

-- 在强化槽加水晶
function LLayerHeroStrengthen:lAddItme(itmeId)
    local itme = self.pItemTemp:clone();
    itme = clscast(itme, 'CCNode');
    itme:addTouchEventListener(self:lOnItme());
    itme:setTouchEnabled(true);

    local goodsIcon = DNDGoods:create(itmeId, false);
    local icon = _.getImageViewByName(itme, 'imgItem');
    icon:addNode(clscast(goodsIcon, 'CCNode'));

    for k, v in pairs(self.tItems) do
        local node = clscast(v, 'CCNode');
        if (node:getTag() == -1) then
            node:setTag(itmeId);
            node:addChild(itme);
            itme:setPosition(CCPoint(0, 0));
            itme:setScale(0.89);
            local effect = DNDUiHelper:createCCBEffect('ui_hzh_fang.ccbi')
            itme:addNode(clscast(effect, 'CCNode'));

            local pMusic = DNDAudioManager:shareAudio();
            local tMusic = { 'normal/ui_zh_shuijing', 'normal/ui_zh_shuijing2' };
            pMusic:PlaySound(table:toStrings(tMusic));
            break;
        end
    end
end

-- 清空强化槽
function LLayerHeroStrengthen:lClearItems()
    local vip = g_lglobal:getAccount():getPlayer():getVipLevel();
    for k, v in pairs(self.tItems) do
        local node = clscast(v, 'CCNode');
        node:removeAllNodes();
        node:removeAllChildren();
        node:setTag(-1);
    end

    local onBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end
        local i = tonumber(pSend:getName());
        local str = string.format(g_lglobal:getClientText("E_ZH_VIP_LIMIT"), g_lglobal.tConfig.tZhVipLimit[i]);
        DNDUiHelper:showMessage(str);

    end

    local pLock = self.pUILayer:getWidgetByName('imgAnLock');
    for i = 1, 4 do
        if vip < g_lglobal.tConfig.tZhVipLimit[i] then
            local node = clscast(pLock:clone(), 'CCNode');
            local item = clscast(self.tItems[12 + i], 'CCNode');
            item:setTag(0);
            item:setName(i);
            item:addChild(node);
            item:addTouchEventListener(onBtn);
            item:setTouchEnabled(true);
            node:setPosition(CCPoint(0, 0));
            node:setScale(0.87);
        end
    end
end

-- 刷新状态
function LLayerHeroStrengthen:lRefAtrr(level)
    level = level - 1;
    local zh = g_lglobal:getOriginalGoodsById(self.iZHId);
    self.pZhTuBiao:loadTexture(UI_PATH_ICON .. zh.icon);

    local pz = self.pUILayer:getWidgetByName('Panel_ZhLv');
    pz:setVisible(false);
    local man = self.pUILayer:getWidgetByName('nlbZhlv_man');
    man:setVisible(false);

    local strAtrr = g_lglobal:lGetAdamWarDescByIdAndLevel(self.iPretendId, level + 2);

    if (level >= 15) then
        man:setVisible(true);
        self.pStrengthen:setBright(false);
        self.pStrengthen:setTouchEnabled(false);
        --        self.pStrengthen:setVisible(false);
        self.pDiam:setText('0');
        self.pDiam:setColor(ccc3(255, 255, 255));
    else
        pz:setVisible(true);
        self.pStratLv:setText('+' .. level);
        self.pEndLv:setText('+' .. level + 1);
        self.pStrengthen:setBright(true);
        self.pStrengthen:setTouchEnabled(true);
        --        self.pStrengthen:setVisible(true);
        local data = g_lglobal:getZhInfoByPretnedIdAndLevel(self.iPretendId, self.iStrengthenLevel);
        self.pDiam:setText(data.iAssurance);
        if (g_lglobal:getAccount():getPlayer():getTickets() >= data.iAssurance) then
            self.pDiam:setColor(ccc3(255, 255, 255));
        else
            self.pDiam:setColor(ccc3(255, 0, 4));
        end
        strAtrr = '+' ..(level + 1) .. '  ' .. strAtrr;
    end

    self.pAttrText:setText(strAtrr);

    self:lShowTitle();

end

function LLayerHeroStrengthen:lRefShow(isOk)
    local pNot = self.pUILayer:getWidgetByName('txtQhs');
    local pOk = self.pUILayer:getWidgetByName('txtQhcg');
    local pSucceed = self.pUILayer:getWidgetByName('txtCg');
    local pGold = self.pUILayer:getWidgetByName('txtJinbi');

    pOk:setVisible(false);
    pNot:setVisible(false);

    if isOk ~= nil then
        if isOk == true then
            pOk:setVisible(true);
        else
            pNot:setVisible(true);
        end
        pGold:setVisible(false);
        pSucceed:setVisible(false);
    else
        pGold:setVisible(true);
        pSucceed:setVisible(true);
        self.pSucceed:setText('0');
        self.pGold:setText('0');
        self.pGold:setColor(ccc3(255, 255, 255));
        self.pSucceed:setColor(ccc3(255, 0, 4));
    end
end

function LLayerHeroStrengthen:lShowTitle()
    local dress = g_lglobal:getMyDressByItemId(self.iPretendId);
    local level = self.iStrengthenLevel - 1;
    local title = self.pUILayer:getWidgetByName('txtQhsMan');
    local title2 = self.pUILayer:getWidgetByName('txtQhsMan2');
    title2:setVisible(false);
    local pSucceed = self.pUILayer:getWidgetByName('txtCg');
    local pGold = self.pUILayer:getWidgetByName('txtJinbi');
    local pDiam = self.pUILayer:getWidgetByName('txtZuanshi');
    local pCheck = self.pUILayer:getWidgetByName('imgSuo');

    local run = function()
        title:setVisible(true);
        self.pStrengthen:setBright(false);
        self.pStrengthen:setTouchEnabled(false);
        self.pStrengthen:setVisible(false);
        pSucceed:setVisible(false);
        pGold:setVisible(false);
        pDiam:setVisible(false);
        pCheck:setVisible(false);
    end

    if (level >= 15) then
        run();
        title:setVisible(false);
        title2:setVisible(true);
    elseif (level >= 12) and(dress.star < g_lglobal.tConfig.tZHOpenStar4) then
        run();
    elseif (level >= 8) and(dress.star < g_lglobal.tConfig.tZHOpenStar3) then
        run();
    elseif (level >= 5) and(dress.star < g_lglobal.tConfig.tZHOpenStar2) then
        run();
    else
        title:setVisible(false);
        self.pStrengthen:setBright(true);
        self.pStrengthen:setTouchEnabled(true);
        self.pStrengthen:setVisible(true);
        pDiam:setVisible(true);
        pCheck:setVisible(true);
    end
end

function LLayerHeroStrengthen:lRefNum()
    for k, v in pairs(self.tGoodsItems) do
        local node = clscast(v, 'CCNode');
        local count = g_lglobal:getAccount():getBagLastNumByItemId(node:getTag());
        count = count - self:lGetItemsNum(node:getTag());
        local val = _.getLabelAtlasByName(node, 'count');
        val:setStringValue(count);

        if (self.iMergeData[node:getTag()] ~= -1) then
            local btn = node:getChildByName('btnHe');
            if (count >= self.iMergeData[node:getTag()]) then
                btn:setVisible(true);
                btn:setTouchEnabled(true);
            else
                btn:setVisible(false);
                btn:setTouchEnabled(false);
            end
        end
    end
end

-- 获取已经放上去的水晶数
function LLayerHeroStrengthen:lGetItemsNum(itmeId)
    local count = 0;
    for k, v in pairs(self.tItems) do
        local node = clscast(v, 'CCNode');
        if node:getTag() == itmeId then
            count = count + 1;
        end
    end
    return count;
end

function LLayerHeroStrengthen:lOnExit()
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end

    self:removeNetEventListener(MAIN_STAR, STAR_UpgradeMedalOrPretendOk)
    self:removeNetEventListener(MAIN_STRENGTHEN, STRENGTHEN_MergeOk)
    self:AddNetEventListener(MAIN_STAR, STAR_UpgradePretendZH)
end 

function LLayerHeroStrengthen:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_STAR) then
        if (buf.iSubType == STAR_UpgradeMedalOrPretendOk) then
            if (buf.iReType ~= 3) and(buf.iReType ~= 4) then return; end

            local dress = g_lglobal:getMyDressByItemId(self.iPretendId);
            if (dress.uniqId == buf.iReUpgradeId) then
                if (self.iStrengthenLevel == buf.iLevel) then
                    self:lStrengthenResult(false, buf.iReType);
                else
                    self.iStrengthenLevel = buf.iLevel;
                    self:lStrengthenResult(true);
                end
            else
                g_lglobal:updateDressStrengthenLevel(buf.iReUpgradeId, buf.iLevel);
            end
        end
    elseif buf.iMainType == MAIN_STRENGTHEN then
        if (buf.iSubType == STRENGTHEN_MergeOk) then
            self:lRefNum();
        end
    elseif buf.iMainType == MAIN_ERROR then
        if buf.iSubType == ERROR_ProtocolError then
            g_lglobal:lShowErrorMsg(buf);
        end
    end
end


function LLayerHeroStrengthen:lSendData(isBx)
    local tUnId = { };
    for k, v in pairs(self.tItems) do
        local node = clscast(v, 'CCNode');
        if (node:getTag() > 0) then
            local uuId = g_lglobal:getBagGoodsUniqIdByItemId(node:getTag());
            table.insert(tUnId, uuId);
            g_lglobal:getAccount():refreshBagItemByUniqId(uuId, -1);
        end
    end

    local dress = g_lglobal:getMyDressByItemId(self.iPretendId);

    local pData = LNetSendZHTP.new();
    pData.iUuId = dress.uniqId;
    pData.tAddItemIds = tUnId;
    if (isBx == false) then
        pData.iType = 3;
    else
        pData.iType = 4;
    end

    lSend(pData, self, true);
    self.isSend = true;

    self.pStrengthen:setBright(false);
    self.pStrengthen:setTouchEnabled(false);
end


function LLayerHeroStrengthen:lStrengthenResult(isOk, iType)

    if (isOk == true) then
        local dress = g_lglobal:getMyDressByItemId(self.iPretendId);
        g_lglobal:updateDressStrengthenLevel(dress.uniqId, self.iStrengthenLevel);
        local pDNDAccount = g_lglobal:getAccount();
        local player = pDNDAccount:getPlayer();
        if player:getSuitPretend() == self.iPretendId then
            player:setBattleSpiritsLv(self.iStrengthenLevel);
        end
        self:lSucceed();
    else
        local that = self;
        local run = function()
            that:lRefShow(false);
            that:lClearItems();
            that:lRefAtrr(that.iStrengthenLevel);
            self.isSend = false;
        end
        local effect = nil;
        for k, v in pairs(self.tItems) do
            local node = clscast(v, 'CCNode');
            if (node:getTag() > 0) then
                node:removeAllNodes();
                node:removeAllChildren();
                local node2 = DNDUiHelper:createCCBEffect('ui_hzh_po.ccbi')
                node:addNode(clscast(node2, 'CCNode'));
                node:setTag(-1);
                effect = node2;
            end
        end

        if (effect) then
            effect:registerEndHandler(run);
            local pMusic = DNDAudioManager:shareAudio();
            local sMusic = 'normal/ui_zh_shuijingbao';
            pMusic:PlaySound(sMusic);
        end

        if iType == 4 then
            self:lShowCallback(self.exp);
        end
    end
    self:lRefNum();
    self.exp = 0;
    self.dSuccced = -1;
end

-- 成功的表现
function LLayerHeroStrengthen:lSucceed()

    local that = self;
    local run = function()
        that.isSend = false;
        that:lRefShow(true);
        that:lClearItems();
        that:lRefAtrr(that.iStrengthenLevel);
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_HERODRESSUPGRADE);
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_DISABLEDGOODS);
        local pMusic = DNDAudioManager:shareAudio();
        local sMusic = 'normal/ui_zh_shengji';
        pMusic:PlaySound(sMusic);
    end

    local item = self.pUILayer:getWidgetByName('effect');
    item = clscast(item, 'ImageView');
    local effect = DNDUiHelper:createCCBEffect('ui_hzh_sh.ccbi')
    item:setVisible(true);
    item:setOpacity(0);
    item:addNode(clscast(effect, 'CCNode'));
    effect:registerEndHandler(run);

    local pMusic = DNDAudioManager:shareAudio();
    local sMusic = 'normal/ui_zh_cheng';
    pMusic:PlaySound(sMusic);

    for k, v in pairs(self.tItems) do
        local node = clscast(v, 'CCNode');
        if (node:getTag() > 0) then
            node:removeAllNodes();
            node:removeAllChildren();
            local node2 = DNDUiHelper:createCCBEffect('ui_hzh_xiao.ccbi')
            node:addNode(clscast(node2, 'CCNode'));
            node:setTag(-1);
        end
    end

end

-- 保险界面
function LLayerHeroStrengthen:lInsurance(diam)
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_wai_zhanhun_ts.json");

    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end

    --    pUILayer:setTouchPriority(-1);

    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(pUILayer);

    local ok = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            if (g_lglobal:getAccount():getPlayer():getTickets() < diam) then
                g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
                -- DNDUiHelper:showMessage(g_lglobal:getClientText("E_TIP_DIAMOND_NOT_ENOUGH"));
                return;
            else
                self:lSendData(true);
            end
            pUILayer:removeFromParentAndCleanup(true);
        end
    end

    local close = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            pUILayer:removeFromParentAndCleanup(true);
        end
    end

    local pDiam = _.getLabelAtlasByName(pLayout, 'nlbDengji');
    pDiam:setStringValue(diam);

    if (g_lglobal:getAccount():getPlayer():getTickets() < diam) then
        pDiam:setColor(ccc3(255, 0, 4));
    end

    -- 百分比
    local pPre = _.getLabelBMFontByName(pLayout, 'BitmapLabel_80');
    pPre:setText("50%");

    -- ok
    local pOkBtn = _.getButtonByName(pLayout, 'btnQue_0');
    local pCloseBtn = _.getButtonByName(pLayout, 'btnClose');
    pOkBtn:addTouchEventListener(ok);
    pCloseBtn:addTouchEventListener(close);

    local pPanlen = _.getPanelByName(pLayout, 'panelTishi');
    local ainmation = DNDAnimation:create(clscast(pPanlen, 'CCNode'));
    ainmation:easebackout();
end

-- 显示反还材料
function LLayerHeroStrengthen:lShowCallback(exp)
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_tishilan_cailiaofan.json");

    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end

    --    pUILayer:setTouchPriority(-1);

    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(pUILayer);



    local ok = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            pUILayer:removeFromParentAndCleanup(true);
        end
    end

    local close = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            pUILayer:removeFromParentAndCleanup(true);
        end
    end

    -- ok
    local pOkBtn = _.getButtonByName(pLayout, 'btnQue');
    local pCloseBtn = _.getButtonByName(pLayout, 'btnClose');
    pOkBtn:addTouchEventListener(ok);
    pCloseBtn:addTouchEventListener(close);

    local title1 = _.getLabelByName(pLayout, 'txtShuoming0');
    title1:setText(g_lglobal:getClientText("E_ZH_TITLE3"));


    local str = string.format(g_lglobal:getClientText("E_ZH_TITLE4"), g_lglobal.tConfig.tZHFailllv * 100);
    local title2 = _.getLabelByName(pLayout, 'txtTips_1');
    title2:setText(str);

    local pItem = _.getPanelByName(pLayout, 'panelGoodsTmp');
    local listView = _.getListViewByName(pLayout, 'listviewReturnItem');

    pItem:setVisible(false);
    pItem:setScale(0);

    local tId, tNum = self:lCountMaterial(exp);
    for k, v in pairs(tId) do
        local goodsIcon = DNDGoods:create(v);
        local goods = g_lglobal:getOriginalGoodsById(v);
        local num = tNum[k];
        local item = clscast(pItem:clone(), 'CCNode');
        local pNode = _.getImageViewByName(item, 'imgItem');
        pNode:addNode(clscast(goodsIcon, 'CCNode'));
        local pName = _.getLabelByName(item, 'txtGoodsName');
        pName:setText(goods.name);
        local pNum = _.getLabelAtlasByName(item, 'txtItemNum');
        pNum:setStringValue(num);

        DNDUiHelper:setFontColorByQuality(pName, goods.border);
        item:setVisible(true);
        item:setScale(1);
        listView:pushBackCustomItem(item);
    end
end

-- 宝箱返还计算
function LLayerHeroStrengthen:lCountMaterial(exp)
    cclog("add exp %d", exp);
    local addExp = { };
    for k, v in pairs(g_lglobal.tCrystalIds) do
        local goods = g_lglobal:getOriginalGoodsById(v);
        table.insert(addExp, goods.add_exp);
    end

    local len = #g_lglobal.tCrystalIds;

    local exp = exp * g_lglobal.tConfig.tZHFailllv;

    local x, y = math.modf(exp);

    if (y >= 0.5) then
        exp = x + 1;
    else
        exp = x;
    end

    cclog("add exp %d * 0.5", exp);

    local tId = { };
    local tNum = { };

    for i = 0, len - 1 do
        local index = len - i;
        local num = math.floor(exp / addExp[index]);
        if (num > 0) then
            table.insert(tId, g_lglobal.tCrystalIds[index]);
            table.insert(tNum, num);
            exp = exp % addExp[index];
        end
    end
    return tId, tNum;
end

-- 检测新手教学
function LLayerHeroStrengthen:lCheckHasNewTeach()
    --    local lTeachCallBack = function()
    --        self:lUpdateNewTeachSetp();
    --        cclog("lTeachCallBack");
    --    end

    --    local pCallFunc = CCCallFunc:create(lTeachCallBack);

    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_ADAMWAR and g_lglobal:getOptionsTeachStep() == 2) then

        self.iTeachSetp = 1;

        --        local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer");
        --        teachLayer:showTeachConversation(g_lglobal.DEF_NEWTEACH_GUIDE_ARTIFACT, 3, pCallFunc);
        --        clscast(self, "CCNode"):addChild(teachLayer);
        self:lUpdateNewTeachSetp();

    end
end

-- 更新新手教学步骤
function LLayerHeroStrengthen:lUpdateNewTeachSetp()
    if self.iTeachSetp <= 0 then
        return;
    end

    local lTeachCallBack = function()
        self:lUpdateNewTeachSetp();
        cclog("lTeachCallBack");
    end

    local pCallFunc = CCCallFunc:create(lTeachCallBack);
    -- 面板
    local panelBg = clscast(self.pUILayer:getWidgetByName("imgWjdi"), "Layout");

    if self.iTeachSetp == 1 then
        -- 添加箭头

        self.pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
        self.pTeachVector = clscast(self.pTeachVector, 'DNDSprite')
        self.pTeachVector:playRepeat()
        self.pTeachVector:setTag(9999)

        local pStoneItme = self:lTeachGetStone();
        if pStoneItme ~= nil then
            local btnPos = pStoneItme:getWorldPosition();
            local newPos = panelBg:convertToNodeSpace(btnPos);
            self.pTeachVector:setPosition(newPos);

            panelBg:addNode(self.pTeachVector, 999);

            self.iTeachSetp = 2;
        else
            -- 没有水晶石结束教学
            g_lglobal:setOptionsTeachStep(1);
            self.iTeachSetp = 0;
        end


    elseif self.iTeachSetp == 2 then

        if self.dSuccced >= g_lglobal.tConfig.iZhQhSucceedRate then

            if self.pTeachVector ~= nil then
                self.pTeachVector:setVisible(false);
            end

            local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer");
            teachLayer:showTeachConversation(g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_ADAMWAR, 3, pCallFunc);
            clscast(self, "CCNode"):addChild(teachLayer);

            self.iTeachSetp = 3;
        end


    elseif self.iTeachSetp == 3 then



        local btnPos = self.pStrengthen:getWorldPosition();
        local newPos = panelBg:convertToNodeSpace(btnPos);

        if self.pTeachVector ~= nil then
            self.pTeachVector:setVisible(true);
            self.pTeachVector:setPosition(newPos);
        end

        self.iTeachSetp = 4;

    elseif self.iTeachSetp == 4 then

        -- 引导退出不强制
        local backBtn = self.pUILayer:getWidgetByName("Buttonup");

        local btnPos = backBtn:getWorldPosition();
        local newPos = panelBg:convertToNodeSpace(btnPos);

        if self.pTeachVector ~= nil then
            self.pTeachVector:setRotation(-90);
            self.pTeachVector:setVisible(true);
            self.pTeachVector:setPosition(newPos);
        end

        self.iTeachSetp = 5;

    elseif self.iTeachSetp == 5 then

        if self.pTeachVector ~= nil then
            self.pTeachVector:setVisible(false);

            self.iTeachSetp = 0;
        end

    end
end

-- 获取数量大于0的水晶石头
function LLayerHeroStrengthen:lTeachGetStone()
    -- 更新水晶数量
    self:lRefNum();

    local listView = self.pUILayer:getWidgetByName('ListView_Item');
    listView = clscast(listView, 'ListView');

    local items = listView:getItems();
    local count = items:count();
    if count > 1 then
        local pItem = clscast(items:objectAtIndex(1), 'ImageView');
        return pItem;
    end
    return nil;
end