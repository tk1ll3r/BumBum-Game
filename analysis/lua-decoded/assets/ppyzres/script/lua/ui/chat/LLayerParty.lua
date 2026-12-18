-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LLayerParty = class("LLayerParty", function()
    return DNDScene:create(999);
end );

local m = LLayerParty;
m.pUILayer = nil;
m.pTitle1 = nil;
m.pTitle2 = nil;
m.pTitle3 = nil;
m.pTitleNum = nil;
m.pTitleTime = nil;
m.pNum = nil;
m.iUpdateScheduleLua = 0;
m.maxCount = 3;
m.time = 0;
m.mode = 0;
m.positionX = nil;
m.positionY = nil;
m.oz = nil;
m.tMsgUuid = { };
-- 是否装备进了
m.isZB = false;


-- 初始化函数
function LLayerParty:lInit()
    if (self.pUILayer ~= nil) and(self.mode ~= 3) then
        clscast(self, "CCNode"):removeFromParentAndCleanup(true);
        return;
    end

    local isNow = false;

    if (self.pUILayer == nil) then
        self.pUILayer = TouchGroup:create();
        local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_FB05_tips.json");

        if (pLayout ~= nil) then
            self.pUILayer:addWidget(pLayout);
            if (self.mode ~= 3) then
                pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
                pLayout:setPositionX(- DNDUtil:getXEdgeCut());
                pLayout:setPositionY(- DNDUtil:getYEdgeCut());
            end
        end

        local pLNode = clscast(self, "CCNode");
        pLNode:addChild(self.pUILayer);
        g_lglobal.pParty = self;

        local pPanelTime = self.pUILayer:getWidgetByName('imgTeamTips');
        self.positionX, self.positionY = clscast(pPanelTime, 'CCNode'):getPosition();
        self.zOrder = pLNode:getZOrder();
        isNow = true;
    end

    if (isNow == true) then
        if (self.mode == 1) then
            self:lRefPosition(true);
        elseif (self.mode == 3) then
            self:lSetAnima(true);
        end
    else
        if (self.mode == 3) then
            self:lSetAnima(false);
        end
    end

    return false;
end


function LLayerParty:lRefPosition(isRef)
    local pPanelTime = self.pUILayer:getWidgetByName('imgTeamTips');

    if (isRef == true) then
        clscast(pPanelTime, 'CCNode'):setPosition(CCPoint(142, -20));
        clscast(self, "CCNode"):setZOrder(222);
    else
        if (self.positionX ~= nil) then
            clscast(pPanelTime, 'CCNode'):setPosition(CCPoint(self.positionX, self.positionY));
        end
        if (self.zOrder ~= nil) then
            clscast(self, "CCNode"):setZOrder(self.zOrder);
        end
    end
end

function LLayerParty:lSetAnima(isModified)
    local pPanelTime = self.pUILayer:getWidgetByName('imgTeamTips');
    pPanelTime = clscast(pPanelTime, 'CCNode');

    if (isModified == true) then
        pPanelTime:setPosition(CCPoint(pPanelTime:getPositionX(), pPanelTime:getPositionY() + 37));
    end

    local pPan = self.pUILayer:getWidgetByName('Panel_3');
    DNDUiHelper:twinkle(pPan, 1.5);
end

function LLayerParty:lOnEnter()
    self:lInit();


    local callback = function()
        if (self.iUpdateScheduleLua > 0) or(isZB == true) then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateScheduleLua);
            self.iUpdateScheduleLua = 0;
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
            g_lglobal.partyTable = { partyNum = 0, roomId = 0, mapId = 0, difficulty = 0 };
            g_lgameLogic:removeNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_GameQueueOk);
        end
    end

    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_STOPPARTTITLESTOP, callback));

    self.pTitle1 = self.pUILayer:getWidgetByName('lab1wait');
    self.pTitle2 = self.pUILayer:getWidgetByName('lab2fin');
    self.pTitle3 = self.pUILayer:getWidgetByName('lab3go');
    self.pTitleNum = self.pUILayer:getWidgetByName('Panel_Num');
    self.pNum = self.pTitleNum:getChildByName('num');
    self.pTitleTime = self.pUILayer:getWidgetByName('timeleft');
    local pPanelTime = self.pUILayer:getWidgetByName('imgTeamTips');
    pPanelTime:setTouchEnabled(true);
    local Btn = function(pSene, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lReturnParty(true);
    end
    pPanelTime:addTouchEventListener(Btn);

    if (g_lglobal.partyRemainingTime == -1) then
        self:refUI(false);
    else
        self:lrefTime(g_lglobal.partyRemainingTime);
    end

end

function LLayerParty:lOnExit()
    g_lglobal.pParty = nil;
    if self.iUpdateScheduleLua > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateScheduleLua);
        self.iUpdateScheduleLua = 0;
        if (g_lglobal.partyTable.partyNum > 0) then
            if (self.time > 1) then self.time = self.time - 1; end
            g_lglobal.partyRemainingTime = self.time;
        else
            g_lglobal.partyRemainingTime = -1;
        end
    end

    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    self.tMsgUuid = { };
    self.isZB = false;
