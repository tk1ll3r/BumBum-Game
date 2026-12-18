

--region LDNDLayerAptitudesUpgrade.lua
--Author : wm
--Date   : 2015/10/30
LDNDLayerAptitudesUpgrade = class("LDNDLayerAptitudesUpgrade", function()
    return DNDScene:create()
end )
LSceneList[g_lglobal.tSceneId.SCENEID_LUA_ZZUPGRADE] = LDNDLayerAptitudesUpgrade
function LDNDLayerAptitudesUpgrade:lInit()
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_wai_zizhi.json")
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

function LDNDLayerAptitudesUpgrade:lOnEnter()
    _.bindEvent(self._pBtnClose, self:lOnCloseBtnTouch() )
    local params = g_lglobal:getGotoSceneParams()
    if (params ~= nil) then
        self.iDressId = params.paramA
    end
    if( self.iDressId ~= nil ) then
        self.query = clscast(g_lglobal:getQuery(), 'DNDQuery')
        self:lInitUi()
    end

    local pImg9 = self._pUILayer:getWidgetByName('img9tishi')
    local ainmation = DNDAnimation:create(clscast(pImg9, 'CCNode'))
    ainmation:easebackout()
    self.animation = ainmation
    self.animation:retain()
end

function LDNDLayerAptitudesUpgrade:lOnExit()
    if( self.animation ~= nil ) then
        self.animation:autorelease()
    end
end

function LDNDLayerAptitudesUpgrade:lOnNetRecv(buf)
end

--关闭按钮回调
function LDNDLayerAptitudesUpgrade:lOnCloseBtnTouch()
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
function LDNDLayerAptitudesUpgrade:close()
    return function( )
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end

function LDNDLayerAptitudesUpgrade:scheduleOnce(node, callback, delay)
    local arr = CCArray:create()
    local delay = CCDelayTime:create(delay)
    local callfunc = CCCallFunc:create(callback)
    arr:addObject(delay)
    arr:addObject(callfunc)
    local sequence = CCSequence:create(arr)
    clscast(node, "CCNode"):runAction(sequence)
    return action
end

