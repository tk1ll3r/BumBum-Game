-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/26
-- 此文件由[BabeLua]插件自动生成

LSceneShop = class("LSceneShop", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_MALL), "CCNode"):getChildByTag(g_lglobal.SCENEID_MALL), "DNDScene");
end );

m = LSceneShop;

m.pUILayer = nil;
m.pPageView = nil;
m.pTempalImte = nil;
m.pTempalPane = nil;
m.pClostBtn = nil;
m.tTab = { };
m.isLoadPage = { };

m.tGold = { }; -- 货币控件

SHOP_TYPE_YX = 16; -- 英雄
SHOP_TYPE_ZB = 17; -- 装备
SHOP_TYPE_SQ = 18; -- 神器
SHOP_TYPE_QT = 19; -- 其他

m.iSelectType = SHOP_TYPE_YX;

m.iUpdateSchedule = 0;
m.isRun = true;
m.tMsgUuid = { };

m.pRightBtn = nil;
m.pLiftBtn = nil;
m.pLabelRef = nil;
m.pGetBuyOKEffect = nil;

m.iTeachSetp = 0;
m.pTeachVector = nil;           -- 教学箭头

m.pLayerSkin = nil; --皮肤层
m.pListViewHero = nil; -- 英雄列表
m.pListViewSkin = nil; --英雄皮肤列表
m.pTempHero = nil; --英雄模板
m.pTempSkin = nil; --皮肤模板
m.pTempSkin2 = nil; --期待皮肤模板
m.pCurrSelectHero = nil; --当前选中的英雄
m.pCurrBuySkinBtn = nil; --当前购买的皮肤的购买按钮
m.tHeroData1 = nil; --已经拥有皮肤的英雄列表，且玩家拥有该英雄
m.tHeroData2 = nil; --已经拥有皮肤的英雄列表，且玩家没有该英雄
m.tMySkin = {}; --玩家拥有的皮肤列表
m.ITEM_TYPE_SKIN = 40; --皮肤的物品类型
m.iScheduleCountDown = 0;--倒计时调度
m.iSkinShopType = 21; --皮肤商店类型
m.iShopHeroId = 0;
m.uuId = 0;

function LSceneShop:lInit()
    return true;
end

function LSceneShop:lInitUI()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_shangdian_zahuo_pifu.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    self:AddNetEventListener(MAIN_TRATE, TRATE_GetMarketListOk)
    self:AddNetEventListener(MAIN_TRATE, TRATE_BuyItemsOk)
    self:AddNetEventListener(MAIN_TRATE, TRATE_GetPretendSkinInfo)

    self.pRefTimeInfo = _.getLabelByName(pLayout, 'txtRefreshTime');
    self.pLayerSkin = clscast(self.pUILayer:getWidgetByName('imgPifu'), "ImageView");
    self.pLayerSkin:setScale(0)
    if g_lglobal.tSDKConfig.SDK_MODE == 'VN' then
        for i = 0, 5 do
            local str = 'chb' .. i;
            local tab = self.pUILayer:getWidgetByName(str);
            if (i == 0) then
                tab:setVisible(false)
                tab:setScale(0)
            end
            tab:setPositionY(tab:getPositionY() + 50)
        end
    end
end

function LSceneShop:lOnEnter()
    --提前加载UI，不然等监听消息到会有短暂的黑屏
    self:lInitUI(); 
    --获取传过来的购买皮肤对应的英雄ID参数
    local params = g_lglobal:getGotoSceneParams()
    if (params ~= nil) then
        self.iShopHeroId = params.paramA
        if (self.iShopHeroId == nil) then
            self.iShopHeroId = 0;
        end
    end
    --[[
    第一步：监听背包消息
    第二步：监听到背包消息，再监听外装消息
    第三步：背包消息和外装消息都监听到后，再调用self:initAfter()开始初始化
    --]]
    local runFirst = function()
        g_lglobal.pSysMessge:unsubscribe(self.uuId);
        self.uuId = 0;
        local runSecend = function()
            g_lglobal.pSysMessge:unsubscribe(self.uuId);
            self.uuId = 0;
            self:initAfter(); --只有背包和外装数据都获取到了再初始化
        end
        local dressInfo = g_lglobal:getMyDressData();
        if (dressInfo ~= nil) then
            runSecend();
        else
            self.uuId = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GETMYDRESSOK, runSecend);
            table.insert(self.tMsgUuid, self.uuId);
        end
    end
    self.uuId = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_ALLBAGDATA, runFirst);
    table.insert(self.tMsgUuid, self.uuId);
    g_lglobal:getAccount():getBagData();
end

function LSceneShop:initAfter()
    --self:lInitUI();
    self:lInitControl();

    if g_lglobal.tSDKConfig.SDK_MODE ~= 'VN' then
        self:lInitSkinLayer();
    end

    local params = g_lglobal:getGotoSceneParams();
    if (params == nil) then
        return;
    end

    local iType = params.paramA;

    if (iType == 4) then
        self:lTabLoadData(4);
    elseif (iType == 3) then
        self:lTabLoadData(3);
    elseif (iType == 2) then
        self:lTabLoadData(2);
    else
        if g_lglobal.tSDKConfig.SDK_MODE == 'VN' then
            self:lTabLoadData(1);
        else
            self:lDataLoading();
        end
    end

    self:lUpData();
    self:lSetMoney();
    self:lAddMsg();

    self:lCheckHasNewTeach();
end

