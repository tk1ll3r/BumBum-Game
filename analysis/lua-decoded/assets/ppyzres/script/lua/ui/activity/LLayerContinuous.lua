-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/21
-- 此文件由[BabeLua]插件自动生成
LLayerContinuous = class("LLayerContinuous", function()
    return DNDScene:create();
end );

local m = LLayerContinuous;
m.pUILayer = nil;
m.iParamA = 0;
m.iParamC = 0;
m.pIcon = nil;
m.pBtnDraw = nil;
m.pBtnOK = nil;
m.pModeNow = nil;
m.pModeLast = nil;
m.pDay = nil;
m.pTitle = nil;
m.tMsgUuid = { };
m.msgUuId = 0;
m.refUuid = 0;
m.TaksId = 0;
m.pTiTleLoad = nil;
m.iMode = 1;
m.pPanelTian = nil;

-- 宝箱特效
m.tBoxEffect = { };
-- 宝箱goods 提示
m.iBoxGoodsId = 20016;

m.isHavDraw = false;
m.isLoad = false;

function LLayerContinuous:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_huodong_CD.json");
    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end

    --    self.pUILayer:setTouchPriority(-99);

    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    return false;
end

function LLayerContinuous:lAnimotion()
    local item = self.pUILayer:getWidgetByName('panelShouchong');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

function LLayerContinuous:refUI(isPlayAnima)
    if (isPlayAnima == false) then
        -- 判断是否
        if (g_lglobal.iRegisterDay < 7) then
            self.iMode = 1;
            self:lRefMode1(true);
        else
            self.iMode = 2;
            self:lRefMode2(true);
        end
    else
        if (self.iMode == 1) then
            self:lRefMode1(false);
        else
            self:lRefMode2(false);
        end
    end
end


