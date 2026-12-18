-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/21
-- 此文件由[BabeLua]插件自动生成
LSceneBuyDress = class("LSceneBuyDress", function()
    return DNDScene:create();
end );

local m = LSceneBuyDress;
m.pUILayer = nil;
m.DBYId = 0;
m.tMsgUuid = { };

function LSceneBuyDress:lInit()

    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_waitishi2.json");
    self.pUILayer:retain();

    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end

    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    self:AddNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);
    return false;

end


-- 监听一个事件
function LSceneBuyDress:lRecv()
    local callback = function()
        self:setUIVisible(true);
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_RECCLOSE, callback));
end

function LSceneBuyDress:setUIVisible(isShow)
    local pPanlen = self.pUILayer:getWidgetByName('imgDis');
    if (isShow ~= nil) then
        pPanlen:setVisible(isShow);
    end
end

function LSceneBuyDress:lOnEnter()

    -- 动画---
    local pPanlen = self.pUILayer:getWidgetByName('imgDis');
    local ainmation = DNDAnimation:create(clscast(pPanlen, 'CCNode'));
    ainmation:easebackout();

    -- 关闭
    local onCloseBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        if (g_lglobal.pDBYClass ~= nil) then
            g_lglobal.pDBYClass:lSetMainPalenShow(true);
        end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end

    -- close
    local pCloseBtn = self.pUILayer:getWidgetByName('btnClose');

    if (pCloseBtn ~= nil) then
        pCloseBtn:setName("btnClose");
        pCloseBtn:setTouchEnabled(true);
        pCloseBtn:addTouchEventListener(onCloseBtn);
    end


    local params = g_lglobal:getGotoSceneParams();
    if (params == nil) then
        return;
    end
    self.DBYId = params.paramA;

    local b = params.paramB;
    if (b == 0) then
        local pPanel = self.pUILayer:getWidgetByName('Panel_9');
        if (pPanel ~= nil) then
            clscast(pPanel, 'Layout'):setBackGroundColorOpacity(0);
        end
    end

    if (self.DBYId == 0) then return; end

    self:lTitle();
    self:lBtn();
    self:lRecv();
end



function LSceneBuyDress:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_TRATE) then
        if (buf.iSubType == TRATE_BuyPretendOk) then
            clscast(buf, 'CCObject'):retain();

            local callback = function()
                -- 添加一个外装数据
                g_lglobal:addDress(buf.iShopItemId, buf.iLevel, buf.iPretendId, buf.leftTime, buf.toolsItemNum, 0, buf.iStar, buf.iQuailty);

                if (g_lglobal.pDBYClass ~= nil) then
                    g_lglobal.pDBYClass:lOnNetRecv(buf);
                    CC_SAFE_RELEASE(clscast(buf, 'CCObject'));
                end

                clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
            end

            local pDelayTime = CCDelayTime:create(0.3);
            local pCallFunc = CCCallFunc:create(callback);
            local arr = CCArray:create();
            arr:addObject(pDelayTime);
            arr:addObject(pCallFunc);
            local pSequence = CCSequence:create(arr);
            clscast(self, 'CCNode'):runAction(pSequence);

        end
    end
end


function LSceneBuyDress:lTitle()
    local id = self.DBYId;
    local goods = g_lglobal:getOriginalGoodsById(id);
    if (goods == nil) then return; end
    local propId = goods.ref_item_id;
    local propGoods = g_lglobal:getOriginalGoodsById(propId);
    if (propGoods == nil) then return; end;
    -- 标签---
    local pBDYName = self.pUILayer:getWidgetByName('txtZi_0');
    local pContent = self.pUILayer:getWidgetByName('txtZi');
    local pBDYIcon = self.pUILayer:getWidgetByName('BDY');
    clscast(pBDYIcon, 'ImageView'):loadTexture(UI_PATH_ICON .. goods.icon);
    pBDYIcon:setVisible(true);
    clscast(pBDYName, 'Label'):setText(goods.name);
    -- 道具

    local pPropIcon = self.pUILayer:getWidgetByName('imgT_R');
    local pKuang = self.pUILayer:getWidgetByName('imgBDJNkuang2');
    clscast(pKuang, 'ImageView'):loadTexture(UI_PATH_HUD .. "imgBDJNkuang2" .. ".png");
    pKuang:setVisible(true);
    clscast(pPropIcon, 'ImageView'):setOpacity(0);
    clscast(pPropIcon, 'ImageView'):removeAllNodes();
    if (propGoods ~= nil) then

        local dressIcon = DNDSkillIcon:create(goods.addition_skill_id, 1, true);

        if (dressIcon ~= nil) then
            dressIcon:hideSkillBorder(true);
            clscast(pPropIcon, 'CCNode'):addNode(clscast(dressIcon, 'CCNode'));
        end
        local str = g_lglobal:getClientText("E_PROP") .. propGoods.item_desc;
        clscast(pContent, 'Label'):setText(str);
        pPropIcon:setVisible(true);
    end
