-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/21
-- 此文件由[BabeLua]插件自动生成


--- 升级

LLayerRechargeGifts = class("LLayerRechargeGifts", function()
    return DNDScene:create();
end );

local m = LLayerRechargeGifts;
m.pUILayer = nil;
m.taksId = 12600;
m.isLoad = false

function LLayerRechargeGifts:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = nil;
    local sdkMode = g_lglobal.tSDKConfig.SDK_MODE;
    if (sdkMode == "VN") then
        pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_huodong_SC.json");
    else
        pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_huodong_SC.json");
    end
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
    return false;
end

function LLayerRechargeGifts:lAnimotion()
    local item = self.pUILayer:getWidgetByName('panelShouchong');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end


function LLayerRechargeGifts:lOnEnter()

    if self.isLoad == true then
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        return;
    end
    self.isLoad = true

    -- 测试用的
    g_lglobal.pTestLayer = self;
    g_lglobal:setTouchLayerIsTouch(false);
    self:lAnimotion();

    local pIcon = self.pUILayer:getWidgetByName('imgJuese');
    local pItem = self.pUILayer:getWidgetByName('effect');


    local effect = DNDUiHelper:createCCBEffect('UI_hd_sc.ccbi');
    local iconEffect = DNDUiHelper:createCCBEffect('UI_hd_nvci.ccbi');

    if (iconEffect ~= nil) then
        clscast(pIcon, 'ImageView'):setOpacity(0);
        clscast(pIcon, 'ImageView'):addNode(clscast(iconEffect, 'CCNode'));
    end

    if (effect ~= nil) then
        clscast(pItem, 'ImageView'):setOpacity(0);
        clscast(pItem, 'ImageView'):addNode(clscast(effect, 'CCNode'));
    end



    local pEnter = self.pUILayer:getWidgetByName('btnQueren');
    local pClose = self.pUILayer:getWidgetByName('btnClose');
    local pDraw = self.pUILayer:getWidgetByName('btnDraw');
    pClose:setName("btnClose");


    if (pEnter ~= nil) then
        pEnter:setTouchEnabled(true);
        pEnter:addTouchEventListener(self:lOnGoTo());
    end

    if (pClose ~= nil) then
        pClose:setTouchEnabled(true);
        pClose:addTouchEventListener(self:lOnClose());
    end

    if (pDraw ~= nil) then
        pDraw:setTouchEnabled(true);
        pDraw:addTouchEventListener(self:lOnDraw());
    end

    if (g_lglobal.isDrawFristPay == true) then
        pEnter:setEnabled(false);
        pDraw:setEnabled(true);
        pDraw:setVisible(true);
    else
        pEnter:setEnabled(true);
        pDraw:setEnabled(false);
        pEnter:setVisible(true);
    end

    -- 奖励

    local taskInfo = g_lglobal:getTaskInfoById(self.taksId);
    if (taskInfo == nil) then return; end
    local boxId = taskInfo.boxId;
    local l = g_lglobal:getBoxInfoNum();
    local tCount = { };
    local tShopId = { };
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();

    if (taskInfo.shopItemId1 > 0) then
        local goods = g_lglobal:getOriginalGoodsById(taskInfo.shopItemId1);
        if (goods ~= nil) then
            table.insert(tCount, taskInfo.shopItemNum1);
            table.insert(tShopId, taskInfo.shopItemId1);
        end
    end

    if (taskInfo.shopItemId2 > 0) then
        local goods = g_lglobal:getOriginalGoodsById(taskInfo.shopItemId2);
        if (goods ~= nil) then
            table.insert(tCount, taskInfo.shopItemNum2);
            table.insert(tShopId, taskInfo.shopItemId2);
        end
    end

    for j = 0, l - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if (box.iBoxId == boxId) then
                local goods = g_lglobal:getOriginalGoodsById(box.iItemId);
                if (goods ~= nil) then
                    if (goods.role == 0) or(goods.role == job) then
                        table.insert(tCount, box.iCount);
                        table.insert(tShopId, box.iItemId);
                    end
                end
            end
        end
    end

    local len = #tCount;
    for k, v in pairs(tShopId) do
        if k > 4 then
            self:lSetPretendId(v);
            break;
        end
        local str = "imgItme" .. k;
        local boxIcon = self.pUILayer:getWidgetByName(str);
        boxIcon = clscast(boxIcon, 'ImageView');
        boxIcon:setVisible(true);
        if (boxIcon ~= nil) then
            local goodsIcon = DNDGoods:create(v);
            clscast(goodsIcon, 'CCNode'):setScale(0.85);
            boxIcon:setOpacity(0);
            boxIcon:addNode(clscast(goodsIcon, 'CCNode'), 2);

            local explain = boxIcon:getChildByName('explain');
            local goods = g_lglobal:getOriginalGoodsById(v);
            local nlb = _.getLabelAtlasByName(boxIcon, 'nlbItme');
            nlb:setStringValue(tCount[k]);
            if (tCount[k] >= 100000) then
                nlb:setScale(0.8);
            end
            --                local num = tCount[k] / 10000;
            --                num = math.floor(num);
            --                local s = "";
            --                if (num > 0) then
            --                    s = 'x' .. num .. 'w';
            --                else
            --                    s = 'x' .. tCount[k];
            --                end
            if (goods ~= nil) then
                DNDUiHelper:setFontColorByQuality(explain, goods.border);
                clscast(explain, 'Label'):setText(goods.name);
            end

        end
    end

    local labelExplain = self.pUILayer:getWidgetByName('txtZi');
    clscast(labelExplain, 'Label'):setText(g_lglobal:getClientText("E_SC_EXPLAIN"));

    g_lglobal:lSetIsLandHaveLayout(true);
