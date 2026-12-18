-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/10
-- 此文件由[BabeLua]插件自动生成
LSceneTheMidasTouch = class("LSceneTheMidasTouch", function()
    return DNDScene:create();
end );

local m = LSceneTheMidasTouch;
m.pUILayer = nil;
m.pVipinfo = nil;
-- 购买信息的列表容器
m.pViewList = nil;
-- 购买信息的模板；
m.pInfoItme = nil;

m.iCount = 1932;
m.iCountBJ = 1832;

m.isLoad = false;

function LSceneTheMidasTouch:lInit()
    -- 监听购买成功的协议
    self:AddNetEventListener(MAIN_TRATE, TRATE_BuyGoldOk);

    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_tishilan_dianjinshou.json");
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
    -- 动画
    self:lAnimotion();
    return false;
end

function LSceneTheMidasTouch:lOnEnter()
    g_lglobal:lSetIsLandHaveLayout(true);
    g_lglobal:setTouchLayerIsTouch(false);
    local pSysMsg = g_lglobal:getSysMsg();
    pSysMsg = clscast(pSysMsg, 'DNDSysMessage');
    pSysMsg:publish(g_lglobal.tConstant.MSG_INTOCHEGOLD);

    if (self.isLoad == true) then
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        return;
    end
    self.isLoad = true;

    -- 购买信息的列表容器
    self.pViewList = self.pUILayer:getWidgetByName('ListView_81');
    self.pViewList:retain();
    ---- 购买信息的模板
    self.pInfoItme = self.pUILayer:getWidgetByName('Panel_UseRecord');
    self.pInfoItme:retain();

    ------ 回调-----
    -- 关闭回调
    local onCloseBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            -- clscast(object, 'CCNode'):removeChildByTag(1944, true);
            clscast(self, "CCNode"):removeFromParentAndCleanup(true);
        end
    end

    local pDNDAccount = g_lglobal:getAccount();
    self.pVipinfo = g_lglobal:getVipInfo(pDNDAccount:getPlayer():getVipLevel());

    -- 变金子了
    local onBuyGold = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local iMyDiam = pDNDAccount:getPlayer():getTickets();
            local time = g_lglobal.iWithTiem + 1;
            if (self.pVipinfo.goldFreeTimes < time) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_BUY_GOLD"));
                return;
            end
            local lenght = table.getn(g_lglobal.tViewGold);
            if (time > lenght) then DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_BUY_GOLD")); return; end
            for i = 1, lenght do
                if (g_lglobal.tViewGold[i].times == time) then
                    local gold = g_lglobal.tViewGold[i].gold;
                    local diam = g_lglobal.tViewGold[i].need_diamond;
                    -- 发协议
                    if (pSender:getTag() == 1) then
                        if (diam > iMyDiam) then
                            --                        DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_TOUCHGOLD"));
                            g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
                            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
                            return;
                        end
                        g_lglobal.iWithTiem = g_lglobal.iWithTiem + 1
                        cclog("gold=%d,diam=%d", gold, diam);
                        self:lSendData(gold, 1);
                        -- 设置钻石
                        iMyDiam = iMyDiam - diam;
                        pDNDAccount:getPlayer():setTickets(iMyDiam);
                        -- 刷新列表
                        self:lRefGoldAndDiamond(g_lglobal.iWithTiem + 1);
                    elseif (pSender:getTag() == 3) then
                        if (time + 2 > lenght) then DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_BUY_GOLD")); return; end
                        local nextA = i + 1;
                        local nextB = i + 2;
                        local sumGold = gold + g_lglobal.tViewGold[nextA].gold + g_lglobal.tViewGold[nextB].gold;
                        local sumDiam = diam + g_lglobal.tViewGold[nextA].need_diamond + g_lglobal.tViewGold[nextB].need_diamond;
                        self:withThreeTimeHint(sumGold, sumDiam);
                        self:lSetMaliLayerIsShow(false);
                    end
                end
            end
        end
    end

    -- 返回按钮
    local pCloseBtn = self.pUILayer:getWidgetByName('btnClose');
    pCloseBtn:setName("btnClose");
    pCloseBtn:setTouchEnabled(true);
    pCloseBtn:addTouchEventListener(onCloseBtn);

    -- 使用1次
    local withNoeTime = self.pUILayer:getWidgetByName('btnSY');
    withNoeTime:setTag(1);
    withNoeTime:addTouchEventListener(onBuyGold);

    -- 使用3次
    local withThreeTime = self.pUILayer:getWidgetByName('btnLXSY');
    withThreeTime:setTag(3);
    withThreeTime:addTouchEventListener(onBuyGold);
    -- 显示信息
    self:lRefGoldAndDiamond(g_lglobal.iWithTiem + 1);

    -- 测试用的
    g_lglobal.pTestLayer = self;

    --vip信息
    local vipTipLab = self.pUILayer:getWidgetByName('txtVipTip');
    vipTipLab:setVisible(false);
    local notVipTipLab = self.pUILayer:getWidgetByName('txtNotVipTip');
    notVipTipLab:setVisible(false);
    --倍数
    local multipleLab = self.pUILayer:getWidgetByName('txtMultiple');
    --vip logo
    local vipImg = self.pUILayer:getWidgetByName('imgVipLogo');

    local playerVipLevel = g_lglobal:getAccount():getPlayer():getVipLevel();
    local vipInfo = self:lGetGoldMultiflyByVip(playerVipLevel);
    if vipInfo ~= nil and playerVipLevel > 0 then
        vipTipLab:setVisible(true);
        -- vip图标
        if (vipImg ~= nil) then
            local pth = string.format("imgVip%02d.png", g_lglobal:getAccount():getPlayer():getVipLevel())
            clscast(vipImg, 'ImageView'):loadTexture(pth, UI_TEX_TYPE_PLIST);
        end
        local multipleVal = string.format(g_lglobal:getClientText("E_GOLD_MULTIPLY_UNIT"), vipInfo.buy_gold_mul);
        clscast(multipleLab, 'Label'):setText(multipleVal);

    else
        notVipTipLab:setVisible(true);
    end

