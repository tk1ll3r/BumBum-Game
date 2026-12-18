-- region LLayerProtocol.lua
-- Author : MW
-- Date   : 2015/4/8
-- 选择、注册界面的公告提示
LLayerProtocol = class('LLayerProtocol', function()
    return DNDScene:create()
end )

local m = LLayerProtocol;
m.isLoadNotic = false;
m.tMsgUuid = { };
m.pParam = nil;

function LLayerProtocol:lOnExit()
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
end 


function LLayerProtocol:lOnEnter()
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_denglu_xuzhi.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else
        return
    end
    local pOkBtn = lpUILayer:getWidgetByName("btnQue");
    local onOkBtnTouch = self:onOkBtnTouch();
    pOkBtn:setName("btnOK");
    clscast(pOkBtn, 'Button'):addTouchEventListener(onOkBtnTouch)
    clscast(self, 'CCNode'):addChild(lpUILayer)
    self._uiLayer = lpUILayer


    local that = self;
    self.isLoadNotic = false;
    local run = function()
        local pPanelZi = _.getPanelByName(lpLayer, "Panel_14");
        local point = _.convertToWorldSpace(pPanelZi, CCPoint(0, 0));
        point = CCDirector:sharedDirector():convertToUI(point);
        cclog("x=" .. point.x .. " y=" .. point.y);
        local fSale = CCDirector:sharedDirector():getRunningScene():getScale();

        that.isLoadNotic = true;
        local bUseSsl = g_lglobal.tSDKConfig.SDK_USE_SSL;
        local strHead = "http://";
        if bUseSsl ~= nil and true == bUseSsl then
            strHead = "https://";
        end
        LWebView.showWebView(strHead .. LConnectCenter:lGetIp() .. ":" .. LConnectCenter:lGetPort() .. "/gameNotice/" .. g_lglobal:getLocal() .. '_' .. LSceneLanguage:lGetCurrLanguage() .. ".html", point.x, point.y, 723 * fSale, 330 * fSale);
    end

    run();

    self.tMsgUuid = { };
    local callback = function()
        if (that.isLoadNotic == true) then
            LWebView.removeWebView();
            that.isLoadNotic = false;
        end
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GAMEBRRAKLINE, callback));
end


function LLayerProtocol:onOkBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if (self.isLoadNotic == true) then
                LWebView.removeWebView();
            end

            local strKeyPc = "PLAYE_PC_OK"
            CCUserDefault:sharedUserDefault():setStringForKey(strKeyPc, 1);
            self.pParam:lShoeGg();

            _.removeFromParentAndCleanup(self);
        end
    end
end

function LLayerProtocol:lAnima(pLayout)
    local pPanlen = _.getPanelByName(pLayout, 'panelTishi');
    local ainmation = DNDAnimation:create(clscast(pPanlen, 'CCNode'));
    ainmation:easebackout();
end



-- endregion