function LSceneShop:lTabLoadData(iType)
    local isLoad = false;
    for k, v in pairs(self.tTab) do
        local node = clscast(v, 'CheckBox')
        if (node ~= nil) then
            if (node:getTag() == iType) then
                node:setSelectedState(true);
                self:lcheck(node, 2);
                isLoad = true;
                break;
            end
        end
    end
    if (isLoad == false) then
        self:lDataLoading();
    end
end

function LSceneShop:lDataLoading()
    -- 请数据
    if (g_lglobal.iSysTime > g_lglobal.iShopRefTime) and(g_lglobal.iShopRefTime > 0) then
        -- 商城的数据
        for k, v in pairs(g_lglobal.tShopData) do
            CC_SAFE_RELEASE(clscast(v, 'CCObject'));
        end
        g_lglobal.tShopData = { };
    end

    local buf = g_lglobal.tShopData[self.iSelectType];
    if (buf ~= nil) then
        self:lInitPage(buf);
    else
        self:lLoadData(self.iSelectType);
    end
end

function LSceneShop:lAddMsg()
    local callback = function()
        self:lRefGold();
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_CURRENCYCHANGE, callback));
end

-- 设置货币
function LSceneShop:lSetMoney()
    local pPanlen = self.pUILayer:getWidgetByName('panelPlayerMoney');
    local node = DNDPlayerMoney:create();
    pPanlen:addNode(clscast(node, 'CCNode'));
end


function LSceneShop:lOnNetRecv(buf)
    if buf.iMainType == MAIN_TRATE then
        if buf.iSubType == TRATE_GetMarketListOk then

            for k, v in pairs(buf.aBuyId) do
                buf.aOriginalGold[k] = buf.aOriginalGold[k] * buf.aGoodsNum[k];
                buf.aDiscountGold[k] = buf.aDiscountGold[k] * buf.aGoodsNum[k];
            end

            local pData = LLoginDispose.new();
            g_lglobal.iShopRefTime = pData:lCountRefTimes();

            CC_SAFE_RELEASE(g_lglobal.tShopData[buf.iShopType]);
            g_lglobal.tShopData[buf.iShopType] = buf;
            -- +1 --
            clscast(g_lglobal.tShopData[buf.iShopType], 'CCObject'):retain();

            if (self.iSelectType == buf.iShopType) then
                self:lInitPage(buf);
            end
            self.isRun = true;
            self.isHaveSetTime = false;
        elseif buf.iSubType == TRATE_BuyItemsOk then
            self:lBuyOk(buf);
        elseif(buf.iSubType == TRATE_GetPretendSkinInfo) then
            local temp ={};
            temp.tBuyId = buf.tBuyId;
            temp.tSkinId = buf.tSkinId;
            temp.tOriginalGold = buf.tOriginalGold;
            temp.tDiscountGold = buf.tDiscountGold;
            temp.tGoldType = buf.tGoldType;
            temp.tUseTime = buf.tUseTime;
            temp.iHeroId = buf.iHeroId;
            table.insert(g_lglobal.tHeroSkinCache,temp);
            self:lCreateSkinList(buf);
        end
    end
end


function LSceneShop:lLoadData(iType)
    self.isRun = false;
    local buf = LNetGetShopList.new();
    buf.iShopType = self.iSelectType;
    lSend(buf, self, true);

end

function LSceneShop:lUpData()

    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
        self.iUpdateSchedule = 0;
    end

    self.isHaveSetTime = false;
    local leftTime = g_lglobal.iShopRefTime - g_lglobal.iSysTime;
    if self.pRefTimeInfo then
        if (leftTime / 3600) >= 1 then
            local n = math.floor(leftTime / 3600);
            local str = string.format(g_lglobal:getClientText("E_REF_HOUR"), n);
            str = g_lglobal:getClientText('E_SHOP_REF_TIME') .. str;
            self.pRefTimeInfo:setText(str);
            self.isHaveSetTime = true;
        else
            local str = string.format("%02d:%02d", math.floor(leftTime / 60), leftTime % 60);
            str = g_lglobal:getClientText('E_SHOP_REF_TIME') .. str;
            self.pRefTimeInfo:setText(str);
        end
    end

    local that = self;
    local run = function()
        if (that.isRun == false) then return; end
        local leftTime = g_lglobal.iShopRefTime - g_lglobal.iSysTime;
        if (leftTime / 3600) < 1 then
            local str = string.format("%02d:%02d", math.floor(leftTime / 60), leftTime % 60);
            str = g_lglobal:getClientText('E_SHOP_REF_TIME') .. str;
            that.pRefTimeInfo:setText(str);
        elseif that.isHaveSetTime == false then
            local n = math.floor(leftTime / 3600);
            local str = string.format(g_lglobal:getClientText("E_REF_HOUR"), n);
            str = g_lglobal:getClientText('E_SHOP_REF_TIME') .. str;
            that.pRefTimeInfo:setText(str);
            that.isHaveSetTime = true;
        end
        -- 请数据
        if (g_lglobal.iSysTime > g_lglobal.iShopRefTime) and(g_lglobal.iShopRefTime > 0) then
            -- 商城的数据
            for k, v in pairs(g_lglobal.tShopData) do
                CC_SAFE_RELEASE(clscast(v, 'CCObject'));
            end
            g_lglobal.tShopData = { };

            that:lLoadData(that.iSelectType);
            that.isHaveSetTime = false;
        end
    end
    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(run, 1, false);
end

