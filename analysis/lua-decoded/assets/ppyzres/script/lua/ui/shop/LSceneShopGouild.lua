-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/26
-- 此文件由[BabeLua]插件自动生成

LSceneShopGouild = class("LSceneShopGouild", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.tSceneId.SCENEID_LUA_GOUILD), "CCNode"):getChildByTag(g_lglobal.tSceneId.SCENEID_LUA_GOUILD), "DNDScene");
end );

m = LSceneShopGouild;

m.pUILayer = nil;
m.pPageView = nil;
m.pTempalImte = nil;
m.pTempalPane = nil;
m.pClostBtn = nil;
m.isLoadPage = { };

m.tGold = { }; -- 货币控件
m.selectGuildLevel = 1;

m.iUpdateSchedule = 0;
m.isRun = true;
m.tMsgUuid = { };

m.pRightBtn = nil;
m.pLiftBtn = nil;
m.pGetBuyOKEffect = nil;

m.tType = { 7, 7, 7, 7, 7 };
m.tAutoType = { 6, 7, 8, 9, 10 };
m.tGuildType = { 11, 11, 11, 11, 11 };

function LSceneShopGouild:lInit()
    return true;
end

function LSceneShopGouild:lInitUI()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_shangdian_gonghui.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    self:AddNetEventListener(MAIN_TRATE, TRATE_GetShopList)
    self:AddNetEventListener(MAIN_TRATE, TRATE_GetShopListOk);
    self:AddNetEventListener(MAIN_TRATE, TRATE_BuyItemsOk)
    self:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildInfo)
end

function LSceneShopGouild:lOnEnter()
    self:lInitUI();
    self:lInitControl();
    self:lInitTab();
    self:lDataLoading();
    self:lUpData();
    self:lSetMoney();
    self:lAddMsg();
    self:lPaySprite();
end

function LSceneShopGouild:lInitTab()
    if (g_lglobal.pMyGuildInfo == nil) then
        -- 加载公会信息
        local pData = LNetGetGuildInfo.new();
        lSend(pData, self, true);
    else
        self:lLoadTab();
    end
end

function LSceneShopGouild:lPaySprite()
    --    local pMusic = DNDAudioManager:shareAudio();
    --    local tMusic = { 'Sound_Jinjishop_1', 'Sound_Jinjishop_2' };
    --    pMusic:PlaySound(table:toStrings(tMusic));
end

function LSceneShopGouild:lDataLoading()
    -- 请数据

    local buf = nil;
    if (g_lglobal.tGuildRefTime[self.selectGuildLevel] > g_lglobal.iSysTime) then
        buf = g_lglobal.tGuildShop[self.selectGuildLevel];
    end

    if (buf ~= nil) then
        self:lInitPage(buf);
        if (buf.ileftTimes > 0) then
            self.pRefBtn:setTouchEnabled(true);
            self.pRefBtn:setBright(true);
        else
            self.pRefBtn:setTouchEnabled(false);
            self.pRefBtn:setBright(false);
        end
    else
        self:lLoadGuildData(self.tAutoType[self.selectGuildLevel]);
    end
end

function LSceneShopGouild:lAddMsg()
    local callback = function()
        self:lRefGold();
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_CURRENCYCHANGE, callback));
end

-- 设置货币
function LSceneShopGouild:lSetMoney()
    local pPanlen = self.pUILayer:getWidgetByName('panelPlayerMoney');
    local node = DNDPlayerMoney:create();
    node:setMode(9);
    pPanlen:addNode(clscast(node, 'CCNode'));
end


