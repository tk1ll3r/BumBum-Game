-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LMsgLayer = class("LMsgLayer", function()
    return DNDScene:create(999);
end );

local m = LMsgLayer;
m.pUILayer = nil;
m.pPaanlLiaoTianMain = nil;
m.pPanelLiaoTian = nil;
m.pPlayerMsg = nil;
m.mode = 0;
m.touchMode = 0;
m.pBtnPanlen = 0;

m.tInviteData = { };
m.tInviteData.iRoomId = 0;
m.tInviteData.iBattleMode = 0;
m.tInviteData.sPlayerName = "";
m.tInviteData.iSeatNum = 0;
m.tInviteData.iMainId = 0;
m.tInviteData.iTime = 0;

m.isHide = false;
m.iCharType = 1;
m.isSet = false;

-- 初始化函数
function LMsgLayer:lInit()
    if (self.pUILayer ~= nil) then return; end
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_MSG.json");

    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end

    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    local params = g_lglobal:getGotoSceneParams();
    if (params == nil) then
        return;
    end

    if (params.paramA == 2) then
        CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    else
        CCDirector:sharedDirector():getRunningScene():addChild(pLNode, 222);
    end

    g_lglobal.pMsg = self;
    return false;
end

-- 设置模式
function LMsgLayer:setMode(mode)
    if (mode == 1) then
        self.mode = 1;
        self.touchMode = 1;
    elseif (mode == 0) then
        self.mode = 0;
    elseif (mode == 2) then
        self.mode = 2;
    end
end


function LMsgLayer:setInvite(buf)
    self.tInviteData = { };
    self.tInviteData.iRoomId = buf.iRoomId;
    self.tInviteData.iBattleMode = buf.iBattleMode;
    self.tInviteData.sPlayerName = buf.sPlayerName;
    self.tInviteData.iSeatNum = buf.iSeatNum;
    self.tInviteData.iMainId = buf.iMainId;
    self.tInviteData.iTime = g_lglobal.iSysTime;
end

function LMsgLayer:initEventListener()
    self:AddNetEventListener(MAIN_CHAT, CHAT_ReceiveMessage);
    self:AddNetEventListener(MAIN_ROOM, ROOM_BeInvite);
    self:AddNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_BeInvite);
end

function LMsgLayer:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_CHAT) then
        if (buf.iSubType == CHAT_ReceiveMessage) then
            if (self.mode == 2) then
                self:lRefChat(buf, true);
            elseif (self.mode == 0) then
                self:lRefChat(buf, false);
            end
            self.touchMode = 0;
        end

    elseif (buf.iMainType == MAIN_ROOM) or(buf.iMainType == MAIN_BOSSMAPROOM) then
        if (buf.iSubType == ROOM_BeInvite) or(buf.iSubType == BOSSMAPROOM_BeInvite) then
            self:setInvite(buf);
            self.touchMode = 1;
            if (self.mode == 2) then
                self:lRefInvite(buf, true);
            else
                self:lRefInvite(buf, false);
            end
        end
    end
end


function LMsgLayer:lOnExit()
    self:removeNetEventListener(MAIN_CHAT, CHAT_ReceiveMessage);
    self:removeNetEventListener(MAIN_ROOM, ROOM_BeInvite);
    g_lglobal.pMsg = nil;
end 

