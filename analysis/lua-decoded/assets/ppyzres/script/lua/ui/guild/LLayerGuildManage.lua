-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/7
-- 此文件由[BabeLua]插件自动生成
LLayerGuildManage = class("LLayerGuildManage", function()
    return DNDScene:create(999);
end );

local m = LLayerGuildManage;
m.pUILayer = nil;
m.iMyRoleId = 0;
m.pParentLayer = nil;

function LLayerGuildManage:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Gonghui_guanli.json");
    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    -- 动画
    self:lAnimotion();
    return false;
end

-- 设置角色 权限
function LLayerGuildManage:lSetRoleId(rolePer)
    self.iMyRoleId = rolePer;
end

-- 设置父类
function LLayerGuildManage:lSetParent(node)
    self.pParentLayer = node;
end

function LLayerGuildManage:lAnimotion()
    local item = self.pUILayer:getWidgetByName('imgGHshenqingdi');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

function LLayerGuildManage:lOnEnter()
    self:AddNetEventListener(MAIN_GUILD, GUILD_DealGuildApply);
    self:lInit();
    self:lLoadCloseBtn();
    self:lLoadInviteBtn();
    self:lLoadNoticBtn();
end

function LLayerGuildManage:lLoadCloseBtn()
    local pCloseBtn = self.pUILayer:getWidgetByName('btnClose');

    local onCloseBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end

    pCloseBtn:setTouchEnabled(true);
    pCloseBtn:addTouchEventListener(onCloseBtn);
end

function LLayerGuildManage:lLoadInviteBtn()

    local pBtnInvite = self.pUILayer:getWidgetByName('btnYaoqing');
    local pText = self.pUILayer:getWidgetByName('TextField_Yaoqing');
    clscast(pText, 'TextField'):setMaxLengthEnabled(true);
    clscast(pText, 'TextField'):setMaxLength(12);
    local onBtnInvite = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local id = tonumber(clscast(pText, 'TextField'):getStringValue());
        if (id == nil) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_MANAGE_TITLE1"))
            clscast(pText, 'TextField'):setText('');
            return;
        else
            local iMyplayerId = g_lglobal:getAccount():getPlayer():getPlayerId();
            if (iMyplayerId == id) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_MANAGE_TITLE4"))
                clscast(pText, 'TextField'):setText('');
                return;
            else
                local pData = lNetInvetePlyaerGuild.new();
                pData.iPlayerId = id;
                lSend(pData, self, false);
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_MANAGE_TITLE5"))
            end
        end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end

    if (g_lglobal:lIsHaveGuildPermission(self.iMyRoleId, g_lglobal.tConstant.INVITEMEMBER) == true) then
        pBtnInvite:setTouchEnabled(true);
        pBtnInvite:setBright(true);
        pBtnInvite:addTouchEventListener(onBtnInvite);
    else
        pBtnInvite:setTouchEnabled(false);
        pBtnInvite:setBright(false);
    end

end


function LLayerGuildManage:lLoadNoticBtn()
    local pBtnModify = self.pUILayer:getWidgetByName('btnXiugai');
    local pText = self.pUILayer:getWidgetByName('TextField_GongGao');
    local onBtnModify = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local str =(clscast(pText, 'TextField'):getStringValue());
        local pData = lNetUpdateNotice.new();
        pData.sNotice = str;
        lSend(pData, self, false);

        self.pParentLayer:lSetNotice(str);
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        cclog(str);
        g_lglobal.pMyGuildInfo.sNotice = str;

    end
    local labelTitle = self.pUILayer:getWidgetByName('Label_Gonggaozishu');

    if (g_lglobal:lIsHaveGuildPermission(self.iMyRoleId, g_lglobal.tConstant.NOTICEMANAGE) == true) then
        pBtnModify:setTouchEnabled(true);
        pBtnModify:setBright(true);
        pBtnModify:addTouchEventListener(onBtnModify);
    else
        pBtnModify:setTouchEnabled(false);
        pBtnModify:setBright(false);
    end

    local onTextChange = function(pSend, iType)
        if (iType == TEXTFIELD_EVENT_INSERT_TEXT) or(iType == TEXTFIELD_EVENT_DELETE_BACKWARD) then
            local str =(clscast(pText, 'TextField'):getStringValue());
            str = DNDUiHelper:getLimitedTextCount(str, 50);
            clscast(pText, 'TextField'):setText(str);

            local len = DNDUiHelper:getCountByte(str);
            local s = len .. '/' .. '100';
            clscast(labelTitle, 'Label'):setText(s);
        end

    end

    clscast(pText, 'TextField'):addEventListenerTextField(onTextChange);

end

function LLayerGuildManage:lSetNotice(str)
    local labelTitle = self.pUILayer:getWidgetByName('Label_Gonggaozishu');
    local label = self.pUILayer:getWidgetByName('TextField_GongGao');
    clscast(label, 'TextField'):setText(str);
    local len = DNDUiHelper:getCountByte(str);
    local s = len .. '/' .. '100';
    clscast(labelTitle, 'Label'):setText(s);

end

function LLayerGuildManage:lOnExit()
    self:removeNetEventListener(MAIN_GUILD, GUILD_DealGuildApply);
end

function LLayerGuildManage:lOnNetRecv(buf)
    if buf.iMainType == MAIN_GUILD then
        if buf.iSubType == GUILD_DealGuildApply then
            local iMyplayerId = g_lglobal:getAccount():getPlayer():getPlayerId();
            if (buf.iPlayerId == iMyplayerId) then
                self.iMyRoleId = buf.iRoleId;
                self:lLoadInviteBtn();
                self:lLoadNoticBtn();
            end
        elseif buf.iSubType == 0 then
            local run = function()
                local pText = self.pUILayer:getWidgetByName('TextField_GongGao');
                local str =(clscast(pText, 'TextField'):getStringValue());
                self.pParentLayer:lSetNotice(str);
                clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
                cclog(str);
                g_lglobal.pMyGuildInfo.sNotice = str;
            end

            DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOTICE_OK"));

            local pDelayTime = CCDelayTime:create(0.2);
            local pCallFunc = CCCallFunc:create(run);
            local arr = CCArray:create();
            arr:addObject(pDelayTime);
            arr:addObject(pCallFunc);
            local pSequence = CCSequence:create(arr);
            clscast(self, 'CCNode'):runAction(pSequence);

        end
    end
end

-- endregion