function LSceneShopGouild:lOnNetRecv(buf)

    if buf.iMainType == MAIN_ERROR then
        if buf.iSubType == ERROR_ProtocolError then
            g_lglobal:lShowErrorMsg(buf);
            return;
        end
    end

    if buf.iMainType == MAIN_TRATE then
        if buf.iSubType == TRATE_GetShopListOk then

            for k, v in pairs(buf.aBuyId) do
                buf.aOriginalGold[k] = buf.aOriginalGold[k] * buf.aGoodsNum[k];
                buf.aDiscountGold[k] = buf.aDiscountGold[k] * buf.aGoodsNum[k];
            end

            --  local pData = LLoginDispose.new();
            --  g_lglobal.iShopRefTime = pData:lCountRefTimes();

            cclog('公会数据保存 level = %d', buf.iGuildLevel);
            CC_SAFE_RELEASE(g_lglobal.tGuildShop[buf.iGuildLevel]);
            g_lglobal.tGuildShop[buf.iGuildLevel] = buf;
            --- +1 ---
            clscast(g_lglobal.tGuildShop[buf.iGuildLevel], 'CCObject'):retain();
            local time = math.floor(buf.iLeftTime * 0.001) + g_lglobal.iSysTime;
            g_lglobal.tGuildRefTime[buf.iGuildLevel] = time;


            if (buf.ileftTimes > 0) then
                self.pRefBtn:setTouchEnabled(true);
                self.pRefBtn:setBright(true);
            else
                self.pRefBtn:setTouchEnabled(false);
                self.pRefBtn:setBright(false);
            end

            self:lInitPage(buf);
            self.isRun = true;
        elseif buf.iSubType == TRATE_BuyItemsOk then
            self:lBuyOk(buf);
        end
    elseif buf.iMainType == MAIN_GUILD then
        if (buf.iSubType == GUILD_GetGuildInfo) then
            if (g_lglobal.pMyGuildInfo ~= nil) then
                CC_SAFE_RELEASE(clscast(g_lglobal.pMyGuildInfo, 'CCObject'));
                g_lglobal.pMyGuildInfo = nil;
            end
            g_lglobal.pMyGuildInfo = buf;
            clscast(g_lglobal.pMyGuildInfo, 'CCObject'):retain();

            -- 同步数据
            g_lglobal:getAccount():getPlayer():setCommunityId(g_lglobal.pMyGuildInfo.iGuildId);
            g_lglobal:getAccount():getPlayer():setGuildName(g_lglobal.pMyGuildInfo.sGuildName);
            self:lLoadTab();
        end
    end
end

function LSceneShopGouild:lUpData()

    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
        self.iUpdateSchedule = 0;
    end

    local that = self;
    local run = function()
        if (that.isRun == false) then return; end
        local t = g_lglobal.tGuildRefTime[that.selectGuildLevel] - g_lglobal.iSysTime;
        if t >= 0 then
            local h = math.floor(t / 3600);
            local m = math.floor(t % 3600 / 60);
            local s = t % 60;
            local str = string.format('%02d:%02d:%02d', h, m, s);
            that.pTime:setText(str);
            if t == 0 then
                that:lLoadGuildData(that.tAutoType[that.selectGuildLevel]);
                g_lglobal.tGuildRefTime = { 0, 0, 0, 0, 0 };
                that.pRefBtn:setTouchEnabled(false);
                that.pRefBtn:setBright(false);
            end
        end

        -- 请数据
    end

    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(run, 1, false);

end

-- 初始化控件
function LSceneShopGouild:lInitControl()
    self.tGold = { };
    self.pPageView = self.pUILayer:getWidgetByName('PagetView_196');
    self.pPageView = clscast(self.pPageView, 'PageView');
    self.pTempalImte = self.pUILayer:getWidgetByName('imgGoodsItem');

    self.pClostBtn = self.pUILayer:getWidgetByName('btnBack');
    local onClose = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD, nil, true)
        end
    end

    local onRef = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            self:lRefShop();
        end
    end

    self.pClostBtn:addTouchEventListener(onClose);

    self.pTempalPane = self.pUILayer:getWidgetByName('Panel_page');
    self.pRightBtn = self.pUILayer:getWidgetByName('btnXia');
    self.pLiftBtn = self.pUILayer:getWidgetByName('btnShang');
    self.pRefBtn = self.pUILayer:getWidgetByName('btnShuxin01');
    self.pRefBtn:setTouchEnabled(true);
    self.pRightBtn:setTouchEnabled(true);
    self.pLiftBtn:setTouchEnabled(true);
    self.pRightBtn:addTouchEventListener(self:lOnDown());
    self.pLiftBtn:addTouchEventListener(self:lOnUp());

    self.pTime = self.pUILayer:getWidgetByName('txtShuruzi_0');
    self.pTime = clscast(self.pTime, 'Label');

    self.pRefBtn:addTouchEventListener(onRef);
    self.pRefBtn:setTouchEnabled(false);
    self.pRefBtn:setBright(false);

