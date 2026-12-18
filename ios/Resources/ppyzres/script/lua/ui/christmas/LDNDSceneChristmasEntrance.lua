LDNDSceneChristmasEntrance = class("LDNDSceneChristmasEntrance", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASENTRANCE), "CCNode"):getChildByTag(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASENTRANCE), "DNDScene");
end );

local m = LDNDSceneChristmasEntrance;
m.pUILayer = nil;
m.iCurSelect = 0;
m.tMsgUuid = { };
m.pBossMapItemsCache = nil;
m.COMPETEMAPID = 9008;
m.BOSSMAPID = 9007;

function LDNDSceneChristmasEntrance:lInit()
    return true;
end
function LDNDSceneChristmasEntrance:lOnExit()
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    -- 移除网络监听
    self:removeNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_SendBossmapItems);
end
function LDNDSceneChristmasEntrance:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_BOSSMAPROOM) then
        if (buf.iSubType == BOSSMAPROOM_SendBossmapItems) then
            local temp = { };
            temp.tMapId = buf.tMapId;
            temp.tFreeTimes = buf.tFreeTimes;
            self.pBossMapItemsCache = temp;
            self:lInitBattleTimes(self.pBossMapItemsCache);
        end
    end
end
function LDNDSceneChristmasEntrance:lOnEnter()

    local params = g_lglobal:getGotoSceneParams();
    if (params ~= nil) then
        if params.paramC == 1 then
            g_lglobal:lCallBackFrame();
        end
    end

    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Christmas01.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        self.pUILayer:addWidget(pLayout)
    else
        return false;
    end

    local pNode = clscast(self, "CCNode");
    pNode:addChild(self.pUILayer);

    -- 活动时间
    local month1 = g_lglobal.tConfig.iChristmasActivityTime[1];
    local day1 = g_lglobal.tConfig.iChristmasActivityTime[2];
    local month2 = g_lglobal.tConfig.iChristmasActivityTime[3];
    local day2 = g_lglobal.tConfig.iChristmasActivityTime[4];

    local time = g_lglobal.iSysTime - 4 * 3600;
    local currM = tonumber(os.date("%m", time));
    local currD = tonumber(os.date("%d", time));
    local currY = tonumber(os.date("%Y", time));

    local isEnd = false;
    if currM > month2 then
        isEnd = true;
    elseif currM == month2 then
        if currD > day2 then
            isEnd = true;
        end
    end

    if currY < g_lglobal.tConfig.iChristmasActivityTime[5] then
        isEnd = false   
    end

    local pFntTime = clscast(self.pUILayer:getWidgetByName("txt_ActivityTime"), "LabelBMFont");
    local pFntTimeEnd = clscast(self.pUILayer:getWidgetByName("txt_ActivityTime1"), "LabelBMFont");
    pFntTime:setVisible(false);
    pFntTimeEnd:setVisible(false);
    if isEnd == false then
        if (g_lglobal:getClientText("E_TIME_MONTH_DAY") ~= "") then
            local str = string.format(g_lglobal:getClientText("E_TIME_MONTH_DAY"), month1, day1) .. "-" .. string.format(g_lglobal:getClientText("E_TIME_MONTH_DAY"), month2, day2);
            pFntTime:setText(str);
        end
        pFntTime:setVisible(true);
    else
        pFntTimeEnd:setVisible(true);
    end

    -- 充值按钮
    local pBtnCharge = clscast(self.pUILayer:getWidgetByName("btnCharge"), "Button");
    if (pBtnCharge ~= nil) then
        pBtnCharge:addTouchEventListener(self:lOnBtnChargeClick());
    end
    -- 领取按钮
    local pBtnExchange = clscast(self.pUILayer:getWidgetByName("btnExchange"), "Button");
    if (pBtnExchange ~= nil) then
        pBtnExchange:addTouchEventListener(self:lOnBtnExchangeClick());
    end
    -- 返回按钮
    local pBtnBack = clscast(self.pUILayer:getWidgetByName("btnBack"), "Button");
    if (pBtnBack ~= nil) then
        pBtnBack:addTouchEventListener(self:lOnBtnBackClick());
    end
    -- 帮助按钮
    local pBtnHelp = clscast(self.pUILayer:getWidgetByName("btnHelp"), "Button");
    if (pBtnHelp ~= nil) then
        pBtnHelp:setVisible(false);
        pBtnHelp:setTouchEnabled(false);
        pBtnHelp:addTouchEventListener(self:lOnBtnHelpClick());
    end
    -- 宠物动画
    local pImgPet = clscast(self.pUILayer:getWidgetByName("imgSDpet"), "ImageView");
    if (pImgPet ~= nil) then
        local pPet = LDNDPet:lCreate(1726, 1);
        -- **
        if (pPet ~= nil) then
            local node = clscast(pPet, "CCNode");
            node:setScale(1.2);
            pImgPet:addNode(node);
        end
    end
    -- 显示钻石
    local pMoney = clscast(self.pUILayer:getWidgetByName("panelPlayerMoney"), "Layout");
    if (pMoney ~= nil) then
        local node = DNDPlayerMoney:create();
        -- node:setMode(3);
        pMoney:addNode(clscast(node, 'CCNode'));
    end
    -- "查看"红点
    local pImgDot1 = clscast(self.pUILayer:getWidgetByName("imgRedDot1"), "ImageView");
    if (pImgDot1 ~= nil) then
        pImgDot1:setVisible(false);
    end
    -- "领取"红点
    local pImgDot2 = clscast(self.pUILayer:getWidgetByName("imgRedDot2"), "ImageView");
    if (pImgDot2 ~= nil) then
        pImgDot2:setVisible(false);
    end

    -- 监听事件
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_INTOBATTLE, self:lSelectMap()));
    -- 网络监听
    self:AddNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_SendBossmapItems);
    -- 发送协议
    local pData = LNetBossmapRoomGetBossmapItems.new();
    pData.iChapterType = 12;
    lSend(pData, self, false);