function LMsgLayer:lOnEnter()
    self.pUILayer:setTouchPriority(-1);
    self:initEventListener();

    self.pPaanlLiaoTianMain = self.pUILayer:getWidgetByName('Panel_LiaoTianMain');
    if (self.pPaanlLiaoTianMain ~= nil) then
        self.pPaanlLiaoTianMain:setEnabled(false);
        DNDUiHelper:setOpacity(self.pPaanlLiaoTianMain, 255);
    end

    self.pPanelLiaoTian = self.pUILayer:getWidgetByName('Panel_LiaoTian');
    if (self.pPanelLiaoTian ~= nil) then
        local pLabelName = self.pPanelLiaoTian:getChildByName('LabelName');
        pLabelName:setVisible(false);
        local pLabelContent = self.pPanelLiaoTian:getChildByName('txt');
        pLabelContent:setVisible(false);
    end

    self.pPlayerMsg = self.pUILayer:getWidgetByName('sysMsg');
    if (self.pPlayerMsg ~= nil) then
        self.pPlayerMsg:setVisible(true);
        self.pPlayerMsg:setEnabled(true);
    end

    self:onTouchPanlen();


    local params = g_lglobal:getGotoSceneParams();
    if (params == nil) then
        return;
    end
    local mode = params.paramA;
    self:setMode(mode);

    if (mode == 1) then
        if (g_lglobal.pMsgBuf ~= nil) then
            self:lOnNetRecv(g_lglobal.pMsgBuf);
            g_lglobal.pMsgBuf = nil;
        end
    end

    if (mode == 2) then
        self.pPaanlLiaoTianMain:setEnabled(true);
        self.pPanelLiaoTian:setEnabled(true);
        self.pPanelLiaoTian:setScale(1);
        self.pPlayerMsg:setScale(0);
        self.pBtnPanlen:setTouchEnabled(true);
        self.pPaanlLiaoTianMain:setScale(0.95);
        --        self.pPaanlLiaoTianMain:setPositionX(self.pPaanlLiaoTianMain:getPositionX() -140);
    end

    self.isHide = false;

    -- 调试兼容性

end


-- 显示邀请信息
function LMsgLayer:lRefInvite(buf, isMode)
    if (self.pPaanlLiaoTianMain == nil) or(self.pPanelLiaoTian == nil) or(self.pPlayerMsg == nil) then return; end

    DNDUiHelper:setOpacity(self.pPaanlLiaoTianMain, 255);
    self.pPanelLiaoTian:setScale(0);
    self.pPlayerMsg:setScale(1);
    self.pPlayerMsg:setEnabled(true);
    self.pBtnPanlen:stopAllActions();
    self.pBtnPanlen:setTouchEnabled(true);

    if (self.isHide == true) then
        DNDUiHelper:stopFade(self.pPaanlLiaoTianMain);
        DNDUiHelper:setOpacity(self.pPaanlLiaoTianMain, 255);
        self.isHide = false;
    end

    if (self.pPaanlLiaoTianMain:isEnabled() == true) then

    else
        self.pPaanlLiaoTianMain:setEnabled(true);
        local pAnima = DNDAnimation:create(self.pPaanlLiaoTianMain);
        pAnima:easebackout();
    end

    if (isMode == false) then
        -- 设置隐藏动画
        local pDelayTime = CCDelayTime:create(g_lglobal.tConfig['inviteDelay']);
        local pCallFunc = CCCallFunc:create(self:hideTitle());
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self.pBtnPanlen, 'Layout'):runAction(pSequence);
    end

    -- 设置内容
    local pLabelFathet = self.pPlayerMsg:getChildByName('Label_Fathet');
    local pLabelSon = self.pPlayerMsg:getChildByName('Label_Son');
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

    elseif (self.tInviteData.iBattleMode == 6) then

        local mapInfo = g_lglobal:getMapInfoById(self.tInviteData.iMainId);
        if (mapInfo ~= nil) then
            str = mapInfo.name .. g_lglobal:getClientText("E_BOSSMAP_INSTACE_MODE");
        end

    end
    str = string.format(g_lglobal:getClientText('E_PLAYER_INVITATION'), buf.sPlayerName, str)
    clscast(pLabelFathet, 'CCNode'):removeAllChildren();
    clscast(pLabelSon, 'Label'):setText("");
    pLabelFathet:stopAllActions();
    pLabelFathet:setPosition(CCPoint(pLabelSon:getPositionX(), pLabelFathet:getPositionY()));

    local len = DNDUiHelper:createTips(pLabelFathet, pLabelSon, str);

    local size = self.pPlayerMsg:getSize();

    if (len > size.width) then
        local x = len - size.width;
        local delayTime = CCDelayTime:create(1);
        local move = CCMoveTo:create(x * 0.01, CCPoint(x * -1.0, pLabelFathet:getPositionY()));
        local pArr = CCArray:create();
        pArr:addObject(delayTime);
        pArr:addObject(move);
        local sequence = CCSequence:create(pArr);
        pLabelFathet:runAction(sequence);
    end

end

