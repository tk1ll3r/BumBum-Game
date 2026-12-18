-- region *.lua
-- Date
-- 此文件由[BabeLua]插件自动生成
LSceneGuildWarGarrison = class("LSceneGuildWarGarrison", function()
    return DNDScene:create()
end )

local m = LSceneGuildWarGarrison
m.tMsgUuid = { } -- 事件监听
m.iMapId = 0
m.iPAGEMAXSIZE=4
m.iPageCount = 0
m.arrMapItems={}

-- 初始化函数
function LSceneGuildWarGarrison:lInit()
    self:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildZhuShouList)
    local pLNode = clscast(self, "CCNode")
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
    return false

end

function LSceneGuildWarGarrison:lOnNetRecv(buf)
    cclog("lOnNetRecv LSceneGuildWarGarrison")
    if buf.iMainType == MAIN_GUILD then
        if buf.iSubType == GUILD_GetGuildZhuShouList then
            if self.pBufCache ~= nil then
                CC_SAFE_RELEASE(self.pBufCache)
            end
            self.pBufCache = buf
            clscast(self.pBufCache, 'CCObject'):retain()
            self:lInitList(buf)
        end
    end
end
-- 设置请求列表的mapId
function LSceneGuildWarGarrison:lSetMapId(mapId)
    self.iMapId = mapId
end

function LSceneGuildWarGarrison:lOnEnter()

    self.pUILayer = TouchGroup:create()
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_GongHuiZhan_10BossWork2.json")
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        self.pUILayer:addWidget(pLayout)
        self.pLayout = pLayout
    end
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(self.pUILayer)

    ----------------初始化参数-----------------
    local params = g_lglobal:getGotoSceneParams()
    self.iMapId = params.paramA
    
    -- 关闭按钮
    local btnBack = self.pUILayer:getWidgetByName("btnClose")
    btnBack:addTouchEventListener(self:lOnBtnClose())
    -- 滑动列表
    self.pListTpl = clscast(self.pUILayer:getWidgetByName("listviewTpl"), 'ListView')
    self.pListItemTpl = clscast(self.pUILayer:getWidgetByName("imgZSliebiaoTpl"), 'ImageView')
    -- 领取奖励
    local btnGetReward = self.pUILayer:getWidgetByName("btnLingqu")
    btnGetReward:addTouchEventListener(self:lOnGetRewardClick())
    self._pBtnLingqu = btnGetReward
    local mapInfo = g_lglobal:getMapInfoById(self.iMapId)
    if mapInfo ~= nil then
        -- 章节名
        local mapName = clscast(self.pUILayer:getWidgetByName("txtPveName1"), 'LabelBMFont')
        mapName:setText(mapInfo.name)
        -- 地图缩略图
        local mapPicture = clscast(self.pUILayer:getWidgetByName("imgMapPic"), 'ImageView')
        mapPicture:loadTexture(UI_PATH_MAPICONNEW .. mapInfo.mapIcon)
    end

    --翻页控件
    self._pPageTpl = _.getPanelByName(pLayout,'PanelPageTpl')
    self._pPageView = _.getPageViewByName(pLayout, 'PageView')
    self._pPageNextBtn = _.getButtonByName(pLayout,'btnYou')
    self._pPagePrevBtn = _.getButtonByName(pLayout, 'btnZuo')
    _.setVisible({self._pPageNextBtn,self._pPagePrevBtn} )
    if(self._pPageView ~=nil ) then
        self._pPageView:addEventListenerPageView(self:lonPageViewChange())
    end
    _.setTouchEnabled({self._pPageNextBtn,self._pPagePrevBtn}, false )
    _.setTag(self._pPagePrevBtn,0)
    _.setTag(self._pPageNextBtn,1)
    _.bindEvent(self._pPagePrevBtn, self:lonChangePageBtnTouch())
    _.bindEvent(self._pPageNextBtn, self:lonChangePageBtnTouch())
    

    local label = _.getLabelByName(pLayout,'nlbtime') --积累时间上限
    local str = label:getStringValue()
    str = string.format(str, g_lglobal.tConfig.guild_garrison_max)
    _.setText(label,str)
    self._pGarrisonNumLabel = _.getLabelByName(pLayout,'nlb_ZShero') --已驻守数量
    self._EfficiencyLabel = _.getLabelByName(pLayout, 'nlb_jiangli2') -- 开采效率
    self._pPrizesNumLabel = _.getLabelByName(pLayout,'nlbAllGold')  --累计奖品数量
    self._pPrizesProcess  = _.getLoadingBarByName(pLayout, 'barItem') --领取奖品进度
    self._pImgPrizesGoodsA = _.getImageViewByName(pLayout,'imgPrizesGoodsA') 
    self._pImgPrizesGoodsB = _.getImageViewByName(pLayout,'imgPrizesGoodsB')
    _.setOpacity(self._pImgPrizesGoodsA ,0)
    _.setOpacity(self._pImgPrizesGoodsB,0 )
    local prizeInfo = g_lglobal.lGetGuildWarRewardByMapId(self.iMapId)
    if(prizeInfo ~=nil) then
        self.iCurRewardItemId = prizeInfo.item_id1
        local goods = DNDGoods:create( prizeInfo.item_id1 )
        if( goods ~= nil ) then
            goods = clscast(goods, 'CCNode')
            goods:setScale(0.8)
            _.addNode( self._pImgPrizesGoodsA, goods )
            goods = DNDGoods:create( prizeInfo.item_id1 )
            goods = clscast(goods, 'CCNode')
            goods:setScale(0.8)
            _.addNode( self._pImgPrizesGoodsB, clscast(goods, 'CCNode') )
        end
    end


    local pGetList = LNetGetGuildZhuShouList.new()
    pGetList.iMapId = self.iMapId
    lSend(pGetList, self, false)
    self.arrGoodsNumLabels = {}
    for i = 0, 5 do
            local str = "imgZiyuan" .. i
            local item = _.getImageViewByName(self.pLayout, str)
            local var = _.getLabelAtlasByName(item, 'nlbZiyuan')
            table.insert(self.arrGoodsNumLabels,var)
    end
    self.accout = g_lglobal:getAccount()
    self.player = self.accout:getPlayer()
    self:lRefMyGoodsNum()()
    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(self:lRefMyGoodsNum(), 2, false)
    