function LSceneShop:lOnCheck()
    return function(pSend, iType)
        if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
            clscast(pSend, 'CheckBox'):setSelectedState(true);
            return;
        end

        self:lcheck(pSend, iType);
    end
end

function LSceneShop:lcheck(pSend, iType)
    if (pSend:getTag() == 0) then
        --什么都不做
    elseif (pSend:getTag() == 1) then
        self.iSelectType = SHOP_TYPE_YX;
    elseif (pSend:getTag() == 2) then
        self.iSelectType = SHOP_TYPE_ZB;
    elseif (pSend:getTag() == 3) then
        self.iSelectType = SHOP_TYPE_SQ;
    elseif (pSend:getTag() == 4) then
        self.iSelectType = SHOP_TYPE_QT;
    end

    for i = 1,#self.tTab do
        local node = clscast(self.tTab[i], 'CheckBox');
        local fonA = node:getChildByName('Label_00');
        local fonB = node:getChildByName('Label_01');
        if (node:getTag() ~= pSend:getTag()) then
            node:setSelectedState(false);
            fonA:setVisible(false);
            fonB:setVisible(true);
            if (i == 1) then
                local hotA = node:getChildByName('imgHot_00');
                local hotB = node:getChildByName('imgHot_01');
                hotA:setVisible(false);
                hotB:setVisible(true);
            end
        else
            fonA:setVisible(true);
            fonB:setVisible(false);
            if (i == 1) then
                local hotA = node:getChildByName('imgHot_00');
                local hotB = node:getChildByName('imgHot_01');
                hotA:setVisible(true);
                hotB:setVisible(false);
            end
        end
    end

    if (pSend:getTag() == 0) then
        self.pPageView:setScale(0);
        self.pLayerSkin:setScale(1);
        self.pRightBtn:setVisible(false);
        self.pLiftBtn:setVisible(false);
        self.pLabelRef:setVisible(false);
    else
        self.pPageView:setScale(1);
        self.pLayerSkin:setScale(0);
        self.pRightBtn:setVisible(true);
        self.pLiftBtn:setVisible(true);
        self.pLabelRef:setVisible(true);
        -- 请数据
        if (g_lglobal.iSysTime > g_lglobal.iShopRefTime) and(g_lglobal.iShopRefTime > 0) then
            -- 商城的数据
            for k, v in pairs(g_lglobal.tShopData) do
                CC_SAFE_RELEASE(clscast(v, 'CCObject'));
            end
            g_lglobal.tShopData = { };
        end

        local buf = g_lglobal.tShopData[self.iSelectType];
        if (buf ~= nil) then
            self:lInitPage(buf);
        else
            self:lLoadData(self.iSelectType);
        end
    end
end

-- 初始化控件
function LSceneShop:lInitControl()
    self.tTab = { };
    self.tGold = { };
    self.pPageView = self.pUILayer:getWidgetByName('PagetView_196');
    self.pPageView = clscast(self.pPageView, 'PageView');
    self.pPageView:setScale(0);

    self.pTempalImte = self.pUILayer:getWidgetByName('imgGoodsItem');

    for i = 0, 5 do
        local str = 'chb' .. i;
        local tab = self.pUILayer:getWidgetByName(str);
        tab:setTag(i);
        if (i == 0) then
            clscast(tab, 'CheckBox'):setSelectedState(true);
        end
        clscast(tab, 'CheckBox'):addEventListenerCheckBox(self:lOnCheck());
        table.insert(self.tTab, tab);
    end

    self.pClostBtn = self.pUILayer:getWidgetByName('btnBack');
    local onClose = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil, true)
        end
    end
    self.pClostBtn:addTouchEventListener(onClose);

    self.pTempalPane = self.pUILayer:getWidgetByName('Panel_page');

    self.pRightBtn = self.pUILayer:getWidgetByName('btnXia');
    self.pLiftBtn = self.pUILayer:getWidgetByName('btnShang');
    self.pLabelRef = self.pUILayer:getWidgetByName('txtRefreshTime');
    self.pLabelRef:setVisible(false);
    self.pRightBtn:setTouchEnabled(true);
    self.pLiftBtn:setTouchEnabled(true);
    self.pRightBtn:addTouchEventListener(self:lOnDown());
    self.pLiftBtn:addTouchEventListener(self:lOnUp());

end

function LSceneShop:lOnDown()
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

function LSceneShop:lOnUp()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end;
        local n = clscast(self.pPageView, 'PageView'):getCurPageIndex();
        if (n - 1) >= 0 then
            clscast(self.pPageView, 'PageView'):scrollToPage(n - 1);
        end
    end
end


function LSceneShop:lOnEquipPageChange()
    return function(pSend, iType)
        if (iType ~= PAGEVIEW_EVENT_TURNING) then return; end;
        local count = clscast(self.pPageView, 'PageView'):getCurPageIndex();
        self:lLoadPage(count + 1);
        self:lIsShowBtn(count);
    end
end


function LSceneShop:lLoadPage(page)
    if (self.isLoadPage[page + 1] == true) or(self.isLoadPage[page + 1] == nil) then return; end

    local pPages = self.pPageView:getPages();
    local count = pPages:count();
    if (page >= count) then return; end

    local buf = g_lglobal.tShopData[self.iSelectType];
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

