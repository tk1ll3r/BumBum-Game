-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/27
-- 此文件由[BabeLua]插件自动生成

LLayerBuyGoods = class("LLayerBuyGoods", function()
    return DNDScene:create(999)
end )

m = LLayerBuyGoods;
m.pUILayer = nil;
m.tData = { };
m.pGold = nil;
m.iBuyNum = 1;
m.iMyCount = 0;
m.isOk = true;
m.iParent = nil;
m.pBtnAdd = nil;
m.pBtnSub = nil;
m.iUpdateSchedule = 0;
m.iState = 0;-- 1add 2sun
m.iSelectTiem = 0;
m.pTimes = nil;
m.iMyGold = nil;
m.iGouildLevel = -1;

function LLayerBuyGoods:lInitUI()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_shangdian_goumai.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    self.pGold = nil;
    self.iBuyNum = 1
end


function LLayerBuyGoods:lSetData(data)
    self.tData = data;
    self.iGouildLevel = -1;
end

function LLayerBuyGoods:lSetGouildLevel(level)
    self.iGouildLevel = level;
end

function LLayerBuyGoods:lOnEnter()
    self.iUpdateSchedule = 0;
    self:lInitUI();

    self:lInitData();
end

function LLayerBuyGoods:lInitData()
    local pCloseBtn = self.pUILayer:getWidgetByName('btnClose');
    local onCloseBtn = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end
    pCloseBtn:addTouchEventListener(onCloseBtn);

    local goods = g_lglobal:getOriginalGoodsById(self.tData.iItemId);

    if (goods == nil) then return; end;

    local pIcon = self.pUILayer:getWidgetByName('imgItme_0');
    pIcon = clscast(pIcon, 'CCNode');
    local goodsIcon = DNDGoods:create(goods.id, false);
    pIcon:addNode(clscast(goodsIcon, 'CCNode'), 0);

    local num = pIcon:getChildByName('num_0');
    num = clscast(num, 'LabelAtlas');
    num:setStringValue(self.tData.iGoodsNum);

    local name = self.pUILayer:getWidgetByName('txtZi_1');
    name = clscast(name, 'Label');
    name:setText(goods.name);

    local myNum = self.pUILayer:getWidgetByName('txtZi_1_3');
    myNum = clscast(myNum, 'Label');
    myNum:setText(g_lglobal:getAccount():getBagLastNumByItemId(self.tData.iItemId));

    local dec = self.pUILayer:getWidgetByName('txtZi_0_1');
    dec = clscast(dec, 'Label');
    dec:setText(goods.item_desc);

    local imgD = self.pUILayer:getWidgetByName('imgDi03');
    local times = imgD:getChildByName('nlabNum');
    times = clscast(times, 'LabelAtlas');
    times:setStringValue(self.iBuyNum);
    self.pTimes = times;


    local pBtnAdd = imgD:getChildByName('Button_add');
    local pBtnSub = imgD:getChildByName('Button_sub');
    self.pBtnAdd = pBtnAdd;
    self.pBtnSub = pBtnSub;


    local myGold = 0;

    if (self.tData.iDiscountGold > 0) then
        myGold = self.tData.iDiscountGold;
    else
        myGold = self.tData.iOriginalGold;
    end

    self.pGold = self.pUILayer:getWidgetByName('nlbjinbi');
    self.pGold = clscast(self.pGold, 'LabelAtlas');
    self.pGold:setStringValue(myGold);
    self.iMyGold = myGold;

    local that = self;
    local updata = function()
        if (that.iState == 1) then
            if (os.clock() - that.iSelectTiem) > 0.1 then
                that:lAddGoods();
                that.iSelectTiem = os.clock();
            end
        elseif that.iState == 2 then
            if (os.clock() - that.iSelectTiem) > 0.1 then
                that:lSubGoods();
                that.iSelectTiem = os.clock();
            end
        end
    end

    local onAdd = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) or(iType == TOUCH_EVENT_CANCELED) then
            self.iState = 0;
            self.iSelectTiem = 0;
        else
            if (self.iUpdateSchedule == 0) then
                self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(updata, 0.05, false);
            end

            if (self.iSelectTiem == 0) then
                self:lAddGoods();
                self.iSelectTiem = os.clock();
            end

            self.iState = 1;
        end
    end

    local onSub = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) or(iType == TOUCH_EVENT_CANCELED) then
            self.iState = 0;
            self.iSelectTiem = 0;
        else
            if (self.iSelectTiem == 0) then
                self:lSubGoods();
                self.iSelectTiem = os.clock();
            end

            self.iState = 2;
        end
    end

    if (self.tData.iBuyTimes > 1) then
        imgD:setVisible(true);
        imgD:setScale(1);
        pBtnSub:setTouchEnabled(false);
        pBtnSub:setBright(false);
        pBtnAdd:addTouchEventListener(onAdd);
        pBtnSub:addTouchEventListener(onSub);
    else
        imgD:setVisible(false);
        imgD:setScale(0);
    end



    local n0 = self.pUILayer:getWidgetByName('imgJinbi');
    local n1 = self.pUILayer:getWidgetByName('imgzhuanshi');
    local n2 = self.pUILayer:getWidgetByName('imgYingBi');
    local n3 = self.pUILayer:getWidgetByName('imgGonghuibi');
    n0:setVisible(false);
    n1:setVisible(false);
    n2:setVisible(false);
    n3:setVisible(false);

    local iType = self.tData.iGoldType;

    -- 0:金币 1:钻石 2:竞技币 3:工会币
    local pBi = ni;
    local count = 0;

    if (iType == 0) then
        n0:setVisible(true);
        pBi = n0;
        count = g_lglobal:getAccount():getPlayer():getPlayerGold();
    elseif (iType == 1) then
        n1:setVisible(true);
        pBi = n1;
        count = g_lglobal:getAccount():getPlayer():getTickets();
    elseif (iType == 2) then
        n2:setVisible(true);
        pBi = n2;
        count = g_lglobal:getAccount():getBagLastNumByItemId(920);
    elseif (iType == 3) then
        n3:setVisible(true);
        pBi = n3;
        count = g_lglobal:getAccount():getBagLastNumByItemId(29002);
    end

    self.iMyCount = count;

    self:lGold();

    local buyBtn = self.pUILayer:getWidgetByName('btnQue');
    local onBuy = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            self:lBuyItem(pSend:getTag());
        end
    end
    buyBtn:setTag(iType);
    buyBtn:addTouchEventListener(onBuy);