end



function LSceneGuildWarGarrison:lInitList(buf)
    local str = string.format('%d/%d',buf.iZhuShouNum, g_lglobal.tConfig.iMyGarrisonNum)
    _.setText( self._pGarrisonNumLabel,str )
    _.setText( self._pPrizesNumLabel, buf.iItemNum)
    self.iMyRewardNum = buf.iItemNum
    if( buf.iItemNum <= 0) then
        _.setTouchEnabled( self._pBtnLingqu, false )
    end
    buf.iAllPrizesCount = 0
    for i = 1, #buf.tAllPrizesCount do
        buf.iAllPrizesCount = buf.iAllPrizesCount  + buf.tAllPrizesCount[i]     
    end

    local mapInfo = g_lglobal:getMapInfoById(self.iMapId)
    local Efficiency = 0 --产出效率
    -- 获取地图难度
    local mapInfoExt = g_lglobal:getMapExtraInfoByMapId(self.iMapId)
    if( mapInfo ~= nil and mapInfoExt ~= nil ) then 
        for i = 1, 100 do
             local subMapInfo = g_lglobal:getMapInfoByTypeAndSubType(11, mapInfo.mapSubtypeid, i, mapInfoExt.difficulty)
            if subMapInfo == nil then
                break
            end
            local item = self:lCreateItem(mapInfo,subMapInfo)
            if( item.myHero ~= nil ) then
                Efficiency = Efficiency + item.myHero.rewardNum
            end
            table.insert( self.arrMapItems, item )
        end

        local len = #self.arrMapItems
        local pageSize = math.floor( len / self.iPAGEMAXSIZE)
        if(len % self.iPAGEMAXSIZE > 0) then
            pageSize = pageSize + 1
        end
        self.iPageCount = pageSize
        for i = 1, pageSize do
            local listView = clscast(self.pListTpl:clone(), 'ListView')
            for n = 1, self.iPAGEMAXSIZE do
                local index = (i-1)*self.iPAGEMAXSIZE + n
                if( index<= len )then
                    listView:pushBackCustomItem(self.arrMapItems[index].el)
                end
            end
            local page = Layout:create()
            page:setSize( listView:getContentSize())
            listView:setPosition(CCPoint(0,0))
            page:addChild(listView)
            self._pPageView:addPage( page )
        end
    end

    self.Efficiency = Efficiency
    _.setText( self._EfficiencyLabel, Efficiency)
    local percent = math.floor(buf.iItemNum / ( Efficiency*g_lglobal.tConfig.guild_garrison_max)  * 100)
    percent = percent > 100 and 100 or percent
    self._pPrizesProcess:setPercent(percent)
    self:lRefreshPageView()
