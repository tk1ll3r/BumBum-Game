--region lDNDLayerBossUpdate.lua
--Author : MW
--Date   : 2015/12/24
--BOSS升级
lDNDLayerBossUpdate = class("lDNDLayerBossUpdate", function()
    return DNDScene:create();
end )

function lDNDLayerBossUpdate:lInit()
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_GongHuiZhan_9BossLV.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(-DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(-DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else
        return
    end
    self._pUILayer = lpUILayer
    self._pLayer = lpLayer
    self._pBtnClose = _.getButtonByName(lpLayer,'btnClose')
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
end

function lDNDLayerBossUpdate:lOnEnter()
    _.bindEvent(self._pBtnClose, self:lOnCloseBtnTouch() )
    local pImg9 = self._pUILayer:getWidgetByName('img9tishi')
    local ainmation = DNDAnimation:create(clscast(pImg9, 'CCNode'))
    ainmation:easebackout()
    self.animation = ainmation
    self.animation:retain();
    
end

function lDNDLayerBossUpdate:lOnExit()
    if( self.animation ~= nil ) then
        self.animation:autorelease()
    end
end

function lDNDLayerBossUpdate:lOnNetRecv(buf)
end

--关闭按钮回调
function lDNDLayerBossUpdate:lOnCloseBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if( self.animation ) then
                self.animation:hide()
            end
            _.scheduleOnce(self, self:close(), 0.1)
        end
    end
end

--删除自己
function lDNDLayerBossUpdate:close()
    return function( )
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end
--endregion  