function LDNDLayerAptitudesUpgrade:lInitUi()
    local dressData = g_lglobal:getMyDressByItemId( self.iDressId )
    local pGoods = g_lglobal:getOriginalGoodsById( self.iDressId )
    if( dressData == nil or pGoods == nil) then
        return
    end

    local name = _.getLabelByName( self._pLayer, 'txtDressName')
    local icon = _.getImageViewByName( self._pLayer, 'imgDressIcon')
    local lv = _.getLabelByName(self._pLayer, 'txtDressLevel')

    _.setText( name, dressData.name )
    local path = string.format("%s%s", UI_PATH_ICON, pGoods.icon)
    if( path ~=nil and icon ~= nil ) then
        icon:loadTexture(path)
    end
    _.setText( lv, dressData.level )

    --星星
    local pStarContaine = _.getPanelByName( self._pLayer, 'panelStarItem')
    local pStarTpl = _.getPanelByName( self._pLayer, 'panelStarTpl')
    if( pStarContaine ~= nil and pStarTpl ~= nil) then
        local startNum = dressData.star
        for i = 1, startNum do
            local star = pStarTpl:clone()
            pStarContaine:addChild( clscast(star,'Layout') )
            star:setPosition(ccp((i-1) * 20, 0))
        end
        local width = startNum * 20
        pStarContaine:setSize(CCSize(width, 22))
        local pStarList = _.getListViewByName(self._pLayer, 'startListView')
        if(pStarList ~= NULL) then 
            pStarList:refreshView()
        end
    end

    local prevZizhiInfo = g_lglobal:getUpdateStarData(dressData.iQuailty - 1, pGoods.quality, g_lglobal.tConstant.ITEM_TYPE_APTITUDE)
    local curlZizhiInfo = g_lglobal:getUpdateStarData(dressData.iQuailty, pGoods.quality, g_lglobal.tConstant.ITEM_TYPE_APTITUDE)
    local nextZizhiInfo = g_lglobal:getUpdateStarData(dressData.iQuailty + 1, pGoods.quality, g_lglobal.tConstant.ITEM_TYPE_APTITUDE)
    local prevIconPath = g_lglobal:lGetQualificationByLevel(dressData.iQuailty - 1)
    local curlIconPath =  g_lglobal:lGetQualificationByLevel(dressData.iQuailty)
    local panelPrev = _.getPanelByName( self._pLayer, 'panelCurrent')
    local panelCurrent = _.getPanelByName( self._pLayer, 'panelNext')
    local prevDressProp = self.query:heroBaseProperties( self.iDressId, dressData.iQuailty-1)
    local curlDressProp = self.query:heroBaseProperties( self.iDressId )
   
    --资质等级图标
    if( prevZizhiInfo ~= nil and curlIconPath ~= nil) then
        local curIcon = _.getImageViewByName( panelPrev, 'imgZiZhiRank')
        curIcon:loadTexture( prevIconPath, UI_TEX_TYPE_PLIST )
        local hp        = _.getLabelByName(panelPrev, 'txtA')
        local defend    = _.getLabelByName(panelPrev, 'txtB')
        local attack    = _.getLabelByName(panelPrev, 'txtC')
        local crit      = _.getLabelByName(panelPrev, 'txtE')
        local crit_rate = _.getLabelByName(panelPrev, 'txtD')

        local iRate = prevZizhiInfo.iAttrRate
        _.setText(hp, math.floor(pGoods.add_hp * iRate))
        _.setText(defend, math.floor(pGoods.add_defend * iRate))
        _.setText(attack, math.floor(pGoods.add_attack * iRate))
        _.setText(crit, math.floor(pGoods.add_crit * iRate))
        _.setText(crit_rate, math.floor(pGoods.add_crit_rate * iRate))

        hp        = _.getLabelByName(panelPrev, 'txtAA')
        defend    = _.getLabelByName(panelPrev, 'txtBB')
        attack    = _.getLabelByName(panelPrev, 'txtCC')
        crit      = _.getLabelByName(panelPrev, 'txtEE')
        crit_rate = _.getLabelByName(panelPrev, 'txtDD')
        if( prevDressProp ~= nil ) then
            _.setText(hp,        prevDressProp.hp)
            _.setText(defend,    prevDressProp.defend)
            _.setText(attack,    prevDressProp.attack)
            _.setText(crit,      prevDressProp.crit)
            _.setText(crit_rate, prevDressProp.crit_rate)
        end
    end

    if( curlZizhiInfo ~= nil ) then 
        if( curlIconPath ~= nil and curlIconPath ~= '' and panelCurrent ~= nil and curlZizhiInfo ~= nil ) then
            local curIcon = _.getImageViewByName( panelCurrent, 'imgZiZhiRankB')
            curIcon:loadTexture( curlIconPath, UI_TEX_TYPE_PLIST )

            local hp        = _.getLabelByName(panelCurrent, 'txtA')
            local defend    = _.getLabelByName(panelCurrent, 'txtB')
            local attack    = _.getLabelByName(panelCurrent, 'txtC')
            local crit      = _.getLabelByName(panelCurrent, 'txtE')
            local crit_rate = _.getLabelByName(panelCurrent, 'txtD')

            local iRate = curlZizhiInfo.iAttrRate
            _.setText(hp, math.floor(pGoods.add_hp * iRate))
            _.setText(defend, math.floor(pGoods.add_defend * iRate))
            _.setText(attack, math.floor(pGoods.add_attack * iRate))
            _.setText(crit, math.floor(pGoods.add_crit * iRate))
            _.setText(crit_rate, math.floor(pGoods.add_crit_rate * iRate))

            hp        = _.getLabelByName(panelCurrent, 'txtAA')
            defend    = _.getLabelByName(panelCurrent, 'txtBB')
            attack    = _.getLabelByName(panelCurrent, 'txtCC')
            crit      = _.getLabelByName(panelCurrent, 'txtEE')
            crit_rate = _.getLabelByName(panelCurrent, 'txtDD')
            if( curlDressProp ~= nil ) then
                _.setText(hp,        curlDressProp.hp        )
                _.setText(defend,    curlDressProp.defend    )
                _.setText(attack,    curlDressProp.attack    )
                _.setText(crit,      curlDressProp.crit      )
                _.setText(crit_rate, curlDressProp.crit_rate )
            end 
        end
    else 
        _.setVisible( panelCurrent, false )
    end

    local txtMaxLvTips = _.getLabelByName( self._pLayer,'txtMaxLvTips')
    local btnQue = _.getButtonByName( self._pLayer, 'btnQue')
    if(txtMaxLvTips ~= nil ) then
        if( nextZizhiInfo ~= nil ) then
            _.setVisible(txtMaxLvTips, false)
            _.bindEvent(btnQue, self:lOnCloseBtnTouch() )
        else 
            _.setVisible2(btnQue)
        end
    end
    
    local effect = DNDUiHelper:createCCBEffect('ui_shengji_c.ccbi')
    local effContainer = _.getImageViewByName(self._pLayer,'imgTx')
    if(effContainer ~= nil ) then
        effContainer:setOpacity(0)
        effContainer:addNode( clscast(effect, 'CCNode'))
    end

end

--endregion

