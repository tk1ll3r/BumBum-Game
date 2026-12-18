--region LDNDLayerMyBattlefieldReport.lua
--Author : mw
--Date   : 2016/3/14
--公会战：我的战报

LDNDLayerMyBattlefieldReport = class("LDNDLayerMyBattlefieldReport", function()
    return DNDScene:create()
end )
local m = LDNDLayerMyBattlefieldReport
-- 消息列表
m.tMsgUuid = { }

function LDNDLayerMyBattlefieldReport:lInit()
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_GongHuiZhan_5MyDate.json")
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
    self.lpUILayer = lpUILayer
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
    return false
end

function LDNDLayerMyBattlefieldReport:lOnEnter()
    local pImg9 = self.lpUILayer:getWidgetByName('imgFangjiandi')
    local ainmation = DNDAnimation:create(clscast(pImg9, 'CCNode'))
    ainmation:easebackout()
    self.animation = ainmation
    self.animation:retain()
    _.bindEvent(self._pBtnClose, self:lOnCloseBtnTouch() )

    self._pNoDataTips = _.getImageViewByName(self._pLayer,'skill_yanwu')
    _.setVisible(self._pNoDataTips, true)
    self._pNoDataTips:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png")

    self._pNLabWinA     = _.getLabelAtlasByName(self._pLayer, 'nlbxx01')
    self._pNLabWinB     = _.getLabelAtlasByName(self._pLayer, 'nlbxx03')
    self._pNLabFieldA   = _.getLabelAtlasByName(self._pLayer, 'nlbxx02')
    self._pNLabFieldB   = _.getLabelAtlasByName(self._pLayer, 'nlbxx04')
    self._pNLabRevenge  = _.getLabelAtlasByName(self._pLayer, 'nlbxx05')
    self._pListView     = _.getListViewByName(self._pLayer, 'listview2')
    self._pListViewItemTpl = _.getImageViewByName(self._pLayer, 'imgLeitiaoTpl')
    _.setVisible(self._pListViewItemTpl ,false)

    self._pLoadingMask  = Layout:create()
    _.bindEvent(self._pLoadingMask, self:lOnloadingLayerTouch())
    self._pLoadingMask:setSize( self._pLayer:getSize() )
    self._pLoadingMask:setTouchEnabled(false)
    self._pLoadingMask:setVisible(false)
    self._pLayer:addChild(self._pLoadingMask, 100)

    self:AddNetEventListener(MAIN_GUILD,GUILD_GetGuildUserMatchRecord) 
    self:AddNetEventListener(MAIN_GUILD,GUILD_CheckCanAvenge) 
    self:lRelayLoadData()
    

end

function LDNDLayerMyBattlefieldReport:lOnExit()
    self:removeNetEventListener(MAIN_GUILD,GUILD_GetGuildUserMatchRecord) 
    self:removeNetEventListener(MAIN_GUILD,GUILD_CheckCanAvenge) 
    if( self.animation ~= nil ) then
        self.animation:autorelease()
    end
end

function LDNDLayerMyBattlefieldReport:lOnNetRecv(buf)
    if buf.iMainType == MAIN_ERROR then
        if buf.iSubType == ERROR_ProtocolError then
            g_lglobal:lShowErrorMsg(buf);
            return;
        end
    end
    if buf.iMainType == MAIN_GUILD  and buf.iSubType == GUILD_GetGuildUserMatchRecord  then        
        self:lInitData(buf)
    elseif(buf.iMainType == MAIN_GUILD  and buf.iSubType == GUILD_CheckCanAvenge) then
        if( self.cacheRevengeBtn ~= nil ) then
            if( buf.rCanRob == 1 ) then
                local revengeId = self.cacheRevengeBtn:getTag()
                LLayerLoot:lGotoRevenge(revengeId)
            end
            --_.setVisible( self.cacheRevengeBtn, false )
            --_.setTouchEnabled( self.cacheRevengeBtn, false )
            self.cacheRevengeBtn = nil
            self._pLoadingMask:setTouchEnabled(false)
        end
    end
end

--关闭按钮回调
function LDNDLayerMyBattlefieldReport:lOnCloseBtnTouch()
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
function LDNDLayerMyBattlefieldReport:close()
    return function( )
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end

function LDNDLayerMyBattlefieldReport:lRelayLoadData()
    _.scheduleOnce(self, self:loadData(), 0.8)
end
function LDNDLayerMyBattlefieldReport:loadData()
    return function( )
        local protocol = LNetGetGuildUserMatchRecord.new()
        lSend(protocol, self, true)
    end
end

--初始化界面数据
function LDNDLayerMyBattlefieldReport:lInitData( buf )
    _.setStringValue(self._pNLabWinA   , buf.rWinTimes    )
    _.setStringValue(self._pNLabWinB   , buf.rRobWinTimes   )
    _.setStringValue(self._pNLabFieldA , buf.rLoseTimes )
    _.setStringValue(self._pNLabFieldB , buf.rRobLoseTimes)
    
    local len = table.length( buf.rArrPlayerName )
    local revengeTimes = 0

    for i = 1 , len do
        local data = {}

        
        data.playerName = buf.rArrPlayerName[i]
        data.guildName  = buf.rArrGuildName[i]
        data.isWin      = buf.rArrIsWin[i]
        data.sysTime    = buf.rArrSysTime[i]
        data.star       = buf.rArrStars[i]
        data.isAttack   = buf.rArrIsAttack[i]
        data.itemId     = buf.rArrItemId[i]
        data.itemNum    = buf.rArrItemNum[i]
        data.jifen      = buf.rArrJifen[i]
        data.mapId      = buf.rArrMapId[i]
        data.playerId   = buf.rArrPlayerId[i]
        data.canRob     = buf.rArrcanRob[i]
        if(data.canRob == 1 ) then
            revengeTimes = revengeTimes + 1
        end
        local listItem = self:lCreateListItem( data )
        self._pListView:pushBackCustomItem( listItem )
    end

    _.setStringValue(self._pNLabRevenge, revengeTimes)
    if( len > 0 ) then
        _.setVisible( self._pNoDataTips, false )
    end