-- 前7天的奖励
function LLayerContinuous:lRefMode1(isLoadGoods)
    self.pPanelTian:setVisible(true);
    self.pTiTleLoad:setVisible(false);
    self.pIcon = clscast(self.pIcon, 'ImageView');
    local day = g_lglobal.iRegisterDay + 1;
    self.pModeNow:setVisible(false);
    self.pModeNow:setScale(0);
    self.pModeLast:setScale(0);
    self.pModeLast:setVisible(false);
    local pMode = clscast(self.pModeNow, 'Layout');
    self.pBtnDraw:setEnabled(false);
    self.pBtnOK:setEnabled(false);
    local isDarw = false;

    if g_lglobal.iLoginTaskId == 0 then
        if (day == 1) then
            self.pTitle:setVisible(true);
        end
        self.pBtnOK:setEnabled(true);
        isDarw = true;
    else
        self.pBtnDraw:setEnabled(true);
        local taksId = self:lGetTaskId(day);
        self.pBtnDraw:setTag(taksId);
        self.TaksId = taksId;
        isDarw = false;
    end

    pMode:setVisible(true);
    pMode:setScale(1);

    local effect = "";
    if (isDarw == true) then
        effect = DNDUiHelper:createCCBEffect(self:getIcon(day + 1));
    else
        effect = DNDUiHelper:createCCBEffect(self:getIcon(day));
    end
    self.pIcon:removeAllNodes();
    if (effect ~= nil) then
        self.pIcon:setOpacity(0);
        self.pIcon:setVisible(true);
        self.pIcon:addNode(clscast(effect, 'CCNode'));
    end

    for i = 1, 3 do
        local str = 'imgYiling' .. i;
        local boxDarw = pMode:getChildByName(str);
        boxDarw:setVisible(isDarw);
    end

    if (isDarw == true) then
        local JTYL = _.getLabelByName(pMode, 'txtZi_jt');
        JTYL:setText(g_lglobal:getClientText("E_CD_YL"));
    end

    -- 是否加载
    if (isLoadGoods == false) then
        for k = 1, 3 do
            local str = 'imgItme' .. k;
            local boxIcon = pMode:getChildByName(str);
            boxIcon = clscast(boxIcon, 'ImageView');
            if (boxIcon ~= nil) then
                boxIcon:removeNodeByTag(88);
            end
        end
        return;
    end

    local tCount, tShopId = self:getBoxInfo(day);
    if (#tShopId <= 0) then
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end

    for k, v in pairs(tShopId) do
        if (k <= 3) then
            local str = 'imgItme' .. k;
            local boxIcon = pMode:getChildByName(str);
            boxIcon:removeAllNodes();
            boxIcon = clscast(boxIcon, 'ImageView');
            if (boxIcon ~= nil) then
                boxIcon:setOpacity(0);
                local effect = DNDUiHelper:createCCBEffect('UI_Itme_Di1.ccbi');
                if (effect ~= nil) and(isDarw == false) then
                    boxIcon:addNode(clscast(effect, 'CCNode'), 1, 88);
                end

                local explain = boxIcon:getChildByName('name');
                local goods = g_lglobal:getOriginalGoodsById(v);

                if (goods ~= nil) then
                    local goodsIcon = nil;
                    if (goods.type == g_lglobal.tConstant.ITEM_TYPE_PET) then
                        goodsIcon = DNDGoods:createPetGoods(v, 1);
                    else
                        goodsIcon = DNDGoods:create(v);
                    end
                    boxIcon:addNode(clscast(goodsIcon, 'CCNode'), 2);
                    --                    local num = tCount[k] / 10000;
                    --                    local s = "";
                    --                    if (num >= 1) then
                    --                        s = 'x' .. num .. 'w';
                    --                    else
                    --                        s = 'x' .. tCount[k];
                    --                    end
                    local labelNum = _.getLabelAtlasByName(boxIcon, 'nlbItme')
                    labelNum:setStringValue(tCount[k]);
                    DNDUiHelper:setFontColorByQuality(explain, goods.border);
                    clscast(explain, 'Label'):setText(goods.name);
                end
            end
        else
            break;
        end
    end

    if (day < 7) then
        local tCount2, tShopId2 = self:getBoxInfo(day + 1);
        for k, v in pairs(tShopId2) do
            if (k <= 3) then
                local n = k + 3;
                local str = 'imgItme' .. n;
                local boxIcon = pMode:getChildByName(str);
                boxIcon:removeAllNodes();
                boxIcon = clscast(boxIcon, 'ImageView');
                local goods = g_lglobal:getOriginalGoodsById(v);
                if (boxIcon ~= nil) and(goods ~= nil) then
                    local goodsIcon = nil;
                    if (goods.type == g_lglobal.tConstant.ITEM_TYPE_PET) then
                        goodsIcon = DNDGoods:createPetGoods(v, 1);
                    else
                        goodsIcon = DNDGoods:create(v);
                    end
                    --                    clscast(goodsIcon, 'CCNode'):setScale(0.9);
                    boxIcon:setOpacity(0);
                    boxIcon:addNode(clscast(goodsIcon, 'CCNode'), 2);
                    local labelNum = _.getLabelAtlasByName(boxIcon, 'nlbItme')
                    labelNum:setStringValue(tCount2[k]);
                end
            else
                break;
            end
        end
    end

    if (day == 7) then
        for k = 4, 6 do
            local str = 'imgItme' .. k;
            local boxIcon = pMode:getChildByName(str);
            boxIcon:removeAllNodes();
            boxIcon = clscast(boxIcon, 'ImageView');
            if (boxIcon ~= nil) then
                boxIcon:setOpacity(0)
                boxIcon:setVisible(false);
                --                local effect = DNDUiHelper:createCCBEffect("UI_Baobox_3.ccbi");
                --                boxIcon:addNode(clscast(effect, 'CCNode'));
                --                clscast(effect, 'CCNode'):setScale(0.75);
                --                clscast(effect, 'DNDSprite'):runAnimationsForSequenceNamed(STATIC_CCBI_BOX_SEQ);

                --                local boxGoods = DNDGoods:create(self.iBoxGoodsId);
                --                if (boxGoods ~= nil) then
                --                    clscast(boxGoods, 'CCNode'):setVisible(false);
                --                    boxIcon:addNode(clscast(boxGoods, 'CCNode'), 4);
                --                end

            end

            local mt = pMode:getChildByName('txtZi_mt');
            mt:setVisible(false);
        end


    end

end

-- 7天后的奖励
function LLayerContinuous:lRefMode2(isLoadGoods)
    self.pPanelTian:setVisible(false);
    self.pTiTleLoad:setVisible(false);
    self.pIcon = clscast(self.pIcon, 'ImageView');
    local day = 8
    self.pModeNow:setVisible(false);
    self.pModeNow:setScale(0);
    self.pModeLast:setScale(0);
    self.pModeLast:setVisible(false);
    local pMode = clscast(self.pModeLast, 'Layout');
    self.pBtnDraw:setEnabled(false);
    self.pBtnOK:setEnabled(false);
    local isDarw = false;

    if g_lglobal.iLoginTaskId == 0 then
        self.pTitle:setVisible(true);
        self.pBtnOK:setEnabled(true);
        isDarw = true;
    else
        self.pBtnDraw:setEnabled(true);
        local taksId = self:lGetTaskId(day);
        self.pBtnDraw:setTag(taksId);
        self.TaksId = taksId;
        isDarw = false;
    end

    pMode:setVisible(true);
    pMode:setScale(1);

    if (isLoadGoods == false) then
        for k = 1, 3 do
            local str = 'imgItme' .. k;
            local boxIcon = pMode:getChildByName(str);
            boxIcon = clscast(boxIcon, 'ImageView');
            if (boxIcon ~= nil) then
                boxIcon:removeNodeByTag(88);
            end
        end

        for k, v in pairs(self.tBoxEffect) do
            clscast(v, 'DNDSprite'):runAnimationsForSequenceNamed(OPEN_CCBI_BOX_SEQ);
        end
        return;
    end

    local effect = DNDUiHelper:createCCBEffect(self:getIcon(day));
    self.pIcon:removeAllNodes();
    if (effect ~= nil) then
        self.pIcon:setOpacity(0);
        self.pIcon:setVisible(true);
        self.pIcon:addNode(clscast(effect, 'CCNode'));
    end

    for k = 1, 3 do
        local str = 'imgItme' .. k;
        local boxIcon = pMode:getChildByName(str);
        boxIcon:removeAllNodes();
        boxIcon = clscast(boxIcon, 'ImageView');
        if (boxIcon ~= nil) then
            boxIcon:setOpacity(0)
            local effect = DNDUiHelper:createCCBEffect('UI_Itme_Di1.ccbi');
            if (effect ~= nil) and(isDarw == false) then
                boxIcon:addNode(clscast(effect, 'CCNode'), 1, 88);
            end
            local effect = DNDUiHelper:createCCBEffect("UI_Baobox_3.ccbi");
            boxIcon:addNode(clscast(effect, 'CCNode'), 2);
            clscast(effect, 'CCNode'):setScale(1);
            if (isDarw == false) then
                clscast(effect, 'DNDSprite'):runAnimationsForSequenceNamed(DYMAMIC_CCBI_BOX_SEQ);
            else
                clscast(effect, 'DNDSprite'):runAnimationsForSequenceNamed(OPEN_CCBI_BOX_SEQ);
            end
            table.insert(self.tBoxEffect, effect);

            local boxGoods = DNDGoods:create(self.iBoxGoodsId);
            if (boxGoods ~= nil) then
                clscast(boxGoods, 'CCNode'):setVisible(false);
                boxIcon:addNode(clscast(boxGoods, 'CCNode'), 4);
            end
        end

    end

end


function LLayerContinuous:lGetTaskId(day)
    local id = 0;

    local taskInfo = g_lglobal:getGiftsTaskInfo(16, day);

    if (taskInfo ~= nil) then
        id = taskInfo.id;
    end

    return id;
end

function LLayerContinuous:loadUI()

    clscast(self.pDay, 'LabelBMFont'):setText(g_lglobal.iRegisterDay + 1);

    if (g_lglobal.iRegisterDay > 6) then return; end

    if (g_lglobal.iLoginTaskId == -1) then

        local that = self;
        local fun = function()
            that:refUI(false);
            g_lglobal.pSysMessge:unsubscribe(that.refUuid);
            that.refUuid = 0;
        end

        self.refUuid = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_REFCDUI, fun);
        table.insert(self.tMsgUuid, self.refUuid);
    else
        self:refUI(false);
    end

