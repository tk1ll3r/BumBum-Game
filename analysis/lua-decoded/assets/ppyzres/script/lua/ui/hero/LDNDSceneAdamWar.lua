--region LDNDSceneAdamWar.lua
--Author : 战魂
--Date   : 2015/4/28
LDNDSceneAdamWar = class('LDNDSceneAdamWar', function()
    return DNDScene:create(999)
end )

local m = LDNDSceneAdamWar;

m.iPertendId = 0;

m.lpUILayer = nil;
m.pListView = nil;
m.pItemTemp = nil;  --列表item模板
m.pScrollTopBtn = nil;
m.pScrollBottomBtn = nil;
m.pBtnClose = nil;

function LDNDSceneAdamWar:lSetPertendId(pertendId)
    self.iPertendId = pertendId;
end

function LDNDSceneAdamWar:lInit()
--    if self.pUILayer ~= nil then
--        clscast(self, "CCNode"):removeFromParentAndCleanup(true);
--        return;
--    end

    self.tMsgUuid = {};
    local lpUILayer = TouchGroup:create();
    self.lpUILayer = lpUILayer;
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. 'UI_wai_zhanhun.json')
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else 
        return false
    end

    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)

    self.lpUILayer = lpUILayer

    self.pBtnClose = self.lpUILayer:getWidgetByName('btnClose')
--    if (pBtnClose ~= nil) then
--        local onCloseBtnTouch = self:lOnCloseBtnTouch();
--        clscast(pBtnClose, 'Button'):addTouchEventListener(onCloseBtnTouch)
--    end

    self.pListView = _.getListViewByName(lpLayer,'listviewShuxing')--列表

    --左右滑动按钮
    self.pScrollTopBtn = clscast(self.lpUILayer:getWidgetByName('btnShang'), 'Button');
    self.pScrollTopBtn:setVisible(false);
    self.pScrollTopBtn:setTouchEnabled(false);
    self.pScrollTopBtn:setTag(0);
--    self.pScrollTopBtn:addTouchEventListener(self:lOnScrollBtnClick());
    self.pScrollBottomBtn = clscast(self.lpUILayer:getWidgetByName('btnXia'), 'Button');
    self.pScrollBottomBtn:setVisible(false);
    self.pScrollBottomBtn:setTouchEnabled(false);
    self.pScrollBottomBtn:setTag(1);
--    self.pScrollBottomBtn:addTouchEventListener(self:lOnScrollBtnClick());

    -- 滑动触发事件
    local scroListView1 = function(pSend, iType)
        if (iType == SCROLLVIEW_EVENT_BOUNCE_TOP) then
            self.pScrollTopBtn:setVisible(false); 
            self.pScrollTopBtn:setTouchEnabled(false); 
            return;
        end
        if (iType == SCROLLVIEW_EVENT_BOUNCE_BOTTOM) then
            self.pScrollBottomBtn:setVisible(false); 
            self.pScrollBottomBtn:setTouchEnabled(false); 
            return;
        end
        local item = clscast(self.pListView:getInnerContainer(), 'CCNode');
        local posY = item:getPositionY();
        local scrollHeight = item:getSize().height - self.pListView:getSize().height;
        
        if scrollHeight <= 0 then
            return;
        end
        cclog("scrolistView Y:::" .. posY .. ", scrollHeight:::" .. scrollHeight);

        if (posY > -scrollHeight) then
            self.pScrollTopBtn:setVisible(true);
            self.pScrollTopBtn:setTouchEnabled(true);
        else
            self.pScrollTopBtn:setVisible(false);
            self.pScrollTopBtn:setTouchEnabled(false);
        end

        if (posY < 0) then
            self.pScrollBottomBtn:setVisible(true);
            self.pScrollBottomBtn:setTouchEnabled(true);
        else

            self.pScrollBottomBtn:setVisible(false);
            self.pScrollBottomBtn:setTouchEnabled(false);
        end

    end
    self.pListView:addEventListenerScrollView(scroListView1);

    self.pItemTemp = _.getImageViewByName(lpLayer,'imgShuxing')--列表
    self.pItemTemp:setVisible(false);


    return false
end