end

function LSceneShopGouild:lOnDown()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end;
        local n = clscast(self.pPageView, 'PageView'):getCurPageIndex();
        local pPages = self.pPageView:getPages();
        local count = pPages:count();
        if (n + 1) < count then
            clscast(self.pPageView, 'PageView'):scrollToPage(n + 1);
        end
    end
end

function LSceneShopGouild:lOnUp()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end;
        local n = clscast(self.pPageView, 'PageView'):getCurPageIndex();
        if (n - 1) >= 0 then
            clscast(self.pPageView, 'PageView'):scrollToPage(n - 1);
        end
    end
end


function LSceneShopGouild:lOnEquipPageChange()
    return function(pSend, iType)
        if (iType ~= PAGEVIEW_EVENT_TURNING) then return; end;
        local count = clscast(self.pPageView, 'PageView'):getCurPageIndex();
        self:lLoadPage(count + 1);
        self:lIsShowBtn(count);
    end
end


function LSceneShopGouild:lLoadPage(page)
    if (self.isLoadPage[page + 1] == true) or(self.isLoadPage[page + 1] == nil) then return; end

    local pPages = self.pPageView:getPages();
    local count = pPages:count();
    if (page >= count) then return; end

    local buf = g_lglobal.tGuildShop[self.selectGuildLevel];

    if (buf == nil) then return; end

    local len = #buf.aItemId;
    local n = page * 6 + 1;
    local pPage = self.pPageView:getPage(page);
    pPage = clscast(pPage, 'Layout');

    local k = 0;
    local j = 0;

    for i = n, n + 5 do
        if (i > len) then break; end
        local t = { };
        t.iItemId = buf.aItemId[i];
        t.iGoodsNum = buf.aGoodsNum[i];
        t.iOriginalGold = buf.aOriginalGold[i];
        t.iDiscountGold = buf.aDiscountGold[i];
        t.iGoldType = buf.aGoldType[i];
        t.iBuyTimes = buf.aBuyTimes[i];
        local item = self.pTempalImte:clone();
        item:setTag(i);
        self:lRefItem(t, item, true);
        item = clscast(item, 'ImageView');
        item:setRotation(-90);
        pPage:addChild(item);
        if (k % 2) == 0 then
            item:setPosition(ccp(139 * j + 2, 207));
        else
            item:setPosition(ccp(139 * j + 2, 207 + 420));
            j = j + 1;
        end
        k = k + 1;
    end
    self.isLoadPage[page + 1] = true;
end

function LSceneShopGouild:lIsShowBtn(page)
    local pPages = self.pPageView:getPages();
    local count = pPages:count();

    self.pRightBtn:setEnabled(true);
    self.pLiftBtn:setEnabled(true);

    if (page >=(count - 1)) then
        self.pRightBtn:setEnabled(false);
    end

    if (page <= 0) then
        self.pLiftBtn:setEnabled(false);
    end

end

-- 页面初始化
function LSceneShopGouild:lInitPage(buf)
    self.isLoadPage = { };
    self.pPageView:removeAllPages();
    local len = #buf.aItemId;
    local pageNum = math.ceil(len / 6);
    self.pPageView:addEventListenerPageView(self:lOnEquipPageChange());

    for i = 1, pageNum do
        table.insert(self.isLoadPage, false);
        local pPage = self.pTempalPane:clone();
        self.pPageView:addPage(clscast(pPage, 'Layout'));
    end

    if (len > 0) then
        self:lLoadPage(0);
        self.pPageView:moveToPage(0);
    end

end