end

function LSceneTheMidasTouch:lSendData(iGoldNum, iTimes)
    local pData = LNetTimeLimitMallBuyItems.new();
    pData.iTemId = 26;
    pData.bShopType = 5;
    pData.iCount = 0;
    pData.bTimes = iTimes;
    lSend(pData, self, false);
    self:lShowBuyInfoList();
end

-- 显示购买的信息 列表
function LSceneTheMidasTouch:lShowBuyInfoList()
    local pPanlenList = self.pUILayer:getWidgetByName('img9tishi_1');
    pPanlenList:setVisible(true);
end

-- 显示购买的信息 列表数据
function LSceneTheMidasTouch:lShowBuyInfoListData(tTimes, tGolds)
    local len = table.getn(tTimes);
    for i = 1, len do
        local iDiam = 0;
        local iGold = 0;
        iDiam, iGold = self:lGetDiamAndGold(tTimes[i]);
        local iCrit = 0;
        iCrit = tGolds[i] / iGold;
        self:addInfo(iDiam, tGolds[i], iCrit, i);
    end
end

-- 加一个信息
function LSceneTheMidasTouch:addInfo(diam, gold, crit, index)
    -- 消耗钻石增加道具的数据采集 lzy
    g_lglobal:lLogItemNumChange(-1, 1, diam, "", g_lglobal["SCENEID_THEMIDASTOUCH"]);

    local addItme = function()
        local item = self.pInfoItme:clone();
        item:setVisible(true);
        local pTxtDiam = item:getChildByName('AtlasLabel_25');
        local pTxtGold = item:getChildByName('AtlasLabel_25_0');
        local pTxtCrit = item:getChildByName('txtBaoji');
        clscast(pTxtDiam, 'LabelAtlas'):setStringValue(diam);
        clscast(pTxtGold, 'LabelAtlas'):setStringValue(gold);
        local strCrit = string.format(g_lglobal:getClientText("E_CRIT"), crit);
        clscast(pTxtCrit, 'Label'):setText(strCrit);
        if (crit < 2) then
            pTxtCrit:setScale(0);
        end;
        if (crit > 3) then
            self:lCriteEffect();
        end
        clscast(self.pViewList, 'ListView'):pushBackCustomItem(item);
        clscast(self.pViewList, 'ListView'):refreshView();
        clscast(self.pViewList, 'ListView'):scrollToBottom(0.15, true);
    end
    local tiem = 0.2 * index;
    local pDelayTime = CCDelayTime:create(tiem);
    local pCallFunc = CCCallFunc:create(addItme);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    arr:addObject(pDelayTime);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end

