--region LDNDLayerHeroStar.lua
--Author : wm
--Date   : 2015/10/28
--英雄升星预览
LDNDLayerHeroStar = class("LDNDLayerHeroStar", function()
    return DNDScene:create()
end )
LSceneList[g_lglobal.tSceneId.SCENEID_LUA_HEROSTAR] = LDNDLayerHeroStar
function LDNDLayerHeroStar:lInit()
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_wai_herostar.json")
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

function LDNDLayerHeroStar:lOnEnter()
    _.bindEvent(self._pBtnClose, self:lOnCloseBtnTouch() )
    local params = g_lglobal:getGotoSceneParams()
    if (params ~= nil) then
        self.iDressId = params.paramA
    end
    if( self.iDressId ~= nil ) then
        self:lInitUi()
    end
    local pImg9 = self._pUILayer:getWidgetByName('imgDi')
    local ainmation = DNDAnimation:create(clscast(pImg9, 'CCNode'))
    ainmation:easebackout()
    self.animation = ainmation
    self.animation:retain()
    
end

function LDNDLayerHeroStar:lOnExit()
    if( self.animation ~= nil ) then
        self.animation:autorelease()
    end
end

function LDNDLayerHeroStar:lOnNetRecv(buf)
end

--关闭按钮回调
function LDNDLayerHeroStar:lOnCloseBtnTouch()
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
function LDNDLayerHeroStar:close()
    return function( )
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end

function LDNDLayerHeroStar:scheduleOnce(node, callback, delay)
    local arr = CCArray:create()
    local delay = CCDelayTime:create(delay)
    local callfunc = CCCallFunc:create(callback)
    arr:addObject(delay)
    arr:addObject(callfunc)
    local sequence = CCSequence:create(arr)
    clscast(node, "CCNode"):runAction(sequence)
    return action
end

function LDNDLayerHeroStar:lInitUi()
    local pecentElA = _.getLabelAtlasByName( self._pLayer, 'txt_ZLpecent01')
    local pecentElB = _.getLabelAtlasByName( self._pLayer, 'txt_ZLpecent02')
    local pecentElC = _.getLabelAtlasByName( self._pLayer, 'txt_ZLpecent03')
    local pecentElD = _.getLabelAtlasByName( self._pLayer, 'txt_ZLpecent04')
    local pecentElE = _.getLabelAtlasByName( self._pLayer, 'txt_ZLpecent05')
--    local skillA    = _.getImageViewByName( self._pLayer, 'imgSkillA')
--    local skillB    = _.getImageViewByName( self._pLayer, 'imgSkillB')
--    local equiA     = _.getImageViewByName( self._pLayer, 'imgEquiA')
--    local equiB     = _.getImageViewByName( self._pLayer, 'imgEquiB')
--    local soulA     = _.getImageViewByName( self._pLayer, 'imgSoulA')
--    local soulB     = _.getImageViewByName( self._pLayer, 'imgSoulB')

--    local dressInfo = g_lglobal:getMyDressByItemId( self.iDressId )
--    local goodsInfo = g_lglobal:getOriginalGoodsById( self.iDressId )
--    local skillInfo = g_lglobal:getSkillById(goodsInfo.addition_skill_id)
--    local equipment =  g_lglobal:getPretendEquipmentDataByPretendId(self.iDressId)

--    local imgIcon = CCSprite:create(string.format("%simgBDJNkuang2.png", DEF_SYSTEM_HUD_PATH))
--    local pSkillIcon = DNDSkillIcon:create(skillInfo.id, dressInfo.level, true)
--    clscast(pSkillIcon,'DNDSkillIcon'):hideSkillBorder( true )
--    _.addNode( skillA, clscast(imgIcon,'CCNode'))
--    _.addNode( skillA, clscast(pSkillIcon,'CCNode'))