-- 创建 item
function LSceneShopGouild:lRefItem(data, item, isAdd)
    local pIcon = _.getImageViewByName(item, 'imgItme');
    local num = _.getLabelAtlasByName(item, 'num');
    num:setColor(ccc3(250, 250, 250));

    local buyOk = _.getImageViewByName(item, 'imgSdFontsqzi');
    buyOk:setVisible(false);

    local name = _.getLabelByName(item, 'txtZilv');
    local goods = g_lglobal:getOriginalGoodsById(data.iItemId);
    if goods then
        name:setText(goods.name);
        name:setColor(ccc3(255, 255, 255));
    end

    local showJinbi = _.getImageViewByName(item, 'imgShoujia');
    local n0 = _.getImageViewByName(showJinbi, 'imgJinbi');
    local n1 = _.getImageViewByName(showJinbi, 'imgJzuanshi');
    local n2 = _.getImageViewByName(showJinbi, 'imgYingBi');
    local n3 = _.getImageViewByName(showJinbi, 'imgGonghuibi');

    n0:setVisible(false);
    n1:setVisible(false);
    n2:setVisible(false);
    n3:setVisible(false);

    local gold = _.getLabelAtlasByName(showJinbi, 'nlbjinbi');
    gold:setTag(data.iGoldType);
    gold:setColor(ccc3(250, 250, 250));

    if (isAdd == true) then
        table.insert(self.tGold, gold);
    end

    local buyBtn = _.getButtonByName(item, 'btnGoumai');
    local txtTime = _.getLabelByName(item, 'nlbKegou');

    local nodeDis = _.getImageViewByName(item, 'imgYuanjia');

    local isBuy = false;
    if (data.iBuyTimes <= 0) then
        isBuy = true;
    end

    local pBi = nil;

    local count = 0;

    -- 0:金币 1:钻石 2:竞技币 3:工会币
    if (data.iGoldType == 0) then
        n0:setVisible(true);
        pBi = n0;
        count = g_lglobal:getAccount():getPlayer():getPlayerGold();
    elseif (data.iGoldType == 1) then
        n1:setVisible(true);
        pBi = n1;
        count = g_lglobal:getAccount():getPlayer():getTickets();
    elseif (data.iGoldType == 2) then
        n2:setVisible(true);
        pBi = n2;
        count = g_lglobal:getAccount():getBagLastNumByItemId(920);
    elseif (data.iGoldType == 3) then
        n3:setVisible(true);
        pBi = n3;
        count = g_lglobal:getAccount():getBagLastNumByItemId(29002);
    end

    if pBi then
        pBi:setColor(ccc3(250, 250, 250));
    end

    if (data.iDiscountGold > 0) then
        nodeDis:setVisible(true);
        self:lItemDispose(nodeDis, data.iGoldType, data.iOriginalGold, isBuy);
        gold:setStringValue(data.iDiscountGold);
        if (count < data.iDiscountGold) then
            gold:setColor(ccc3(255, 0, 15));
        end
        --        local pHot = item:getChildByName('imgHot');
        --        pHot:setVisible(true);
    else
        nodeDis:setVisible(false);
        gold:setStringValue(data.iOriginalGold);
        if (count < data.iOriginalGold) then
            gold:setColor(ccc3(255, 0, 15));
        end
    end

    local strTime = string.format(g_lglobal:getClientText("E_SHOP_NOT7"), data.iBuyTimes);
    if (data.iBuyTimes == 255) then
        strTime = g_lglobal:getClientText("E_SHOP_NOT8")
    end
    txtTime:setText(strTime);

    if (pIcon:getChildByTag(99) == nil) then
        pIcon:removeAllNodes();
        local goodsIcon = DNDGoods:create(data.iItemId);
        if (goodsIcon ~= nil) then
            clscast(pIcon, 'CCNode'):addNode(clscast(goodsIcon, 'CCNode'), 0, 99);
            if (isBuy == true) then
                goodsIcon:setBright(false);
            end
        end
    else
        local node = pIcon:getChildByTag(99);
        if (isBuy == false) then
            clscast(node, 'DNDGoods'):setBright(true);
        else
            clscast(node, 'DNDGoods'):setBright(false);
        end
    end

    if (isBuy == true) then
        if pBi then
            pBi:setColor(ccc3(150, 150, 150));
        end
        gold:setColor(ccc3(150, 150, 150));
        num:setColor(ccc3(150, 150, 150));
        name:setColor(ccc3(150, 150, 150));
        item:setColor(ccc3(150, 150, 150));
        gold:setTag(5);
        buyBtn:setTouchEnabled(false);
        buyBtn:setBright(false);
        buyOk:setVisible(true);
    else
        buyBtn:setTouchEnabled(true);
        buyBtn:setBright(true);
        buyBtn:setTag(item:getTag());
        buyBtn:addTouchEventListener(self:lonBuy());
    end

    num:setStringValue(data.iGoodsNum);