end
-- 充值按钮回调
function LDNDSceneChristmasEntrance:lOnBtnChargeClick()
    return function(pSened, iType)
        g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMAS_RECH, nil);
    end
end
-- 兑换按钮回调
function LDNDSceneChristmasEntrance:lOnBtnExchangeClick()
    return function(pSened, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASEXCHANGE, nil);
            -- local pLayer = LDNDSceneChristmasExchange.new();
            -- clscast(self, "CCNode"):addChild(clscast(pLayer, "CCNode"));
        end
    end
end
-- 对抗开战按钮回调
--[[
function LDNDSceneChristmasEntrance:lOnBtnCompeteClick()
    return function(pSened, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local iFreeTimes = self:lGetFreeTimes(self.COMPETEMAPID)
        if (iFreeTimes <= 0) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_PVP_TITLE"));
            return;
        end
        self.iCurSelect = 1;
        -- 是否穿外装
        if g_lglobal:getAccount():getPveProgress(1) >= g_lglobal.tConfig.limitPretendLevel then
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setTaskId(1);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, pGotoParams);
        else
            -- 进入房间
            self:lSelectMap();
        end
    end
end
--]]
-- 夺宝开战按钮回调
function LDNDSceneChristmasEntrance:lOnBtnCaptureClick()
    return function(pSened, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local iFreeTimes = self:lGetFreeTimes(self.BOSSMAPID)
        local pLayerLevel = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();
        local limitLevel = g_lglobal.tConfig.iChristmasBossLevelLimit
        if (pLayerLevel < limitLevel) then
            DNDUiHelper:showMessage(string.format(g_lglobal:getClientText("E_CHRISTMAS_LEVELLIMIT"), limitLevel));
            -- E_PVP_TITLE
            return;
        end
        if (iFreeTimes <= 0) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_PVP_TITLE"));
            return;
        end
        self.iCurSelect = 2;

        if (g_lglobal:lIsOnEnterRoom(DEF_CHAPTER_TYPE_CHRISTMAS) == false) then
            return;
        elseif (g_lglobal.partyTable.partyNum > 0) then
            g_lglobal.pParty:lEnterPartyIs();
            return
        end

        -- 是否穿外装
        --        if g_lglobal:getAccount():getPveProgress(1) >= g_lglobal.tConfig.limitPretendLevel then
        --            local pGotoParams = DNDGotoSceneParams:create();
        --            pGotoParams:setTaskId(1);
        --            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, pGotoParams);
        --        else
        -- 进入房间
        self:lSelectMap()();
        --        end


    end
end
-- 返回按钮回调
function LDNDSceneChristmasEntrance:lOnBtnBackClick()
    return function(pSened, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil);
        end
    end
end
-- 帮助按钮回调
function LDNDSceneChristmasEntrance:lOnBtnHelpClick()
    return function(pSened, iType)
    end
end
-- 选择地图
function LDNDSceneChristmasEntrance:lSelectMap()
    return function()
        local iMapId = self.BOSSMAPID;
        local iFreeTimes = 0;
        if (self.iCurSelect == 1) then
            iMapId = self.COMPETEMAPID;
            iFreeTimes = self:lGetFreeTimes(iMapId);
        elseif (self.iCurSelect == 2) then
            iMapId = self.BOSSMAPID;
            iFreeTimes = self:lGetFreeTimes(iMapId);
        end
        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setParamA(iMapId);
        pGotoParams:setParamB(iFreeTimes);
        g_lglobal:lGotoScene(g_lglobal.SCENEID_BOSSMAP_CREATETEAM, pGotoParams);
    end
end
function LDNDSceneChristmasEntrance:lGetFreeTimes(iMapId)
    if (self.pBossMapItemsCache ~= nil) then
        for k, v in pairs(self.pBossMapItemsCache.tMapId) do
            if (v == iMapId) then
                return self.pBossMapItemsCache.tFreeTimes[k];
            end
        end

    end
    return 0;
end
function LDNDSceneChristmasEntrance:lInitBattleTimes(buf)
    --[[
    local pLabel1 = clscast(self.pUILayer:getWidgetByName("txtRemaniTimes1"), "Label");
    if (pLabel1 ~= nil) then
        local iFreeTimes = self:lGetFreeTimes(self.COMPETEMAPID)
        pLabel1:setText(iFreeTimes);
    end
    --]]
    local pLabel2 = clscast(self.pUILayer:getWidgetByName("txtRemaniTimes2"), "Label");
    if (pLabel2 ~= nil) then
        local iFreeTimes = self:lGetFreeTimes(self.BOSSMAPID)
        pLabel2:setText(iFreeTimes);
    end
    --[[
    -- 对抗开战按钮
    local pBtnCompete = clscast(self.pUILayer:getWidgetByName("btnCompete"), "Button");
    if (pBtnCompete ~= nil) then
        pBtnCompete:addTouchEventListener(self:lOnBtnCompeteClick());
    end
    --]]
    -- 夺宝开战按钮
    local pBtnCapture = clscast(self.pUILayer:getWidgetByName("btnCapture"), "Button");
    if (pBtnCapture ~= nil) then
        pBtnCapture:addTouchEventListener(self:lOnBtnCaptureClick());
    end
end

LSceneList[g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASENTRANCE] = LDNDSceneChristmasEntrance;