end

function LSceneGuildWarGarrison:lCreateItem(mapInfo,subMapInfo)
    local item = self.pListItemTpl:clone()
    item:setTag( subMapInfo.id )
    local cacheItem = { subMapId=subMapInfo.id, otherHeroes = {}, myHero = nil, el = item }
    item:setTag(subMapInfo.id)
    --驻守面板与驻守按钮
    local zhushouContainer = _.getPanelByName(item, 'PanelZhuShou')
    _.setVisible2(zhushouContainer ,false)
    local zhushouBtn = _.getButtonByName(item, "btnZhushou")
    zhushouBtn:setTouchEnabled(false)
    zhushouBtn:addTouchEventListener(self:lOnGarrisonBtnClick())
    zhushouBtn:setTag(subMapInfo.id)

     -- 已驻守
    local hasZhImg = clscast(UIHelper:seekWidgetByName(item, "imgYizhushou"), "ImageView")
    hasZhImg:setVisible(false)

    --更换
    local replateBtn = clscast(UIHelper:seekWidgetByName(hasZhImg, "btnHuan"), "Button")
    replateBtn:setVisible(false)
    replateBtn:setTouchEnabled(false)
    replateBtn:setTag(subMapInfo.id)

    --收取
    local btnShouqu = _.getButtonByName(item, 'btnShouqu')
    _.setVisible2(btnShouqu, false)

    -- 章节
    local chapterFnt = clscast(UIHelper:seekWidgetByName(item, "Label_Guanka"), "LabelBMFont")
    chapterFnt:setText(subMapInfo.name)

    local arrPlayerIcon = {}
    --驻守小人图标
    for i = 1, 3 do
        local icon = _.getImageViewByName(item, 'imgHero1_' .. i)
        _.setVisible(icon, false)
        table.insert( arrPlayerIcon, icon )
    end

    --关卡ICON
    local icon = _.getImageViewByName(item, 'imgGuanIcon_'..mapInfo.mapCode)
    if( icon ~=nil) then
        icon:setVisible(true)
    end

    if(self.iCurRewardItemId ~=nil ) then
        local rewardIconImg =_.getImageViewByName(item, 'imgZiyuan')
        rewardIconImg:setOpacity(0)
        local rewardIcon = clscast(DNDGoods:create(self.iCurRewardItemId), 'CCNode')
        rewardIcon:setScale(0.8)
        rewardIconImg:addNode(rewardIcon)
    end
    local viewHeroBtn = _.getButtonByName(item, 'btnChakan')    
    _.bindEvent(viewHeroBtn, self:lOnViewHeroBtnTouch())
    local bufIndex = self:lGetBufIndexByMapId(subMapInfo.id)

    if( bufIndex ~= -1 ) then
        local heroes = self:lGetBufHerooByIndex(bufIndex)
        local fight = 0
        local isGarrison  = false --我是否已经驻守的英雄

        for i = 1 , #heroes do
             _.setVisible(arrPlayerIcon[i], true)
            local v = heroes[i]
            fight = fight + v.heroFighting            
            local rewardNum = 0
                local dressInfo = g_lglobal:getMyDressByItemId(v.pretendId)
                if dressInfo ~= nil then
                    -- 获取驻守奖励
                    local tReward = g_lglobal.lGetGuildWarRewardByMapId(self.iMapId, dressInfo.star, dressInfo.level)
                    if tReward ~= nil then
                        rewardNum = rewardNum + math.floor(tReward.item_num1 *(60 / tReward.round_time))
                    end
                end
            v.rewardNum = rewardNum

                             
            if( v.playerName == g_lglobal:getAccount():getPlayer():getPlayerName() ) then
                isGarrison = true                
                cacheItem.myHero = v
                -- 英雄图标
                local heroIconImg = clscast(UIHelper:seekWidgetByName(item, "imgMyhero"), "LabelAtlas")
                local pGoods = DNDGoods:createPretendGoods(v.pretendId, v.heroStar, false)
                pGoods = clscast(pGoods, 'CCNode')
                pGoods:setTag(9998)
                heroIconImg:setOpacity(0)
                pGoods:setScale(0.5)
                heroIconImg:addNode(pGoods)
                _.setVisible(hasZhImg,true)
                -- 更换英雄
                replateBtn:setVisible(true)
                replateBtn:setTouchEnabled(true)
                replateBtn:addTouchEventListener(self:lOnChangeBtnTouch(v.pretendId))                  
            else
                table.insert(cacheItem.otherHeroes, v)
            end 
        end
         -- 战力
        local fightLab = clscast(UIHelper:seekWidgetByName(item, "nlbAllZhanli"), "LabelAtlas")
        fightLab:setStringValue(fight)
        viewHeroBtn:setTag(subMapInfo.id)
        if( #heroes == 0 ) then
            _.setVisible2(viewHeroBtn, false)
        else
             local node = _.getLabelAtlasByName(item, 'nlbRenshu1')
            _.setStringValue(node, #heroes)            
            _.setVisible2(viewHeroBtn, true)
        end

        if( isGarrison == false ) then
            _.setVisible2(zhushouContainer, true)
            if #heroes >= 3 then
                -- 队伍已经满不能驻守
                zhushouBtn:setBright(false)
                zhushouBtn:setTouchEnabled(false)
            else
                zhushouBtn:setBright(true)
                zhushouBtn:setTouchEnabled(true)
            end
        end

    else 
        _.setVisible2(viewHeroBtn, false)
        _.setVisible2(zhushouContainer, true)
        zhushouBtn:setBright(true)
        zhushouBtn:setTouchEnabled(true)
    end
    
    return cacheItem
end

-- 根据mapid获取对应索引位置
function LSceneGuildWarGarrison:lGetBufIndexByMapId(mapId)
    local index = -1
    if self.pBufCache == nil then
        return -1
    end

    for k, v in pairs(self.pBufCache.tMapId) do
        if v == mapId then
            index = k
            break
        end
    end

    return index
end

-- 根据网络返回索引获取驻守英雄信息
function LSceneGuildWarGarrison:lGetBufHerooByIndex(index)
    local tHeroList = { }
    if self.pBufCache == nil then
        return tHeroList
    end
    -- 获取英雄索引
    local curHeroIndex = 0
    -- 英雄个数
    local heroCount = self.pBufCache.tPretendNum[index]

    for k, v in pairs(self.pBufCache.tPretendNum) do
        if k < index then
            curHeroIndex = curHeroIndex + v
        else
            break
        end
    end

    if curHeroIndex == 0 then
        if heroCount > 0 then
            curHeroIndex = 1
        else
            return tHeroList
        end
    else
        curHeroIndex = curHeroIndex + 1
    end

    for i = 1, heroCount do
        local newHeroIndex = curHeroIndex +(i - 1)

        local tHeroInfo = { }
        tHeroInfo.pretendId = self.pBufCache.tPretendId[newHeroIndex]
        tHeroInfo.playerName = self.pBufCache.tPlayerName[newHeroIndex]
        tHeroInfo.heroLevel = self.pBufCache.tHeroLevel[newHeroIndex]
        tHeroInfo.heroFighting = self.pBufCache.tFighting[newHeroIndex]
        tHeroInfo.heroStar = self.pBufCache.tHeroStar[newHeroIndex]
        table.insert(tHeroList, tHeroInfo)

    end

    return tHeroList
end

function LSceneGuildWarGarrison:lOnExit()
    cclog("lOnExit LSceneGuildWarGarrison")
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule)
    end

    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end

    if self.pBufCache ~= nil then
        CC_SAFE_RELEASE(self.pBufCache)
    end

    self:removeNetEventListener(MAIN_GUILD, GUILD_GetGuildZhuShouList)
end

--驻守、取消、切换驻守英雄回调
function LSceneGuildWarGarrison:lAddGarrisonHero(mapId, tHeros)
    cclog("----------------------------------------------------lAddGarrisonHero")
    local item = nil
    for k, v in pairs( self.arrMapItems ) do
        if(v.subMapId == mapId ) then
            item = v
            break
        end
    end
    if( item == nil ) then return end
    local me = self
    local hero = nil
    local otherHeroes = {}
    local heroCount = #tHeros
    local el = item.el             
    local hasZhImg = clscast(UIHelper:seekWidgetByName(item.el, "imgYizhushou"), "ImageView")   -- 已驻守
    local fightLab = clscast(UIHelper:seekWidgetByName(item.el, "nlbAllZhanli"), "LabelAtlas")  -- 战力
    local zhushouContainer = _.getPanelByName(item.el, 'PanelZhuShou')  --驻守面板与驻守按钮
    local zhushouBtn = _.getButtonByName(item.el, "btnZhushou")
    local viewHeroBtn = _.getButtonByName(item.el, 'btnChakan')
    local garrison = function(tHero) --驻守
        me.Efficiency =  me.Efficiency + tHero.rewardNum
        _.setText( me._EfficiencyLabel, me.Efficiency)
            
        -- 战力
        local fight = fightLab:getStringValue()
        fight = tonumber(fight) + tHero.heroFighting
        fightLab:setStringValue(fight)

        local node = _.getLabelAtlasByName(el, 'nlbRenshu1')
        _.setStringValue(node, heroCount)
        for i = 1, 3 do
            local icon = _.getImageViewByName(el, 'imgHero1_' .. i)
            if( i <= heroCount ) then
                _.setVisible(icon, true)
            else
                _.setVisible(icon, false)
            end
        end
        _.setVisible2(viewHeroBtn, true)
        viewHeroBtn:setTouchEnabled( true )        
        me.pBufCache.iZhuShouNum = me.pBufCache.iZhuShouNum + 1
        local str = string.format('%d/%d',me.pBufCache.iZhuShouNum, g_lglobal.tConfig.iMyGarrisonNum)
        _.setText( me._pGarrisonNumLabel,str )
        item.myHero = tHero
    end      
    local cancelGarrison = function() --取消驻守
        local rewardNum = item.myHero.rewardNum
        me.Efficiency =  me.Efficiency - rewardNum
        _.setText( me._EfficiencyLabel, me.Efficiency)
        local percent = math.floor(me.iMyRewardNum / ( me.Efficiency*g_lglobal.tConfig.guild_garrison_max)  * 100)
        percent = percent > 100 and 100 or percent
        me._pPrizesProcess:setPercent(percent)
        hasZhImg:setVisible(false)
        _.setVisible2(zhushouContainer ,true)        
        zhushouBtn:setTouchEnabled(true)
        -- 更换英雄按钮
        local replateBtn = clscast(UIHelper:seekWidgetByName(hasZhImg, "btnHuan"), "Button")
        replateBtn:setVisible(false)
        replateBtn:setTouchEnabled( false )        
        local fight = fightLab:getStringValue()
        fight = tonumber(fight) - item.myHero.heroFighting
        fightLab:setStringValue(fight)

        local node = _.getLabelAtlasByName(item.el, 'nlbRenshu1')
        local num = node:getStringValue()
        _.setStringValue(node, heroCount)
        for i = 1, 3 do
            local icon = _.getImageViewByName(item.el, 'imgHero1_' .. i)
            if( i <= heroCount ) then
                _.setVisible(icon, true)
            else
                _.setVisible(icon, false)
            end
        end
        if(heroCount <= 0) then
            viewHeroBtn:setVisible(false)
            viewHeroBtn:setTouchEnabled( false )        
        end

        if(item.myHero ~= nil ) then
            local pretendId = item.myHero.pretendId
            item.myHero = nil
        
            local index = _.indexOf(me.pBufCache.tMyPPretendId,  pretendId)
            if( index > 0 ) then
                table.remove(me.pBufCache.tMyPPretendId, index)
            end
        end
        me.pBufCache.iZhuShouNum = me.pBufCache.iZhuShouNum - 1
        local str = string.format('%d/%d',me.pBufCache.iZhuShouNum, g_lglobal.tConfig.iMyGarrisonNum)
        _.setText( me._pGarrisonNumLabel,str )
        
    end    
    local replaceGarrison = function(tHero) --更换驻守英雄
        local oldRewardNum = item.myHero.rewardNum
        me.Efficiency =  me.Efficiency - oldRewardNum + tHero.rewardNum
        _.setText( me._EfficiencyLabel, me.Efficiency)
            
            -- 战力
        local fight = fightLab:getStringValue()
        fight = tonumber(fight) - item.myHero.heroFighting + tHero.heroFighting
        fightLab:setStringValue(fight)
        local index = _.indexOf(me.pBufCache.tMyPPretendId,  item.myHero.pretendId)
        if( index > 0 ) then
            table.remove(me.pBufCache.tMyPPretendId, index)
        end
    end

    for i = 1, heroCount do
        local dressInfo = g_lglobal:getMyDressByItemId(tHeros[i].pretendId)
        if dressInfo ~= nil then
            -- 获取驻守奖励
            local tReward = g_lglobal.lGetGuildWarRewardByMapId(self.iMapId, dressInfo.star, dressInfo.level)
            local rewardNum = 0
            if tReward ~= nil then
                rewardNum = rewardNum + math.floor(tReward.item_num1 *(60 / tReward.round_time))
            end
            tHeros[i].rewardNum = rewardNum
        end
        if(tHeros[i].playerName == g_lglobal:getAccount():getPlayer():getPlayerName()) then
            hero = tHeros[i]
        else 
            table.insert(otherHeroes, tHeros[i])
        end        
    end

    if(  hero ~= nil ) then         
        local replateBtn = clscast(UIHelper:seekWidgetByName(hasZhImg, "btnHuan"), "Button")
        hasZhImg:setVisible(true)
        _.setVisible2(zhushouContainer ,false)        
        zhushouBtn:setTouchEnabled(false)
        replateBtn:setVisible(true)
        replateBtn:setTouchEnabled(true)
        replateBtn:addTouchEventListener(self:lOnChangeBtnTouch(hero))        
        
        local heroIconImg = clscast(UIHelper:seekWidgetByName(hasZhImg, "imgMyhero"), "LabelAtlas")     -- 英雄图标
        local pGoods = DNDGoods:createPretendGoods(hero.pretendId, hero.heroStar, false)
        heroIconImg:removeNodeByTag(9998)
        pGoods = clscast(pGoods, 'CCNode')
        pGoods:setTag(9998)
        heroIconImg:setOpacity(0)
        pGoods:setScale(0.5)
        heroIconImg:addNode(pGoods)
        
        local replateBtn = clscast(UIHelper:seekWidgetByName(hasZhImg, "btnHuan"), "Button")-- 更换英雄按钮
        replateBtn:setVisible(true)
        replateBtn:setTouchEnabled(true)
        replateBtn:addTouchEventListener(self:lOnChangeBtnTouch(hero.pretendId))
        local rewardNum = 0  
       
        if(item.myHero == nil ) then    --驻守
            garrison(hero)
        else    --更换
            replaceGarrison(hero)
        end        
        table.insert(self.pBufCache.tMyPPretendId, hero.pretendId)
        item.myHero = hero
        local percent = math.floor(self.iMyRewardNum / ( self.Efficiency*g_lglobal.tConfig.guild_garrison_max)  * 100)
        percent = percent > 100 and 100 or percent
        self._pPrizesProcess:setPercent(percent)
    else
        cancelGarrison()  --取消驻守
    end

    item.otherHeroes = otherHeroes

    local pSysMsg = g_lglobal:getSysMsg()
    pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
    local params = pSysMsg:getParamsTpl()
    local count, pretendIds = self:lGetMyZhuShouNum()
    params.iParamA = self.iMapId    -- 战斗地图id    
    params.iParamB =count           -- 我的驻守的总人数    
    params.iParamC= self:lGetAllPlayerHeroCount() -- 所有驻守总人数    
    params.sParamG = table.concat(pretendIds, ',')-- 当前子地图驻守英雄id 
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_GUILDWARCHANGEHERO, params)
end