end

function LSceneShopGouild:lonBuy()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end;
        local i = pSend:getTag();
        local buf = g_lglobal.tGuildShop[self.selectGuildLevel];
        if (buf == nil) then return; end

        if (i > #buf.aItemId) then return; end
        local t = { };
        t.buyId = buf.aBuyId[i];
        t.iItemId = buf.aItemId[i];
        t.iGoodsNum = buf.aGoodsNum[i];
        t.iOriginalGold = buf.aOriginalGold[i];
        t.iDiscountGold = buf.aDiscountGold[i];
        t.iGoldType = buf.aGoldType[i];
        t.iBuyTimes = buf.aBuyTimes[i];

        t.buyType = self.tGuildType[self.selectGuildLevel];

        local node = LLayerBuyGoods.new();
        node.iParent = self;
        node:lSetData(t);
        node:lSetGouildLevel(self.selectGuildLevel - 1);
        local pLNode = clscast(self, "CCNode");
        pLNode:addChild(clscast(node, 'CCNode'));
    end
end

-- 打折
function LSceneShopGouild:lItemDispose(item, iType, count, isBuy)
    local n0 = _.getImageViewByName(item, 'imgJinbi');
    local n1 = _.getImageViewByName(item, 'imgJzuanshi');
    local n2 = _.getImageViewByName(item, 'imgYingBi');
    local n3 = _.getImageViewByName(item, 'imgGonghuibi');
    n0:setVisible(false);
    n1:setVisible(false);
    n2:setVisible(false);
    n3:setVisible(false);

    -- 0:金币 1:钻石 2:竞技币 3:工会币
    local pBi = ni;
    if (iType == 0) then
        n0:setVisible(true);
        pBi = n0;
    elseif (iType == 1) then
        n1:setVisible(true);
        pBi = n1;
    elseif (iType == 2) then
        n2:setVisible(true);
        pBi = n2;
    elseif (iType == 3) then
        n3:setVisible(true);
        pBi = n3;
    end

    if (isBuy == true) then
        pBi:setColor(ccc3(150, 150, 150));
    else
        pBi:setColor(ccc3(250, 250, 250));
    end

    local pGold = _.getLabelByName(item, 'nlbYuanjia');
    pGold:setText(count);
end

function LSceneShopGouild:lRefGold()

    for k, v in pairs(self.tGold) do

        local node = clscast(v, 'LabelAtlas');
        if (node ~= nil) then
            local iType = node:getTag();
            local count = 0;
            if (iType ~= 5) then
                local gold = node:getStringValue();
                -- 0:金币 1:钻石 2:竞技币 3:工会币
                if (iType == 0) then
                    count = g_lglobal:getAccount():getPlayer():getPlayerGold();
                elseif (iType == 1) then
                    count = g_lglobal:getAccount():getPlayer():getTickets();
                elseif (iType == 2) then
                    count = g_lglobal:getAccount():getBagLastNumByItemId(920);
                elseif (iType == 3) then
                    count = g_lglobal:getAccount():getBagLastNumByItemId(29002);
                end

                if (count >= tonumber(gold)) then
                    node:setColor(ccc3(250, 250, 250));
                else
                    node:setColor(ccc3(255, 0, 15));
                end
            end
        end
    end

end

function LSceneShopGouild:lBuyOk2(buf)
    local iType = buf.iType;
    local ibuyId = buf.iBuyId;
    local times = buf.iTime;

    local data = g_lglobal.tGuildShop[self.selectGuildLevel];

    if (data == nil) then return; end

    local n = 0;
    for k, v in pairs(data.aBuyId) do
        if (v == ibuyId) then
            n = k;
            if (data.aBuyTimes[k] ~= 255) then
                data.aBuyTimes[k] = data.aBuyTimes[k] - times;
            end
            break;
        end
    end

    if (n > 0) then
        local k = n;
        local page = math.ceil(k / 6);
        local pPages = self.pPageView:getPages();
        local count = pPages:count();
        if (page <= count) then
            local pPage = self.pPageView:getPage(page - 1);
            pPage = clscast(pPage, 'Layout');
            local item = pPage:getChildByTag(k);
            item = clscast(item, 'ImageView');

            if (item ~= nil) and(data.aItemId[k] ~= nil) then
                local t = { };
                t.iItemId = data.aItemId[k];
                t.iGoodsNum = data.aGoodsNum[k];
                t.iOriginalGold = data.aOriginalGold[k];
                t.iDiscountGold = data.aDiscountGold[k];
                t.iGoldType = data.aGoldType[k];
                t.iBuyTimes = data.aBuyTimes[k];
                self:lRefItem(t, item, false);
            end

        end
    end
end

-- 购买成功
function LSceneShopGouild:lBuyOk(buf)
    local iType = buf.iShopLevel;
    local ibuyId = buf.shopItemId;
    local times = buf.iTime;
    local iBuyItemNum = 0;
    local shopItemId = 0;

    local data = g_lglobal.tGuildShop[buf.iShopLevel + 1];

    if (data == nil) then return; end

    for k, v in pairs(data.aBuyId) do
        if (v == ibuyId) then
            iBuyItemNum = data.aGoodsNum[k] * times;
            shopItemId = data.aItemId[k];
            break;
        end
    end

    if (shopItemId > 0) then
        self:lBuyOkEffect(shopItemId, iBuyItemNum);
    end
end

function LSceneShopGouild:lBuyOkEffect(shopItemId, iBuyItemNum)

    -- 特效播放完的特效
    local that = self;
    local lEndRoundCallback = function()
        clscast(that, 'CCNode'):removeChildByTag(193, true);
    end
    -- 特效对象
    self.pGetBuyOKEffect = DNDSprite:create();
    -- 注册 购买物品图标对象
    local pGoodsIcon = CCNode:create();
    self.pGetBuyOKEffect:registerCCBNodeObject('imgIcon', pGoodsIcon);
    -- 注册获得数量文本数量
    local pGoodsNum = CCLabelTTF:create();
    self.pGetBuyOKEffect:registerCCBNodeObject('txtShu', pGoodsNum);
    -- 获取播放特效
    DNDUiHelper:createCCBEffect("UI_itme.ccbi", self.pGetBuyOKEffect);
    -- 设置图标对象
    local pIconNode = pGoodsIcon:getUserObject();
    if (pIconNode ~= nil) then
        local goodsIcon = DNDGoods:create(shopItemId, false);
        local fade = function()
            clscast(goodsIcon, 'DNDGoods'):fadeOut(0.4);
        end
        local pDelayTime = CCDelayTime:create(0.85);
        local pCallFunc = CCCallFunc:create(fade);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
        clscast(pIconNode, 'CCNode'):addChild(clscast(goodsIcon, 'CCNode'));
    end
    -- 设置数量
    local pGoodsNumNode = pGoodsNum:getUserObject();
    if (pGoodsNumNode ~= nil) then
        local str = string.format("x%d", iBuyItemNum);
        clscast(pGoodsNumNode, 'CCLabelBMFont'):setString(str);
    end
    -- 注册特效播放完的操作
    self.pGetBuyOKEffect:registerEndHandler(lEndRoundCallback);

    clscast(self, 'CCNode'):addChild(self.pGetBuyOKEffect, 193, 193);
    self.pGetBuyOKEffect:setPosition(CCPoint(DNDUtil:GetWindowSizeInPixels().width * 0.5, DNDUtil:GetWindowSizeInPixels().height * 0.5));
end


function LSceneShopGouild:lOnExit()
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
        self.iUpdateSchedule = 0;
    end

    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    self:removeNetEventListener(MAIN_TRATE, TRATE_GetShopList)
    self:removeNetEventListener(MAIN_TRATE, TRATE_GetShopListOk);
    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyItemsOk)
    self:removeNetEventListener(MAIN_GUILD, GUILD_GetGuildInfo)