-- 根据次数获取 钻石和金币
function LSceneTheMidasTouch:lGetDiamAndGold(time)
    local lenght = table.getn(g_lglobal.tViewGold);
    for i = 1, lenght do
        if (g_lglobal.tViewGold[i].times == time) then
            local diam = g_lglobal.tViewGold[i].need_diamond;
            local gold = g_lglobal.tViewGold[i].gold;
            return diam, gold;
        end
    end
    return 0, 1;
end

function LSceneTheMidasTouch:lRefGoldAndDiamond(times)
    -- 可用次数
    local pTimeText = self.pUILayer:getWidgetByName('txtMsgZi_1_0_1_2');
    local time = self.pVipinfo.goldFreeTimes;
    local txt = string.format("%d/%d", time - g_lglobal.iWithTiem, time);
    clscast(pTimeText, 'Label'):setText(txt);
    for i = 1, table.getn(g_lglobal.tViewGold) do
        if (g_lglobal.tViewGold[i].times == times) then
            -- 钻石数
            local pDiamondText = self.pUILayer:getWidgetByName('AtlasLabel_25');
            clscast(pDiamondText, 'LabelAtlas'):setStringValue(g_lglobal.tViewGold[i].need_diamond);

            -- 金币数
            local pGoldText = self.pUILayer:getWidgetByName('AtlasLabel_25_0');
            clscast(pGoldText, 'LabelAtlas'):setStringValue(g_lglobal.tViewGold[i].gold);
        end
    end
end

function LSceneTheMidasTouch:withThreeTimeHint(sumGold, sumDiam)
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_tishilan_dianjinshou2.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(pUILayer, 102, 1946);

    local item = pUILayer:getWidgetByName('img9tishi_2_2');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();

    -- 按钮事件
    local pBtnOk = pUILayer:getWidgetByName("btnQueding");
    local pBtnClose = pUILayer:getWidgetByName("btnQuxiao");

    local onBtnOk = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            -- 判断次数
            local time = g_lglobal.iWithTiem;
            if (self.pVipinfo.goldFreeTimes < time + 3) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_BUY_GOLD_B"));
                return;
            end
            -- 获取玩家钻石
            local pDNDAccount = g_lglobal:getAccount();
            local iMyDiam = pDNDAccount:getPlayer():getTickets();
            -- 判断钻石
            if (sumDiam > iMyDiam) then
                g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
                --                DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_TOUCHGOLD_B"));
                clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
                return;
            end

            -- 设置玩家钻石
            iMyDiam = iMyDiam - sumDiam;
            pDNDAccount:getPlayer():setTickets(iMyDiam);

            -- 刷新使用次数
            g_lglobal.iWithTiem = g_lglobal.iWithTiem + 3;
            -- 发送数据
            self:lSendData(sumGold, 3);
            -- 刷新列表
            self:lRefGoldAndDiamond(g_lglobal.iWithTiem + 1);
            clscast(self, "CCNode"):removeChildByTag(1946, true);
            self:lSetMaliLayerIsShow(true);
        end
    end

    local onClose = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            clscast(self, "CCNode"):removeChildByTag(1946, true);
            self:lSetMaliLayerIsShow(true);
        end
    end

    pBtnClose:setTouchEnabled(true);
    pBtnOk:setTouchEnabled(true);
    pBtnClose:addTouchEventListener(onClose);
    pBtnOk:addTouchEventListener(onBtnOk);

    -- 显示
    local pTxtDiam = pUILayer:getWidgetByName('AtlasLabel_25_1');
    local pTxtGold = pUILayer:getWidgetByName('AtlasLabel_25_0_0');
    clscast(pTxtDiam, 'LabelAtlas'):setStringValue(sumDiam);
    clscast(pTxtGold, 'LabelAtlas'):setStringValue(sumGold);

