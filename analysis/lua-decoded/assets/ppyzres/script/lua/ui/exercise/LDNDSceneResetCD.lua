--region LDNDSceneResetCD.lua
--Author : 重置试练CD时间
--Date   : 2015/4/28
LDNDSceneResetCD = class('LDNDSceneResetCD', function()
    return DNDScene:create()
end )

function LDNDSceneResetCD:lInit()
    self.tMsgUuid = {};
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. 'UI_tishilan_shilian.json')
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else 
        return false
    end

    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)
    self._sceneParams = g_lglobal:getGotoSceneParams()
    self.lpUILayer = lpUILayer
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)

    return false
end

function LDNDSceneResetCD:lOnExit()
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    self.tMsgUuid = {};
    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk)
end

function LDNDSceneResetCD:lOnEnter()
    local pBtnClose = self.lpUILayer:getWidgetByName('btnClose')
    local pNlabNum  = self.lpUILayer:getWidgetByName('nLabNum')
    local pBtnOk    = self.lpUILayer:getWidgetByName('btnQue')
    local onCloseTouch = self:onCloseTouch()
    local onOkBtnTouch = self:onOkBtnTouch()
    local pImg9 = self.lpUILayer:getWidgetByName('img9')
    local ainmation = DNDAnimation:create(clscast(pImg9, 'CCNode'))
    ainmation:easebackout()


    if( pBtnClose ~= nil ) then
        clscast(pBtnClose,'Button'):addTouchEventListener(onCloseTouch)
    end

    if( pNlabNum ~= nil ) then
        pNlabNum = clscast(pNlabNum,'LabelAtlas')
        pNlabNum:setStringValue( g_lglobal.tConfig.clearExerciseCDPrice )
    end

    if( pBtnOk ~= nil ) then
        clscast(pBtnOk,'Button'):addTouchEventListener(onOkBtnTouch)
    end
    self._pImg9 =pImg9

    local callback = function()
        local scaleB = CCScaleTo:create(0.1, 0)
        clscast(self._pImg9, "ImageView"):runAction(scaleB)
        local close = self:close()
        self:scheduleOnce(self, close, 0.1)
    end

    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_RESETEXERCDOVER, callback));
end

function LDNDSceneResetCD:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_TRATE) then
        if (buf.iSubType == TRATE_BuyPretendOk) then
        end
    end
end

----------------------------UI回调--------------------------------
--关闭按钮回调
function LDNDSceneResetCD:onCloseTouch()
    return function( pSender, eventType )
        if (eventType == TOUCH_EVENT_ENDED) then
            local scaleB = CCScaleTo:create(0.1, 0)
            clscast(self._pImg9, "ImageView"):runAction(scaleB)
            local close = self:close()
            self:scheduleOnce(self, close, 0.1)

        end
    end
end

--确定按钮回调
function LDNDSceneResetCD:onOkBtnTouch()
    return function( pSender, eventType )
        if (eventType == TOUCH_EVENT_ENDED) then
            if (g_lglobal.tConfig.clearExerciseCDPrice > g_lglobal:getAccount():getPlayer():getTickets()) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_BUYPOWER"));
                return;
            end

            local pData = LNetTimeLimitMallBuyItems.new()
            pData.bShopType = 6
            pData.iTemId = self._sceneParams.paramA
            lSend(pData, self, true)

            local scaleB = CCScaleTo:create(0.1, 0)
            clscast(self._pImg9, "ImageView"):runAction(scaleB)
            local close = self:close2()
            self:scheduleOnce(self, close, 0.1)
           
            
        end
    end
end

function LDNDSceneResetCD:close()
    return function( )
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end

function LDNDSceneResetCD:close2()
    return function( )
        self:close()()
        local pSysMsg = g_lglobal:getSysMsg()
              pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
        pSysMsg:publish(g_lglobal.tConstant.MSG_RESETEXERCDOK)
    end
end


function LDNDSceneResetCD:scheduleOnce(node, callback, delay)
    local arr = CCArray:create()
    local delay = CCDelayTime:create(delay)
    local callfunc = CCCallFunc:create(callback)
    arr:addObject(delay)
    arr:addObject(callfunc)
    local sequence = CCSequence:create(arr);
    clscast(node, "CCNode"):runAction(sequence)
    return action
end
LSceneList[g_lglobal.SCENEID_RESETEXERCD] = LDNDSceneResetCD
--endregion
