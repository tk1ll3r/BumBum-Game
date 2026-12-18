--region LDNDLayerApplyFor.lua
--Author : mw
--Date   : 2015/8/5
--申请列表
LDNDLayerApplyFor = class("LDNDLayerApplyFor", function()
    return DNDScene:create();
end );

function LDNDLayerApplyFor:lInit()
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Gonghui_ shenqing.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(-DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(-DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else
        return
    end

    self._pListView= _.getListViewByName(lpLayer,'ListView_GH_liebiao')--列表
    self._pLabelTips = _.getLabelByName(lpLayer,'Label_Noshenqing' )
    self._pBtnClose = _.getButtonByName(lpLayer,'btnClose')
    self._pImgListItemTpl = _.getImageViewByName(lpLayer,'imgLiebiaodiTpl')

    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)
    self.lpUILayer = lpUILayer
    self:AddNetEventListener(MAIN_GUILD, GUILD_GetApplyList)

    local sendData = lNetApplyList.new()
    lSend( sendData, self, true)

    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
end

function LDNDLayerApplyFor:lOnEnter()
    local pImg9 = self.lpUILayer:getWidgetByName('imgGHshenqingdi')
    local ainmation = DNDAnimation:create(clscast(pImg9, 'CCNode'))
    ainmation:easebackout()
    self.animation = ainmation
    self.animation:retain();
    _.bindEvent(self._pBtnClose, self:lOnCloseBtnTouch() )
end

function LDNDLayerApplyFor:lOnExit()
    if( self.animation ~= nil ) then
        self.animation:autorelease();
    end
     self:removeNetEventListener(MAIN_GUILD, GUILD_GetApplyList)  
end

function LDNDLayerApplyFor:lOnNetRecv(buf)
    if buf.iMainType == MAIN_GUILD  and buf.iSubType == GUILD_GetApplyList then
        local guildIds   = buf.aReGuildIds 
        local guildNames = buf.aReGuildNames
        --local guildState = buf.aReGuildState
        local dataset =  {}
        table.foreach( guildIds, function(i, id) 
            local data = {}
            data.id = guildIds[i]
            data.name = guildNames[i]
            --data.state = guildState[i]

            table.insert( dataset, data )
        end)
        self:lAppendChildsToListView(dataset)
    end
end

--给列表添加子元素
function LDNDLayerApplyFor:lAppendChildsToListView( dataset )

    if( dataset == nil or type(dataset) ~= 'table' or self._pListView == nil ) then 
        return
    end
    local len = 0
    table.foreach( dataset, function(i,data) 
        len = len + 1
        local item = self:lcreateListItem( data )
        if( item ~= nil ) then
            self._pListView:pushBackCustomItem( item )
        end
    end)

    if( len > 0 ) then
        _.setVisible( self._pLabelTips, false )
    end

end


--创建列表ITEM
function LDNDLayerApplyFor:lcreateListItem( data )
    if( self._pImgListItemTpl == nil  or data == nil) then
        return nil
    end

    local item = clscast(self._pImgListItemTpl, 'CCNode')
    item = item:clone()
    
    local btnDelete = _.getButtonByName(item,'btnDelete')
    local labName   = _.getLabelByName(item,'Label_GHname')

    _.bindEvent(btnDelete, self:lOnDeleteBtnTouch())
    _.setTag(btnDelete, data.id)
    _.setText( labName, data.name )
    return item
end

--关闭按钮回调
function LDNDLayerApplyFor:lOnCloseBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if( self.animation ) then
                self.animation:hide()
            end
            self:scheduleOnce(self, self:close(), 0.1)
        end
    end
end

--删除自己
function LDNDLayerApplyFor:close()
    return function( )
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end

--删除公会按钮回调
function LDNDLayerApplyFor:lOnDeleteBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
           local node = clscast(pSender, 'CCNode')
           local guildId = node:getTag() 
           local parentNode = node:getParent()
           parentNode:removeFromParentAndCleanup(true)
           local sendData = lNetCancelApply.new()
           sendData.iSeGuildId = guildId
           lSend( sendData,self, false)
           DNDUiHelper:showMessage(g_lglobal:getClientText("E_G_NOTIFY_FRIEND_DELETESUCCESS"))
           local pSysMsg = g_lglobal:getSysMsg()
           pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
           local params = pSysMsg:getParamsTpl()
            params.iParamA = guildId
           g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_REMOVEGUILDAPPLY,params)

          local items = clscast( self._pListView:getItems(), 'CCArray')
          local count = items:count()
          if( count == 0 ) then
             _.setVisible( self._pLabelTips, true )
          end
        end
    end
end

function LDNDLayerApplyFor:scheduleOnce(node, callback, delay)
    local arr = CCArray:create()
    local delay = CCDelayTime:create(delay)
    local callfunc = CCCallFunc:create(callback)
    arr:addObject(delay)
    arr:addObject(callfunc)
    local sequence = CCSequence:create(arr);
    clscast(node, "CCNode"):runAction(sequence)
    return action
end
--endregion
