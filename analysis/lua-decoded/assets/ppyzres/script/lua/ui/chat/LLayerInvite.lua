-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LLayerInvite = class("LLayerInvite", function()
    return DNDScene:create(999);
end );

local m = LLayerInvite;
m.pUILayer = nil;

m.CLOSE = 0;
m.REJECT = 1;
m.ACCEPT = 2;
-- 同意
m.m_pBtnAccept = nil;
-- 拒绝          
m.m_pBtnReject = nil;
-- 关闭         
m.m_pBtnClose = nil;
m.m_pLabTxt1 = nil;
m.m_pLabTxt2 = nil;
-- 竞技      
m.m_pImgFlag1 = nil;
-- 混战    
m.m_pImgFlag2 = nil;

m.tInviteData = { };
m.tInviteData.iRoomId = 0;
m.tInviteData.iBattleMode = 0;
m.tInviteData.sPlayerName = "";
m.tInviteData.iSeatNum = 0;
m.tInviteData.iMainId = 0;
m.tInviteData.iTime = 0;

-- 初始化函数
function LLayerInvite:lInit()
    if (self.pUILayer ~= nil) then
        clscast(self, "CCNode"):removeFromParentAndCleanup(true);
        return;
    end

    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_haoyouyaoqing.json");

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


function LLayerInvite:initEventListener()

end

function LLayerInvite:lOnNetRecv(buf)

end


function LLayerInvite:lOnExit()
    g_lglobal.isOpenInvite = false;
    g_lglobal:setTouchLayerIsTouch(true);
end 

function LLayerInvite:lOnEnter()
    g_lglobal.isOpenInvite = true;
    g_lglobal:setTouchLayerIsTouch(false);
    self.tInviteData = g_lglobal.pMsgData;
    -- 同意
    self.m_pBtnAccept = self.pUILayer:getWidgetByName("btnQue");
    -- 拒绝
    self.m_pBtnReject = self.pUILayer:getWidgetByName("btnJj");
    -- 关闭
    self.m_pBtnClose = self.pUILayer:getWidgetByName("btnClose");
    self.m_pLabTxt1 = self.pUILayer:getWidgetByName("txtMsgZi_0");
    self.m_pLabTxt2 = self.pUILayer:getWidgetByName("txtMsgZi_0_1_2");
    -- 竞技
    self.m_pImgFlag1 = self.pUILayer:getWidgetByName("imgJingji");
    -- 混战
    self.m_pImgFlag2 = self.pUILayer:getWidgetByName("imgMijing");

    -- 战斗的提示
    local pTitleBattle = self.pUILayer:getWidgetByName("txtTishiBatt");
    if (g_lglobal:lGetBattleGlobal():isBattle() == true) then
        pTitleBattle:setVisible(true);
        local str = g_lglobal:getClientText('E_PVP_NOT_INVITE')
        clscast(pTitleBattle, 'Label'):setText(str)
        self.m_pBtnAccept:setBright(false);
        self.m_pBtnAccept:setTouchEnabled(false);
    else
        pTitleBattle:setVisible(false);
    end


    if g_lglobal:lGetIsloadingScene() == true then
        pTitleBattle:setVisible(true);
        local str = g_lglobal:getClientText('E_AWAIT_NOT_INVITE')
        clscast(pTitleBattle, 'Label'):setText(str)
        self.m_pBtnAccept:setBright(false);
        self.m_pBtnAccept:setTouchEnabled(false);
    end


    self.m_pLabTxt1 = clscast(self.m_pLabTxt1, 'Label');
    self.m_pLabTxt2 = clscast(self.m_pLabTxt2, 'Label');

    self.m_pLabTxt1:setText("");
    self.m_pLabTxt2:setText("");
    self.m_pImgFlag1:setVisible(false);
    self.m_pImgFlag2:setVisible(false);
    self.m_pBtnAccept:setTag(self.ACCEPT);
    self.m_pBtnReject:setTag(self.REJECT);
    self.m_pBtnClose:setTag(self.CLOSE);
    self.m_pBtnAccept:addTouchEventListener(self:onButtonTouch());
    self.m_pBtnReject:addTouchEventListener(self:onButtonTouch());
    self.m_pBtnClose:addTouchEventListener(self:onButtonTouch());

    if (g_lglobal:getAccount():isCanSendEnterRoom(self.tInviteData.iRoomId, self.tInviteData.iBattleMode, self.tInviteData.iTime) == false) then
        self.m_pBtnAccept:setBright(false);
        self.m_pBtnReject:setBright(false);
        self.m_pBtnAccept:setTouchEnabled(false);
        self.m_pBtnReject:setTouchEnabled(false);
    end

    self:lSetInfo();