--切换页面
function LSceneGuildWarGarrison:lonPageViewChange()
    return function(pSend, iType)
            if (iType ~= PAGEVIEW_EVENT_TURNING) then return end
            self:lRefreshPageView()
        end
end

function  LSceneGuildWarGarrison:lonChangePageBtnTouch()
    return function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return end
            local tag = clscast(pSend, 'Button'):getTag()
            local curPageIndex = self._pPageView:getCurPageIndex()
            local pageMax = self.iPageCount-1
            if( tag > 0) then
                curPageIndex = curPageIndex+1
                curPageIndex = curPageIndex > pageMax and pageMax or curPageIndex
                self._pPageView:moveToPage(curPageIndex)
            else
                curPageIndex = curPageIndex-1
                curPageIndex = curPageIndex < 0 and 0 or curPageIndex
                self._pPageView:moveToPage(curPageIndex)
            end
    end
end

--刷新PAGEVIEW
function LSceneGuildWarGarrison:lRefreshPageView()
    local curPageIndex = self._pPageView:getCurPageIndex()
    _.setVisible({self._pPageNextBtn,self._pPagePrevBtn}, true )
    if( curPageIndex == 0 ) then
        _.setTouchEnabled(self._pPageNextBtn, true )
        _.setTouchEnabled(self._pPagePrevBtn, false )
    elseif(curPageIndex == self.iPageCount-1) then
        _.setTouchEnabled(self._pPageNextBtn, false )
        _.setTouchEnabled(self._pPagePrevBtn, true )
    else
        _.setTouchEnabled({self._pPageNextBtn,self._pPagePrevBtn}, true )
    end
