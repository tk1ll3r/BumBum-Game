-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/27
-- 此文件由[BabeLua]插件自动生成

LLayerSdkLogin = class("LLayerSdkLogin", function()
    return DNDScene:create(999)
end )

m = LLayerSdkLogin;
m.pUILayer = nil;
m.pLayout = nil;
m.mode = 0;
m.tMsgUuid = { };

function LLayerSdkLogin:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_choose_account2.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
        self.pLayout = pLayout;
    end

    ----------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
end

function LLayerSdkLogin:lAnimotion()
    local item = self.pUILayer:getWidgetByName('panelDengru');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

function LLayerSdkLogin:lOnEnter()
    self:lInit();
    -- 动画
    self:lAnimotion();
    self:lInitBtn();

    local that = self;
    local callback = function()
        clscast(that, 'CCNode'):removeFromParentAndCleanup(true);
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SDK_REMOVELOGIN, callback));
end

function LLayerSdkLogin:lInitBtn()
    local pksLoginBtn = _.getButtonByName(self.pLayout, 'btnFastEnter');
    local pFbLoginBtn = _.getButtonByName(self.pLayout, 'btnFBLogin');
    local pGcLoginBtn = _.getButtonByName(self.pLayout, 'btnGCLogin');
    local pCloseBtn = _.getButtonByName(self.pLayout, 'btnClose');
    local pFbLoginBtn2 = _.getButtonByName(self.pLayout, 'btnFBLogin2');
    local pGcLoginBtn2 = _.getButtonByName(self.pLayout, 'btnGCLogin2');

    pFbLoginBtn:setVisible(true)
    pGcLoginBtn:setVisible(true)
    pFbLoginBtn2:setVisible(true)
    pGcLoginBtn2:setVisible(true)

    pFbLoginBtn:setScale(0)
    pGcLoginBtn:setScale(0)
    pFbLoginBtn2:setScale(0)
    pGcLoginBtn2:setScale(0)


    local close = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then return; end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end

    if (self.mode == 0) then pCloseBtn:setEnabled(false); else pksLoginBtn:setTouchEnabled(false); pksLoginBtn:setBright(false); end

    pCloseBtn:addTouchEventListener(close);
    pksLoginBtn:addTouchEventListener(self:lOnBtn());

    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
        pFbLoginBtn:addTouchEventListener(self:lOnBtn());
        pGcLoginBtn:addTouchEventListener(self:lOnBtn());
        pFbLoginBtn:setScale(1)
        pGcLoginBtn:setScale(1)
    else
        pFbLoginBtn2:addTouchEventListener(self:lOnBtn());
        pGcLoginBtn2:addTouchEventListener(self:lOnBtn());
        pFbLoginBtn2:setScale(1)
        pGcLoginBtn2:setScale(1)
        pFbLoginBtn2:setTouchEnabled(true)
        pGcLoginBtn2:setTouchEnabled(true)
    end


    if (self.mode == 0) then
        pksLoginBtn:setTag(1);
        pFbLoginBtn:setTag(2);
        pGcLoginBtn:setTag(3);
        pFbLoginBtn2:setTag(2)
        pGcLoginBtn2:setTag(3)
    end

    if (self.mode == 1) then
        pFbLoginBtn:setTag(5);
        pGcLoginBtn:setTag(6);
        pFbLoginBtn2:setTag(5)
        pGcLoginBtn2:setTag(6)
    end
end

function LLayerSdkLogin:lOnBtn()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local tag = pSend:getTag();
        if tag == 1 then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_KSLOGIN);
        elseif tag == 2 then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_FBLOGIN);
        elseif tag == 3 then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_GCLOGIN);

            -- 绑定
        elseif tag == 5 then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_FBBOUND);
        elseif tag == 6 then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_GCBOUND);
        end

        if tag == 1 then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end
end

function LLayerSdkLogin:lOnExit()
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = { };
end