end


function LSceneBuyDress:lBtn()

    local id = self.DBYId;

    local goods = g_lglobal:getOriginalGoodsById(id);
    if (goods == nil) then return; end

    local pDNDAccount = g_lglobal:getAccount();
    local playerLv = pDNDAccount:getPlayer():getPlayerCurLevel();


    local updateInfo = g_lglobal:getUpdateStarData(1, goods.quality);
    if (updateInfo ~= nil) then
        local node = self.pUILayer:getWidgetByName('PanelUpInfo');
        local icon = _.getImageViewByName(node, 'imgItem');
        icon:setOpacity(0);
        local parBar = node:getChildByName('barTiao2');
        parBar = clscast(parBar, 'LoadingBar');
        local star = _.getLabelByName(node, 'txtStart');
        local txtEnd = _.getLabelByName(node, 'txtEnd');

        local itemId = updateInfo.iItemId;
        local num = updateInfo.iItemNum;
        local iTnum = g_lglobal:getAccount():getBagGoodsNumByShopId(itemId);

        local goodsIcon = DNDGoods:create(itemId, true);
        icon:addNode(clscast(goodsIcon, 'CCNode'));
        star:setText(iTnum);
        txtEnd:setText(num);

        -- 永久
        local onBuyBtn = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return; end

            if (playerLv < goods.level) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOt_BUY_LV"));
                return;
            end

            pDNDAccount:refreshBagItemByItemId(itemId, num * -1);
            clscast(pSend, 'CCNode'):stopAllActions();
            pSend:setBright(false);
            pSend:setTouchEnabled(false);
            self:lBuyBDYSend(-1);
        end

        local pBuyBtn = self.pUILayer:getWidgetByName('btnGoumai');
        pBuyBtn:addTouchEventListener(onBuyBtn);

        -- 获取材料回调
        local onGetBtn = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return; end

            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setParamA(itemId);
            pGotoParams:setTaskId(1);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_MERGE, pGotoParams);

            self:setUIVisible(false);
        end
        local pAddBtn = node:getChildByName('Button_22');
        if (pAddBtn ~= nil) then
            pAddBtn:setTouchEnabled(true);
            pAddBtn:addTouchEventListener(onGetBtn);
        end

        local pre = 0;

        if (num > iTnum) then
            pBuyBtn:setTouchEnabled(false);
            pBuyBtn:setBright(false);
            star:setColor(ccc3(255, 0, 15));
            pre =(iTnum / num) * 100;
        else
            star:setColor(ccc3(0, 255, 81));
            pBuyBtn:setTouchEnabled(true);
            pBuyBtn:setBright(true);
            pre = 100;
            local ainmation = DNDAnimation:create(clscast(pBuyBtn, 'CCNode'));
            ainmation:scaling();
        end

        if (pre < 6) then pre = 6; end
        parBar:setPercent(pre);

    end
end

function LSceneBuyDress:lBuyBDYSend(day)
    local pData = LNetTimeLimitMallBuyItems.new();
    pData.iCount = 1;
    pData.iTemId = self.DBYId;
    pData.bShopType = 4;
    pData.bTimes = day;
    lSend(pData, self, true);
end

function LSceneBuyDress:lOnExit()
    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);
    CC_SAFE_RELEASE(self.pUILayer);
    g_lglobal.pDBYClass = nil;
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    self.tMsgUuid = { };
end
-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_BUYDRESS] = LSceneBuyDress;

-- endregion