end

function LLayerBuyGoods:lAddGoods()
    local n = self.iBuyNum;
    if (n + 1) > self.tData.iBuyTimes or(n + 1) > 100 then
        self.pBtnAdd:setTouchEnabled(false);
        self.pBtnAdd:setBright(false);
        return;
    end

    self.pBtnSub:setTouchEnabled(true);
    self.pBtnSub:setBright(true);

    if (n + 1) <= 100 then
        self.iBuyNum = n + 1;
        self.pTimes:setStringValue(self.iBuyNum);
        self.pGold:setStringValue(self.iMyGold * self.iBuyNum);
        self:lGold();
        if (self.iBuyNum) == self.tData.iBuyTimes or(n + 1) == 100 then
            self.pBtnAdd:setTouchEnabled(false);
            self.pBtnAdd:setBright(false);
        end
    end
end

function LLayerBuyGoods:lSubGoods()
    local n = self.iBuyNum;
    if ((n - 1) < 1) then
        self.pBtnSub:setTouchEnabled(false);
        self.pBtnSub:setBright(false);
        return;
    end

    self.pBtnAdd:setTouchEnabled(true);
    self.pBtnAdd:setBright(true);

    if (n - 1) >= 1 then
        self.iBuyNum = n - 1;
        self.pTimes:setStringValue(self.iBuyNum);
        self.pGold:setStringValue(self.iMyGold * self.iBuyNum);
        self:lGold();
        if self.iBuyNum <= 1 then
            self.pBtnSub:setTouchEnabled(false);
            self.pBtnSub:setBright(false);
        end
    end
end

function LLayerBuyGoods:lGold()
    if (self.iMyCount < tonumber(self.pGold:getStringValue())) then
        self.pGold:setColor(ccc3(255, 0, 15));
        self.isOK = false;
    else
        self.pGold:setColor(ccc3(255, 250, 250));
        self.isOK = true;
    end
end

function LLayerBuyGoods:lBuyItem(iType)
    if (self.isOK == false) then
        if (iType == 0) then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_NOGOLD);
            --            DNDUiHelper:showMessage(g_lglobal:getClientText("SCENEID_THEMIDASTOUCH"), 2)
        elseif (iType == 1) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
            --            DNDUiHelper:showMessage(g_lglobal:getClientText("E_TIP_DIAMOND_NOT_ENOUGH"), 2)
        elseif (iType == 2) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_TIP_COIN_NOT_ENOUGH"), 2)
        elseif (iType == 3) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_SHOP_NOT6"), 2)
        end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        return;
    else

        local pData = LNetTimeLimitMallBuyItems.new();
        pData.iTemId = self.tData.buyId;
        pData.iCount = self.tData.iGoodsNum * self.iBuyNum;
        pData.bShopType = self.tData.buyType;
        pData.bTimes = self.iBuyNum;

        if self.iGouildLevel ~= -1 then
            pData.iGouildLevel = self.iGouildLevel;
        end

        lSend(pData, self, true);

        if (iType == 0) then
            local count = g_lglobal:getAccount():getPlayer():getPlayerGold();
            g_lglobal:getAccount():getPlayer():setPlayerGold(count - tonumber(self.pGold:getStringValue()));
        elseif (iType == 1) then
            local count = g_lglobal:getAccount():getPlayer():getTickets();
            g_lglobal:getAccount():getPlayer():setTickets(count - tonumber(self.pGold:getStringValue()));
        elseif (iType == 2) then
            g_lglobal:getAccount():refreshBagItemByItemId(920, tonumber(self.pGold:getStringValue()) * -1);
        elseif (iType == 3) then
            g_lglobal:getAccount():refreshBagItemByItemId(29002, tonumber(self.pGold:getStringValue()) * -1);
        end

        if (self.iParent) then
            local t = { };
            t.iType = self.tData.buyType;
            t.iBuyId = self.tData.buyId;
            t.iTime = self.iBuyNum;
            self.iParent:lBuyOk2(t);
        end

        self:lLogAddItem(iType);


        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end
end

function LLayerBuyGoods:lLogAddItem(iType)
    --       self.tData.iItemId
    --        pData.iCount;
    --       self.pGold:getStringValue()
    --       g_lglobal:
    local itemNum = self.tData.iGoodsNum * self.iBuyNum;
    local diamondStr = self.pGold:getStringValue();
    local diamondNum = tonumber(diamondStr);
    if (iType == 1) then
        g_lglobal:lLogItemNumChange(self.tData.iItemId, itemNum, diamondNum, "", -1);
    else
        g_lglobal:lLogItemNumChange(self.tData.iItemId, itemNum, 0, "", -1);
    end

end

function LLayerBuyGoods:lOnExit()
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
        g_lgameLogic.iUpdateSchedule = 0;
    end
end

-- endregion