end

function LLayerContinuous:getBoxInfo(day)
    local taskInfo = g_lglobal:getTaskInfoById(self:lGetTaskId(day));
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

    return tCount, tShopId;
end

function LLayerContinuous:getIcon(day)

    local tData = ldofile("data/view_cd.lua");

    for k, v in pairs(tData) do
        if (v.day == day) then
            return v.effect;
        end
    end

    return "";
end


function LLayerContinuous:lOnEnter()

    if self.isLoad == true then
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        return;
    end
    self.isLoad = true

    self.tBoxEffect = { };
    g_lglobal:setTouchLayerIsTouch(false);
    self:AddNetEventListener(MAIN_DRAW, DRAW_DrawOk);
    self.TaksId = 0;
    self:lAnimotion();
    local params = g_lglobal:getGotoSceneParams();
    if (params == nil) then
        return;
    end
    self.iParamA = params.paramA;
    self.iParamC = params.paramC;

    if self.iParamC == 1 then
        g_lglobal:lSetLayoutInListFrame(true);
    end

    self.pBtnOK = self.pUILayer:getWidgetByName('btnQueren2');

    if (self.pBtnOK ~= nil) then
        self.pBtnOK:setTouchEnabled(true);
        self.pBtnOK:setVisible(true);
        self.pBtnOK:addTouchEventListener(self:lOnOK());
    end

    self.pBtnDraw = self.pUILayer:getWidgetByName('btnQueren');

    if (self.pBtnDraw ~= nil) then
        self.pBtnDraw:setTouchEnabled(true);
        self.pBtnDraw:setVisible(true);
        self.pBtnDraw:addTouchEventListener(self:lOnDraw());
        self.pBtnDraw:setEnabled(false);
    end

    self.pIcon = self.pUILayer:getWidgetByName('imgJuese');
    self.pIcon:setVisible(false);

    self.pModeNow = self.pUILayer:getWidgetByName('panelDl01');
    self.pModeNow:setVisible(false);

    self.pModeLast = self.pUILayer:getWidgetByName('panelDl02');
    self.pModeLast:setVisible(false);

    self.pDay = self.pUILayer:getWidgetByName('dayNum');

    self.pTitle = self.pUILayer:getWidgetByName('Panel_title');
    self.pTitle:setVisible(false);

    self.pTiTleLoad = self.pUILayer:getWidgetByName('tishi');
    self.pTiTleLoad:setVisible(true);

    self.pPanelTian = self.pUILayer:getWidgetByName('panelTian');
    self.pPanelTian:setVisible(false);

    self:loadUI();

    -- 测试用的
    g_lglobal.pTestLayer = self;

    g_lglobal:lSetIsLandHaveLayout(true);