end

--查看驻守英雄列表
function LSceneGuildWarGarrison:lOnViewHeroBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
             local tag = clscast(pSender, 'Button'):getTag()
             local item = nil
             for k,v in pairs( self.arrMapItems ) do
                if( tag == v.subMapId ) then
                    item = v
                    break
                end
             end
            local data = { }
            -- 这个MapId不是章节的 列：1-3章
            data.iMapId = tag
            data.tHeroId = {}
            data.tHeroLevel = {}
            data.tHeroFighting = {}
            data.tHeroStar = {}
            data.tPlayerName = { }
            data.prizeId = self.iCurRewardItemId
            data.effA = 0   --总产出效率
            data.effB = 0   --我自己的产出效率
            data.myPrizesCount = self.iMyRewardNum
            data.mode = 1
            data.iAllPrizesCount =  self.pBufCache.iAllPrizesCount

            for k,v in pairs( item.otherHeroes )do
                table.insert(data.tHeroId ,         v.pretendId     )
                table.insert(data.tHeroLevel ,      v.heroLevel)
                table.insert(data.tHeroFighting ,   v.heroFighting)
                table.insert(data.tHeroStar,        v.heroStar)
                table.insert(data.tPlayerName,      v.playerName)
                data.effA = data.effA + v.rewardNum
            end
            if( item.myHero ~= nil ) then
                table.insert(data.tHeroId ,         item.myHero.pretendId     )
                table.insert(data.tHeroLevel ,      item.myHero.heroLevel)
                table.insert(data.tHeroFighting ,   item.myHero.heroFighting)
                table.insert(data.tHeroStar,        item.myHero.heroStar  )
                table.insert(data.tPlayerName,      item.myHero.playerName    )
                data.effA = data.effA + item.myHero.rewardNum
                data.effB =  item.myHero.rewardNum
            end
            LLayerChekMapInfo:lCheMapInfo(data)
        end
    end