--滑动按钮点击回调
function LDNDSceneAdamWar:lOnScrollBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local curSelect = clscast(pSender, 'Button');
            local btnType = curSelect:getTag();

            local item = clscast(self.pListView:getInnerContainer(), 'CCNode');
            local posY = item:getPositionY();
            local scrollHeight = item:getSize().height - self.pListView:getSize().height;

            local curPercent = 0;

            --单页占的百分比
            local pagePercent = (self.pListView:getSize().height / item:getSize().height) * 100;

            if posY < 0 then
                curPercent = (math.abs(posY) / (scrollHeight)) * 100;
            else
                curPercent = 0;
            end
            
            --判断是上还是下
            if btnType == 0 then
                curPercent = curPercent - pagePercent;
            else
                curPercent = curPercent + pagePercent;
            end

            if curPercent < 0 then
                curPercent = 0;
            end
            if curPercent > 100 then
                curPercent = 100;
            end


            clscast(self.pListView, 'ListView'):scrollToPercentVertical(curPercent, 0.2, false);
        end
    end
end

--关闭按钮点击
function LDNDSceneAdamWar:lOnCloseBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if( self.animation ) then
                self.animation:hide()
            end
            self:scheduleOnce(self, self:close(), 0.1)
        end
    end
end

function LDNDSceneAdamWar:scheduleOnce(node, callback, delay)
    local arr = CCArray:create()
    local delay = CCDelayTime:create(delay)
    local callfunc = CCCallFunc:create(callback)
    arr:addObject(delay)
    arr:addObject(callfunc)
    local sequence = CCSequence:create(arr)
    clscast(node, "CCNode"):runAction(sequence)
    return action
end

--删除自己
function LDNDSceneAdamWar:close()
    return function( )
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end


--初始化列表
function LDNDSceneAdamWar:lInitList()
    if self.pListView == nil then
        return;
    end

    local pertendId = self.iPertendId;

--    getEquipmentAttrInfo2
--    getOriginalGoodsById
    local tQualInfo = {}; --战魂所有等级
    for i=2, 100 do
        local zhInfo = g_lglobal:getZhInfoByPretnedIdAndLevel(pertendId, i);
        if zhInfo == nil then
            break;
        end

        tQualInfo[i - 1] = zhInfo;
    end

    local zhLevel = g_lglobal:getDressZhLevel(pertendId);

    --读取列表
    for i = 1, #tQualInfo do
        local tipStr = g_lglobal:lGetAdamWarDescByIdAndLevel(tQualInfo[i].iPretendId, tQualInfo[i].iLevel);
        local item = clscast(self.pItemTemp:clone(), 'ImageView');
        item:setVisible(true);

        --描述
        local attrDesc = _.getLabelByName(item, 'LabelZHVal');
        attrDesc:setText(tipStr);
        --等级(显示等级减1)
        local levelLab = _.getLabelAtlasByName(item, 'nlbZHlv');
        levelLab:setStringValue(tQualInfo[i].iLevel - 1);
        local levelJaImg = _.getImageViewByName(item, 'imgJia');

        if tQualInfo[i].iLevel > zhLevel then
            item:setColor(ccc3(153, 145, 140));
            item:setOpacity(128);
            attrDesc:setColor(ccc3(130, 129, 103));
            attrDesc:setOpacity(128);
            levelLab:setOpacity(128);
            levelJaImg:setOpacity(128);
        end

        self.pListView:pushBackCustomItem(item);

    end

--    --获取列表
--    for i = 0, 10 do
--        local item = clscast(self.pItemTemp:clone(), 'ImageView');
--        item:setVisible(true);

--        if i > 5 then
--            item:setColor(ccc3(122, 96, 67));
--            item:setOpacity(128);
--        end
--        self.pListView:pushBackCustomItem(item);
--    end



    self.pListView:refreshView();

    local item = clscast(self.pListView:getInnerContainer(), 'CCNode');
    local posY = item:getPositionY();
    local scrollHeight = item:getSize().height - self.pListView:getSize().height;
    if (posY > -scrollHeight) then
        self.pScrollTopBtn:setVisible(false);
        self.pScrollTopBtn:setTouchEnabled(false);
    end

    --加载战魂动画
    local loadAniCallBack = function()
        self:lOLoadAdamWarAni();
    end

    local pDelayTime = CCDelayTime:create(1);
    local pCallFunc = CCCallFunc:create(loadAniCallBack);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);

    

end