end

--创建列表ITEM
function LDNDLayerMyBattlefieldReport:lCreateListItem( data )
    local listItem = clscast( self._pListViewItemTpl:clone(), 'ImageView' )
    _.setVisible(listItem, true)

    local labTime = _.getLabelByName(listItem, 'Label_time')
    local labName = _.getLabelByName(listItem, 'Label_attName1')
    local labChapterName = _.getLabelByName(listItem, 'LabelChapterName')
    local mapInfo = g_lglobal:getMapInfoById(data.mapId)
    if( mapInfo ~= nil ) then
        local name = mapInfo.name ~= nil and mapInfo.name or ''
       _.setText(labChapterName,name )
    end
    local time=g_lglobal.iSysTime
    local timeTpl = _.getStringValue(labTime)
    time = time - data.sysTime
    if( time > 120 ) then
        time = DNDUiHelper:formatTime(time, true)
        print(time)
        _.setText(labTime, string.format(timeTpl,time) )
    else
        _.setText(labTime, g_lglobal:getClientText("E_TXTTPL_29"))
    end
    for i=1,3 do
        local node = _.getImageViewByName(listItem,'imgStar' .. i)
        if( i <= data.star ) then
            _.setVisible( node, true)
        else
            _.setVisible( node, false)
        end
    end

    local node =  _.getImageViewByName( listItem, 'imgAttackWin' )
    _.setVisible(node, false)
    node =  _.getImageViewByName( listItem, 'imgAttackFail' )
    _.setVisible(node, false)
    node =  _.getImageViewByName( listItem, 'imgDefendWin' )
    _.setVisible(node, false)
    node =  _.getImageViewByName( listItem, 'imgDefendFail' )
    _.setVisible(node, false)
    local Label_fuchou = _.getLabelByName(listItem, 'Label_fuchou')
    if( data.canRob ~= 2 ) then
        _.setVisible(Label_fuchou,false)
    end 
    

    if(data.isAttack == true ) then
        if( data.isWin == true ) then 
            node = _.getImageViewByName( listItem, 'imgAttackWin' )
            local prizesLabel = _.getLabelAtlasByName(node, 'nlbZiyuan')
            local jifenLabel = _.getLabelAtlasByName(node, 'nlbJifen')
            _.setStringValue(prizesLabel, data.itemNum )
            _.setStringValue(jifenLabel, data.jifen)
            local goodsWarp = _.getImageViewByName(node, 'imgZiyuan')
            _.setOpacity(goodsWarp, 0)
            local goodsNode = DNDGoods:create( data.itemId )
            if( goodsNode ~= nil) then
                goodsNode = clscast( goodsNode, 'CCNode')
                goodsNode:setScale(0.3)
                goodsWarp:addNode( goodsNode )
            end
        else
            node = _.getImageViewByName(listItem, 'imgAttackFail' )
        end
        local Label_fwqName = _.getLabelByName(node, 'Label_fwqName')
        _.setText(Label_fwqName, data.playerName)
        local Label_GHName = _.getLabelByName(node, 'Label_GHName')
        _.setText(Label_GHName, data.guildName)        
        _.setVisible(node, true)
    else
        if( data.isWin == true ) then 
            node = _.getImageViewByName( listItem, 'imgDefendWin' )            
        else
            node = _.getImageViewByName( listItem, 'imgDefendFail' )
            local goodsWarp = _.getImageViewByName(node, 'imgZiyuan')
            _.setOpacity(goodsWarp, 0)
            local goodsNode = DNDGoods:create( data.itemId )
            if( goodsNode ~= nil) then
                goodsNode = clscast( goodsNode, 'CCNode')
                goodsNode:setScale(0.3)
                goodsWarp:addNode( goodsNode )
            end
            local prizesLabel = _.getLabelAtlasByName(node, 'nlbZiyuan')
            _.setStringValue(prizesLabel, data.itemNum )
            local btn = _.getButtonByName(listItem, 'btnAvanger')
            if( data.canRob == 1 ) then
                _.setVisible( btn, true)
                _.setTag(btn, data.playerId)
                _.bindEvent( btn, self:lOnBtnRevengeTouch() )
            else 
                _.setVisible( btn, false)
            end
        end
        local Label_fwqName = _.getLabelByName(listItem, 'Label_attName1')
        _.setText(Label_fwqName, data.playerName)
        local Label_GHName = _.getLabelByName(node, 'Label_GHNamexxx')
        _.setText(Label_GHName, data.guildName)
         
    end
    _.setVisible(node, true)
    return listItem 
end

function LDNDLayerMyBattlefieldReport:lOnBtnRevengeTouch()
    return function( node, type)
        if( type ~= TOUCH_EVENT_ENDED ) then return end
        node = clscast(node, 'Button')
        self.cacheRevengeBtn = node
        self._pLoadingMask:setTouchEnabled(true)
        local protocol = LNetCheckCanAvenge.new()
        protocol.sRecordId = self.cacheRevengeBtn:getTag()
        lSend(protocol, self, true)

    end
end

function LDNDLayerMyBattlefieldReport:lOnloadingLayerTouch()
    return function( node , type )
        if( TOUCH_EVENT_ENDED ~= type ) then return end
        self.cacheRevengeBtn = nil
        self._pLoadingMask:setTouchEnabled(false)
        DNDNotifyManager:shareNotify():EndShowLoading()
    end
end

--endregion
