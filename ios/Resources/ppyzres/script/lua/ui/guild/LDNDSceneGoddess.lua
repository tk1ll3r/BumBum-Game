--region LDNDSceneGoddess.lua
--Author : mw
--Date   : 2015/8/10
--女神
LDNDSceneGoddess = class("LDNDSceneGoddess", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_GUILDGODDESS), "CCNode"):getChildByTag(g_lglobal.SCENEID_GUILDGODDESS), "DNDScene")
end )

function LDNDSceneGoddess:lInit()
    self.iSelectGoddessId = 0           --选中的女神物品Id
    self.iGuildStone = 0                --公会拥有的魂石数量
    self._iUpdgradeNeedMoney = 0        --升级需要消耗魂石数量
    self.tGoodsItems={}                 
    self.tGoods={}
    self.tGoddessData = {}
    self.iOpenGoddessLv = g_lglobal.getGoddessOpenLv( g_lglobal.pMyGuildInfo.iGuildLevel )
    self.tDot = { };
    return true
end

function LDNDSceneGoddess:lOnEnter()
    self:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildNvShenList)
    self:AddNetEventListener(MAIN_STAR, STAR_UpgradeMedalOrPretendOk)
    self:AddNetEventListener(MAIN_STAR, STAR_UpgradeNvShenStarOk)

    local lpUILayer = TouchGroup:create()
    self.pUILayer = lpUILayer
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Gonghui_nvshen1.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(-DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(-DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else
        return false
    end

    self._pPanelCurrencyBox     = _.getPanelByName(lpLayer,'Panel_Huobi')               --货币栏
    self._pNlabFighting         = _.getLabelAtlasByName(lpLayer,'nlbArtifactAllFight')  --总战斗力
    self._pNlabHaveCostNum      = _.getLabelAtlasByName(lpLayer,'nlbYihuoxing')         --公会拥有货币
    self._pNlabNeedCostNum      = _.getLabelAtlasByName(lpLayer,'NlbCost')         --升级需要货币
    self._pNlabLevelCur         = _.getLabelAtlasByName(lpLayer,'NlbLVA')               --当前女神等级
    self._pNlabLevelMax         = _.getLabelAtlasByName(lpLayer,'NlbLVB')               --当前女神等级上限
    self._pLabGoddessName       = _.getLabelByName(lpLayer,'LabelNSname')               --女神名称
    self._pLabProgressA         = _.getLabelByName(lpLayer,'Label_NSJingyan1')          --进度条：当前进度
    self._pLabProgressB         = _.getLabelByName(lpLayer,'Label_NSJingyan2')          --进度条：进度上限
    self._pLabGoddessValA       = _.getLabelByName(lpLayer,'LabelAttrValA')             --当前爱心属性加N
    self._pLabGoddessValB       = _.getLabelByName(lpLayer,'LabelAttrValB')             --下一级爱心属性加N
    self._pLabUpgradeTips       = _.getLabelByName(lpLayer,'LabelUpgradeTips')          --会长可操作
    self._pBtnUpgrade           = _.getButtonByName(lpLayer,'btnJiaxing')               --升级按钮
    self._pBtnBack              = _.getButtonByName(lpLayer,'btnBack')                  --返回按钮
    self._pBtnBlessing          = _.getButtonByName(lpLayer,'btnZhufu')                 --祝福按钮
    self._pBtnPagePrev          = _.getButtonByName(lpLayer,'btnLeft')                  --上一页按钮
    self._pBtnPageNext          = _.getButtonByName(lpLayer,'btnRight')                 --下一页按钮
    self._pBtnQuestion          = _.getButtonByName(lpLayer,'btnZLxiangxi')             --问号按钮
    self._pPageViewGoddess      = _.getPageViewByName(lpLayer,'pageViewItems')          --女神翻页容器
    self._pPageViewGoddessTplA  = _.getListViewByName(lpLayer,'panelPageTpl')              --女神页面模板
    self._pPageViewGoddessTplB  = _.getImageViewByName(lpLayer,'imgItemTpl')            --女神模板
    self._pBarProp              = _.getLoadingBarByName(lpLayer,'barNSExp')         --爱心进度条
    self._pPanelAttrs           = _.getPanelByName(lpLayer,'panelAllAttr')              --总属性面板
    self._pfntAttrA             = _.getLabelBMFontByName(lpLayer,'txtAttrName0')
    self._pfntAttrB             = _.getLabelBMFontByName(lpLayer,'txtAttrName1')
    self._pfntAttrC             = _.getLabelBMFontByName(lpLayer,'txtAttrName2')
    self._pfntAttrD             = _.getLabelBMFontByName(lpLayer,'txtAttrName3')
    self._pfntAttrE             = _.getLabelBMFontByName(lpLayer,'txtAttrName4')
    self._pFntAttrValA          = _.getLabelAtlasByName(lpLayer,'nlbLeftValue')
    self._pFntAttrValB          = _.getLabelAtlasByName(lpLayer,'nlbRightValue')
    self._pImageEffContainer    = _.getImageViewByName(lpLayer,'ImageEffContainer')
    self._pImgMoenyIcon         = _.getImageViewByName(lpLayer,'imgMoneyIocnA')
    self._pLabNextTips          = _.getLabelByName(lpLayer,'labNextTip')
    self._pLabOpenLv            = _.getLabelByName(lpLayer,'labOpenLv')
    self._pLabLvCapsTips        = _.getLabelByName(lpLayer, 'labLvCapsTips')            --公会等级限止提示文字
    self._pLabLvTopTips         = _.getLabelByName(lpLayer, 'labLvTopTips')            --女神最高等级提示文字
    self._pLabLoveLvTip         = _.getLabelByName( lpLayer, 'labLoveLvTip')           --女神爱心已满
    self._pPanelBar             = _.getPanelByName(lpLayer, 'panelBar')                --进度条父器
    

    self._pImgHeartes           = {}
    for i = 1, 5 do
        self._pImgHeartes[i]    = _.getImageViewByName( lpLayer, 'imgHeartB' .. i)
    end

    if(self._pBtnBlessing ~= nil ) then
        local redDot = _.getImageViewByName( self._pBtnBlessing, 'imgRedDian')
        _.setVisible( redDot, false )
    end

    _.bindEvent(self._pBtnPagePrev, self:lOnPrevBtnTouch())
    _.bindEvent(self._pBtnPageNext, self:lOnNextBtnTouch())
    _.setVisible({self._pBtnPageNext,self._pBtnPagePrev},false)
    _.setTouchEnabled({self._pBtnPageNext,self._pBtnPagePrev},false)

    if( self._pPanelCurrencyBox ~= nil) then
        local node = DNDPlayerMoney:create()
        node:fixPosition()
        node = clscast(node, 'CCNode')
         _.addNode(self._pPanelCurrencyBox, node)
    end
    _.setVisible(self._pLabUpgradeTips, false)

    self._pLpLayer = lpLayer
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(self.pUILayer)

    _.bindEvent(self._pBtnBack, self:lOnBack())
    _.bindEvent( self._pBtnQuestion, self:lOnQuestionBtnTouch())
    _.bindEvent( self._pPanelAttrs, self:lOnAttrsBgTouch())
    _.bindEvent( self._pBtnBlessing, self:lOnBlessingBtnTouch())
    
    if( self._pPanelAttrs ~= nil ) then
        _.setTouchEnabled(self._pPanelAttrs, false)
        _.setVisible(self._pPanelAttrs, false)
    end

    if( g_lglobal.pMyGuildInfo ~= nil  and g_lglobal.pMyGuildInfo.bIsOwner == true and self._pBtnUpgrade ~= nil ) then
        _.bindEvent( self._pBtnUpgrade, self:lOnUpgradeBtnTouch())
    else
        _.setTouchEnabled(self._pBtnUpgrade, false)
        _.setVisible({self._pBtnUpgrade, self._pImgMoenyIcon,self._pNlabNeedCostNum}, false)

    end

    _.setVisible({self._pLabOpenLv,self._pLabLvCapsTips,self._pLabLvTopTips,self._pLabLoveLvTip}, false)
    self:lInitPageView()           
    local sendData = lNetGetGoddessList.new()
    lSend( sendData, self, true)
end

function LDNDSceneGoddess:lOnExit()
    self:removeNetEventListener(MAIN_GUILD, GUILD_GetGuildNvShenList)
    self:removeNetEventListener(MAIN_STAR, STAR_UpgradeMedalOrPretendOk)
    self:removeNetEventListener(MAIN_STAR, STAR_UpgradeNvShenStarOk)
end

function LDNDSceneGoddess:lOnNetRecv(buf)
    if buf.iMainType == MAIN_GUILD  and buf.iSubType == GUILD_GetGuildNvShenList then
        local nsIds = buf.aReNsIds      
        local shopItemIds = buf.aReShopItemIds
        local stars = buf.aReStars      
        local levels = buf.aReLevels     
        local exps = buf.aReExps
        local progress = buf.aReProgress
        local playerNum = buf.aRePlayerNum
        local playerProgress = buf.aRePlayerProgress
        local ReTodayExps = buf.aReTodayExps
        local blessyTimes = buf.aBlessyTimes
        table.foreach( shopItemIds, function(i, id) 
            self.tGoddessData[id] = {}
            self.tGoddessData[id]['nsId'] = nsIds[i] 
            self.tGoddessData[id]['shopItemId'] = shopItemIds[i]
            self.tGoddessData[id]['star'] = stars[i]
            self.tGoddessData[id]['level'] = levels[i]
            self.tGoddessData[id]['exp'] = exps[i]
            self.tGoddessData[id]['progress'] = progress[i]
            self.tGoddessData[id]['playerNum'] = playerNum[i]
            self.tGoddessData[id]['playerProgress'] = playerProgress[i]
            self.tGoddessData[id]['todayExp'] =  ReTodayExps[i]
            self.tGoddessData[id]['blessyTimes'] = blessyTimes[i]
        end)

        if( table.length(self.tGoodsItems) > 0 and table.length(self.aGoddessIds) > 0  ) then
            self:lOnGoddessItemTouch()( self.tGoodsItems[ tonumber(self.aGoddessIds[1])], TOUCH_EVENT_ENDED)
        end

        -- 触发分享事件
        -- 女神开启,升心,升级分享事件
        self:lSdkGodnessShareAll();

    elseif (buf.iMainType == MAIN_STAR and buf.iSubType == STAR_UpgradeMedalOrPretendOk) then    
        if( buf.iReType == 0 ) then
            cclog("升级")
        else
            cclog("升星")
        end
    elseif (buf.iMainType == MAIN_STAR and buf.iSubType == STAR_UpgradeNvShenStarOk) then
        local tempData = {}
        tempData.nsid = buf.iReUpgradeId
        tempData.level = buf.iReLevel + 1
        tempData.exp = buf.iReExp
        tempData.playerNum = buf.iRePlayerNum
        
        --祝福成功数据
        self.tempGlessingData = tempData

    end
end

--初始化女神列表
function LDNDSceneGoddess:lInitPageView()
    local pagesize = 5
    local itemPosition = { ccp(43, 396), ccp(43, 308), ccp(43, 220), ccp(43, 132), ccp(43, 44) }

    local goddessIds = g_lglobal:getAllGoddessId()
    if( goddessIds == "") then
        return
    end
    goddessIds = string.split( goddessIds, ',')
    self.aGoddessIds = goddessIds
    local pagecount = math.ceil( table.length( goddessIds ) / pagesize )
     
    for i = 1, pagecount do
        local page = self._pPageViewGoddessTplA:clone()
        page = clscast(page,'Layout')
        for j = 1 , pagesize do
            local index = (i - 1) * 5 + j
            local item = self._pPageViewGoddessTplB:clone()
            local redDot = _.getImageViewByName( item ,'imgRedDian')
            local selectFrame = _.getImageViewByName( item ,'imgSelect')
            _.setVisible({redDot,selectFrame},false)
            local goods = DNDGoods:create( goddessIds[index], false)
            if( goods ~= nil ) then                
                self.tGoods[tonumber(goddessIds[index])] = goods
                local shopItemInfo = g_lglobal:getOriginalGoodsById(tonumber(goddessIds[index]))
                local lock = _.getImageViewByName(item,'imgLock')
                --判断女神是否开启
                if( shopItemInfo == nil or shopItemInfo.level > self.iOpenGoddessLv) then
                    goods:setBright( false )
                    _.setVisible(lock, true)
                else
                    redDot:setTag(tonumber(goddessIds[index]));
                    table.insert(self.tDot, redDot);
                     _.setVisible(lock, false)
                end                
                goods = clscast( goods, 'CCNode')
                goods:setTag(9999)
                item:addNode( goods )
                item:setVisible( true )
                item:setPosition( itemPosition[j] )
                item:setTag( goddessIds[index] )
                _.bindEvent(item,  self:lOnGoddessItemTouch() )
                page:addChild( clscast( item, 'CCNode') )
                self.tGoodsItems[tonumber(goddessIds[index])] = item
                
            end
        end
        self._pPageViewGoddess:addPage( page )
    end

    self:lRefreshPageHandler()
end

--显示女神
function LDNDSceneGoddess:lShowGoddessInfo()
    self:lRefreshFighting()
    self:lRefreshUpdateUi()
    self:lRefreshBlesingUi()    
end
--更新战斗力
function LDNDSceneGoddess:lRefreshFighting()
    local fighting = 0;
    local attrs = {}
    for i =1, 5 do
        attrs[i] = _.getLabelAtlasByName( self._pLpLayer, 'nlbAllAttrVal'.. i -1)
    end

    --获取祝福加成
    local addExt = 0
    local data = g_lglobal:getEquipmentAttrInfo2(self.tGoddessData[ self.iSelectGoddessId ].level,self.pGoddessInfo.type,self.pGoddessInfo.quality)
    if( data ~= nil ) then
        if( data ~= nil and data.hp ~= 0 ) then
            addExt = (data.hp - 10000) * 0.0001
        elseif( data ~= nil and data.defend ~= 0 ) then
            addExt = (data.defend - 10000) * 0.0001
        elseif( data ~= nil and data.attack ~= 0 ) then
            addExt = (data.attack - 10000) * 0.0001
        elseif( data ~= nil and data.crit ~= 0 ) then
            addExt = (data.crit - 10000) * 0.0001
        elseif( data ~= nil and data.crit_rate ~= 0 ) then
            addExt = (data.crit_rate - 10000) * 0.0001
        end

    end

    table.foreach( self.tGoddessData, function(i, item) 
        local goddessInfo = g_lglobal:getOriginalGoodsById( item.shopItemId )
        if(goddessInfo ~= nil and item.star > 0) then
            local pAttr = g_lglobal:getUpdateStarData(item.star,goddessInfo.quality,goddessInfo.type)
            if( pAttr ~= nil ) then
                local  val = 0
                 --生命
                if( pAttr.hp ~= 0 ) then
                    val = pAttr.hp  + pAttr.hp * addExt
                    _.setStringValue(attrs[1], math.floor(val))
                --防御
                elseif( pAttr.defend ~= 0 ) then
                    val = pAttr.defend + pAttr.defend * addExt
                    _.setStringValue(attrs[3], math.floor(val))
                --攻击
                elseif( pAttr.attack ~= 0 ) then
                    val = pAttr.attack + pAttr.attack * addExt
                     _.setStringValue(attrs[2], math.floor(val))
                --暴击
                elseif( pAttr.crit ~= 0 ) then
                    val = pAttr.crit + pAttr.crit * addExt
                     _.setStringValue(attrs[4], math.floor(val))
                --幸运
                elseif( pAttr.critrate ~= 0 ) then
                    val = pAttr.critrate + pAttr.critrate * addExt
                     _.setStringValue(attrs[5], math.floor(val))
                end

                fighting = fighting + val
            end
        end
    end)

    _.setStringValue( self._pNlabFighting, math.floor(fighting))
end
--刷新升级UI
function LDNDSceneGoddess:lRefreshUpdateUi() 
    --刷新公会魂石数量
    local guildStone = g_lglobal.pMyGuildInfo:lGetSoulStone()
    _.setStringValue(self._pNlabHaveCostNum,guildStone)
    self.iGuildStone = guildStone

    local goddessItemId = self.iSelectGoddessId
    local goddessInfo = self.pGoddessInfo
    assert("not fonud id（%d) in view(si)", goddessItemId)
    _.setText( self._pLabGoddessName, goddessInfo.name )
    local currLevel, nextLevel = self:lGetGoddessLevel( goddessItemId )
    local pAttr = g_lglobal:getUpdateStarData(currLevel,goddessInfo.quality,goddessInfo.type)
    assert(pAttr,'没有获取到强化属性')
    local pAttr2 = nil
    if( currLevel ~= nextLevel and nextLevel ~= -1 ) then
        pAttr2 = g_lglobal:getUpdateStarData(nextLevel, goddessInfo.quality,goddessInfo.type)
        assert(pAttr,'没有获取到强化属性')
    end
    _.setVisible({self._pfntAttrA,self._pfntAttrB,self._pfntAttrC,self._pfntAttrD,self._pfntAttrE}, false )
    _.setVisible(self._pFntAttrValB,false)
    local val = 0
    local val2 = -1;
    --生命
    if( pAttr.hp ~= 0 ) then
        val = pAttr.hp
        _.setVisible(self._pfntAttrA, true)
    --防御
    elseif( pAttr.defend ~= 0 ) then
        val = pAttr.defend
        _.setVisible(self._pfntAttrC, true)
    --攻击
    elseif( pAttr.attack ~= 0 ) then
        val = pAttr.attack
         _.setVisible(self._pfntAttrB, true)
    --暴击
    elseif( pAttr.crit ~= 0 ) then
        val = pAttr.crit
         _.setVisible(self._pfntAttrD, true)
    --幸运
    elseif( pAttr.critrate ~= 0 ) then
        val = pAttr.critrate
         _.setVisible(self._pfntAttrE, true)
    end
    --下一级数据
    --生命
     if(pAttr2 ~= nil and pAttr2.hp ~= 0) then
        val2 = pAttr2.hp
        _.setVisible(self._pfntAttrA, true)
    --防御
    elseif( pAttr2 ~= nil and pAttr2.defend ~= 0 ) then
         val2 = pAttr2.defend
        _.setVisible(self._pfntAttrC, true)
    --攻击
    elseif(  pAttr2 ~= nil and pAttr2.attack ~= 0 ) then
         val2 = pAttr2.attack
          _.setVisible(self._pfntAttrB, true)
    --暴击
    elseif(  pAttr2 ~= nil and pAttr2.crit ~= 0 ) then
        val2 = pAttr2.crit
        _.setVisible(self._pfntAttrD, true)
    --幸运
    elseif(  pAttr2 ~= nil and pAttr2.critrate ~= 0 ) then
        val2 = pAttr2.critrate
        _.setVisible(self._pfntAttrE, true)
    end

    if( currLevel == 0 ) then
        val = 0
    end

    if( val2 ~= -1) then
         _.setVisible(self._pFntAttrValB,true)
         _.setStringValue(self._pFntAttrValB, val2)
    end
    _.setStringValue( self._pFntAttrValA, val )

    --升级    
    if(pAttr2 ~= nil ) then
        --多少货币
        _.setStringValue(self._pNlabNeedCostNum, pAttr2.iItemNum)
        self._iUpdgradeNeedMoney = pAttr2.iItemNum
    else
        _.setVisible(self._pNlabNeedCostNum, false)
    end
    --特效
    self._pImageEffContainer:removeNodeByTag(9997)
    local effectName = string.gsub( goddessInfo.icon,'jpg','ccbi')
    local effect = DNDUiHelper:createCCBEffect(effectName)
    if( effect ~= nil ) then
        effect = clscast(effect, 'CCNode')
        effect:setScale(1.4)
        effect:setTag(9997)
        _.addNode( self._pImageEffContainer, effect)
    end    

    --等级
    _.setStringValue(self._pNlabLevelCur,currLevel)
    _.setStringValue(self._pNlabLevelMax, g_lglobal.tConfig.GUILDGODDESSMAXSTARLEVEL)
    _.setVisible({self._pLabOpenLv,self._pLabLvCapsTips,self._pLabLvTopTips,self._pNlabNeedCostNum,self._pLabNextTips }, false)
    _.setTouchEnabled(self._pBtnUpgrade,false)
    
    --最高等级
    if(currLevel >= g_lglobal.tConfig.GUILDGODDESSMAXSTARLEVEL) then
        _.setVisible(self._pLabLvTopTips,true)
    elseif( goddessInfo.level <= self.iOpenGoddessLv ) then
        local   guildMaxNsLv = g_lglobal.getGuildMaxNsLv(g_lglobal.pMyGuildInfo.iGuildLevel)
        --公会等级关联着女神当前能升级的最高等级
        if( currLevel < guildMaxNsLv ) then 
             _.setVisible(self._pLabNextTips, true)
            --公会会长才显示升级按钮
            if( g_lglobal.pMyGuildInfo ~= nil  and g_lglobal.pMyGuildInfo.bIsOwner == true ) then
                _.setTouchEnabled(self._pBtnUpgrade,true)
                _.setVisible(self._pBtnUpgrade,true)
                _.setVisible(self._pNlabNeedCostNum, true)
             end
        else
             _.setVisible(self._pLabLvCapsTips,true)
        end
    else
         _.setVisible(self._pNlabNeedCostNum, false)
        _.setTouchEnabled(self._pBtnUpgrade,false)
        local openLv = g_lglobal.getGuildLevel(goddessInfo.level)
        _.setText(self._pLabOpenLv, openLv)
         _.setVisible(self._pLabOpenLv,true)
    end

end
--刷新祝福UI
function LDNDSceneGoddess:lRefreshBlesingUi()     
    for i = 1, 5 do
        _.setVisible( self._pImgHeartes[i], false)
    end
    --星星列表
    local pGoddessInfo = self.pGoddessInfo
    local level = self.tGoddessData[ self.iSelectGoddessId ].level
    local isPlayUpHeartEff = false
    local isPlayUpExpEff = false
    if( self.tempGlessingData ~= nil  and self.tempGlessingData.nsid == self.tGoddessData[ self.iSelectGoddessId ].nsId ) then
        --服务器不能祝福到5级(最高级)需客户端计算
        if( self.tempGlessingData.level == g_lglobal.tConfig.GUILDGODDESSMAXLEVEL )  then
            local dataA = g_lglobal:getEquipmentAttrInfo2(self.tempGlessingData.level ,pGoddessInfo.type,pGoddessInfo.quality)
            local dataB = g_lglobal:getEquipmentAttrInfo2(g_lglobal.tConfig.GUILDGODDESSMAXLEVEL ,pGoddessInfo.type,pGoddessInfo.quality)
            if( dataA ~= nil and dataB ~= nil ) then
                local needExp = dataB.need_exp - dataA.need_exp
                --达到了升级需要的经验则增加等级
                if( self.tempGlessingData.exp >= needExp ) then
                    self.tempGlessingData.level =  g_lglobal.tConfig.GUILDGODDESSMAXLEVEL
                    self.tempGlessingData.exp = 0
                end
            end                    
        end

        if(self.tempGlessingData.level > level  ) then
            level = self.tempGlessingData.level - 1
            isPlayUpHeartEff = true
        elseif(self.tempGlessingData.exp > self.tGoddessData[ self.iSelectGoddessId ].exp ) then
            isPlayUpExpEff = true
        end

        self.tGoddessData[ self.iSelectGoddessId ].level = self.tempGlessingData.level
        self.tGoddessData[ self.iSelectGoddessId ].playerNum = self.tempGlessingData.playerNum
        self.tGoddessData[ self.iSelectGoddessId ].exp = self.tempGlessingData.exp
    end

    for i = 1, level-1 do
         _.setVisible( self._pImgHeartes[i], true)
    end

    if( level >= g_lglobal.tConfig.GUILDGODDESSMAXLEVEL) then
        _.setVisible({ self._pPanelBar,self._pLabGoddessValB}, false)
        _.setVisible(self._pLabLoveLvTip, true)
    else
        _.setVisible({ self._pPanelBar,self._pLabGoddessValB}, true)
        _.setVisible(self._pLabLoveLvTip, false)
    end

     --祝福属性
    local goddess = self.tGoddessData[ self.iSelectGoddessId ]
    local currLv = goddess.level
    local nextLv = goddess.level + 1
    if( goddess.level >= g_lglobal.tConfig.GUILDGODDESSMAXLEVEL ) then
        nextLv = currLv
    end
    local dataA = g_lglobal:getEquipmentAttrInfo2(currLv,pGoddessInfo.type,pGoddessInfo.quality)
    local dataC = g_lglobal:getEquipmentAttrInfo2(currLv - 1,pGoddessInfo.type,pGoddessInfo.quality)
    local dataB
    if( currLv ~= nextLv ) then
        dataB = g_lglobal:getEquipmentAttrInfo2(nextLv ,pGoddessInfo.type,pGoddessInfo.quality)
    end

    _.setText(self._pLabProgressA,goddess.exp)

    if( dataB == nil  and currLv == nextLv) then
        _.setText(self._pLabProgressB,goddess.exp)
        self._pBarProp:setPercent(100)
    else
        local exp = dataA.need_exp - dataC.need_exp
        local percent = goddess.exp / exp * 100
        if(percent < 5) then percent = 5 end
        _.setText(self._pLabProgressB,exp)
        if percent > 100 then percent = 100; end
        self._pBarProp:setPercent(percent)
    end

    local extA = 0
    local extB = -1
    local txt = ''
    if( dataA ~= nil and dataA.hp ~= 0 ) then
        extA = (dataA.hp - 10000) * 0.01
        txt = g_lglobal:getClientText('E_INLAYATTRLAB_HP')
    elseif( dataA ~= nil and dataA.defend ~= 0 ) then
        extA = (dataA.defend - 10000) * 0.01
        txt = g_lglobal:getClientText('E_INLAYATTRLAB_DEFEND')
    elseif( dataA ~= nil and dataA.attack ~= 0 ) then
        extA = (dataA.attack - 10000) * 0.01
        txt = g_lglobal:getClientText('E_INLAYATTRLAB_ATTACK')
    elseif( dataA ~= nil and dataA.crit ~= 0 ) then
        extA = (dataA.crit - 10000) * 0.01
        txt = g_lglobal:getClientText('E_INLAYATTRLAB_CRIT')
    elseif( dataA ~= nil and dataA.crit_rate ~= 0 ) then
        extA = (dataA.crit_rate - 10000) * 0.01
        txt = g_lglobal:getClientText('E_INLAYATTRLAB_CRITRATE')
    end
    if( dataB ~= nil and dataB.hp ~= 0 ) then
        extB = (dataB.hp - 10000) * 0.01
    elseif( dataB ~= nil and dataB.defend ~= 0 ) then
        extB = (dataB.defend - 10000) * 0.01
    elseif( dataB ~= nil and dataB.attack ~= 0 ) then
        extB = (dataB.attack - 10000) * 0.01
    elseif( dataB ~= nil and dataB.crit ~= 0 ) then
        extB = (dataB.crit - 10000) * 0.01
    elseif( dataB ~= nil and dataB.crit_rate ~= 0 ) then
        extB = (dataB.crit_rate - 10000) * 0.01
    end
    local txtTpl = g_lglobal:getClientText('E_TXTTPL_22')
    _.setText(self._pLabGoddessValA,  string.format( txtTpl, txt, extA))
    if( extB ~= -1) then
        _.setText(self._pLabGoddessValB, string.format( txtTpl, txt, extB))
    end
    

    if( pGoddessInfo.level <= self.iOpenGoddessLv ) then
        if(currLv >= nextLv) then
            _.setTouchEnabled(self._pBtnBlessing,true)
            _.setVisible(self._pBtnBlessing,true)
        else
            _.setTouchEnabled(self._pBtnBlessing,true)
            _.setVisible(self._pBtnBlessing,true)
            if g_lglobal:lIsFendNvHero(self.iSelectGoddessId, self.tGoddessData[ self.iSelectGoddessId ].playerProgress) == true then
                local redDot = _.getImageViewByName( self._pBtnBlessing, 'imgRedDian')
                _.setVisible( redDot, true )
            else
                local redDot = _.getImageViewByName( self._pBtnBlessing, 'imgRedDian')
                _.setVisible( redDot, false )
            end
        end
    else
            _.setVisible( self._pBtnBlessing, false)
        _.setTouchEnabled(self._pBtnBlessing,false)
    end
    --播放升心特效
    if( isPlayUpHeartEff ) then
        self:playUpHeartEff(self.tempGlessingData.level)
    --播放升Exp特效
    elseif( isPlayUpExpEff) then
        self:playUpExpEff()
    end

end

function LDNDSceneGoddess:lGetGoddessLevel( goddessId  )
    assert( goddessId,'goddessId is not nil!! ')
    assert( self.tGoddessData, ' self.tGoddessData in not nil')
    local lvA = 1
    local lvB =2
    if( self.tGoddessData[ goddessId ] ~= nil) then
        lvA = self.tGoddessData[ goddessId ].star

        if( lvA == 0 ) then
            --本地判断女神是否达到开启条件，将等级设为1级 
            local shopItemInfo = g_lglobal:getOriginalGoodsById(goddessId)
            if( shopItemInfo ~= nil or shopItemInfo.level > self.iOpenGoddessLv) then
                lvA = 1
            end
        end
        lvB = lvA + 1
        --是否达到最高等级
        if( lvA >= g_lglobal.tConfig.GUILDGODDESSMAXSTARLEVEL ) then
            lvB = lvA
        end
    end
    
    return lvA, lvB
end

--返回按钮回调
function LDNDSceneGoddess:lOnBack()
     return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal.pMyGuildInfo:lSetNvId(0);
            for k , v in pairs(self.tDot) do
                local localNvId = v:getTag();
                if g_lglobal:lIsFendNvHero(localNvId,self.tGoddessData[localNvId].playerProgress) == true then
                    g_lglobal.pMyGuildInfo:lSetNvId(localNvId);
                    break;
                end
            end
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD, nil , true)
        end
   end
end

--问号按钮回调
function LDNDSceneGoddess:lOnQuestionBtnTouch()
   return  function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
             _.setTouchEnabled(self._pPanelAttrs, true)
            _.setVisible(self._pPanelAttrs, true)
        end
   end
end

--升级按钮回调
function LDNDSceneGoddess:lOnUpgradeBtnTouch()
   return  function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if( self.updating == true ) then
                return
            end
            local callback = function() 
                self.updating = false
                self._pImageEffContainer:removeNodeByTag(9989)
                -- TODO 升级特效播放完后调用升级分享
                self:lSdkGodnessShareAll();
            end
            self.updating = true
            _.scheduleOnce( self, callback,0.5)

            --魂石数量检查
            if( self.iGuildStone < self._iUpdgradeNeedMoney ) then
                 DNDUiHelper:showMessage(g_lglobal:getClientText("E_TXTTPL_18"))
                return
            end
            
            --发送升级协议
            local sendData = lNetUpgradeStarGoddess.new()
            sendData.iSendNsId =  self.tGoddessData[ self.iSelectGoddessId ].nsId
            lSend(sendData, self, false)
            --播放升级特效
            local effect = DNDUiHelper:createCCBEffect('ui_npcns_sj.ccbi') 
            if( effect ~= nil ) then
                effect = clscast(effect, 'CCNode')
                effect:setTag(9998)
                _.addNode( self._pImageEffContainer, effect)
            end
            --修改本地数据
            g_lglobal.pMyGuildInfo:lSetSoulStone(self._iUpdgradeNeedMoney*-1) --修改公会币数量
            self.tGoddessData[ self.iSelectGoddessId ].star =  self.tGoddessData[ self.iSelectGoddessId ].star + 1 --女神升级
            self:lRefreshFighting()
            self:lRefreshUpdateUi()
        end
   end
end

--祝福按钮回调
function LDNDSceneGoddess:lOnBlessingBtnTouch()
   return  function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
              local callback = function()
                if( self.tempGlessingData ~= nil ) then
                    --当前选中的，不是网络返回的，仅更新数据，不播放特效（主要是处理网络延时问题）
                    if( self.tGoddessData[self.iSelectGoddessId].nsId ~= self.tempGlessingData.nsid ) then
                        local localData
                        for key, val in pairs(self.tGoddessData) do
                            if( val.nsId == nsid ) then
                                localData = val
                                break
                            end
                        end 
                        if( localData ~= nil ) then
                            localData.star = self.tempGlessingData.star
                            localData.playerNum = self.tempGlessingData.playerNum
                            localData.exp = self.tempGlessingData.exp
                        end
                        self.tempGlessingData = nil
                        return
                    end

                    self:lRefreshBlesingUi()
                    self.tempGlessingData = nil
                    self:lRefDot();
                end
              end
              local goddessBlessing = LDNDLayerGoddessBlessing.new()
              goddessBlessing:lSetTgoddessData(self.tGoddessData[ self.iSelectGoddessId ] )
              goddessBlessing:lSetFnCallback( callback )
              goddessBlessing:lInit() 
        end
   end
end

--上一页按钮回调
function LDNDSceneGoddess:lOnPrevBtnTouch()
   return  function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
        --TODO
        end
   end
end

--下一页按钮回调
function LDNDSceneGoddess:lOnNextBtnTouch()
   return  function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
        --TODO
        end
   end
end

--翻页事件
function LDNDSceneGoddess:lOnPageViewEvent()
    return  function(pSender, eventType)
        if (eventType == PAGEVIEW_EVENT_TURNING) then
            self:lRefreshPageHandler()
        end
   end
end

--总属性背景点击回调
function LDNDSceneGoddess:lOnAttrsBgTouch()
    return  function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            _.setTouchEnabled(self._pPanelAttrs, false)
            _.setVisible(self._pPanelAttrs, false)
        end
   end
end

--女神图标点击
function LDNDSceneGoddess:lOnGoddessItemTouch()
    return  function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local node = clscast(pSender,'ImageView')
            local tagId = node:getTag()
            if( self.iSelectGoddessId == tagId) then
                return
            end

            if( self.iSelectGoddessId ~= 0) then
                local item = self.tGoodsItems[self.iSelectGoddessId]
                local selectFrame = _.getImageViewByName( item ,'imgSelect')
                _.setVisible( selectFrame, false)
            end

            local selectFrame = _.getImageViewByName( node ,'imgSelect')
            _.setVisible( selectFrame, true)
            self.iSelectGoddessId = tagId
            self.pGoddessInfo = g_lglobal:getOriginalGoodsById( tagId )
            self:lShowGoddessInfo()
            self:lRefDot();
        end
   end
end

--刷新翻页控制按钮
function LDNDSceneGoddess:lRefreshPageHandler()
    local pages = self._pPageViewGoddess:getPages()
    local currentPageIndex = self._pPageViewGoddess:getCurPageIndex()
    local pageCount = pages:count()
    if( pageCount == 1) then
        return
    end

    if( currentPageIndex  == 1) then
        _.setVisible(self._pBtnPagePrev,false)
        _.setTouchEnabled(self._pBtnPagePrev,false)
        _.setVisible(self._pBtnPageNext,true)
        _.setTouchEnabled(self._pBtnPageNext,true)
    elseif ( currentPageIndex  == pageCount) then
        _.setVisible(self._pBtnPagePrev,true)
        _.setTouchEnabled(self._pBtnPagePrev,true)

        _.setVisible(self._pBtnPageNext,false)
        _.setTouchEnabled(self._pBtnPageNext,false)
    else
        _.setVisible({self._pBtnPageNext,self._pBtnPagePrev},true)
        _.setTouchEnabled({self._pBtnPageNext,self._pBtnPagePrev},true)
    end
end

--播放升心特效
function LDNDSceneGoddess:playUpHeartEff( level )
    level = level - 1;
    if( level == nil  or self._pImgHeartes[ level ] == nil ) then 
        return
    end

    --增加心特效
    local heart = self._pImgHeartes[ level ]
    local parent = clscast(heart:getParent(),'Layout')
    local lEndRoundCallback = function()
        parent:removeNodeByTag(9969)
        _.setVisible(heart, true)
        -- TODO 播放完升心特效后分享
        self:lSdkGodnessShareAll();
    end
    
    local effect = DNDUiHelper:createCCBEffect('ui_npcns_sx1.ccbi') 
    if( effect ~= nil ) then
        effect = clscast(effect, 'CCNode')
        effect:setTag(9969)
        effect:setPosition( self._pImgHeartes[ level ]:getPosition() )
        effect:registerEndHandler(lEndRoundCallback)
        _.addNode( parent, effect)
    end

    --播放升级特效
    self._pImageEffContainer:removeNodeByTag(9969)
    effect = DNDUiHelper:createCCBEffect('ui_npcns_sx2.ccbi') 
    if( effect ~= nil ) then
        effect = clscast(effect, 'CCNode')
        effect:setTag(9969)
        _.addNode( self._pImageEffContainer, effect)
    end
end
--播放升EXP特效
function LDNDSceneGoddess:playUpExpEff()
                --播放升级特效
            self._pBarProp:removeNodeByTag(9959)
            local effect = DNDUiHelper:createCCBEffect('ui_npcns_jdt.ccbi') 
            if( effect ~= nil ) then
                effect = clscast(effect, 'CCNode')
                effect:setTag(9959)
                _.addNode( self._pBarProp, effect,2)
            end

            --播放升级特效
            self._pImageEffContainer:removeNodeByTag(9959)
            effect = DNDUiHelper:createCCBEffect('ui_npcns_zf2.ccbi') 
            if( effect ~= nil ) then
                effect = clscast(effect, 'CCNode')
                effect:setTag(9959)
                _.addNode( self._pImageEffContainer, effect ,2)
            end
end

-- 女神开启,升心,升级事件SDK分享事件
function LDNDSceneGoddess:lSdkGodnessShareAll()
    local tOpenedGoddess = { };
    for k, v in pairs(self.tGoddessData) do
        local goddnessGoods = g_lglobal:getOriginalGoodsById(v.shopItemId);
        if (goddnessGoods ~= nil and goddnessGoods.level <= self.iOpenGoddessLv) then
            table.insert(tOpenedGoddess, v);
        end
    end
    local pPlayer = g_lglobal:getAccount():getPlayer();

    local preGuildIdKey = "preGuildIdForShareGodness"..pPlayer:getPlayerId();
    local preGuildIdStr = DNDUiHelper:getStringForKey(preGuildIdKey);
    local iPreGuildId = tonumber(preGuildIdStr);
    local isNewGuild = false;

    if(iPreGuildId ~=  g_lglobal.pMyGuildInfo.iGuildId) then
        isNewGuild = true;
        DNDUiHelper:setStringForKey(preGuildIdKey,g_lglobal.pMyGuildInfo.iGuildId);
    end


    local goddessLvKey = "GoddessOpenShare"..pPlayer:getPlayerId();
    local preGoddessLvStr = DNDUiHelper:getStringForKey(goddessLvKey)
    local iPreGoddessLv = tonumber(preGoddessLvStr);

    --如果是新的公会
    if(iPreGoddessLv == nil or isNewGuild == true) then
        DNDUiHelper:setStringForKey(goddessLvKey,#(tOpenedGoddess));
    elseif(iPreGoddessLv ~= #(tOpenedGoddess)) then
        --女神开启分享
        g_lglobal:lSdkShareByType(4, tOpenedGoddess[#(tOpenedGoddess)].shopItemId, g_lglobal.pMyGuildInfo.iGuildId, 3);
        DNDUiHelper:setStringForKey(goddessLvKey,#(tOpenedGoddess));
    end

    
    -- 女神升星开启事件分享 类型:2 值存在且发生改变时进行分享
    for k, v in pairs(tOpenedGoddess) do
        if(isNewGuild == true) then
            g_lglobal:lSdkShareByType(6, v.shopItemId, v.level, 4); --重设值不分享
        else
           g_lglobal:lSdkShareByType(6, v.shopItemId, v.level, 2);
        end
      
    end

    -- 女神升级事件分享 类型:2 值存在且发生改变时进行分享
    for k, v in pairs(tOpenedGoddess) do
         if(isNewGuild == true) then
            g_lglobal:lSdkShareByType(5, v.shopItemId, v.star, 4); --重设值不分享
        else
           g_lglobal:lSdkShareByType(5, v.shopItemId, v.star, 2);
        end
    end

end

function LDNDSceneGoddess:lRefDot()
    --判断时候可以免费祝福
    for k , v in pairs(self.tDot) do
        local localNvId = v:getTag();
        if g_lglobal:lIsFendNvHero(localNvId,self.tGoddessData[localNvId].playerProgress) == true then
            v:setVisible(true);
        else
            v:setVisible(false);
        end
    end
end

LSceneList[g_lglobal.SCENEID_GUILDGODDESS] = LDNDSceneGoddess
--endregion
