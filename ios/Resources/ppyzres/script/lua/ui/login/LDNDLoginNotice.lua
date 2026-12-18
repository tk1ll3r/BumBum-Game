-- region LDNDLoginNotice.lua
-- Author : MW
-- Date   : 2015/4/8
-- 选择、注册界面的公告提示
LDNDLoginNotice = class('LDNDLoginNotice', function()
    return DNDScene:create()
end )

local m = LDNDLoginNotice;
m.isLoadNotic = false;
m.tMsgUuid = { };

function LDNDLoginNotice:lOnExit()
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
end 

function LDNDLoginNotice:lInit()
end

function LDNDLoginNotice:lOnEnter()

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
    local pOkBtn = lpUILayer:getWidgetByName("btnQue");
    local onOkBtnTouch = self:onOkBtnTouch();
    pOkBtn:setName("btnOK");
    clscast(pOkBtn, 'Button'):addTouchEventListener(onOkBtnTouch)
    clscast(self, 'CCNode'):addChild(lpUILayer)
    self._uiLayer = lpUILayer

    --    self:lAnima(lpLayer);


    local that = self;
    self.isLoadNotic = false;
    local run = function()
        local pPanelZi = _.getPanelByName(lpLayer, "Panel_14");
        local point = _.convertToWorldSpace(pPanelZi, CCPoint(0, 0));
        point = CCDirector:sharedDirector():convertToUI(point);
        cclog("x=" .. point.x .. " y=" .. point.y);
        local fSale = CCDirector:sharedDirector():getRunningScene():getScale();

        that.isLoadNotic = true;
        -- LWebView.showWebView("http://www.baidu.com", DNDUtil:getXEdgeCut() + 132, DNDUtil:getYEdgeCut() + 148, 695 * fSale, 313 * fSale);
        local bUseSsl = g_lglobal.tSDKConfig.SDK_USE_SSL;
        local strHead = "http://";
        if bUseSsl ~= nil and true == bUseSsl then
            strHead = "https://";
        end

        if g_lglobal.tSDKConfig.SDK_MODE == 'HK' and tonumber(g_lglobal.lGetVersionInfo().port) >= 30000 then
            strHead = "http://";
        end

        LWebView.showWebView(strHead .. LConnectCenter:lGetIp() .. ":" .. LConnectCenter:lGetPort() .. "/gameNotice/" .. DNDUtil:getAreaId() .. ".html", point.x, point.y, 695 * fSale, 383 * fSale);
    end

    --    local pDelayTime = CCDelayTime:create(0.3);
    --    local pCallFunc = CCCallFunc:create(run);
    --    local arr = CCArray:create();
    --    arr:addObject(pDelayTime);
    --    arr:addObject(pCallFunc);
    --    local pSequence = CCSequence:create(arr);
    --    clscast(lpUILayer, 'CCNode'):runAction(pSequence);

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

function LDNDLoginNotice:onOkBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if (self.isLoadNotic == true) then
                LWebView.removeWebView();
            end
            if (g_lglobal.tSDKConfig.SDK_REGION == 1) then
                self:lAutoLogin();
            end
            if g_lglobal.tSDKConfig.SDK_MODE == 'HK' or g_lglobal.tSDKConfig.SDK_MODE == 'ID' then
                -- 自动登入
                CCApplication:sharedApplication():callJavaMethod(-10003, "on aout Login");
            end
            _.removeFromParentAndCleanup(self);
        end
    end
end

-- 自动登入
function LDNDLoginNotice:lAutoLogin()
    -- 测试代码
    -- self:lAndroidAutoLogin();
    if CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
        self:lAndroidAutoLogin();
    else
        CCApplication:sharedApplication():callJavaMethod(-10003, "on aout Login");
    end
end

function LDNDLoginNotice:lAnima(pLayout)
    local pPanlen = _.getPanelByName(pLayout, 'panelTishi');
    local ainmation = DNDAnimation:create(clscast(pPanlen, 'CCNode'));
    ainmation:easebackout();
end

function LDNDLoginNotice:lAndroidAutoLogin()
    local strLoginType = CCUserDefault:sharedUserDefault():getStringForKey('XMTLOGINTYPESAVEKEY');

    if strLoginType == "NO_LOGIN" or strLoginType == "" or strLoginType == nil then
        -- 用户没有登录时弹出登录窗口
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_SHOWLOGIN);
    elseif strLoginType == "FAST_LOGIN" then
        -- 快速登录直接设置账号为设备号然后调用java接口用于记录登录状态为快速登录
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_KSLOGIN);
        CCApplication:sharedApplication():callJavaMethod(23, "SHOW_BOUND_ACCOUNT_DIALOG");
    elseif strLoginType == "GOOGLE_PLAY_LOGIN" then
        -- 调用java使用googleplay进行快速登录
        CCApplication:sharedApplication():callJavaMethod(1, "GOOGLE_PLAY_LOGIN");
    elseif strLoginType == "FACEBOOK_LOGIN" then
        -- 调用java使用facebook进行快速登录
        CCApplication:sharedApplication():callJavaMethod(1, "FACEBOOK_LOGIN");
    end
end


-- endregion