--        -- 新手教学
--        if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_SHOP and g_lglobal:getOptionsTeachStep() == 2) then
--            if self.iTeachSetp == 2 and i == 1 then
--                if self.iSelectType == SHOP_TYPE_QT then
--                    self:lUpdateNewTeachSetp();
--                    self.pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi");
--                    self.pTeachVector = clscast(self.pTeachVector, 'DNDSprite');
--                    self.pTeachVector:playRepeat();
--                    self.pTeachVector:setTag(9999);
--                    self.pTeachVector:setRotation(-90);
--                    self.pTeachVector:setPosition(ccp(126, -82));
--                    item:addNode(self.pTeachVector, 10);
--                end
--            end
--        end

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

function LSceneShop:lIsShowBtn(page)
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
function LSceneShop:lInitPage(buf)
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
function LSceneShop:lRefItem(data, item, isAdd)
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
        local pHot = item:getChildByName('imgHot');
        pHot:setVisible(true);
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

function LSceneShop:lonBuy()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end;
        local i = pSend:getTag();
        local buf = g_lglobal.tShopData[self.iSelectType];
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
        t.buyType = self.iSelectType;

--        -- 新手教学
--        if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_SHOP and g_lglobal:getOptionsTeachStep() == 2) then
--            if self.iTeachSetp == 3 then
--                self:lUpdateNewTeachSetp();
--            end
--        end

        local node = LLayerBuyGoods.new();
        node.iParent = self;
        node:lSetData(t);
        local pLNode = clscast(self, "CCNode");
        pLNode:addChild(clscast(node, 'CCNode'));

    end
end

-- 打折
function LSceneShop:lItemDispose(item, iType, count, isBuy)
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

function LSceneShop:lRefGold()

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

function LSceneShop:lBuyOk2(buf)
    local iType = buf.iType;
    local ibuyId = buf.iBuyId;
    local times = buf.iTime;

    local data = g_lglobal.tShopData[iType];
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
function LSceneShop:lBuyOk(buf)
    local iType = buf.iShopLevel;
    local ibuyId = buf.shopItemId;
    local times = buf.iTime;
    local iBuyItemNum = 0;
    local shopItemId = 0;

    if (iType == self.iSkinShopType) then
        for k,v in pairs(g_lglobal.tHeroSkinCache) do
            for k1,v1 in pairs(v.tBuyId) do
                if (v1 == ibuyId) then
                    table.insert(self.tMySkin, self.pCurrBuySkinBtn:getTag());
                    local parent = clscast(self.pCurrBuySkinBtn:getParent(), "ImageView");
                    local pBtnBuy = clscast(UIHelper:seekWidgetByName(parent, "bntBuySkin"), "Button");
                    local pImgHave = clscast(UIHelper:seekWidgetByName(parent, "imgAlreadyHave"), "ImageView");
                    if (pBtnBuy ~= nil and pImgHave ~= nil) then
                        pBtnBuy:setScale(0);
                        pImgHave:setScale(1);
                    end
                end
            end
        end
    end

    local data = g_lglobal.tShopData[iType];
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

function LSceneShop:lBuyOkEffect(shopItemId, iBuyItemNum)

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


function LSceneShop:lOnExit()

    -- 结束新手
    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_SHOP and g_lglobal:getOptionsTeachStep() == 2) then
        g_lglobal:setTeachStep(g_lglobal.DEF_NEWTEACH_GUIDE_STRENGTHEN_WEAPON2);
        g_lglobal:setOptionsTeachStep(1);
    end

    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
        self.iUpdateSchedule = 0;
    end

    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    self:removeNetEventListener(MAIN_TRATE, TRATE_GetMarketListOk)
    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyItemsOk)
    --[[
    if self.iScheduleCountDown > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iScheduleCountDown);
    end
    --]]
end

-- 更新新手教学步骤
--[[
function LSceneShop:lUpdateNewTeachSetp()
    if self.iTeachSetp <= 0 then
        return;
    end

    local lTeachCallBack = function()
        self:lUpdateNewTeachSetp();
        cclog("lTeachCallBack");
    end

    local pCallFunc = CCCallFunc:create(lTeachCallBack);


    if self.iTeachSetp == 1 then
        -- 添加箭头
        local panelShengqi = clscast(self.pUILayer:getWidgetByName("Panel_di"), "Layout");
        self.pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
        self.pTeachVector = clscast(self.pTeachVector, 'DNDSprite')
        self.pTeachVector:playRepeat()
        self.pTeachVector:setTag(9999)
        self.pTeachVector:setPosition(ccp(440, -136));
        panelShengqi:addNode(self.pTeachVector, 999);

        -- 禁用按钮
        for k, v in pairs(self.tTab) do
            local node = clscast(v, 'CheckBox')
            if (node ~= nil and k ~= 4) then
                node:setTouchEnabled(false);
            end
        end

        self.iTeachSetp = 2;

    elseif self.iTeachSetp == 2 then

        if self.pTeachVector ~= nil then
            self.pTeachVector:setVisible(false);
            self.pTeachVector:removeFromParentAndCleanup(true);
            self.pTeachVector = nil;
        end
        self.iTeachSetp = 3;

    elseif self.iTeachSetp == 3 then

        g_lglobal:setOptionsTeachStep(1);
        self.iTeachSetp = 0;

        if self.pTeachVector ~= nil then
            self.pTeachVector:setVisible(false);
        end

        -- 开启按钮
        for k, v in pairs(self.tTab) do
            local node = clscast(v, 'CheckBox')
            if (node ~= nil) then
                node:setTouchEnabled(true);
            end
        end

        --        --引导退出不强制
        --        local backBtn = self.pUILayer:getWidgetByName("btnBack");
        --        local pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi");
        --        pTeachVector = clscast(pTeachVector, 'DNDSprite');
        --        pTeachVector:playRepeat();
        --        pTeachVector:setTag(9999);
        --        pTeachVector:setRotation(-90);
        --        backBtn:addNode(pTeachVector, 999);

    end
end
]]--

