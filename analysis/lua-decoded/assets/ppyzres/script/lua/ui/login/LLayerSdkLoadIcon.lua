-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/27
-- 此文件由[BabeLua]插件自动生成

LLayerSdkLoadIcon = class("LLayerSdkLoadIcon", function()
    return DNDScene:create(999)
end )

m = LLayerSdkLoadIcon;
m.pUILayer = nil;
m.pLayout = nil;
m.tMsgUuid = { };

function LLayerSdkLoadIcon:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_choose_account4.json");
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

function LLayerSdkLoadIcon:lAnimotion()
    local item = self.pUILayer:getWidgetByName('panelDengru');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

function LLayerSdkLoadIcon:lSetLayoutTouch(isTouch)
    local pPanelTouch = self.pUILayer:getWidgetByName("Tcouch");
    local pPanelTouchMain = self.pUILayer:getWidgetByName("Panel_4");
    pPanelTouch:setTouchEnabled(isTouch);
    pPanelTouchMain:setTouchEnabled(isTouch);
end

function LLayerSdkLoadIcon:lOnEnter()
    self:lInit();

    local pPanelTouch = self.pUILayer:getWidgetByName("Tcouch");
    pPanelTouch:setTouchEnabled(true);
    local icon = _.getImageViewByName(pPanelTouch, 'eff');
    local effect = DNDUiHelper:createCCBEffect("Ui_loadeff.ccbi");
    icon:setVisible(true);
    icon:setOpacity(0);
    icon:addNode(clscast(effect, 'CCNode'));

    local that = self;
    local callback = function()
        clscast(that, 'CCNode'):removeFromParentAndCleanup(true);
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SDK_HIDEIC, callback));
end

function LLayerSdkLoadIcon:lOnExit()
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = { };
end
