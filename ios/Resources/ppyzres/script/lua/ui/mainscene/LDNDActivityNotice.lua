-- region LDNDActivityNotice.lua
-- Author : MW
-- Date   : 2015/4/8
-- 选择、注册界面的公告提示
LDNDActivityNotice = class('LDNDActivityNotice', function()
    return DNDScene:create()
end )

local m = LDNDActivityNotice
m.isLoadNotic = false
m.tMsgUuid = { }
m.iParamC = 0;
m.isLoad = false;

function LDNDActivityNotice:lOnExit()

    g_lglobal:lSetLayoutInListFrame(false);
    g_lglobal:lSetIsLandHaveLayout(false);
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    LWebView.removeWebView()
    g_lglobal:setTouchLayerIsTouch(true);
    if (self.iParamC == 1) then
        g_lglobal:lCallBackFrame();
    end
end 

LSceneList[g_lglobal.tSceneId.SCENEID_ACTIVITYNOTICE] = LDNDActivityNotice

function LDNDActivityNotice:lInit()
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_denglu_gonggao.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else
        return
    end
    self.lpLayer = lpLayer
    self._uiLayer = lpUILayer
    local pLNode = clscast(self, 'CCNode')
    pLNode:addChild(lpUILayer)

    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
    return false

end

function LDNDActivityNotice:lOnEnter()
    if self.isLoad == true then
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        return;
    end
    self.isLoad = true

    g_lglobal:lSetIsLandHaveLayout(false);

    g_lglobal:setTouchLayerIsTouch(false);
    local params = g_lglobal:getGotoSceneParams();
    self.iParamC = params.paramC;
    if self.iParamC == 1 then
        g_lglobal:lSetLayoutInListFrame(true);
    end

    local pOkBtn = self._uiLayer:getWidgetByName("btnQue")
    local onOkBtnTouch = self:onOkBtnTouch()
    pOkBtn:setName("btnOK")
    clscast(pOkBtn, 'Button'):addTouchEventListener(onOkBtnTouch)

    local that = self
    self.isLoadNotic = false
    local run = function()
        local pPanelZi = _.getPanelByName(self.lpLayer, "Panel_14")
        local point = _.convertToWorldSpace(pPanelZi, CCPoint(0, 0))
        point = CCDirector:sharedDirector():convertToUI(point)
        local fSale = CCDirector:sharedDirector():getRunningScene():getScale()
        local bUseSsl = g_lglobal.tSDKConfig.SDK_USE_SSL;
        local strHead = "http://";
        if bUseSsl ~= nil and true == bUseSsl then
            strHead = "https://";
        end
        local url = strHead .. LConnectCenter:lGetIp() .. ":" .. LConnectCenter:lGetPort() .. "/gameNotice/" .. DNDUtil:getAreaId() .. "_2.html"
        that.isLoadNotic = true
        LWebView.showWebView(url, point.x, point.y, 695 * fSale, 383 * fSale)
    end
    run()

    self.tMsgUuid = { }
    local callback = function()
        if (that.isLoadNotic == true) then
            LWebView.removeWebView()
            that.isLoadNotic = false
        end
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GAMEBRRAKLINE, callback))

end

function LDNDActivityNotice:onOkBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if (self.isLoadNotic == true) then
                LWebView.removeWebView()
            end
            _.removeFromParentAndCleanup(self)
        end
    end
end

function LDNDActivityNotice:lAnima(pLayout)
    local pPanlen = _.getPanelByName(pLayout, 'panelTishi')
    local ainmation = DNDAnimation:create(clscast(pPanlen, 'CCNode'))
    ainmation:easebackout()
end


-- endregion