--     imgIcon = CCSprite:create(string.format("%simgBDJNkuang2.png", DEF_SYSTEM_HUD_PATH))
--     pSkillIcon = DNDSkillIcon:create(skillInfo.id, dressInfo.level, true)
--     clscast(pSkillIcon,'DNDSkillIcon'):hideSkillBorder( true )
--    _.addNode( skillB, clscast(imgIcon,'CCNode'))
--    _.addNode( skillB, clscast(pSkillIcon,'CCNode'))

--    local equiGoodsA = DNDGoods:create(equipment.itemAId, true)
--    local equiGoodsB = DNDGoods:create(equipment.itemBId, true)
--     _.addNode( equiA, clscast(equiGoodsA,'CCNode'))
--     _.addNode( equiB, clscast(equiGoodsB,'CCNode'))
    local goodsInfo = g_lglobal:getOriginalGoodsById( self.iDressId )
     for i = 1, 5 do
        local starInfo = g_lglobal:getUpdateStarData( i, goodsInfo.quality )
        if( starInfo ~= nil ) then
            local node = _.getLabelBMFontByName( self._pLayer, 'txt_ZLpecent0'..i)
            _.setText( node, math.floor(starInfo.hp* 0.01)  )
        end
     end

    local pDNDAccount = g_lglobal:getAccount()
    local pSelfInfo = pDNDAccount:getPlayer()
    local info = pDNDAccount:getBuildHeroInfo()
    info.accessories:clear()
    info.accessories:push_back(pSelfInfo:getSuitHead())
    info.accessories:push_back(pSelfInfo:getSuitFace())
    info.accessories:push_back(pSelfInfo:getSuitBody())
    info.accessories:push_back(pSelfInfo:getSuitWeapon())
    -- info.accessories:push_back(pSelfInfo:getSuitWing())
    info.accessories:push_back(self.iDressId)
    info.isWearPretend = true
    info.name = pSelfInfo:getPlayerName()
    info.mode = 1
    info.sex = pSelfInfo:getPlayerSex()
    info.role = pSelfInfo:getJobType()
    info.level = pSelfInfo:getPlayerCurLevel()
    --外装战魂
    info.pretendId = self.iDressId
    info.zizhiLevel = 0
    info.zhLevel = 1
    self.heroInfo = info
    self:scheduleOnce(self, self:buildHeroA(), 0.5)
    self:scheduleOnce(self, self:buildHeroB(), 1)
end

function LDNDLayerHeroStar:buildHeroA()
    return function()
        local hero = clscast(DNDHero:BuildHero(self.heroInfo), 'DNDHero')
        hero:setAnimation(DNDHero.DEF_STANDING)
        clscast(hero, 'DNDSprite'):playRepeat()
        clscast(hero, 'CCNode'):setScale(1)
        local container = _.getImageViewByName( self._pLayer,'imgHerostar01')
        if (container ~= nil ) then
            local placeholder = _.getImageViewByName(container, 'juesekongA')
            _.setVisible(placeholder, false)
            local pointEl = _.getImageViewByName(container, 'juese')
            local x, y = pointEl:getPosition()
            clscast(hero, 'CCNode'):setPosition(ccp(x,y-20))
            
            container:addNode(clscast(hero, 'CCNode'))
        end
    end
end
function LDNDLayerHeroStar:buildHeroB()
    return function()
        self.heroInfo.zizhiLevel= 3
        self.heroInfo.zhLevel = 16
        local hero = clscast(DNDHero:BuildHero(self.heroInfo), 'DNDHero')
        hero:setAnimation(DNDHero.DEF_STANDING)
        clscast(hero, 'DNDSprite'):playRepeat()
        clscast(hero, 'CCNode'):setScale(1)
        local container = _.getImageViewByName( self._pLayer,'imgHerostar05')
        if (container ~= nil ) then
            local placeholder = _.getImageViewByName(container, 'juesekongB')
            _.setVisible(placeholder, false)
            local pointEl = _.getImageViewByName(container, 'juese')
            local x, y = pointEl:getPosition()
            clscast(hero, 'CCNode'):setPosition(ccp(x,y-10))
            container:addNode(clscast(hero, 'CCNode'))
        end
    end
end
--endregion
