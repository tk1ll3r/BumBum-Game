--region LDNDLayerGuildWarGarrison.lua
--Author : mw
--Date   : 2016/3/22
--公会战：驻守
LDNDLayerGuildWarGarrison = class("LDNDLayerGuildWarGarrison", function()
    return DNDScene:create()
end )
local m = LDNDLayerGuildWarGarrison
-- 消息列表
m.tMsgUuid = {}
m.tPageCacheData = {}
m.page2mapId = {}
m.garrisonPretendIds={}  --我已经驻守的外装ID
m.MAXCHAPTER = 6
m.icons = {'imgGHFBIcon0.png', 'imgGHFBIcon1.png', 'imgGHFBIcon2.png', 'imgGHFBIcon3.png', 'imgGHFBIcon4.png', 'imgGHFBIcon5.png'}
m.mapImg = {'imgGHwork0.jpg','imgGHwork1.jpg','imgGHwork2.jpg','imgGHwork3.jpg','imgGHwork4.jpg','imgGHwork5.jpg',}
m.cacheShieldTimeLab = {length = 0}
function LDNDLayerGuildWarGarrison:lInit( curMapId, tMapData )
    if( curMapId == nil or type(tMapData) ~= 'table') then
        return
    end
    self.curMapId = curMapId
    self.mapData = tMapData
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_GongHuiZhan_10BossWork3.json")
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
    self.minuteStr = g_lglobal:getClientText("E_TXTTPL_5")
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)
    self:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildZhuShouList)
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
end

function LDNDLayerGuildWarGarrison:lOnEnter()
    local pImg9 = self._pUILayer:getWidgetByName('img9tishi')
    local ainmation = DNDAnimation:create(clscast(pImg9, 'CCNode'))
    ainmation:easebackout()
    self.animation = ainmation
    self.animation:retain()
    _.bindEvent(self._pBtnClose, self:lOnCloseBtnTouch() )

    self._plabEfficiency = _.getLabelByName( self._pLayer, 'labEfficiency')
    self._pPrizeIcon = _.getImageViewByName( self._pLayer, 'imgPrizesGoodsB')
    self._pImgMapPic = _.getImageViewByName( self._pLayer,'imgMapPic')
    self._pLabTitle = _.getLabelBMFontByName( self._pLayer, 'labTitle') 
    self._pLabelOutPutMax = _.getLabelByName(self._pLayer,'labTime') --积累产出上限
    self._pLabOutputCycle = _.getLabelByName(self._pLayer,'labOutputCycle')
    self.outputCycleTxtTpl = self._pLabOutputCycle:getStringValue()
    --翻页控件
    self._pPageTpl = _.getImageViewByName(self._pLayer,'imgZSliebiaoTpl')
    self._pPageView = _.getPageViewByName(self._pLayer, 'PageView')
    self._pPageNextBtn = _.getButtonByName(self._pLayer,'btnYou')
    self._pPagePrevBtn = _.getButtonByName(self._pLayer, 'btnZuo')
    _.setVisible({self._pPageNextBtn,self._pPagePrevBtn,pPageTpl} )
    if(self._pPageView ~=nil ) then
        self._pPageView:addEventListenerPageView(self:lonPageViewChange())
    end
    _.setTouchEnabled({self._pPageNextBtn,self._pPagePrevBtn}, true )
    _.setTag(self._pPagePrevBtn,0)
    _.setTag(self._pPageNextBtn,1)
    _.bindEvent(self._pPagePrevBtn, self:lonChangePageBtnTouch())
    _.bindEvent(self._pPageNextBtn, self:lonChangePageBtnTouch())

    local curPageNum = 0
    local index = 0    
    for i = 1, #self.mapData do                
        local v = self.mapData[i]
        local k = v.mapId
        if( v.progress == 100 ) then 
            local mapInfo = g_lglobal:getMapInfoById(k)
            local prizeInfo = g_lglobal.lGetGuildWarRewardByMapId(k)
            local mapInfoExt = g_lglobal:getMapExtraInfoByMapId(k)
            local subMapInfo = self:lGetSubMapInfo(mapInfo, mapInfoExt)
            if( mapInfo ~= nil  and prizeInfo ~= nil and subMapInfo ~= nil) then
                table.insert(self.page2mapId, k)
                prizesIconPath = g_lglobal.lGetGoodsIconPath(prizeInfo.item_id1)
                prizesIconPath = string.gsub(prizesIconPath,'.jpg','.png')
                local cacheData = {}
                cacheData['mapId'] = k
                cacheData['mapInfo'] = mapInfo
                cacheData['subMapInfo'] = subMapInfo
                cacheData['prizesId'] = prizeInfo.item_id1
                cacheData['prizesIconPath'] = prizesIconPath
                cacheData['state']  = 0
                cacheData['outputMax'] = 0
                cacheData['outputCycle'] = g_lglobal.lGetGuildWarOutputCycleByMapId(k)
                cacheData['icon'] = self.icons[i]
                local page = self:lCreatePage(index, k, prizeInfo.item_id1,self.mapImg[i], prizesIconPath)
                cacheData['el'] = page
                self._pPageView:addPage( page )
        
                if( self.curMapId == k ) then
                    curPageNum = index
                end
                self.tPageCacheData[k] = cacheData
                index = index + 1
            end
        end
    end
    self.iPageCount = index
    self._pPageView:moveToPage(curPageNum)

    --奖品数量
    self.arrGoodsNumLabels = {}
    for i = 0, 5 do
            local str = "imgZiyuan" .. i
            local item = _.getImageViewByName(self._pLayer, str)
            local var = _.getLabelAtlasByName(item, 'nlbZiyuan')
            table.insert(self.arrGoodsNumLabels,var)
    end
    self.accout = g_lglobal:getAccount()
    self.player = self.accout:getPlayer()
    self:lRefMyGoodsNum()()
    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(self:lRefMyGoodsNum(), 1, false)