-- 显示或刷新提示
function LMsgLayer:lRefChat(buf, isMode)
    if (self.pPaanlLiaoTianMain == nil) or(self.pPanelLiaoTian == nil) or(self.pPlayerMsg == nil) then return; end

    DNDUiHelper:setOpacity(self.pPaanlLiaoTianMain, 255);
    self.pPanelLiaoTian:setEnabled(true);
    self.pPanelLiaoTian:setScale(1);
    self.pPlayerMsg:setScale(0);
    local pLabelFathet = self.pPlayerMsg:getChildByName('Label_Fathet');
    clscast(pLabelFathet, 'CCNode'):removeAllChildren();
    self.pBtnPanlen:setTouchEnabled(true);

    self.pBtnPanlen:stopAllActions();

    if (self.isHide == true) then
        DNDUiHelper:stopFade(self.pPaanlLiaoTianMain);
        DNDUiHelper:setOpacity(self.pPaanlLiaoTianMain, 255);
        self.isHide = false;
    end

    if (self.pPaanlLiaoTianMain:isEnabled() == true) then

    else
        self.pPaanlLiaoTianMain:setEnabled(true);
        local pAnima = DNDAnimation:create(self.pPaanlLiaoTianMain);
        pAnima:easebackout();
    end

    if (isMode == false) then
        -- 设置隐藏动画
        local pDelayTime = CCDelayTime:create(30);
        local pCallFunc = CCCallFunc:create(self:hideTitle());
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self.pBtnPanlen, 'Layout'):runAction(pSequence);
    end

    -- 设置提示内容
    local pList = self.pPanelLiaoTian:getChildByName('ListLiaotian');
    local pLabelName = self.pPanelLiaoTian:getChildByName('LabelName'):clone();
    local pLabelTitle = self.pPanelLiaoTian:getChildByName('LabelName'):clone();
    local pLabelContentPanlen = self.pPanelLiaoTian:getChildByName('txt'):clone();
    pList:stopAllActions();
    pList = clscast(pList, 'ListView');
    pList:removeAllItems();

    pLabelName = clscast(pLabelName, 'Label');
    pLabelTitle = clscast(pLabelTitle, 'Label');
    pLabelContentPanlen = clscast(pLabelContentPanlen, 'Layout');

    self.iCharType = buf.iChannel;
    pLabelName:setText(buf.sSenderName .. ':');
    pLabelName:setColor(ccc3(111, 201, 255));


    local isFace = false;
    local faceIndx = g_lglobal:lIsHaveFace(buf.sMessage);
    if (faceIndx ~= -1) then
        isFace = true;
        buf.sMessage = "  ";
    end


    local pLabelContent = pLabelContentPanlen:getChildByName('LabelWenzi');
    pLabelContent = clscast(pLabelContent, 'Label');
    pLabelContent:setText(buf.sMessage);
    pLabelContent:setColor(ccc3(232, 219, 164));

    if (buf.iChannel == 5) then
        pLabelTitle:setText("");
        local str = '[' .. buf.sSenderName .. ']:';
        pLabelName:setColor(ccc3(232, 255, 0));
        pLabelContent:setColor(ccc3(232, 255, 0));
        pLabelName:setText(str);

        -- 去掉样式
        local msgText = g_lglobal:lClearTipsStyle(buf.sMessage);
        pLabelContent:setText(msgText);
    elseif (buf.iChannel == 0) then
        -- 世界
        local str = g_lglobal:getClientText('E_CHAT_CHAN_WORLD')
        pLabelTitle:setText(str);
        pLabelTitle:setColor(ccc3(75, 142, 255));
    elseif (buf.iChannel == 1) then
        -- 当前
        local str = g_lglobal:getClientText('E_CHAT_CHAN_CUR')
        pLabelTitle:setText(str);
        pLabelTitle:setColor(ccc3(247, 154, 27));
    elseif (buf.iChannel == 4) then
        -- 私聊
        local str = g_lglobal:getClientText('E_CHAT_CHAN_PRI')
        pLabelTitle:setText(str);
        pLabelTitle:setColor(ccc3(242, 145, 255));
    elseif (buf.iChannel == 2) then
        -- 公会
        local str = g_lglobal:getClientText('E_CHAT_CHAN_COMM')
        pLabelTitle:setText(str);
        pLabelTitle:setColor(ccc3(242, 255, 0));
    end


    local pPanle = clscast(self.pPanelLiaoTian, 'Layout');
    if pPanle:getNodeByTag(812) then
        pPanle:removeNodeByTag(812);
    end


    if isFace == true then
        local faceString = g_lglobal:lGetFaceCCbi(faceIndx);
        local effect = DNDUiHelper:createCCBEffect(faceString);
        pPanle:addNode(clscast(effect, 'CCNode'), 10, 812);
        local size = pLabelName:getSize();
        local size1 = pLabelTitle:getSize();
        clscast(effect, 'CCNode'):setPosition(CCPoint(size.width + size1.width + 20, 12));
        clscast(effect, 'CCNode'):setScale(0.53);

    end

    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
        pLabelContent:setPositionY(-2);
    elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
        pLabelContent:setPositionY(-3);
    else
        pLabelContent:setPositionY(2);
    end

    if (self.isSet == false) then
        self.isSet = true;
        if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
            cclog('this is IOS ...');
            pList:setPositionY(pList:getPositionY() + 2);
        end
    end

    -- 显示
    pLabelTitle:setVisible(true);
    pLabelName:setVisible(true);
    pLabelContentPanlen:setVisible(true);
    pList:pushBackCustomItem(pLabelTitle);
    pList:pushBackCustomItem(pLabelName);
    pList:pushBackCustomItem(pLabelContentPanlen);

    -- 设计动画
    local size1 = pLabelName:getSize();
    local size11 = pLabelTitle:getSize();
    local size2 = pLabelContent:getSize();
    local size = pList:getSize();

    local lenght = size.width - size1.width - size11.width;
    if (size2.width > lenght) then
        local x = size2.width - lenght + 6;
        local delayTime = CCDelayTime:create(1);
        local move = CCMoveTo:create(x * 0.01, CCPoint(x * -1.0, pLabelContent:getPositionY()));
        local pArr = CCArray:create();
        pArr:addObject(delayTime);
        pArr:addObject(move);
        local sequence = CCSequence:create(pArr);
        pLabelContent:runAction(sequence);
    end

