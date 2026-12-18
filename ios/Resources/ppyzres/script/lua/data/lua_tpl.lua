--region lua_tpl.lua
--Author : wm
--Date   : 2015/10/28
--lua模板
$ClassName$ = class("$ClassName$", function()
    return DNDScene:create()
    --return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_GUILDGODDESS), "CCNode"):getChildByTag(g_lglobal.SCENEID_GUILDGODDESS), "DNDScene")
end )
local m = $ClassName$
-- 消息列表
m.tMsgUuid = { }

function $ClassName$:lInit()
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "$cocos_ui$.json")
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
    return false
end

function $ClassName$:lOnEnter()
    local pImg9 = self.lpUILayer:getWidgetByName('imgGHshenqingdi')
    local ainmation = DNDAnimation:create(clscast(pImg9, 'CCNode'))
    ainmation:easebackout()
    self.animation = ainmation
    self.animation:retain()
    _.bindEvent(self._pBtnClose, self:lOnCloseBtnTouch() )
end

function $ClassName$:lOnExit()
    if( self.animation ~= nil ) then
        self.animation:autorelease()
    end
end

function $ClassName$:lOnNetRecv(buf)
end

--关闭按钮回调
function $ClassName$:lOnCloseBtnTouch()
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
function $ClassName$:close()
    return function( )
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end


LSceneList[g_lglobal.$XXXXXXXX$] = $ClassName$
--endregion