end

function LDNDLayerGuildWarGarrison:lOnExit()
    self:removeNetEventListener(MAIN_GUILD, GUILD_GetGuildZhuShouList)
 if self.iUpdateSchedule ~= nil and self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule)
    end
    if( self.animation ~= nil ) then
        self.animation:autorelease()
    end
end

function LDNDLayerGuildWarGarrison:lOnNetRecv(buf)
    if buf.iMainType == MAIN_GUILD then
        if buf.iSubType == GUILD_GetGuildZhuShouList then
            local mapId = buf.mapId
            local cacheData = self.tPageCacheData[mapId]
            local data = {}
            if( cacheData == nil ) then return end
            cacheData['state'] = 2
            data['itemId'] = buf.itemId
            data['itemNum'] = buf.itemNum
            data['mapId'] = buf.mapId
            data['subMapId'] = buf.subMapId
            data['tPretendId'] = _.copy(buf.tPretendId)           
            data['iShieldLeftTime'] = buf.iShieldLeftTime
            self.garrisonPretendIds = _.copy(buf.tMyPretendId)
            cacheData['garrisonData'] = data
            self:lRefreshDataByNet( mapId )
        end
    end
end

function LDNDLayerGuildWarGarrison:lCreatePage( index, mapId, prizesId, mapImg, prizesIconPath)
    local pageContent   = clscast(self._pPageTpl:clone(), 'ImageView')
    local imgIcon       = _.getImageViewByName( pageContent, 'imgGuanIcon_xx')
    local imgHeros      = _.getImageViewByName( pageContent, 'imgHeros' )
    local btnChange     = _.getButtonByName(imgHeros,'btnHuan')
    local heroA         = _.getImageViewByName(imgHeros, 'imgHero1_di')
    local heroB         = _.getImageViewByName(imgHeros, 'imgHero2_di')
    local heroC         = _.getImageViewByName(imgHeros, 'imgHero3_di')
    local panelShouqu   = _.getPanelByName(pageContent, 'PanelShouqu')
    local panelZhuShou  = _.getPanelByName(pageContent, 'PanelZhuShou')
    local btnGetPrizes  = _.getButtonByName(panelShouqu, 'btnLingqu')
    local btnGarrison   = _.getButtonByName(panelZhuShou, 'btnZhushou')
    local imgZiyuan     = _.getImageViewByName(panelZhuShou,'imgZiyuan')
    local imgShield     =_.getImageViewByName( pageContent, 'imgShield')
    local imgHeroA      = _.getImageViewByName( pageContent,'imgHero1_1')
    local imgHeroB      = _.getImageViewByName( pageContent,'imgHero1_2')
    local imgHeroC      = _.getImageViewByName( pageContent,'imgHero1_3')

    _.setVisible({imgShield,btnGetPrizes,imgHeroA,imgHeroB,imgHeroC}, false)
    _.setVisible2({panelShouqu,panelZhuShou,imgHeros}, false)
    _.bindEvent(btnChange, self:lOnChangeBtnTouch())
    _.bindEvent(heroA, self:lOnChangeBtnTouch())
    _.bindEvent(heroB, self:lOnChangeBtnTouch())
    _.bindEvent(heroC, self:lOnChangeBtnTouch())
    _.bindEvent(btnGetPrizes, self:lOnGetRewardClick())
    _.bindEvent(btnGarrison, self:lOnGarrisonBtnClick())
    _.setTag(btnChange, mapId)
    _.setTag(heroA, mapId)
    _.setTag(heroB, mapId)
    _.setTag(heroC, mapId)
    _.setTag(btnGetPrizes, mapId)
    _.setTag(btnGarrison, mapId)
    
    imgIcon:loadTexture(UI_BG_PATH .. mapImg)

    local x = self._pPageView:getSize().width * 0.5
    local y = self._pPageView:getSize().height * 0.5 + 30
    local page = Layout:create()
    page:setSize( self._pPageView:getSize())
    pageContent:setPosition(CCPoint(x,y))
    pageContent:setVisible( true )
    page:addChild(pageContent)

    if( prizesIconPath ~= nil ) then
        imgZiyuan:loadTexture(prizesIconPath)
    else
        imgZiyuan:setVisible(false)
    end
    return page