-- 检测新手教学
function LSceneShop:lCheckHasNewTeach()

    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_SHOP and g_lglobal:getOptionsTeachStep() == 2) then

--        self.iTeachSetp = 1;
--        self:lUpdateNewTeachSetp();

        local lTeachCallBack = function()
            --结束新手教学
            g_lglobal:setTeachStep(g_lglobal.DEF_NEWTEACH_GUIDE_STRENGTHEN_WEAPON2);
            g_lglobal:setOptionsTeachStep(1);
        end

        local pCallFunc = CCCallFunc:create(lTeachCallBack);

        local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer");
        teachLayer:showTeachConversation(g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_SHOP, 3, pCallFunc);
        clscast(self, "CCNode"):addChild(teachLayer);

    end
end

-------------------------------------------------------------------皮肤-------------------------------------------------------------------
function LSceneShop:lInitSkinLayer()
    self.pLayerSkin:setScale(1);
    self.pListViewHero = clscast(self.pLayerSkin:getChildByName("listHero"),"ListView");
    self.pListViewHero:removeAllItems();
    self.pListViewHero:addEventListenerScrollView(self:lScrollListViewHero());
    self.pListViewSkin = clscast(self.pLayerSkin:getChildByName("ListSkin"),"ListView");
    self.pListViewSkin:removeAllItems();
    self.pTempHero = self.pLayerSkin:getChildByName("imgHero");
    self.pTempHero:setVisible(false);
    self.pTempSkin = clscast(self.pLayerSkin:getChildByName("panelSkin00"), "Layout");
    self.pTempSkin:setVisible(false);
    self.pTempSkin2 = clscast(self.pLayerSkin:getChildByName("panelSkin01"), "Layout");
    self.pTempSkin2:setVisible(false);
    --找到背包中玩家已经拥有的皮肤，放在成员self.tMySkin中
    self:lFindMySkin();
    --构建英雄列表
    local tHeroData1, tHeroData2 = self:lGetHeroData();
    self.tHeroData1 = tHeroData1;
    self.tHeroData2 = tHeroData2;
    for k, v in pairs(tHeroData1) do
        local heroItem = self:lCreateHeroItem(v.iItemId);
        self.pListViewHero:pushBackCustomItem(heroItem);
    end
    for k, v in pairs(tHeroData2) do
        local heroItem = self:lCreateHeroItem(v.iItemId);
        local pImgIcon = clscast(heroItem:getChildByName("imgKuang"), "ImageView");
        DNDUiHelper:addColorGray(pImgIcon:getNodeByTag(8888), true);
        self.pListViewHero:pushBackCustomItem(heroItem);
    end
    --创建完英雄列表后模拟点击第一个英雄
    local pSelectItem = self:lSelectItemByHeroId(self.iShopHeroId);
    if (pSelectItem ~= nil) then
        self:lOnHeroIconClick()(pSelectItem,TOUCH_EVENT_ENDED);
    end
end
--寻找需要模拟点击的英雄
function LSceneShop:lSelectItemByHeroId(heroId)
    if (heroId == 0) then
        return clscast(self.pListViewHero:getItem(0),"ImageView");
    end
    local pItemArray = self.pListViewHero:getItems();
    local heroNum = pItemArray:count()
    for i = 0, heroNum - 1 do
        local pListItem = clscast(self.pListViewHero:getItem(i), "ImageView");
        if (pListItem:getTag() == heroId) then
            return pListItem;
        end
    end
    return clscast(self.pListViewHero:getItem(0),"ImageView");
end
--英雄列表滚动回调
function LSceneShop:lScrollListViewHero()
    return function(pSend, iType)
        local pImgUp = clscast(self.pLayerSkin:getChildByName("imgJiantou1"),"ImageView");
        local pImgDown = clscast(self.pLayerSkin:getChildByName("imgJiantou"),"ImageView");
        if (pImgUp ~= nil and pImgDown ~= nil) then
            pImgUp:setVisible(false);
            pImgDown:setVisible(false);
        end
        if (iType == SCROLLVIEW_EVENT_BOUNCE_TOP) then
            pImgUp:setVisible(false);
            return;
        end
        if (iType == SCROLLVIEW_EVENT_BOUNCE_BOTTOM) then
            pImgDown:setVisible(false);
            return;
        end
        local pContainer = clscast(self.pListViewHero:getInnerContainer(), "CCNode");
        local posY = pContainer:getPositionY();
        local scrollHeight = pContainer:getSize().height - self.pListViewHero:getSize().height;
        
        if scrollHeight <= 0 then
            return;
        end
        if (posY > -scrollHeight) then
            pImgUp:setVisible(true);
        else
            pImgUp:setVisible(false);
        end

        if (posY < 0) then
            pImgDown:setVisible(true);
        else

            pImgDown:setVisible(false);
        end
    end