end

--更换按钮回调
function LSceneGuildWarGarrison:lOnChangeBtnTouch( pretendId )
    return function(pSender, eventType)
            if (eventType == TOUCH_EVENT_ENDED) then
                local mapId = clscast(pSender, 'Button'):getTag()

                local pLayer = LSceneGuildWarSendHero.new()
                pLayer:lSetMapId(mapId)
                pLayer:lSetBattleMapId(self.iMapId)
                pLayer:lSetGarrisonLayer(self)
                pLayer:lSetOldHero(pretendId)
                clscast(self, "CCNode"):addChild(clscast(pLayer, "CCNode"), 9999)
            end
        end
end
--驻守按钮回调
function LSceneGuildWarGarrison:lOnGarrisonBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local mapId = clscast(pSender, 'Button'):getTag()
            local  iZhuShouNum = self:lGetMyZhuShouNum()
            if iZhuShouNum >= g_lglobal.tConfig.iMyGarrisonNum then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_GUILDWAR_GARRISON_MAX_TIP"))
                return
            end

            local pLayer = LSceneGuildWarSendHero.new()
            pLayer:lSetMapId(mapId)
            pLayer:lSetBattleMapId(self.iMapId)
            pLayer:lSetGarrisonLayer(self)
            clscast(self, "CCNode"):addChild(clscast(pLayer, "CCNode"), 9999)
        end
    end
