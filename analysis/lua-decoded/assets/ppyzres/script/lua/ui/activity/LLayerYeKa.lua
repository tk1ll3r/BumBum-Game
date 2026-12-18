-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/1
-- 此文件由[BabeLua]插件自动生成

--

LLayerYeKa = class("LLayerYeKa", function()
    return DNDScene:create();
end );

m = LLayerYeKa;
m.pUILayer = nil;
m.pLayout = nil;
m.tMsgUuid = { };
m.iTaskId = 0;
m.iDiam = 0;
m.ykEffect = nil;

function LLayerYeKa:lOnEnter()
    if (self.pUILayer ~= nil) then
        self:lRefUI();
        self:lAddEvent();
        self:lAddEffect();
        return;
    end

    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Huodong_Yueka.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
        self.pLayout = pLayout;
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);


    self.iTaskId = 0;
    self.iDiam = 0;
    local boxId = 0;
    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == 82) then
                self.iTaskId = data.id;
                boxId = data.boxId;
                break;
            end
        end
    end

    local l = g_lglobal:getBoxInfoNum();

    for j = 0, l - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if (box.iBoxId == boxId) then
                self.iDiam = box.iCount;
                break;
            end
        end
    end

    self:lRefUI();
    self:lAddEvent();
    self:lAddEffect();

end

function LLayerYeKa:lAddEffect()
    local pEff = self.pUILayer:getWidgetByName('imgYueka');
    pEff:setOpacity(0);
    pEff:removeAllNodes();
    local effect = DNDUiHelper:createCCBEffect("ui_yueka.ccbi");
    pEff:setVisible(true);
    pEff:addNode(clscast(effect, 'CCNode'));

    local isDraw = g_lglobal.pRechargeData.isDraw;
    if isDraw == false then
        clscast(effect, 'DNDSprite'):runAnimationsForSequenceNamed(OPEN_PROCESS_CCBI_BOX_SEQ);
    end

    self.ykEffect = effect;

end

function LLayerYeKa:lAddEvent()
    local callback = function()
        self:lRefUI();
    end
    self.tMsgUuid = { };
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_ACRIVITYK, callback));
end

function LLayerYeKa:lRefUI()
    local pLayout = self.pLayout;
    if (pLayout == nil) then return; end
    local tiTle = _.getLabelByName(pLayout, 'ykDec');
    local tiTleDay = _.getLabelByName(pLayout, 'ykDJS');
    local tiTleDiam = _.getLabelByName(pLayout, 'ykZS');
    local pYL = _.getImageViewByName(pLayout, 'imgYiling');

    local btnDraw = _.getButtonByName(pLayout, 'btnLingquZS');
    local btnXF = _.getButtonByName(pLayout, 'btnXufei');

    local diam = self.iDiam;
    local day = g_lglobal.pRechargeData.iLastDay;
    local isDraw = g_lglobal.pRechargeData.isDraw;

    tiTle:setText(string.format(g_lglobal:getClientText("E_HUODONG_YK"), diam));
    tiTleDay:setText(string.format(g_lglobal:getClientText("E_EXCHANGE_ITEM_LIMIT_DAY"), day));
    tiTleDiam:setText(diam);

    if (day < 4) and(day > 0) then
        btnXF:setTouchEnabled(true);
        btnXF:setVisible(true);
        btnXF:addTouchEventListener(self:lOnXunFei());
    else
        btnXF:setEnabled(false);
    end

    if (isDraw == false) then
        btnDraw:setEnabled(false);
        pYL:setVisible(true);
    else
        btnDraw:setEnabled(true);
        btnDraw:setTouchEnabled(true);
        btnDraw:setBright(true);
        btnDraw:setVisible(true);
        btnDraw:addTouchEventListener(self:lOnGetDraw(diam));
    end

    if (day <= 0) then
        btnDraw:setEnabled(false);
        btnXF:setEnabled(false);
        pYL:setVisible(true);
    end
end

function LLayerYeKa:lOnGetDraw(diam)
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        pSend:setEnabled(false);
        if (g_lglobal.pRechargeData) then
            g_lglobal.pRechargeData.isDraw = false;
            --          self:lBuyOkEffect(27, diam);

            local pData = LNetGetReward.new();
            pData.iRewardType = 6;
            pData.iTaskId = self.iTaskId;
            lSend(pData, self, false);

            clscast(self.ykEffect, 'DNDSprite'):runAnimationsForSequenceNamed(STATIC_CCBI_BOX_SEQ);

        end
    end
end

function LLayerYeKa:lOnXunFei()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local id = self:lGetDiscountData();

        local pData = DNDPayManager:shareInstance();
        if (pData ~= nil) then
            local pay = DNDPayInfo:create();
            local info = g_lglobal:getRechargeInfoById(id);
            if (info ~= nil) then
                pay:setMoney(info.needRmb);
                -- 多少钱
                cclog('Recharge >> %d rmb', info.needRmb);

                -- 获得多少钻石
                local diamond = info.diamond;

                pay:setItemId(id);
                pay:setTicket(diamond);
                pData:pay(pay);
            end
        end
    end
end

function LLayerYeKa:lGetDiscountData()
    local len = g_lglobal:getRechargeInfoNum();
    local dev = DNDUtil:getSystemName();
    local curLocal = g_lglobal:getLocal()
    for i = 0, len - 1 do
        local info = g_lglobal:getRechargeInfo(i);
        if (info ~= nil) then
            local productDev = g_lglobal:lGetProductDev(info.id)
            local productLocal = g_lglobal:lGetProductLocal(info.id)
            if (info.code == 'S1001') and(productLocal == curLocal) and(productDev == dev) then
                return info.id, info.discount;
            end
        end
    end
    return 0, 100;
end

function LLayerYeKa:lOnExit()
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
end

function LLayerYeKa:lOnNetRecv(buf)

end

function LLayerYeKa:lBuyOkEffect(shopItemId, iBuyItemNum)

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

-- endregion