end

function LLayerRechargeGifts:lSetPretendId(itemId)

    if itemId > 0 then
        local goods = g_lglobal:getOriginalGoodsById(itemId);
        local pretendIcon = self.pUILayer:getWidgetByName('Wai_MR_ALL');
        local pretendName = self.pUILayer:getWidgetByName('PretendName');
        clscast(pretendIcon, 'ImageView'):loadTexture(UI_PATH_ICON .. goods.icon);
        clscast(pretendName, 'Label'):setText(goods.name);
    end

end

function LLayerRechargeGifts:lOnClose()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end

        if g_lglobal:lGetTaskValue() > 1 then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_PLAYERUPGRADECLOSE);
        end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end
end

function LLayerRechargeGifts:lOnDraw()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end

        g_lglobal:lSetTaskValue(1);

        pSend:setTouchEnabled(false);
        pSend:setBright(false);

        local pData = LNetGetReward.new();
        pData.iRewardType = 0;
        pData.iTaskId = 12600;
        lSend(pData, self, false);

        self:lRemoveListBtn();

        local pShowDraw = LLayerSignInDraw.new();
        pShowDraw:lDrawOKShowByTaskId(self, self.taksId);

        g_lglobal.isDrawFristPay = false;
    end
end


function LLayerRechargeGifts:lRemoveListBtn()
    local sene = CCDirector:sharedDirector():getRunningScene();
    local secenTag = sene:getTag();
    if (secenTag == g_lglobal.SCENEID_ISLAND) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_ISLAND), "DNDSceneIsLand");
        if (layer ~= nil) then
            layer:removelistBtn('PanelJiangli');
        end
    end
end

function LLayerRechargeGifts:lOnGoTo()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end

        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        local sdkMode = g_lglobal.tSDKConfig.SDK_MODE;
        if (sdkMode == "VN") then
            -- SDK充值界面特殊处理
            g_lglobal:lOnSdkPayment();
        else
            g_lglobal:lGotoScene(g_lglobal.SCENEID_RECHARGE, nil);
        end

    end
end


function LLayerRechargeGifts:lOnExit()
    g_lglobal:setTouchLayerIsTouch(true);
    CC_SAFE_RELEASE(self.pUILayer);
    -- 测试用的
    g_lglobal.pTestLayer = nil;
    g_lglobal:lSetTaskValue(0)
    g_lglobal:lSetIsLandHaveLayout(false);
end

-- 绑定c++对象
LSceneList[115] = LLayerRechargeGifts;

-- endregion
