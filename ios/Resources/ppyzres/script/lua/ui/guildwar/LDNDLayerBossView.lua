--region LDNDLayerBossView.lua
--Author : MW
--Date   : 2015/12/23
--攻击与守护BOSS

LDNDLayerBossView = class("LDNDLayerBossView", function()
    return DNDScene:create()
end )

local m = LDNDLayerBossView
-- 消息列表
m.tMsgUuid = { }
-- 当前地图id
m.iCurrMapId = 0
m.difficulty = nil
m.atkMode = 0 --0：单人 ,1：组队

function LDNDLayerBossView:lInit()
    if( self.mapId == nil ) then
        return
    end
    self.bBossState = 1 -- 0:未战斗，1:已通关 , -1:未通关
    self.dataCache = {}
    self.msgData = {self.mapId, -1, 0,0,0} --地图ID,BOSS血量，通关奖励是否已领，产出奖励是否已领，是否还可以驻守英雄 
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_GongHuiZhan_8Boss.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(-DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(-DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else
        return
    end
    local panelA            = _.getPanelByName( lpLayer, 'Panel_Boss1Fight')
    self._pUILayer          = lpUILayer
    self._pLayer            = lpLayer
    self._pBtnClose         = _.getButtonByName(lpLayer,'btnClose')
    self._pListTplA         = _.getPanelByName(lpLayer, 'PanelListTplA')
    self._pListTplB         = _.getPanelByName(lpLayer, 'PanelListTplB')
    self._pLabPrizeTipA     = _.getLabelByName(lpLayer, 'labPrizeTipA')
    self._pLabPrizeTipB     = _.getLabelByName(lpLayer, 'labPrizeTipB')
    self._panelOutput       = _.getPanelByName( lpLayer, 'panelOutput')
    self._pListViewOutput   = _.getListViewByName(lpLayer, 'ListViewOutput')
    self._pPanelListItemTpl = _.getPanelByName(lpLayer, 'panelOutputTpl')
    self._pListViewHero     = _.getListViewByName(lpLayer, 'ListViewHero')
    self._pImgHeroTpl       = _.getImageViewByName(lpLayer, 'imgHeroTpl')    
    self._panelA            = panelA
    self._pgetPrizeBtnA     = _.getButtonByName(lpLayer, 'btnLingqu')
    self._pAttackBtn        = _.getButtonByName(panelA, 'btnChuang')
    self._pAttackBtnB        = _.getButtonByName(panelA, 'btnChuang1')
    self._pHelpBtn          = _.getButtonByName(lpLayer, 'btnJiangli')
    _.setTag(self._pAttackBtn,1)
    _.setTag(self._pAttackBtnB,0)

    local elImg               =_.getImageViewByName( self._pLayer, 'Image_Boss')
    _.setVisible( {self._pLabPrizeTipA,self._pLabPrizeTipB, self._panelOutput,self._pgetPrizeBtnA,elImg}, false )
    _.setVisible2(self._panelA, false )
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
    return false
end

function LDNDLayerBossView:lSetMapId( mapId )
    local mapInfo = g_lglobal:getMapInfoById(mapId)
    if( mapInfo ~= nil ) then
        self.mapId = mapId
        self.mapInfo = mapInfo
        id = self.mapInfo.id
        self.guaiInfo = g_lglobal:getMapBossGuaiInfo(mapId)
        self.mapGuaiInfo = g_lglobal:getMapBossGuai(mapId)
        self.mapExtInfo = g_lglobal:getMapExtraInfoByMapId(mapId)
    end
end

function  LDNDLayerBossView:lSetMapDiff(difficulty) 
    self.difficulty = difficulty
end

function LDNDLayerBossView:lOnEnter()
    _.bindEvent(self._pBtnClose, self:lOnCloseBtnTouch() )
    local pImg9 = self._pUILayer:getWidgetByName('img9tishi')
    local ainmation = DNDAnimation:create(clscast(pImg9, 'CCNode'))
    ainmation:easebackout()
    self.animation = ainmation
    self.animation:retain()
    _.setTouchEnabled({ self._pgetPrizeBtnA,self._pAttackBtn,self._pAttackBtnB},false)
    
    _.bindEvent(self._pHelpBtn, self:lonHelpBtnTouch())
    --tab
    self.arrTabs = {}
    self.arrCons = {}
    self.currentTabIndex = 0
    for n = 1,1 do
        local tab = _.getCheckBoxByName(self._pLayer, "CheckBoxTab" .. n)
        local con = _.getImageViewByName(self._pLayer, "imgContent" .. n)
        local list = _.getListViewByName(con, 'listview');
        local loadingTips = _.getLabelByName( con, 'labLoading')
        _.setTag( tab, n )
        _.setSelectedState(tab, false)
        _.setVisible2(con, false)
        _.setVisible(loadingTips, false)
        table.insert(self.arrTabs, tab)
        table.insert(self.arrCons, con)
        tab:addEventListenerCheckBox(self:lOnTabTouch() )
        list:setTag(n)
        list:removeAllItems()
        list:addEventListenerScrollView(self:onListViewRolling())
        self.dataCache[n] = {
            index = n,
            data = {},
            loading = false,
            pageNum = 0,
            pageCount = 0,
            pTab = tab,
            pCon = con
        }
    end

    --通关奖励
    local goods = g_lglobal:getBoxGoodsByBoxID( self.mapExtInfo.boxId2, false )
    goods = string.split(goods, '|')
    local prizes = {}
    self.passPrize={
        shopIds= {},
        num = {}
    }
    for i = 1, table.length(goods) do
        local prize = string.split(goods[i],',')
        if(table.length(prize) == 2 and table.length(prizes) <= 3) then
            table.insert( prizes, { shopItemId = tonumber(prize[1]), num = tonumber(prize[2])} )
        end
        table.insert(self.passPrize.shopIds, tonumber(prize[1]))
        table.insert(self.passPrize.num, tonumber(prize[2]))
    end
    --显示奖品代码
    local prizesContainer = _.getListViewByName(self._pLayer, 'ListView_Prizes')
    local listTpl =_.getListViewByName(self._pLayer, 'ListViewPrizesTpl')
    local prizeTpl = _.getImageViewByName(self._pLayer, 'imgPrizeTpl')
    local listView =  clscast( listTpl:clone(), 'ListView')
    --_.setOpacity(prizeTpl,0)
    local k = 0
    local len = table.length(prizes)
    local itemWidth = 0
    for i = 1, len do
        local prizeItem  = prizeTpl:clone()
        local goods = DNDGoods:create( prizes[i]['shopItemId'])
        if( goods ) then
            itemWidth = goods:getContentWidth() * 0.7
            goods = clscast(goods, 'CCNode')
            goods:setScale(0.7)
            prizeItem:addNode( goods )
            local num = _.getLabelAtlasByName(prizeItem,'nlab')
            _.setStringValue(num,prizes[i]['num'] )
            listView:pushBackCustomItem(prizeItem)
            k= k+1
        end
    end
    local width =itemWidth * k + (k-1)*10
    listView:setSize(CCSize(width, listView:getContentSize().height))
    prizesContainer:pushBackCustomItem(listView)
    self:lChangeTab(1, true)
    self:lInitNetEvent()
    self:lMapCallbace()

    _.scheduleOnce(self, self:lInitBoss(),1)
end

function LDNDLayerBossView:lOnExit()

    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end

    if( self.animation ~= nil ) then
        self.animation:autorelease()
    end

    self:removeNetEventListener(MAIN_GUILD,GUILD_QuickGuildPve) --开始战斗
    self:removeNetEventListener(MAIN_GUILD,GUILD_GetGuildMapInfo)--获取守护boss信息
    self:removeNetEventListener(MAIN_GUILD,GUILD_GetGuildJfRankList) --积分排行榜
    self:removeNetEventListener(MAIN_GUILD,GUILD_GetGuildBattleReward)--获取0:驻守奖励 1：通关奖励
end

function LDNDLayerBossView:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_GUILD  and buf.iSubType == GUILD_QuickGuildPve) then
    elseif (buf.iMainType == MAIN_GUILD  and buf.iSubType == GUILD_GetGuildMapInfo) then
        local data = {}
        data['rBossHp'   ]=buf.rBossHp   
        data['rZsNum'    ]=buf.rZsNum    
        data['rItemId'   ]=buf.rItemId   
        data['rItemNum'  ]=buf.rItemNum  
        data['rBosslv'   ]=buf.rBosslv   
        data['rBossExp'  ]=buf.rBossExp  
        data['rLeftTimes']=buf.rLeftTimes
        data['rHeroes'   ]=buf.rHeroes 
        data['rIsGet'    ]=buf.rIsGet  
        self.guildMapInfo = data
        self:lRefreshMapInfo( data )        
    elseif (buf.iMainType == MAIN_GUILD  and buf.iSubType == GUILD_GetGuildJfRankList) then
        local data = {}
        local jifens = buf.rJiFen
        local names = buf.rplayerName
        local count = buf.rCount
        for i = 1, table.length(names) do
            local item = {
                jifen = jifens[i],
                name = names[i]
            }
            table.insert( data, item)
            table.insert( self.dataCache[1].data, item)
        end
        self.dataCache[1].loading = false;
        self.dataCache[1].pageCount = math.ceil(count/10)
        self:lInitViewList(data, 1)
    elseif (buf.iMainType == MAIN_GUILD  and buf.iSubType == GUILD_GetGuildBattleReward) then
    end
end

function LDNDLayerBossView:lInitNetEvent()
    self:AddNetEventListener(MAIN_GUILD,GUILD_QuickGuildPve) --开始战斗
    self:AddNetEventListener(MAIN_GUILD,GUILD_GetGuildMapInfo)--获取守护boss信息
    self:AddNetEventListener(MAIN_GUILD,GUILD_GetGuildJfRankList) --积分排行榜
    self:AddNetEventListener(MAIN_GUILD,GUILD_GetGuildBattleReward)--获取0:驻守奖励 1：通关奖励

    --发送协议:获取守护boss信息
    local data = LNetGuildMapInfo:new()
    data.sMapId = self.mapId
    lSend(data, self, true)
end

--关闭按钮回调
function LDNDLayerBossView:lOnCloseBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if( self.animation ) then
                self.animation:hide()
            end
            local pSysMsg = g_lglobal:getSysMsg()
            pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
            local params = pSysMsg:getParamsTpl()
            params.iParamA = self.msgData[1]
            params.iParamB = self.msgData[2]
            params.iParamC = self.msgData[3] --通关奖品
            params.iParamD = self.msgData[4]
            params.iParamE = self.msgData[5]
            pSysMsg:publish(g_lglobal.tConstant.MSG_REFGOULIDMAPINFO, params)
            _.scheduleOnce(self, self:close(), 0.1)
        end
    end
end

function LDNDLayerBossView:lInitBoss()
    return function() 
        local dndbattleglobal = clscast( g_lglobal:getBattleGlobal(), 'DNDBattleGlobal')
        local lpNewGuai = clscast(dndbattleglobal:getGuai( self.guaiInfo.aniName), 'DNDMonster')
        local wrap = _.getImageViewByName( self._pLayer, 'img9tishi')
        lpNewGuai = clscast(lpNewGuai, 'CCNode')
        local position = _.getImageViewByName( self._pLayer, 'Image_Boss')
        _.setVisible(position, false)
        lpNewGuai:setPosition(position:getPosition())
        lpNewGuai:setAnchorPoint(ccp(0.5, 0.0));
        lpNewGuai:setScale(0.9)
        wrap:addNode( lpNewGuai )
    end
end
function LDNDLayerBossView:lRefreshMapInfo(data)
    if( self.mapInfo == nil ) then 
        cclog("没有找到地图数据：%d", self.mapId)
        return
    end
    if( self.guaiInfo == nil ) then 
        cclog("没有找到怪物数据")
        return
    end

    _.setVisible( {self._pLabPrizeTipA,self._pLabPrizeTipB, self._panelOutput,self._pgetPrizeBtnA,elImg}, false )
    _.setTouchEnabled({self._pgetPrizeBtnA,self._pAttackBtn},false)
    _.setVisible2(self._panelA, false )

        _.setVisible( self._pLabPrizeTipA, true )
        _.setVisible2(self._panelA, true )
        local hpProcessBar = _.getLoadingBarByName(self._panelA,'barJindu')
        local hpLable = _.getLabelBMFontByName(self._panelA,'fntJindu')
        local leftTimes = _.getLabelByName( self._panelA, 'txtCishu')
        local bossName = _.getLabelByName( self._panelA,'txtBiaoTi')
        local nlbJindu = _.getLabelAtlasByName(self._panelA, 'nlbJindu')

        local process = math.floor(data['rBossHp'] / self.mapGuaiInfo.hp * 100 )
        if( process < 3 ) then process = 3 end
        if( process > 100 ) then process = 100 end
        if (hpProcessBar ~= nil ) then hpProcessBar:setPercent(process) end
        _.setText( bossName, self.guaiInfo.name )
        _.setText(hpLable, data['rBossHp'])
        _.setText(leftTimes, data['rLeftTimes'])
        _.setStringValue( nlbJindu, process )
        
        _.bindEvent(self._pAttackBtn, self:lonAttackBtnTouch())
        _.bindEvent(self._pAttackBtnB, self:lonAttackBtnTouch())
        self.msgData[2] = process
end

--TAB TOUCH 事件
function LDNDLayerBossView:lOnTabTouch()
    return function( pSender, eventType)
        local index = clscast(pSender, 'CCNode'):getTag()
        if( eventType == CHECKBOX_STATE_EVENT_SELECTED  and  index == self.currentTabIndex) then
            self:lChangeTab( self.currentTabIndex, true )
            return
        elseif(eventType == CHECKBOX_STATE_EVENT_SELECTED and index ~= self.currentTabIndex) then
            if(self.currentTabIndex ~=0) then self:lChangeTab( self.currentTabIndex, false ) end
            self:lChangeTab( index, true )
           
        elseif( eventType ~= CHECKBOX_STATE_EVENT_SELECTED and index == self.currentTabIndex ) then
            _.setSelectedState( self.arrTabs[index], true)
        end
    end
end

--切换TAB
function LDNDLayerBossView:lChangeTab( index, state )
    _.setSelectedState( self.arrTabs[index], state)
    _.setVisible2( self.arrCons[index], state)
    if( state == true ) then 
         self.currentTabIndex = index
         local hasNextPage = true
         if(self.dataCache[index].pageCount > 0 and self.dataCache[index].pageNum >= self.dataCache[index].pageCount) then
            hasNextPage = false
         end
         if(self.dataCache[index] ~= nil and  self.dataCache[index].loading == false and hasNextPage) then
            local loadingTips = _.getLabelByName( self.arrCons[index], 'labLoading')
            _.setVisible(loadingTips, true)
            self:lLoadTabData(index)
         end
    end
end

function LDNDLayerBossView:lLoadTabData( index )
    self.dataCache[index].pageNum = self.dataCache[index].pageNum + 1
    self.dataCache[index].loading = true
    if( index == 1 ) then
        local data = LNetGuildJfRankList:new()
        data.iPageNum = self.dataCache[index].pageNum
        lSend(data, self, false)
    elseif( index == 2) then

    end
end

--初始化tab列表
function LDNDLayerBossView:lInitViewList( data, index )
    if( index == 0) then        
        table.foreach( data, function(i,item) 
            local item = self:createItemA(item)
            if( item ~= nil ) then
                self.arrCons[index]:pushBackCustomItem( item )
            end
        end)
    else 
        local loadingTips = _.getLabelByName(self.arrCons[index],'labLoading' )
        local nodataTips = _.getLabelByName(self.arrCons[index],'Label_Tips' )
        _.setVisible(loadingTips ,false)

        if( table.length(data) == 0 ) then
            _.setVisible(nodataTips ,true)
        else
            _.setVisible(nodataTips ,false)
            local listview = _.getListViewByName(self.arrCons[index],'listview')            
            table.foreach( data, function(i,item) 
                local item = self:createItemB(i,item)
                _.bindEvent(item, self:lonHelpBtnTouch())
                if( item ~= nil ) then
                    listview:pushBackCustomItem( item )
                end
            end)
        end
    end

end

function LDNDLayerBossView:createItemA( data )
    local listItem = clscast( self._pListTplA:clone(), 'Layout')
    local order = _.getLabelAtlasByName(listItem, 'nlbPM')
    local name = _.getLabelByName(listItem, 'Label_GHName')
    local process = _.getLabelByName(listItem, 'Label_Score')
    local processBar = _.getLoadingBarByName(listItem, 'barJindu')

    return listItem
end

function LDNDLayerBossView:createItemB( index, data )
    local listItem = clscast( self._pListTplB:clone(), 'Layout')
    local order = _.getLabelAtlasByName(listItem, 'nlbPM')
    local name = _.getLabelByName(listItem, 'Label_GHName')
    local num = _.getLabelAtlasByName(listItem, 'nlbScore')
    _.setStringValue(order, index)
    _.setText(name, data.name)
    _.setStringValue(num, data.jifen)
    return listItem
end

--删除自己
function LDNDLayerBossView:close()
    return function( )
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end

--列表滚动到底部事件
function LDNDLayerBossView:onListViewRolling()
    return function(pSender, eventType)
        if (eventType == SCROLLVIEW_EVENT_BOUNCE_BOTTOM) then
            pSender = clscast(pSender,'ListView')
            local index = pSender:getTag()
            local hasNextPage = true
            if(self.dataCache[index].pageCount > 0 and self.dataCache[index].pageNum >= self.dataCache[index].pageCount) then
                hasNextPage = false
            end
            if( hasNextPage and self.dataCache[index].loading == false) then
                self:lLoadTabData(index)
            end
        end
    end
end

--处理提升BOSS touch事件
function LDNDLayerBossView:lonUpdateBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local updateBoss = lDNDLayerBossUpdate:new() 
            updateBoss:lInit()
        end
    end
end

--处理奖品问号touch事件
function LDNDLayerBossView:lonHelpBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog('TODO:处理奖品问号touch事件!')
        end
    end
end

--处理领取奖品touch事件A(通关奖品)
function LDNDLayerBossView:lonGetPrizeABtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            _.setTouchEnabled( self._pgetPrizeBtnA, false)
            _.setVisible( self._pgetPrizeBtnA, false)
            local data = LNetGuildBatteReward:new()
            data.sType = 1
            data.sMapId = self.mapId
            lSend(data, self, false)
            local layerDraw = LLayerSignInDraw:new()
            layerDraw:lDrawOKShow(self, 0, false, self.passPrize.num, self.passPrize.shopIds)
            _.setVisible( self._pLabPrizeTipB, true)
            self.msgData[3] = 0
        end
    end
end

-- 处理进攻按钮touch事件
function LDNDLayerBossView:lonAttackBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local mapId = self.mapId
            local mode = clscast(pSender, 'CCNode'):getTag()
            local count =  self.guildMapInfo['rLeftTimes']
            if (count > 0) then
                self.iCurrMapId = mapId;
                self.atkMode = mode
                if(mode == 0) then
                    g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, nil);
                else
                    local pGotoParams = DNDGotoSceneParams:create();
                    pGotoParams:setTaskId(1);
                    g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, pGotoParams);
                end
            else
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_TXTTPL_28"))
            end
        end
    end
end

-- 回调进入地图
function LDNDLayerBossView:lMapCallbace()
    local that = self;

    local run = function()
        that:lGotoMap();
    end

    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_INTOBATTLE, run));
end

-- 进入地图
function LDNDLayerBossView:lGotoMap()
    if(self.atkMode == 0) then
        local data = LNetQuickGuildPve:new()
        data.sMapId = self.iCurrMapId
        lSend(data, self, true)
    else 
        local pGotoParams = DNDGotoSceneParams:create()
        pGotoParams:setParamA(self.iCurrMapId)
        pGotoParams:setParamB(self.guildMapInfo['rLeftTimes'])
        pGotoParams:setParamC(self.difficulty)
        g_lglobal:lGotoScene(g_lglobal.SCENEID_BOSSMAP_CREATETEAM, pGotoParams)
    end
end

LSceneList[g_lglobal.tSceneId.SCENEID_LUA_GUILDWAR_BOSSVIEW] = LDNDLayerBossView
--endregion