end
--关闭按钮回调
function LDNDLayerGuildWarGarrison:lOnCloseBtnTouch()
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
function LDNDLayerGuildWarGarrison:close()
    return function( )
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end

--切换页面
function LDNDLayerGuildWarGarrison:lonPageViewChange()
    return function(pSend, iType)
            if (iType ~= PAGEVIEW_EVENT_TURNING) then return end
            self:lRefreshPageView()
        end
end

function  LDNDLayerGuildWarGarrison:lonChangePageBtnTouch()
    return function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return end
            local tag = clscast(pSend, 'Button'):getTag()
            local curPageIndex = self._pPageView:getCurPageIndex()
            local pageMax = self.iPageCount-1
            if( tag > 0) then
                curPageIndex = curPageIndex+1
                curPageIndex = curPageIndex > pageMax and pageMax or curPageIndex
                --self._pPageView:moveToPage(curPageIndex)
                
            else
                curPageIndex = curPageIndex-1
                curPageIndex = curPageIndex < 0 and 0 or curPageIndex
                --self._pPageView:moveToPage(curPageIndex)
            end
            self._pPageView:scrollToPage(curPageIndex)
    end
end

--刷新PAGEVIEW
function LDNDLayerGuildWarGarrison:lRefreshPageView()
    local curPageIndex = self._pPageView:getCurPageIndex()
    _.setVisible({self._pPageNextBtn,self._pPagePrevBtn}, true )
    if( self.iPageCount == 1) then
        _.setTouchEnabled(self._pPageNextBtn, false)
        _.setTouchEnabled(self._pPagePrevBtn, false)
        _.setVisible({self._pPageNextBtn,self._pPagePrevBtn}, false)
    elseif( curPageIndex == 0 ) then
        _.setTouchEnabled(self._pPageNextBtn, true )
        _.setTouchEnabled(self._pPagePrevBtn, false )
    elseif(curPageIndex == self.iPageCount-1) then
        _.setTouchEnabled(self._pPageNextBtn, false )
        _.setTouchEnabled(self._pPagePrevBtn, true )
    else
        _.setTouchEnabled({self._pPageNextBtn,self._pPagePrevBtn}, true )
    end

    self:lRefreshData(curPageIndex)
end