end
--找到玩家拥有的皮肤列表
function LSceneShop:lFindMySkin()
    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();
    local bagLen = bagInfo.vItemId:size();
    local goodsLen = g_lglobal:getOriginalNum();
    for i=0, goodsLen-1 do
        local goods = g_lglobal:getOriginalGoodsIndex(i);
        if (goods ~= nil) then
            if (goods.type == self.ITEM_TYPE_SKIN) then
                for j = 0,bagLen-1 do
                    if (bagInfo.vItemId[j] == goods.id) then
                        local sysTime = g_lglobal.iSysTime;
                        if (bagInfo.vLastNum[j] > 0 and (bagInfo.vLastTimeMark[j] == -1 or bagInfo.vLastTimeMark[j] > sysTime)) then
                            table.insert(self.tMySkin, goods.id);
                        end
                        break;
                    end
                end
            end
        end
    end   
end
--寻找外装数据，tData1返回玩家已经获得的英雄，tData2返回玩家还未获得的英雄
function LSceneShop:lGetHeroData()
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local sex = player:getPlayerSex();
    local job = player:getJobType();
    local iHeroType = ITEM_TYPE_PRETEND;
    local iSkinType = 40;
    local tBuyData = { };
    local tData1 = { };
    local tData2 = { };
    local star = 0;
    len = g_lglobal:getOriginalNum();
    for i = 0, len - 1 do
        local goods = g_lglobal:getOriginalGoodsIndex(i);
        if (goods ~= nil) then
            if (goods.type == iHeroType) then
                if (goods.role == job) or(goods.role == 0) then
                    if (goods.sex == sex) or(goods.sex == 2) then
                        --在g_lglobal.tHeroSkin表中寻找该英雄是否有皮肤
                        for k,v in pairs(g_lglobal.tHeroSkin) do
                            if (v.hero_item_id == goods.id) then
                                local t = { };
                                t.iItemId = goods.id;
                                t.iPropId = goods.ref_item_id;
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
                                break;--找到英雄后就break,不然有可能会在表中插入重复的英雄
                            end
                        end
                    end
                end
            end
        else
            break;
        end
    end
    return tData1, tData2;
end
--根据英雄ID创建列表项
function LSceneShop:lCreateHeroItem(heroId)
    local heroItem = self.pTempHero:clone();
    heroItem:setVisible(true);
    local pImgIcon = clscast(heroItem:getChildByName("imgKuang"), "ImageView");
    if (pImgIcon ~= nil) then
        local icon = clscast(DNDGoods:create(heroId, false), 'CCNode');
        if (icon ~= nil) then
            icon:setTag(8888);
            pImgIcon:addNode(icon);
            heroItem:setTag(heroId);
            heroItem:setTouchEnabled(true);
            heroItem:addTouchEventListener(self:lOnHeroIconClick());
        end
    end
    local pImgSelect = clscast(heroItem:getChildByName("imgLiang"),"ImageView");
    if (pImgSelect ~= nil) then
        pImgSelect:setVisible(false);
    end
    return heroItem;
end
--英雄图标点击回调
function LSceneShop:lOnHeroIconClick()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local heroItem = clscast(pSend,"ImageView");
        if (self.pCurrSelectHero == heroItem) then
            return;
        end
        if (self.pCurrSelectHero ~= nil) then
            local pImgSelect = clscast(self.pCurrSelectHero:getChildByName("imgLiang"),"ImageView");
            pImgSelect:setVisible(false);
        end
        local pImgSelect = clscast(heroItem:getChildByName("imgLiang"),"ImageView");
        pImgSelect:setVisible(true);
        self.pCurrSelectHero = heroItem;
        --每次重新加载一个英雄的皮肤的时候，先去除上一个英雄皮肤的schedule
        --[[
        if self.iScheduleCountDown > 0 then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iScheduleCountDown);
            self.iScheduleCountDown = 0;
        end
        --]]
        --点击一个不同的英雄的时候，把self.pCurrBuySkinBtn设为空
        self.pCurrBuySkinBtn = nil;
        self:lLoadSkinData(heroItem:getTag());
    end
end
--加载皮肤数据
function LSceneShop:lLoadSkinData(heroId)
    --先在缓存中寻找数据，如果没有就向服务器申请
    for k,v in pairs(g_lglobal.tHeroSkinCache) do
        if (v.iHeroId == heroId) then
            self:lCreateSkinList(g_lglobal.tHeroSkinCache[k]);
            return
        end
    end
    local pData = LNetGetHeroSkin.new();
    pData.iHeroId = heroId;
    lSend(pData, self, true);
end
--构造皮肤列表
function LSceneShop:lCreateSkinList(buf)
    self.pListViewSkin:removeAllItems();
    if (self.pCurrSelectHero:getTag() ~= buf.iHeroId) then
        return;
    end
    for k,v in pairs(buf.tSkinId) do
        local skinItem = self:lCreateSkinItem(buf,k);
        self.pListViewSkin:pushBackCustomItem(skinItem);
    end
    local skinItem2 = self.pTempSkin2:clone();
    skinItem2:setVisible(true);
    self.pListViewSkin:pushBackCustomItem(skinItem2);