end

--获取我驻守英雄个数
function LSceneGuildWarGarrison:lGetMyZhuShouNum()
    local count = 0
    local pretendIds = {}
    local arrMapItems = self.arrMapItems 
    for k,v in pairs( arrMapItems ) do
        if(  v.myHero ~= nil ) then 
            count = count + 1
            table.insert( pretendIds,v.myHero.pretendId)
        end 
    end
    return count,pretendIds

end

--获取驻守英雄的总个数
function LSceneGuildWarGarrison:lGetAllPlayerHeroCount()
    local count = 0
    for k,v in pairs( self.arrMapItems )do
        count = count + #v.otherHeroes
        if(  v.myHero ~= nil ) then 
            count = count + 1
        end 
    end
    return count
end
-- 返回按钮
function LSceneGuildWarGarrison:lOnBtnClose()
    return  function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
        end
    end
end

-- 获取奖励
function LSceneGuildWarGarrison:lOnGetRewardClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if self.iMyRewardNum > 0 then
                local curSelect = clscast(pSender, 'Button')
                curSelect:setTouchEnabled(false)
                curSelect:setBright(false)

                local pSendData = LNetGetGuildBattleReward.new()
                pSendData.bRewardType = 0
                pSendData.iMapId = self.iMapId
                lSend(pSendData, self, false)
                self:lAutoGetReward()
            end
        end
    end