end

function LSceneShopGouild:lRefShop()
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_shangdian_gengxin.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        pUILayer:addWidget(pLayout);
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(pUILayer);

    local onClose = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            clscast(pUILayer, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end

    local num = 0;
    local times = 0;
    local shopType = 0;

    num = g_lglobal.tGuildShop[self.selectGuildLevel].iRefreshDiamond;
    times = g_lglobal.tGuildShop[self.selectGuildLevel].ileftTimes;

    local onQue = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            if (g_lglobal:getAccount():getPlayer():getTickets() < num) then
                g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
                clscast(pUILayer, 'CCNode'):removeFromParentAndCleanup(true);
                return;
            end
            self:lLoadGuildData2(self.tType[self.selectGuildLevel]);
            g_lglobal.tGuildRefTime = { 0, 0, 0, 0, 0 };

            g_lglobal:getAccount():getPlayer():setTickets(g_lglobal:getAccount():getPlayer():getTickets() - num);
            clscast(pUILayer, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end

    local pClose = _.getButtonByName(pLayout, 'btnClose');
    local pCancel = _.getButtonByName(pLayout, 'btnClose1');
    pClose:addTouchEventListener(onClose);
    pCancel:addTouchEventListener(onClose);

    local pQue = _.getButtonByName(pLayout, 'btnQue');
    pQue:addTouchEventListener(onQue);
    --
    local pTitle = _.getLabelByName(pLayout, 'txtShuaxin_ref');
    local pDima = _.getLabelAtlasByName(pLayout, 'nlbZuanshi_ref');
    local str = string.format(g_lglobal:getClientText('E_TIME_MALL_REF'), times);
    pTitle:setText(str);
    pDima:setStringValue(num);
end


function LSceneShopGouild:lLoadTab()
    self.tTab = { }
    local pUILayer = self.pUILayer;
    pUILayer = clscast(pUILayer, 'TouchGroup');
    for i = 1, 5 do
        local str = 'chb' .. i;
        local tab = pUILayer:getWidgetByName(str);
        tab = clscast(tab, 'CheckBox');
        tab:setTag(i);
        tab:addEventListenerCheckBox(self:lOnTab());
        table.insert(self.tTab, tab);
        if (i == 1) then
            tab:setSelectedState(true);
        end
    end
end

function LSceneShopGouild:lOnTab()
    return function(pSend, iType)
        if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
            clscast(pSend, 'CheckBox'):setSelectedState(true);
            return;
        end

        local selectGuildLevel = pSend:getTag();

        local isHave = false;
        local level = 0;
        for k, v in pairs(g_lglobal.tGuildBaseInfo) do
            if (v.shop_box_level == selectGuildLevel) then
                isHave = true;
                level = v.level;
                break;
            end
        end

        if isHave == true then
            if (level > g_lglobal.pMyGuildInfo.iGuildLevel) then
                local str = string.format(g_lglobal:getClientText("E_SHOP_NOT4"), level, pSend:getTag());
                DNDUiHelper:showMessage(str)
                clscast(pSend, 'CheckBox'):setSelectedState(false);
                return;
            end
        else
            return;
        end

        self.selectGuildLevel = pSend:getTag();
        for k, v in pairs(self.tTab) do
            clscast(v, 'CheckBox'):setSelectedState(false);
            local title1 = v:getChildByName("Label_00");
            local title2 = v:getChildByName("Label_01");
            title1:setVisible(false);
            title2:setVisible(true);
        end


        clscast(pSend, 'CheckBox'):setSelectedState(true);
        local title1 = pSend:getChildByName("Label_00");
        local title2 = pSend:getChildByName("Label_01");
        title1:setVisible(true);
        title2:setVisible(false);

        if (g_lglobal.tGuildRefTime[self.selectGuildLevel] <= g_lglobal.iSysTime) then
            self:lLoadGuildData(self.tAutoType[self.selectGuildLevel]);
        else
            self:lInitPage(g_lglobal.tGuildShop[self.selectGuildLevel])
        end

    end
end

function LSceneShopGouild:lLoadGuildData2(bShopType)
    local pData = LNetMallListGet.new();
    pData.bType = bShopType;
    pData.iPageNum = self.selectGuildLevel - 1;
    lSend(pData, self, true);
end

function LSceneShopGouild:lLoadGuildData(bShopType)
    self.isRun = false;
    local pData = LNetMallListGet.new();
    pData.bType = 6;
    pData.iPageNum = bShopType - 6;
    lSend(pData, self, true);
end

LSceneList[g_lglobal.tSceneId.SCENEID_LUA_GOUILD] = LSceneShopGouild;


-- endregion