end
--创建皮肤列表项
function LSceneShop:lCreateSkinItem(buf, k)
    local skinItem = self.pTempSkin:clone();
    skinItem:setVisible(true);
    local pretendId = self.pCurrSelectHero:getTag();
    local skinId = buf.tSkinId[k];
    --皮肤动画
    local pImgHero = clscast(UIHelper:seekWidgetByName(skinItem, "imgHeroAnimation00"), "ImageView");
    if (pImgHero ~= nil) then
        pImgHero:setOpacity(0);
        local heroAnimation = clscast(DNDHero:BuildHero(self:buildSkinData(pretendId, skinId)), "CCNode");
        if (heroAnimation ~= nil) then
            heroAnimation:setScale(1.5);
            pImgHero:addNode(heroAnimation, 100, 8888);
        end
    end
    --[[
    local fun = function()
        local pImgHero = clscast(UIHelper:seekWidgetByName(self.pLayerSkin, "imgHeroAnimation00"), "ImageView");
        local tag = pImgHero:getTag();
        pImgHero:setOpacity(0);
        pImgHero:removeNodeByTag(8888);
        if (pImgHero ~= nil) then
            local heroAnimation = clscast(DNDHero:BuildHero(self:buildSkinData(pretendId, skinId)), "CCNode");
            if (heroAnimation ~= nil) then
                heroAnimation:setScale(1.5);
                pImgHero:addNode(heroAnimation, 100, 8888);
            end
        end
    end
    local pDelayTime = CCDelayTime:create(0.5);
    local pCallFunc = CCCallFunc:create(fun);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
    --]]
    --名字
    local pLabelName = clscast(UIHelper:seekWidgetByName(skinItem, "txtSkinName"), "Label");
    if (pLabelName ~= nil) then
        local skinInfo = g_lglobal:getOriginalGoodsById(buf.tSkinId[k]);
        if (skinInfo ~= nil) then
            pLabelName:setText(skinInfo.name);
        end
    end
    --属性
    local pLabelAttribute = clscast(UIHelper:seekWidgetByName(skinItem, "nlbSkinItemShuxing"), "Label");
    if (pLabelAttribute ~= nil) then
        local str = self:getAttribute(buf.tSkinId[k]);
        pLabelAttribute:setText(str);
    end
    --现价（或折扣价）
    local pImgDiscountPrice = clscast(UIHelper:seekWidgetByName(skinItem, "imgShoujia"), "ImageView");
    if (pImgDiscountPrice ~= nil) then
        local pLabelPrice = clscast(pImgDiscountPrice:getChildByName("nlbXianjia"),"LabelAtlas");
        if (buf.tDiscountGold[k] ~= 0) then
            pLabelPrice:setStringValue(buf.tDiscountGold[k]);
        else
            pLabelPrice:setStringValue(buf.tOriginalGold[k]);
        end
    end
    --原价,打折标签
    local pImgOriginalPrice = clscast(UIHelper:seekWidgetByName(skinItem, "imgYuanjia"), "ImageView");
    local pImgDiscount = clscast(UIHelper:seekWidgetByName(skinItem, "imgDiscount"), "ImageView");
    if (pImgDiscount ~= nil and pImgOriginalPrice ~= nil) then
        if (buf.tDiscountGold[k] == 0) then
            pImgOriginalPrice:setVisible(false);
            pImgDiscount:setVisible(false);
        else
            local pLabelPrice = clscast(pImgOriginalPrice:getChildByName("nlbYuanjia"),"Label")
            pLabelPrice:setText(buf.tOriginalGold[k]);
            local pFntDiscount = clscast(pImgDiscount:getChildByName("fntDiscount"),"LabelBMFont");
            local str = string.format(g_lglobal:getClientText("E_SKIN_DISCOUNT"),buf.tDiscountGold[k]/buf.tOriginalGold[k]*10);
            pFntDiscount:setText(str);
        end
    end
    --使用期限
    local pLabelUseTime = clscast(UIHelper:seekWidgetByName(skinItem, "txtUseTime"), "Label");
    if (pLabelUseTime ~= nil) then
        if (buf.tUseTime[k] == -1) then -- -1表示永久
            pLabelUseTime:setText(g_lglobal:getClientText("E_EXCHANGE_ITEM_LIMIT_DAY_TITLE")..g_lglobal:getClientText("E_ROULETT_HERO_TIME_FOREVER"));
        else
            local days = buf.tUseTime[k];
            local str = string.format(g_lglobal:getClientText("E_EXCHANGE_ITEM_LIMIT_DAY"), days);
            pLabelUseTime:setText(str);
        end
    end
    --售卖期限
    local pLabelSaleTime = clscast(UIHelper:seekWidgetByName(skinItem, "txtSaleTime"), "Label");
    if (pLabelSaleTime ~= nil) then
        if (buf.tUseTime[k] == -1) then
            pLabelSaleTime:setText(g_lglobal:getClientText("E_EXCHANGE_ITEM_LIMIT_DAY_TITLE")..g_lglobal:getClientText("E_ROULETT_HERO_TIME_FOREVER"));
        else
            local sysTime = g_lglobal.iSysTime;
            --local remainTime = buf.tSaleTime[k] - sysTime;
            --self:lCountDown(pLabelSaleTime, remainTime);
        end
    end
    --隐藏选中框
    local pImgSelect = clscast(UIHelper:seekWidgetByName(skinItem, "imgSkinSelect"), "ImageView");
    pImgSelect:setVisible(false);
    --购买按钮,已经获得图标
    local pBtnBuy = clscast(UIHelper:seekWidgetByName(skinItem, "bntBuySkin"), "Button");
    local pImgHave = clscast(UIHelper:seekWidgetByName(skinItem, "imgAlreadyHave"), "ImageView");
    if (pBtnBuy ~= nil and pImgHave ~= nil) then
        pBtnBuy:setScale(0);
        pBtnBuy:setTag(skinId);
        pBtnBuy:addTouchEventListener(self:lOnBtnBuyClick());
        pImgHave:setScale(0);
        DNDUiHelper:addColorGray(pImgHave:getVirtualRenderer());
        local state = false;
        if (state == false) then
            for k,v in pairs(self.tMySkin) do
                if (v == skinId) then
                    pImgHave:setScale(1);
                    state = true;
                end
            end
        end
        if (state == false) then
            pBtnBuy:setScale(1);
        end
    end
    return skinItem;