end
-- 自动领奖
function LSceneGuildWarGarrison:lAutoGetReward()

    if self.iMyRewardNum <= 0 then
        return
    end
    -- 领奖窗口
    local layerDraw = LLayerSignInDraw:new()
    layerDraw:lDrawOKShow(self, 0, false, { self.iMyRewardNum }, { self.iCurRewardItemId })

    self.iMyRewardNum = 0
    -- 累计奖励
    local rewardNumLab = clscast(self.pUILayer:getWidgetByName("nlbAllGold"), 'Label')
    rewardNumLab:setText(self.iMyRewardNum)

    -- 禁止领奖按钮
    local btnGetReward = self.pUILayer:getWidgetByName("btnLingqu")
    btnGetReward:setTouchEnabled(false)
    btnGetReward:setBright(false)
    self._pPrizesProcess:setPercent(0)
    -- 派发领奖事件
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_GARRISON_GET_REWARD, nil)

end

--获取已经驻守英雄的外装ID
function LSceneGuildWarGarrison:lGetAddedHeros()   
    local pretendIds = { };
    if self.pBufCache ~= nil then
        pretendIds = self.pBufCache.tMyPPretendId;
    end
    return pretendIds
end

--更新物品数量
function LSceneGuildWarGarrison:lRefMyGoodsNum()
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
    end
end

LSceneList[g_lglobal.tSceneId.SCENEID_LUA_GUILDWAR_GARRISON] = LSceneGuildWarGarrison
-- endregion
