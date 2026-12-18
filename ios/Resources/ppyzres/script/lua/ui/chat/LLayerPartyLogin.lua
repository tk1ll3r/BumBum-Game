-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LLayerPartyLogin = class("LLayerPartyLogin", function()
    return DNDScene:create(999);
end );

local m = LLayerPartyLogin;
m.pUILayer = nil;
m.pLabel = nil;
m.iUpdateScheduleLua = 0;
m.sc = 10;
m.tMsgUuid = { };
m.isLoad = false;

-- 初始化函数
function LLayerPartyLogin:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_tishilan_FB.json");

    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end

    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode, 222);
    return false;
end

function LLayerPartyLogin:lOnEnter()

    if (self.isLoad == true) then
        self.isLoad = false;
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        return;
    end

    self.isLoad = true;

    local that = self;
    local refUI = function()
        that:refUI();
    end

    self.pLabel = self.pUILayer:getWidgetByName('txtTishi');
    self.pLabel = clscast(self.pLabel, 'Label');
    self.pLabel:setText('10');

    local pBtnEnter = self.pUILayer:getWidgetByName('btnQue');
    --    local pBtnOff = self.pUILayer:getWidgetByName('btnJj');
    local pClose = self.pUILayer:getWidgetByName('btnClose');

    local onBtnEnter = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        pSend:setTouchEnabled(false);
        self:lEnterParty();
    end

    --    local onBtnOff = function(pSend, iType)
    --        if (iType ~= TOUCH_EVENT_ENDED) then return; end
    --        pSend:setTouchEnabled(false);
    --        self:lOffParty();
    --    end

    local onBtnClose = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        pSend:setTouchEnabled(false);
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end

    pBtnEnter:addTouchEventListener(onBtnEnter);
    --    pBtnOff:addTouchEventListener(onBtnOff);
    pClose:addTouchEventListener(onBtnClose);

    self:lSetTitle();

    self.iUpdateScheduleLua = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(refUI, 1, false);


    local callback = function()
        if self.iUpdateScheduleLua > 0 then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
            g_lglobal.partyTable = { partyNum = 0, roomId = 0, mapId = 0, difficulty = 0 };
            g_lgameLogic:removeNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_GameQueueOk);
        end
    end

    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_STOPPARTTITLESTOP, callback));
end


function LLayerPartyLogin:lSetTitle()
    local pMapName = self.pUILayer:getWidgetByName('txtMsgZi_1');

    if (pMapName ~= nil) then
        local sDifficulty = '';
        if (g_lglobal.partyTable.difficulty == 1) then
            sDifficulty = g_lglobal:getClientText('E_COMMON');
        elseif (g_lglobal.partyTable.difficulty == 2) then
            sDifficulty = g_lglobal:getClientText('E_DIFFICULTY_DIFFICULTY');
        else
            sDifficulty = g_lglobal:getClientText('E_ELITE');
        end

        local name = '';

        local mapInfo = g_lglobal:getMapInfoById(g_lglobal.partyTable.mapId);

        if (mapInfo ~= nil) then
            name = mapInfo.name;
        end

        local str = name .. '(' .. sDifficulty .. ')';

        clscast(pMapName, 'Label'):setText(str);

    end

end

function LLayerPartyLogin:lOnExit()
    if self.iUpdateScheduleLua > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateScheduleLua);
        self.iUpdateScheduleLua = 0;
    end

    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    self.tMsgUuid = { };

    if (g_lglobal.partyTable.roomId ~= 0) and(self.sc > 0) then
        if (self.sc > 1) then self.sc = self.sc - 1; end
        g_lglobal.pParty:lrefTime(self.sc);
    end
end 

function LLayerPartyLogin:refUI()
    self.sc = self.sc - 1;

    self.pLabel:setText(self.sc);

    if (self.sc == 0) then
        self:lEnterParty();
    elseif (self.sc < 0) then
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end
end

function LLayerPartyLogin:lEnterParty()
    if (g_lglobal.partyTable.roomId == 0) then return; end

    clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    g_lgameLogic:removeNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_GameQueueOk);
    pData = LNetEnterBossRoom.new();

    pData.roomId = g_lglobal.partyTable.roomId;
    pData.roomSeatId = -1;
    pData.iType = 2;
    lSend(pData, nil, false);

    g_lglobal.partyTable = { partyNum = 0, roomId = 0, mapId = 0, difficulty = 0 };
end

function LLayerPartyLogin:lOffParty()
    clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    g_lgameLogic:removeNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_GameQueueOk);
    g_lglobal.partyTable = { partyNum = 0, roomId = 0, mapId = 0, difficulty = 0 };
end


function LLayerPartyLogin:initEventListener()

end

function LLayerPartyLogin:lOnNetRecv(buf)

end







LSceneList[g_lglobal.SCENEID_PARTYENTER] = LLayerPartyLogin;