end
function LSceneShop:getAttribute(skinId)
    local skinInfo = g_lglobal:getOriginalGoodsById(skinId);
    local skinAttribute = g_lglobal:getEquipmentAttrInfo(skinInfo.advanced_level, skinInfo.type, skinInfo.quality, 0); --第四个参数role皮肤统一配为0
    local strAttribute = "";
    if (skinAttribute.hp > 0) then
        strAttribute = strAttribute..g_lglobal:getClientText("E_INLAYATTRLAB_HP").."+"..skinAttribute.hp.." ";
    end
    if (skinAttribute.defend > 0) then
        strAttribute = strAttribute..g_lglobal:getClientText("E_INLAYATTRLAB_DEFEND").."+"..skinAttribute.defend.." ";
    end
    if (skinAttribute.attack > 0) then
        strAttribute = strAttribute..g_lglobal:getClientText("E_INLAYATTRLAB_ATTACK").."+"..skinAttribute.attack.." ";
    end
    if (skinAttribute.crit > 0) then
        strAttribute = strAttribute..g_lglobal:getClientText("E_INLAYATTRLAB_CRIT").."+"..skinAttribute.crit.." ";
    end
    if (skinAttribute.crit_rate > 0) then
        strAttribute = strAttribute..g_lglobal:getClientText("E_INLAYATTRLAB_CRITRATE").."+"..skinAttribute.crit_rate.." ";
    end
    if (strAttribute == "") then
        strAttribute = g_lglobal:getClientText("E_FRIENDINFO_NEW_NOTITLE")
    end
    return strAttribute;
end
--倒计时
function LSceneShop:lCountDown(pLabeTime, remainTime)
    if (remainTime <=0) then
        pLabeTime:setText("00:00:00");
    elseif(remainTime >86400) then --大于一天，“xx天xx小时”格式
        local  str1 = string.format("%d",math.floor(remainTime/86400))..g_lglobal:getClientText("E_TXTTPL_3")..string.format("%d",math.floor((remainTime%86400)/3600))..g_lglobal:getClientText("E_TXTTPL_4");
        pLabeTime:setText(str1);
    elseif(remainTime > 0 and remainTime <= 86400) then --小于一天，“xx:xx:xx”格式
        local countFunc = function ()
            if (pLabeTime == nil) then
                return;
            end
            if (remainTime <= 0) then
                pLabeTime:setText("00:00:00");
            else
                local hour = math.floor(remainTime/3600);
                local minute = math.floor((remainTime%3600)/60);
                local second = remainTime%60;
                local str2 = hour..":"..minute..":"..second;
                pLabeTime:setText(str2);
                remainTime = remainTime -1;
            end
        end
        --要在合适的时候调用unscheduleScriptEntry
        --self.iScheduleCountDown = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(countFunc, 1, false);
    end
end
--创建英雄数据
function LSceneShop:buildSkinData(pretendId, skinId)
    local pDNDAccount = g_lglobal:getAccount();
    local info = pDNDAccount:getBuildHeroInfo();
    info.accessories:push_back(pretendId);
    if (pretendId > 0) then
        info.isWearPretend = true;
    else
        info.isWearPretend = false;
    end
    local player = pDNDAccount:getPlayer();
    info.randEffect:clear();
    info.pretendId = pretendId;
    info.skinId = skinId;
    info.zhLevel = player:getBattleSpiritsLv();
    info.hasWing = false;

    return info;
end
--购买按钮回调
function LSceneShop:lOnBtnBuyClick()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local heroId = self.pCurrSelectHero:getTag();
        local skinId = clscast(pSend, "Button"):getTag();
        self.pCurrBuySkinBtn = clscast(pSend, "Button");
        --如果没有获得对应的英雄，提示获得英雄后购买
        local state = false;
        for k,v in pairs(self.tHeroData1) do
            if (v.iItemId == heroId) then
                state = true;
                break;
            end
        end
        if (state == false) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_SKIN_NEEDHAVEHERO"), 2);
            return;
        end
        for k,v in pairs(g_lglobal.tHeroSkinCache) do
            if (v.iHeroId == heroId) then
                for k1,v1 in pairs(v.tSkinId) do
                    if (v1 == skinId) then
                        --发送购买协议
                        local t = { };
                        t.buyId = v.tBuyId[k1];
                        t.iItemId = v.tSkinId[k1];
                        t.iGoodsNum  = 1;
                        t.iOriginalGold = v.tOriginalGold[k1];
                        t.iDiscountGold = v.tDiscountGold[k1];
                        t.iGoldType = v.tGoldType[k1];
                        t.iBuyTimes = 1;
                        t.buyType = self.iSkinShopType;
                        local node = LLayerBuyGoods.new();
                        node.iParent = self;
                        node:lSetData(t);
                        local pLNode = clscast(self, "CCNode");
                        pLNode:addChild(clscast(node, 'CCNode'));
                    end
                end
            end
        end
    end
end

LSceneList[g_lglobal.SCENEID_MALL] = LSceneShop;


-- endregion