--加载战魂动画
function LDNDSceneAdamWar:lOLoadAdamWarAni()

    local pertendId = self.iPertendId;

    local adamWarAni1 = clscast(self.lpUILayer:getWidgetByName('imgZhAni1'), 'ImageView');
    adamWarAni1:setOpacity(0);
    adamWarAni1:removeAllChildren();
    local adamWarAni2 = clscast(self.lpUILayer:getWidgetByName('imgZhAni2'), 'ImageView');
    adamWarAni2:setOpacity(0);
    adamWarAni2:removeAllChildren();
    local adamWarAni3 = clscast(self.lpUILayer:getWidgetByName('imgZhAni3'), 'ImageView');
    adamWarAni3:setOpacity(0);
    adamWarAni3:removeAllChildren();

    local pDNDAccount = g_lglobal:getAccount()
    local pSelfInfo = pDNDAccount:getPlayer()
    local info = pDNDAccount:getBuildHeroInfo()
    info.accessories:clear()
    info.accessories:push_back(pSelfInfo:getSuitHead())
    info.accessories:push_back(pSelfInfo:getSuitFace())
    info.accessories:push_back(pSelfInfo:getSuitBody())
    info.accessories:push_back(pSelfInfo:getSuitWeapon())
    -- info.accessories:push_back(pSelfInfo:getSuitWing())
    info.accessories:push_back(pertendId)
    info.isWearPretend = true
    info.name = pSelfInfo:getPlayerName()
    info.mode = 1
    info.sex = pSelfInfo:getPlayerSex()
    info.role = pSelfInfo:getJobType()
    info.level = pSelfInfo:getPlayerCurLevel()
    --外装战魂
    info.pretendId = pertendId;
    info.zhLevel = 6;
    local heroAni1 = clscast(DNDHero:BuildHero(info), 'DNDHero')
    clscast(heroAni1, 'CCNode'):setScale(0.9)
    clscast(heroAni1, 'CCNode'):setPositionY(25)
    heroAni1:setAnimation(DNDHero.DEF_STANDING)
    clscast(heroAni1, 'DNDSprite'):playRepeat();

--    local updateAction = function()
--        self.m_heroAni:setAnimation(self.m_heroAni.DEF_STANDING);

--    end

--    clscast(self.m_heroAni, 'DNDSprite'):registerEndHandler(updateAction);

    --10阶动画
    info.zhLevel = 11;
    local heroAni2 = clscast(DNDHero:BuildHero(info), 'DNDHero')
    clscast(heroAni2, 'CCNode'):setScale(0.9)
    clscast(heroAni2, 'CCNode'):setPositionY(25)
    heroAni2:setAnimation(DNDHero.DEF_STANDING)
    clscast(heroAni2, 'DNDSprite'):playRepeat();

    --15阶动画
    info.zhLevel = 16;
    local heroAni3 = clscast(DNDHero:BuildHero(info), 'DNDHero')
    clscast(heroAni3, 'CCNode'):setScale(0.9)
    clscast(heroAni3, 'CCNode'):setPositionY(25)
    heroAni3:setAnimation(DNDHero.DEF_STANDING)
    clscast(heroAni3, 'DNDSprite'):playRepeat();

    adamWarAni1:addNode(clscast(heroAni1, 'CCNode'))
    adamWarAni2:addNode(clscast(heroAni2, 'CCNode'))
    adamWarAni3:addNode(clscast(heroAni3, 'CCNode'))
end

function LDNDSceneAdamWar:lOnExit()
    if( self.animation ~= nil ) then
        self.animation:autorelease()
    end
end

function LDNDSceneAdamWar:lOnEnter()

    self:lInit();

    _.bindEvent(self.pBtnClose, self:lOnCloseBtnTouch() );

    --打开动画
    local pImg9 = self.lpUILayer:getWidgetByName('Panel_2')
    local ainmation = DNDAnimation:create(clscast(pImg9, 'CCNode'))
    ainmation:easebackout()
    self.animation = ainmation
    self.animation:retain()

    --初始化列表
    self:lInitList();
end

function LDNDSceneAdamWar:lOnNetRecv(buf)

end

----------------------------UI回调--------------------------------


--LSceneList[g_lglobal.SCENEID_AdamWar] = LDNDSceneAdamWar
--endregion