end


-- 触控
function LMsgLayer:onTouchPanlen()
    local btn = function(pSender, eventType)
        if (eventType ~= TOUCH_EVENT_ENDED) then
            return;
        end

        if (self.touchMode == 1) then
            if (g_lglobal.isOpenInvite == false) then
                g_lglobal.pMsgData = self.tInviteData;
                g_lglobal:lGotoScene(g_lglobal.SCENEID_INVITATIO, nil);
                clscast(self.pPaanlLiaoTianMain, 'Layout'):stopAllActions();
                self.pBtnPanlen:setTouchEnabled(false);
                self:hideTitle()();
            end
        elseif (self.touchMode == 0) then
            local n = 4;
            if (self.mode == 2) then n = 5; end
            local chat = g_lglobal:getChat(n);
            if (chat ~= nil) then
                local parent = clscast(chat, 'CCNode'):getParent();
                if (parent ~= nil) then
                    chat = clscast(chat, 'DNDSceneChat');
                    chat:onHandleBtnTouch(pSender, self.iCharType);
                end
            end
        end

    end

    self.pBtnPanlen = self.pUILayer:getWidgetByName('Panel_btn');
    if (self.pBtnPanlen ~= nil) then
        self.pBtnPanlen:setTouchEnabled(true);
        self.pBtnPanlen:addTouchEventListener(btn);
    end
end

-- 隐藏提示
function LMsgLayer:hideTitle()
    return function()

        self.isHide = true;
        DNDUiHelper:fadeOut(self.pPaanlLiaoTianMain, 1.0);

        local endFad = function()
            self.isHide = false;
            self.pPaanlLiaoTianMain:setEnabled(false);
        end

        local pDelayTime = CCDelayTime:create(1);
        local pCallFunc = CCCallFunc:create(endFad);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self.pBtnPanlen, "CCNode"):runAction(pSequence);
    end
end




LSceneList[g_lglobal.SCENEID_CHATMSG] = LMsgLayer;


-- endregion
