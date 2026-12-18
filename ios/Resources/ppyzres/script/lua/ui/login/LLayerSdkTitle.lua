-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/27
-- 此文件由[BabeLua]插件自动生成

LLayerSdkTitle = class("LLayerSdkTitle", function()
    return DNDScene:create(999)
end )

m = LLayerSdkTitle;
m.pUILayer = nil;
m.pLayout = nil;
m.tMsgUuid = { };

function LLayerSdkTitle:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_choose_account3.json");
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

function LLayerSdkTitle:lAnimotion()
    local item = self.pUILayer:getWidgetByName('panelDengru');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

function LLayerSdkTitle:lOnEnter()
    self:lInit();
    -- 动画
    self:lAnimotion();
    self:lInitBtn();

    local that = self;
    local callback = function()
        clscast(that, 'CCNode'):removeFromParentAndCleanup(true);
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SDK_HIDETl, callback));
end

function LLayerSdkTitle:lInitBtn()
    local pFbLoginBtn = _.getButtonByName(self.pLayout, 'btnFBLogin');
    local pGcLoginBtn = _.getButtonByName(self.pLayout, 'btnGCLogin');
    local pCloseBtn = _.getButtonByName(self.pLayout, 'btnClose');
    local pCloseImge = _.getButtonByName(self.pLayout, 'imgClose');

    local pFbLoginBtn2 = _.getButtonByName(self.pLayout, 'btnFBLogin2');
    local pGcLoginBtn2 = _.getButtonByName(self.pLayout, 'btnGCLogin2');

    pFbLoginBtn2:setVisible(true)
    pGcLoginBtn2:setVisible(true)
    pFbLoginBtn:setVisible(true)
    pGcLoginBtn:setVisible(true)

    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
        pFbLoginBtn2:setScale(0)
        pGcLoginBtn2:setScale(0)
    else
        pFbLoginBtn:setScale(0)
        pGcLoginBtn:setScale(0)
        pFbLoginBtn2:setTouchEnabled(true)
        pGcLoginBtn2:setTouchEnabled(true)
    end

    local close = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then return; end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end

    pCloseBtn:addTouchEventListener(close);
    pCloseImge:addTouchEventListener(close);
    pFbLoginBtn:addTouchEventListener(self:lOnBtn());
    pGcLoginBtn:addTouchEventListener(self:lOnBtn());
    pFbLoginBtn2:addTouchEventListener(self:lOnBtn());
    pGcLoginBtn2:addTouchEventListener(self:lOnBtn());

    pFbLoginBtn:setTag(5);
    pGcLoginBtn:setTag(6);
    pFbLoginBtn2:setTag(5);
    pGcLoginBtn2:setTag(6);
end

function LLayerSdkTitle:lOnBtn()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        -- 绑定
        local tag = pSend:getTag();
        if tag == 5 then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_FBBOUND);
        elseif tag == 6 then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_GCBOUND);
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        end

    end
end

function LLayerSdkTitle:lOnExit()
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = { };
end