--刷新章节信息
function LDNDLayerGuildWarGarrison:lRefreshData( index,  force)
    local mapId = self.page2mapId[index+1] 
    local cacheData = self.tPageCacheData[ self.page2mapId[index+1] ]
    if( cacheData == nil ) then return end
    if( mapId == self.curMap and force == nil ) then return end
    self.curMap = mapId
    self:lGetData( mapId )
    self._pPrizeIcon:removeNodeByTag(8899)
    local goods = DNDGoods:create( cacheData['prizesId'] )
    if( cacheData['prizesIconPath'] ~= nil ) then
        self._pPrizeIcon:loadTexture(cacheData['prizesIconPath'])
        self._pPrizeIcon:setVisible(true)
    else
        self._pPrizeIcon:setVisible(false)
    end
    
    self._pImgMapPic:loadTexture(cacheData['icon'], UI_TEX_TYPE_PLIST)
    self._pLabTitle:setText( index+1 ..' ' .. cacheData.mapInfo.name)
    self._pLabelOutPutMax:setText( cacheData['outputMax'])
    if( type(cacheData['rewardNums'] ) == 'table') then
        local count = 0
        for k,v in pairs(cacheData['rewardNums']) do
            count = count + v
        end
        _.setText(self._plabEfficiency , count)
    end

    local str = string.format(self.outputCycleTxtTpl, cacheData['outputCycle'])
    self._pLabOutputCycle:setText( str )
end                           