end 

function LLayerParty:refUI(isStart)
    self.pTitle1:setVisible(false);
    self.pTitle2:setVisible(false);
    self.pTitle3:setVisible(false);
    self.pTitleTime:setVisible(false);
    self.pTitleNum:setVisible(true);
    local num = g_lglobal.partyTable.partyNum;
    clscast(self.pNum, 'Label'):setText(num);
    if (isStart == false) then
        self.pTitle1:setVisible(true);
    else
        self.pTitle2:setVisible(true);
        g_lglobal:lGotoScene(g_lglobal.SCENEID_PARTYENTER, nil);
    end

    if self.iUpdateScheduleLua > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateScheduleLua);
        self.iUpdateScheduleLua = 0;
    end
end

function LLayerParty:lSetMode(mode)
    self.mode = mode;
end

function LLayerParty:lrefTime(times)
    self.pTitle1:setVisible(false);
    self.pTitle2:setVisible(false);
    self.pTitle3:setVisible(true);
    self.pTitleNum:setVisible(false);
    self.pTitleTime:setVisible(true);
    self.time = times;
    local that = self;
    local refTime = function()
        that:lRefTime();
    end
    clscast(self.pTitleTime, 'Label'):setText(times .. 's');
    self.iUpdateScheduleLua = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(refTime, 1, false);

end


function LLayerParty:lEnterParty(isDele)
    if (isDele == true) then
        clscast(self, "CCNode"):removeFromParentAndCleanup(true);
    end
    pData = LNetEnterBossRoom.new();

    pData.roomId = g_lglobal.partyTable.roomId;
    pData.roomSeatId = -1;
    pData.iType = 2;
    lSend(pData, nil, false);

    g_lglobal.partyRemainingTime = -1;

    g_lglobal.partyTable = { partyNum = 0, roomId = 0, mapId = 0, difficulty = 0 };
    g_lgameLogic:removeNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_GameQueueOk);
end

function LLayerParty:lReturnParty(isDele)
    if (isDele == true) then
        clscast(self, "CCNode"):removeFromParentAndCleanup(true);
    end
    pData = LNetEnterBossRoom.new();

    pData.roomId = g_lglobal.partyTable.roomId;
    pData.roomSeatId = -1;
    pData.iType = 3;
    lSend(pData, nil, false);

    g_lglobal.partyRemainingTime = -1;

    g_lglobal.partyTable = { partyNum = 0, roomId = 0, mapId = 0, difficulty = 0 };
    g_lgameLogic:removeNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_GameQueueOk);
end



-- function LLayerParty:lRemoveLayerParty()
--    g_lgameLogic:removeNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_GameQueueOk);
--    clscast(self, "CCNode"):removeFromParentAndCleanup(true);
-- end

function LLayerParty:lEnterPartyIs()
    if self.iUpdateScheduleLua > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateScheduleLua);
        self.iUpdateScheduleLua = 0;
    end

    pData = LNetEnterBossRoom.new();

    pData.roomId = g_lglobal.partyTable.roomId;
    pData.roomSeatId = -1;
    pData.iType = 3;
    lSend(pData, nil, false);

    g_lglobal.partyTable = { partyNum = 0, roomId = 0, mapId = 0, difficulty = 0 };
    g_lgameLogic:removeNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_GameQueueOk);
end


function LLayerParty:lRefTime()
    self.time = self.time - 1;
    clscast(self.pTitleTime, 'Label'):setText(self.time .. 's');
    if (self.time <= 0) then
        self.isZB = true;
        self:lEnterParty(true);
    end
end

function LLayerParty:initEventListener()
end

function LLayerParty:lOnNetRecv(buf)
    if buf.iMainType == MAIN_BOSSMAPROOM then
        if buf.iSubType == BOSSMAPROOM_GameQueueOk then
            if buf.iPlayerNum == 0 then
                -- 如果是0表示被移除，直接删除
                --                self:lRemoveLayerParty();
                local that = self;

                local lRemoveLayerParty = function()
                    g_lglobal.partyTable = { partyNum = 0, roomId = 0, mapId = 0, difficulty = 0 };
                    g_lgameLogic:removeNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_GameQueueOk);
                    clscast(that, "CCNode"):removeFromParentAndCleanup(true);
                end

                local pDelayTime = CCDelayTime:create(0.3);
                local pCallFunc = CCCallFunc:create(lRemoveLayerParty);
                local arr = CCArray:create();
                arr:addObject(pDelayTime);
                arr:addObject(pCallFunc);
                local pSequence = CCSequence:create(arr);
                clscast(self, 'CCNode'):runAction(pSequence);

            else
                g_lglobal.partyTable.partyNum = buf.iPlayerNum;
                self:refUI(buf.isStart);
            end

        end
    end
end

-- LSceneList[117] = LLayerParty;