end


function LLayerInvite:lSetInfo()

    local str = "";
    if (self.tInviteData.iBattleMode == 1) then

        local data = { };

        for k, v in pairs(g_lglobal.tViewPVPModel) do
            if (v.id == self.tInviteData.iMainId) then
                data = v;
                break;
            end
        end

        if (data.id == nil) then return; end

        str = g_lglobal:getClientText("E_PVP_NAME") .. '[' .. data.desc .. ']';

        self.m_pImgFlag1:setVisible(true);

    elseif (self.tInviteData.iBattleMode == 6) then

        local mapInfo = g_lglobal:getMapInfoById(self.tInviteData.iMainId);


        if (mapInfo ~= nil) then
            str = mapInfo.name .. g_lglobal:getClientText("E_BOSSMAP_INSTACE_MODE");
        end

        self.m_pImgFlag2:setVisible(true);
    end

    self.m_pLabTxt1:setText(self.tInviteData.sPlayerName);
    self.m_pLabTxt2:setText(str);
end

function LLayerInvite:onButtonTouch()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end


        if (pSend:getTag() == self.ACCEPT) then

            -- 组队中不能接受其它邀请
            if (g_lglobal.partyTable.partyNum > 0) or g_lglobal:getNowSceneTag() == g_lglobal.SCENEID_BOSSMAPROOM then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_PARTY"), 2);
                return;
            end

            g_lglobal:refChatInviteItem(self.tInviteData.iRoomId, self.tInviteData.iBattleMode, self.tInviteData.iTime);

            if (g_lglobal.iSysTime - self.tInviteData.iTime) > g_lglobal.tConfig['inviteDelay'] then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_INVITE_NOT"));
            else
                local pData = nil;
                if (self.tInviteData.iBattleMode == 1) then

                    local roomInfo = { };
                    local isLock = false;
                    for k, v in pairs(g_lglobal.tViewPVPModel) do
                        if (v.id == self.tInviteData.iMainId) then
                            roomInfo = v;
                            break;
                        end
                    end

                    local needLevel = roomInfo.need_level;
                    local currLevel = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();
                    if currLevel < needLevel then
                        isLock = true;
                    end

                    if isLock == true then
                        DNDUiHelper:showMessage(g_lglobal:getClientText("E_PVP_NOT_IN"));
                        return;
                    end

                    pData = LNetEnterRoom.new();
                    pData.isPvp = true
                    g_lglobal.lGotobattleMode = roomInfo.type
                elseif (self.tInviteData.iBattleMode == 6) then
                    pData = LNetEnterBossRoom.new();
                end

                if (pData ~= nil) then
                    pData.roomId = self.tInviteData.iRoomId;
                    pData.roomSeatId = self.tInviteData.iSeatNum;
                    pData.iType = 1;
                    lSend(pData, self, false);
                end
            end
        elseif (pSend:getTag() == self.REJECT) then
            g_lglobal:refChatInviteItem(self.tInviteData.iRoomId, self.tInviteData.iBattleMode, self.tInviteData.iTime);
        end

        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end
end


LSceneList[g_lglobal.SCENEID_INVITATIO] = LLayerInvite;