--刷新数据（服务端返回数据）
function LDNDLayerGuildWarGarrison:lRefreshDataByNet( mapId )
    local cacheData= self.tPageCacheData[mapId]
    local garrisonData = cacheData.garrisonData
    local page = cacheData.el        

    local imgHeros      = _.getImageViewByName( page, 'imgHeros' )
    local btnChange     = _.getButtonByName(imgHeros,'btnHuan')
    local heroA         = _.getImageViewByName(imgHeros, 'imgHero1_di')
    local heroB         = _.getImageViewByName(imgHeros, 'imgHero2_di')
    local heroC         = _.getImageViewByName(imgHeros, 'imgHero3_di')
    local panelShouqu   = _.getPanelByName(page, 'PanelShouqu')
    local panelZhuShou  = _.getPanelByName(page, 'PanelZhuShou')
    local btnGetPrizes  = _.getButtonByName(panelShouqu, 'btnLingqu')
    local btnGarrison   = _.getButtonByName(panelZhuShou, 'btnZhushou')
    local imgZiyuan     = _.getImageViewByName(panelZhuShou,'imgZiyuan')
    local imgShield     =_.getImageViewByName( page, 'imgShield')
    local imgHeroA      = _.getImageViewByName( page,'imgHero1_1')
    local imgHeroB      = _.getImageViewByName( page,'imgHero1_2')
    local imgHeroC      = _.getImageViewByName( page,'imgHero1_3')
    local imgGoodsWrap  = _.getImageViewByName( page, 'imgGoodsWrap')
    local nlbAllZhanli  = _.getLabelAtlasByName( page, 'nlbAllZhanli')
    local nlbRenshu     = _.getLabelAtlasByName( page, 'nlbRenshu1' )
    local barItem       = _.getLoadingBarByName(page, 'barItem')
    local barNum        = _.getLabelByName( page, 'labBarNum')
    local labFullTip    = _.getLabelByName( page, 'labFull')
    local btnGetPrizes  = _.getButtonByName(panelShouqu, 'btnLingqu')   
    local heroes = { heroA, heroB, heroC }
    local heroes2 = { imgHeroA, imgHeroB, imgHeroC }
    heroA:removeNodeByTag(9998)
    heroB:removeNodeByTag(9998)
    heroC:removeNodeByTag(9998)


    if( #garrisonData.tPretendId == 0 ) then --未驻守
        _.setVisible2({panelShouqu,imgHeros}, false)
        _.setVisible( {imgHeroA,imgHeroB,imgHeroC,imgShield}, false)
        nlbAllZhanli:setStringValue( 0 )
        nlbRenshu:setStringValue( 0 )     

        if(self.cacheShieldTimeLab[mapId] ~= nil ) then
            self.cacheShieldTimeLab[mapId] = nil
            self.cacheShieldTimeLab.length = self.cacheShieldTimeLab.length - 1
        end

        _.setVisible2(panelZhuShou, true)
        _.setTouchEnabled(btnGarrison, true)
    else    --已驻守
        _.setVisible2(panelZhuShou, false)
        _.setTouchEnabled(btnGarrison, false)

        _.setVisible2({panelShouqu,imgHeros}, true)
        if(garrisonData.itemNum>0) then
            _.setTouchEnabled(btnGetPrizes, true)
            _.setVisible(btnGetPrizes, true)
        end
        
        local pQuery = clscast(g_lglobal:getQuery(), 'DNDQuery')
        local fight = {}
        local fight2 = 0
        local rewardNums = {}
        local rewardNum2 = 0
        local len = #garrisonData.tPretendId  
        for i = 1, len do
            local pretendId = garrisonData.tPretendId[i]
            local dressInfo = g_lglobal:getMyDressByItemId(pretendId)
            if( dressInfo ~= nil ) then 
                local f = pQuery:lGetMyHeroFightById(pretendId )
                fight[pretendId] = f
                fight2 = fight2 + f
                local tReward = g_lglobal.lGetGuildWarRewardByMapId(mapId, dressInfo.star, dressInfo.level)
                if tReward ~= nil then
                     local rewardNum =  tReward.item_num1
                     rewardNums[pretendId] = rewardNum
                     rewardNum2 = rewardNum2 + rewardNum
                end
                local heroWrap = table.remove(heroes, 1)
                if( heroWrap ~= nil ) then
                    local pGoods = DNDGoods:createPretendGoods(pretendId, dressInfo.star, false)
                    pGoods = clscast(pGoods, 'CCNode')
                    pGoods:setTag(9998)
                    pGoods:setScale(0.9)
                    heroWrap:addNode(pGoods)
                end

                if(heroes2[i] ~= nil ) then
                    _.setVisible(heroes2[i], true)
                end
            end
        end
        cacheData['rewardNums'] = rewardNums
        cacheData['fight']      = fight
        nlbAllZhanli:setStringValue( fight2 )
        nlbRenshu:setStringValue( len )

        _.setText(barNum, garrisonData.itemNum )
        if( cacheData['prizesIconPath'] ~= nil ) then
            imgGoodsWrap:loadTexture(cacheData['prizesIconPath'])
        end
        local max = rewardNum2*(g_lglobal.tConfig.guild_garrison_max * 60 / cacheData['outputCycle'])
        local percent = math.floor(garrisonData.itemNum /max  * 100)
        percent = percent > 100 and 100 or percent
        barItem:setPercent(percent)
        if( percent == 100 ) then
            _.setVisible( labFullTip, true )
        else
            _.setVisible( labFullTip, false )
        end
        cacheData['outputMax'] = max

        if( garrisonData.iShieldLeftTime > 0 ) then
            local timeLab = _.getLabelByName(imgShield, 'LabelShieldTime')
            local timerStr = self:lformatTime(garrisonData.iShieldLeftTime)
            _.setText(timeLab, timerStr)
            _.setVisible(imgShield, true)
            self.cacheShieldTimeLab[mapId] = timeLab
            self.cacheShieldTimeLab.length = self.cacheShieldTimeLab.length + 1
        end
        
    end

    local curPageIndex = self._pPageView:getCurPageIndex()
    local curMapId = self.page2mapId[curPageIndex+1]
    if( curMapId == mapId ) then
        self:lRefreshData(curPageIndex, true)
    end

end

--更换按钮回调
function LDNDLayerGuildWarGarrison:lOnChangeBtnTouch( pretendId )
    return function(pSender, eventType)
            if (eventType == TOUCH_EVENT_ENDED) then
                local mapId = clscast(pSender, 'Button'):getTag()
                local pLayer = LSceneGuildWarSendHero.new()
                local cacheData = self.tPageCacheData[ mapId ]
                local subMapInfo = cacheData.subMapInfo
                local garrisonPretendIds = _.copy(self.garrisonPretendIds)
                for k, v in pairs(cacheData['garrisonData'].tPretendId) do
                    local index = _.indexOf(garrisonPretendIds, v)
                    if( index ~= -1) then
                        table.remove(garrisonPretendIds, index)
                    end
                end
                pLayer:lSetMapId(subMapInfo.id)
                pLayer:lSetBattleMapId(mapId)
                pLayer:lSetAddedHeroIds( garrisonPretendIds )
                pLayer:lSetGarrisonLayer(self)
                pLayer:lSetSendCount(3)
                pLayer:lSetOldHero(cacheData['garrisonData'].tPretendId)
                clscast(self, "CCNode"):addChild(clscast(pLayer, "CCNode"), 9999)
            end
        end
end

--驻守按钮回调
function LDNDLayerGuildWarGarrison:lOnGarrisonBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local mapId = clscast(pSender, 'Button'):getTag()
            local pLayer = LSceneGuildWarSendHero.new()
            local cacheData = self.tPageCacheData[ mapId ]
            local subMapInfo = cacheData.subMapInfo
            pLayer:lSetMapId(subMapInfo.id)
            pLayer:lSetBattleMapId(mapId)
            pLayer:lSetAddedHeroIds( self.garrisonPretendIds )
            pLayer:lSetGarrisonLayer(self)
            pLayer:lSetSendCount(3)
            clscast(self, "CCNode"):addChild(clscast(pLayer, "CCNode"), 9999)
        end
    end
end

--更新物品数量
function LDNDLayerGuildWarGarrison:lRefMyGoodsNum()
    return function()
        local count = { self.player:getPlayerGold(),
                        self.accout:getBagLastNumByItemId(g_lglobal.tConstant.ITME_ID_MT ),
                        self.accout:getBagLastNumByItemId(g_lglobal.tConstant.ITME_ID_HS ),
                        self.accout:getBagLastNumByItemId(g_lglobal.tConstant.ITME_ID_ZS ),
                        self.accout:getBagLastNumByItemId(g_lglobal.tConstant.ITME_ID_LJ ),
                        self.accout:getBagLastNumByItemId(g_lglobal.tConstant.ITME_ID_LL )}

        for i = 1, 6 do
            local label = self.arrGoodsNumLabels[i]
            label:setStringValue(count[i])
        end

        for k,v in pairs( self.cacheShieldTimeLab )do
            if( k ~= 'length' ) then
                local cacheData = self.tPageCacheData[k]
                local iShieldLeftTime = cacheData.garrisonData.iShieldLeftTime - 1
                local timeStr = self:lformatTime(iShieldLeftTime)
                if( timeStr == 0 ) then
                    cacheData.garrisonData.iShieldLeftTime = 0
                    local parentNode = v:getParent()
                    parentNode:setVisible( false )
                    self.cacheShieldTimeLab[k] = nil
                    self.cacheShieldTimeLab.length = self.cacheShieldTimeLab.length  - 1
                else 
                    cacheData.garrisonData.iShieldLeftTime = iShieldLeftTime
                    v:setText(timeStr)
                end
            end
        end
    end
end

function LDNDLayerGuildWarGarrison:lGetSubMapInfo(mapInfo,mapInfoExt)
    local result = nil
    if( mapInfo ~=nil and mapInfoExt ~= nil) then
        for i = 1, 100 do
            local subMapInfo = g_lglobal:getMapInfoByTypeAndSubType(11, mapInfo.mapSubtypeid, i, mapInfoExt.difficulty)
            if subMapInfo ~= nil then
               result =  subMapInfo
               break
            end
        end
    end

    return result
end

--驻守、取消、切换驻守英雄回调
function LDNDLayerGuildWarGarrison:lAddGarrisonHero(mapId, tHeros)
    local cacheData = self.tPageCacheData[mapId]
    if( cacheData == nil )  then return end
    local pretendIds = {}
    for k,v in pairs(tHeros) do
        table.insert(pretendIds, v.pretendId)
    end
    if( cacheData['garrisonData'] == nil ) then
        local data = {}
            data['state'] = 2
            data['itemId'] = 0
            data['itemNum'] = 0
            data['mapId'] = mapId
            data['subMapId'] = 0
            data['tPretendId'] = pretendIds
            cacheData['garrisonData'] = data
            _.mergeArray(self.garrisonPretendIds, pretendIds)
    elseif(#cacheData['garrisonData'].tPretendId == 0 ) then
        cacheData['garrisonData'].tPretendId = pretendIds
        _.mergeArray(self.garrisonPretendIds, pretendIds)
    else
        local oldPretendIds = cacheData['garrisonData'].tPretendId
        local garrisonPretendIds = self.garrisonPretendIds
        for k,v in pairs(oldPretendIds) do
            local index = _.indexOf( garrisonPretendIds, v) 
            if( index ~= -1 ) then
                table.remove(garrisonPretendIds, index)
            end
        end
        cacheData['garrisonData'].tPretendId = pretendIds
        _.mergeArray(self.garrisonPretendIds, pretendIds)
    end

    self:lRefreshDataByNet( mapId )

    local pSysMsg = g_lglobal:getSysMsg()
    pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
    local params = pSysMsg:getParamsTpl()
    params.iParamA = mapId   -- 战斗地图id    
    params.iParamB =#pretendIds           -- 我的驻守的总人数    
    params.iParamC= #pretendIds -- 所有驻守总人数    
    params.sParamG = table.concat(pretendIds, ',')-- 当前子地图驻守英雄id 
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_GUILDWARCHANGEHERO, params)

end

--加载数据
--cacheData['state'] 0:未加载数据，1:加载中,2:加载完成
function LDNDLayerGuildWarGarrison:lGetData( mapId )
    local cacheData = self.tPageCacheData[mapId]
    if( cacheData ~= nil and  cacheData['state'] ~= 0 ) then return end    
    cacheData['state'] = 1
    local pGetList = LNetGetGuildZhuShouList.new()
    pGetList.iMapId = mapId
    lSend(pGetList, self, false)
end

-- 获取奖励
function LDNDLayerGuildWarGarrison:lOnGetRewardClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local mapId = clscast(pSender, 'Button'):getTag()
            local cacheData = self.tPageCacheData[mapId]
            if( cacheData ~= nil and cacheData['garrisonData'].itemNum > 0 ) then
                local curSelect = clscast(pSender, 'Button')
                local pSendData = LNetGetGuildBattleReward.new()
                pSendData.bRewardType = 0
                pSendData.iMapId = cacheData.subMapInfo.id
                lSend(pSendData, self, false)
                self:lAutoGetReward( mapId )
            end
        end
    end
end

function LDNDLayerGuildWarGarrison:lAutoGetReward(mapId)
    if(mapId == nil ) then
        local pageIndex = self._pPageView:getCurPageIndex()
        mapId = self.page2mapId[ pageIndex+1 ]
    end
    local cacheData = self.tPageCacheData[mapId]
    if cacheData == nil then
        return
    end
    local btnHuan = _.getButtonByName(cacheData.el, 'btnLingqu')
    btnHuan:setTouchEnabled(false)
    btnHuan:setBright(false)
    btnHuan:setVisible(false)
    local iMyRewardNum = cacheData['garrisonData'].itemNum
    local iCurRewardItemId = cacheData['prizesId']
    if(iMyRewardNum  == nil or iMyRewardNum <= 0 ) then return end 
    -- 领奖窗口
    local layerDraw = LLayerSignInDraw:new()
    layerDraw:lDrawOKShow(self, 0, false, { iMyRewardNum }, { iCurRewardItemId })

    cacheData['garrisonData'].itemNum = 0
    -- 累计奖励
    local page = cacheData.el        
    local barItem       = _.getLoadingBarByName(page, 'barItem')
    local barNum        = _.getLabelByName( page, 'labBarNum')
    local labFullTip    = _.getLabelByName( page, 'labFull')
    barNum:setText(0)
    barItem:setPercent(0)
    labFullTip:setVisible(false)
    -- 派发领奖事件
    local pSysMsg = g_lglobal:getSysMsg()
    pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
    local params = pSysMsg:getParamsTpl()
    params.iParamA = mapId 
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_GARRISON_GET_REWARD, params)
end


function LDNDLayerGuildWarGarrison:lformatTime( seceond )
    
    local seceond2 = seceond / 60
    if(seceond2 >1) then
        seceond2 = math.ceil(seceond2)        
        seceond2 = seceond2  .. self.minuteStr
    elseif( seceond2 == 1  or (seceond2 < 1 and seceond2 > 0) ) then
       seceond2 = seceond
    else
        seceond2 = 0
    end

    return seceond2
end
--endregion