end


function LLayerContinuous:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_DRAW) then
        if (buf.iSubType == DRAW_DrawOk) then
            local tShopId = buf.tItemsId;
            local tCount = buf.tItemsNum;
            local pShowDraw = LLayerSignInDraw.new();
            if (#tCount == 0) then
                return;
            end
            self.isHavDraw = true;
            pShowDraw:lDrawOKShow(self, 0, false, tCount, tShopId);
        end
    end
end

function LLayerContinuous:lOnOK()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end

        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);

        local pDNDAccount = g_lglobal:getAccount();
        local iPlayerId = pDNDAccount:getPlayer():getPlayerId();
        local key = 'CD' .. iPlayerId;
        local pData = LLoginDispose.new();
        DNDUiHelper:setIntegerForKey(key, pData:lCountRefTimes());

        if (self.iParamA == 1) then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_LOGOOK)
        end
    end
end



function LLayerContinuous:lRefListBtn(isDelect)
    local sene = CCDirector:sharedDirector():getRunningScene();
    local secenTag = sene:getTag();
    if (secenTag == g_lglobal.SCENEID_ISLAND) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_ISLAND), "DNDSceneIsLand");
        if (layer ~= nil) then
            layer:refCDlistBtn(false);
        end
    end
end


function LLayerContinuous:lOnDraw()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end

        pSend:setBright(false);
        pSend:setTouchEnabled(false);
        local pShowDraw = LLayerSignInDraw.new();
        local that = self;
        local fun = function()
            g_lglobal.iLoginTaskId = 0;
            g_lglobal.pSysMessge:unsubscribe(that.msgUuId);
            that.msgUuId = 0;
            that:refUI(true);
            self:lRefListBtn(false);
        end

        self.msgUuId = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_DRAWOK, fun);
        table.insert(self.tMsgUuid, self.msgUuId);

        if (g_lglobal.iLoginTaskId > 0) then
            if (self.iMode == 1) then
                pShowDraw:lDrawOKShowByTaskId(self, g_lglobal.iLoginTaskId);
                local pData = LNetCommitActivityTask.new();
                pData.iTaskId = g_lglobal.iLoginTaskId;
                lSend(pData, self, false);
            else
                local run = function()
                    local pData = LNetDraw.new();
                    pData.iType = 4;
                    lSend(pData, self, false);
                    self:lErro();
                end

                for k, v in pairs(self.tBoxEffect) do
                    local anim = function()
                        clscast(v, 'DNDSprite'):runAnimationsForSequenceNamed(OPEN_PROCESS_CCBI_BOX_SEQ);
                    end

                    local n = k - 1;
                    local pDelayTime = CCDelayTime:create(0.2 * n);
                    local pCallFunc = CCCallFunc:create(anim);
                    local arr = CCArray:create();
                    arr:addObject(pDelayTime);
                    arr:addObject(pCallFunc);
                    local pSequence = CCSequence:create(arr);
                    clscast(self, 'CCNode'):runAction(pSequence);

                    if (k == 2) then
                        clscast(v, 'DNDSprite'):registerEndHandler(run);
                    end
                end
            end
        else
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end
end


function LLayerContinuous:lErro()
    local removeSelf = function()
        if (self.isHavDraw == false) then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end

    local pDelayTime = CCDelayTime:create(10);
    local pCallFunc = CCCallFunc:create(removeSelf);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end

function LLayerContinuous:lOnExit()

    g_lglobal:lSetLayoutInListFrame(false);
    g_lglobal:lSetIsLandHaveLayout(false);

    g_lglobal:setTouchLayerIsTouch(true);
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    self.tMsgUuid = { };

    self:removeNetEventListener(MAIN_DRAW, DRAW_DrawOk);

    if (self.iParamC == 1) then
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SHOWNEWTEACH);
        g_lglobal:lCallBackFrame();
    else
        if g_lglobal:lGetTaskValue() > 1 then
            g_lglobal.pSysMessge.publish(g_lglobal.tConstant.MSG_PLAYERUPGRADECLOSE);
        end
    end
    g_lglobal:lSetTaskValue(0);
    -- 测试用的
    g_lglobal.pTestLayer = nil;
end

-- 绑定c++对象
LSceneList[116] = LLayerContinuous;

-- endregion
