-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/1/13
-- 此文件由[BabeLua]插件自动生成
LLayerCHritmasTj = class("LLayerCHritmasTj", function()
    return DNDScene:create(999);
end );

local m = LLayerCHritmasTj;
m.pUILayer = nil;
m.iCurSelect = 0;
m.tMsgUuid = { };
m.pBossMapItemsCache = nil;
m.COMPETEMAPID = 9008;
m.BOSSMAPID = 9007;
m.isLoad = false

function LLayerCHritmasTj:lInit()
    local pLNode = clscast(self, "CCNode");
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    return false;
end


function LLayerCHritmasTj:lOnExit()
    g_lglobal:setTouchLayerIsTouch(true);
    g_lglobal:lSetIsLandHaveLayout(false);

    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    -- 移除网络监听
    self:removeNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_SendBossmapItems);
end

function LLayerCHritmasTj:lOnNetRecv(buf)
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
function LLayerCHritmasTj:lOnEnter()

    if self.isLoad == true then
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        return;
    end
    self.isLoad = true

    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Christmas05.json");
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
        local pBtnCapture = clscast(self.pUILayer:getWidgetByName("btnCapture"), "Button");
        pBtnCapture:setBright(false);
        pBtnCapture:setTouchEnabled(false);
        pFntTimeEnd:setVisible(true);
    end

    -- 返回按钮
    local pBtnBack = clscast(self.pUILayer:getWidgetByName("btnClose"), "Button");
    if (pBtnBack ~= nil) then
        pBtnBack:addTouchEventListener(self:lOnBtnBackClick());
    end

    -- 帮助按钮
    local pBtnHelp = clscast(self.pUILayer:getWidgetByName("btnHelp"), "Button");
    if (pBtnHelp ~= nil) then
        pBtnHelp:setTouchEnabled(true);
        pBtnHelp:addTouchEventListener(self:lOnBtnHelpClick());
    end

    -- 网络监听
    self:AddNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_SendBossmapItems);
    -- 发送协议
    local pData = LNetBossmapRoomGetBossmapItems.new();
    pData.iChapterType = 12;
    lSend(pData, self, false);

    g_lglobal:setTouchLayerIsTouch(false);
    g_lglobal:lSetIsLandHaveLayout(true);
end



-- 夺宝开战按钮回调
function LLayerCHritmasTj:lOnBtnCaptureClick()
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
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
            return
        end

        -- 进入房间
        self:lSelectMap();
    end
end
-- 返回按钮回调
function LLayerCHritmasTj:lOnBtnBackClick()
    return function(pSened, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end
end
-- 帮助按钮回调
function LLayerCHritmasTj:lOnBtnHelpClick()
    return function(pSened, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setParamA(24);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_PKBOOSEXPLAIN, pGotoParams);
        end
    end
end

-- 选择地图
function LLayerCHritmasTj:lSelectMap()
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
    pGotoParams:setBackSceneId(g_lglobal.SCENEID_ISLAND);
    g_lglobal:lGotoScene(g_lglobal.SCENEID_BOSSMAP_CREATETEAM, pGotoParams);
    clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
end

function LLayerCHritmasTj:lGetFreeTimes(iMapId)
    if (self.pBossMapItemsCache ~= nil) then
        for k, v in pairs(self.pBossMapItemsCache.tMapId) do
            if (v == iMapId) then
                return self.pBossMapItemsCache.tFreeTimes[k];
            end
        end

    end
    return 0;
end

function LLayerCHritmasTj:lInitBattleTimes(buf)
    local pLabel2 = clscast(self.pUILayer:getWidgetByName("txtRemaniTimes2"), "Label");
    if (pLabel2 ~= nil) then
        local iFreeTimes = self:lGetFreeTimes(self.BOSSMAPID)
        pLabel2:setText(iFreeTimes);
    end

    -- 夺宝开战按钮
    local pBtnCapture = clscast(self.pUILayer:getWidgetByName("btnCapture"), "Button");
    if (pBtnCapture ~= nil) then
        pBtnCapture:addTouchEventListener(self:lOnBtnCaptureClick());
    end
end

LSceneList[g_lglobal.tSceneId.SCENEID_LUA_ChRISTMATJ] = LLayerCHritmasTj;