end

function LSceneTheMidasTouch:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_TRATE) then
        if (buf.iSubType == TRATE_BuyGoldOk) then
            self:lShowBuyInfoListData(buf.tTimes, buf.tGold);
            local len = table.getn(buf.tGold);
            local gold = 0;
            for i = 1, len do
                gold = gold + buf.tGold[i];
            end
            self:lBuyOkEffect(26, gold);
        end
    end
end

function LSceneTheMidasTouch:lAnimotion()
    local item = self.pUILayer:getWidgetByName('img9tishi_0');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

-- 设置页面是否影藏
function LSceneTheMidasTouch:lSetMaliLayerIsShow(isShow)
    local item = self.pUILayer:getWidgetByName('img9tishi_0');
    item:setVisible(isShow);
end


function LSceneTheMidasTouch:lBuyOkEffect(shopItemId, iBuyItemNum)

    -- 特效播放完的特效
    local that = clscast(self, 'CCNode'):getParent();
    local tag = self.iCount;
    cclog("tag=%d", tag);
    local lEndRoundCallback = function()
        cclog("tag=%d", tag);
        clscast(that, 'CCNode'):removeChildByTag(tag, true);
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

    clscast(self, 'CCNode'):getParent():addChild(self.pGetBuyOKEffect, 1931, self.iCount);
    self.pGetBuyOKEffect:setPosition(CCPoint(DNDUtil:GetWindowSizeInPixels().width * 0.5, DNDUtil:GetWindowSizeInPixels().height * 0.5));
    self.iCount = self.iCount + 1;
end

function LSceneTheMidasTouch:lCriteEffect()
    local effect = DNDUiHelper:createCCBEffect("UI_jinbibao.ccbi");
    local tag = self.iCountBJ;
    local that = clscast(self, 'CCNode'):getParent();
    local run = function()
        cclog("tag=%d", tag);
        clscast(that, 'CCNode'):removeChildByTag(tag, true);
    end
    effect:registerEndHandler(run);
    clscast(self, 'CCNode'):getParent():addChild(effect, 1930, self.iCountBJ);
    self.iCountBJ = self.iCountBJ + 1;
    effect:setPosition(CCPoint(DNDUtil:GetWindowSizeInPixels().width * 0.5, DNDUtil:GetWindowSizeInPixels().height * 0.5));
end

function LSceneTheMidasTouch:lOnExit()
    g_lglobal:lSetIsLandHaveLayout(false);
    g_lglobal:setTouchLayerIsTouch(true);
    CC_SAFE_RELEASE(self.pUILayer);
    CC_SAFE_RELEASE(self.pViewList);
    CC_SAFE_RELEASE(self.pInfoItme);
    self.pUILayer = nil;
    self.pViewList = nil;
    self.pInfoItme = nil;
    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyGoldOk);

    -- 测试用的
    g_lglobal.pTestLayer = nil;
end

--获取对应vip的倍数
function LSceneTheMidasTouch:lGetGoldMultiflyByVip(vipLevel)
    local vipInfo = nil;
    for k, v in pairs(g_lglobal.tGoldMultiply) do
        if v.vip_level == vipLevel then
            vipInfo = v;
            break;
        end
    end
    return vipInfo;
end

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_THEMIDASTOUCH] = LSceneTheMidasTouch;
-- endregion
