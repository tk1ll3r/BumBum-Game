--region LBattleElements.lua
--Author : sheng
--Date   : 2016/6/15
--战斗元素（地震、雷电、魔法球、时空裂痕、龙卷风）

LBattleElements = class("LBattleElements", function()
    return DNDScene:create()
end)

local m = LBattleElements
m.iType = -1
m.iRound = 1
-- 持续回合数
m.maxLastRound = 1
m.params = nil
m.centerPoint = nil
m.pHudLayer = nil
m.pGameLayer = nil
m.pBattleGlobal = nil
m.pScheduler = nil
m.completeCallback = nil
-- 随机坐标
m.tPos = {}
m.tMsgUuid = {}
m.bIsInit = false;

m.iSpringCount = 0
m.iSpringScheduler = -1
m.tThunderEffect = nil

m.tMagicBallEffect = nil
m.tTimespaceEffect = nil
m.tTornadoEffect = nil

-- 定义检测炮弹碰撞半径
m.BULLET_RADIUS = 30

m.TYPE_EARTH_QUAKE = 1      --地震
m.TYPE_THUNDER = 2          --雷电
m.TYPE_MAGIC_BALL = 3       --魔法球
m.TYPE_TIMESPACE_DOOR = 4   --时空门
m.TYPE_TORNADO_ANGLE = 5    --紫龙（斜45度攻击）
m.TYPE_TORNADO_SPLIT = 6    --金龙（随机散射炮弹）
m.TYPE_WIND = 7             --风力

-- 图标名称
m.tIconNames = {}
m.tIconNames[m.TYPE_EARTH_QUAKE] = "imgTT_dizhen.png"
m.tIconNames[m.TYPE_THUNDER] = "imgTT_shandian.png"
m.tIconNames[m.TYPE_MAGIC_BALL] = "imgTT_mofaqiu.png"
m.tIconNames[m.TYPE_TIMESPACE_DOOR] = "imgTT_men.png"
m.tIconNames[m.TYPE_TORNADO_ANGLE] = "imgTT_longjuan.png"
m.tIconNames[m.TYPE_TORNADO_SPLIT] = "imgTT_longjuan.png"
m.tIconNames[m.TYPE_WIND] = ""
-- 元素名称
m.tElementNames = {}
m.tElementNames[m.TYPE_EARTH_QUAKE] = "E_EARTH_QUAKE"
m.tElementNames[m.TYPE_THUNDER] = "E_THUNDER"
m.tElementNames[m.TYPE_MAGIC_BALL] = "E_MAGIC_BALL"
m.tElementNames[m.TYPE_TIMESPACE_DOOR] = "E_TIMESPACE_DOOR"
m.tElementNames[m.TYPE_TORNADO_ANGLE] = "E_TORNADO"
m.tElementNames[m.TYPE_TORNADO_SPLIT] = "E_TORNADO"
m.tElementNames[m.TYPE_WIND] = ""



function LBattleElements:lCreate(params, pHudLayer, completeCallback)
    
    --复制当前概率
    self.pBattleGlobal = g_lglobal:lGetBattleGlobal()
    self.tRandomTable = self.pBattleGlobal:lGetCloneBattleRandNum();
    self.iType = params.type
    self.params = params
    if self.iType == self.TYPE_EARTH_QUAKE then
        self.maxLastRound = 1;
    else    
        self.maxLastRound = params.param4;
    end
    self.pHudLayer = pHudLayer
    self.pGameLayer = pHudLayer:lGetGameLayer()
    self.pScheduler = CCDirector:sharedDirector():getScheduler()
    self.completeCallback = completeCallback
    local size = _.getContentSize(self.pGameLayer)
    self.centerPoint = ccp(size.width * 0.5, size.height * 0.5)

    self:lLoadPos()
    -- 显示触发特效
    self:lShowTriggerEffect()

    -- 监听事件
    local callback = function() self:lOnMsgNextRound() end
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_NEXT_ROUND, callback))
    
    _.addChild(self.pGameLayer, self)
end

function LBattleElements:lOnExit()
    -- 释放雷电特效
    self:lRemoveEffects(self.tThunderEffect)
    -- 释放魔法球特效
    self:lRemoveEffects(self.tMagicBallEffect)
    -- 释放时空门特效
    self:lRemoveEffects(self.tTimespaceEffect)
    -- 释放龙卷风特效
    self:lRemoveEffects(self.tTornadoEffect)

    self.pBattleGlobal:lRemoveBattleElements(self.iType)
    self:lSpringUnschedule()

    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = {}
end

function LBattleElements:lRemoveEffects(tEffect)
    if nil ~= tEffect then
        for k, v in pairs(tEffect) do
            
            if nil ~= clscast(v, 'CCNode'):getParent() then
                _.removeFromParentAndCleanup(v)
            end
            CC_SAFE_RELEASE(clscast(v, 'CCObject'))
        end
    end
end

function LBattleElements:lOnEnd()
    self.params.lastRound = 1
    self.pBattleGlobal:lRemoveBattleElements(self.iType)
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = {}
    _.removeFromParentAndCleanup(self)
end

-- 触发战斗元素
function LBattleElements:lInitElements()
    if self.bIsInit == true then
        return;
    end

    --cclog("LBattleElements:lInitElements type="..self.iType);

    self.bIsInit = true;
    if self.iType == self.TYPE_WIND then
        self:lOnWind()        
    elseif self.iType == self.TYPE_EARTH_QUAKE then
        self:lOnEarthQuake()
    elseif self.iType == self.TYPE_THUNDER then
        self:lOnThunder()
    elseif self.iType == self.TYPE_MAGIC_BALL then
        self:lOnMagicBall()
    elseif self.iType == self.TYPE_TIMESPACE_DOOR then
        self:lOnTimespaceDoor()
    elseif self.iType == self.TYPE_TORNADO_ANGLE or self.iType == self.TYPE_TORNADO_SPLIT then
        self:lOnTornado()
    end
end

-- 显示触发特效
function LBattleElements:lShowTriggerEffect()
    local name = self.tElementNames[self.iType]
    if nil == name or "" == name then
        self:lInitElements()
        return 
    end

    -- 元素图片文字
    local pBMFont = Label:create()
    pBMFont:setFontSize(20)
    pBMFont:setText(g_lglobal:getClientText(name))
    -- 图标
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_NORMAL_PATH .. "imgTTskill.plist")
    local pImgIcon = ImageView:create()
    pImgIcon:loadTexture(self.tIconNames[self.iType], UI_TEX_TYPE_PLIST)
    -- 初始化特效
    local pEffect = DNDSprite:create()
    -- 注册节点
    local pNodeTitle = CCNode:create()
    local pNodeIcon = CCNode:create()
    pEffect:registerCCBNodeObject("txtZi", pNodeTitle)
    pEffect:registerCCBNodeObject("imgIcon", pNodeIcon)
    -- 创建特效
    DNDUiHelper:createCCBEffect("ui_tt_item.ccbi", pEffect)
    -- 加入文字
    local pTxtNode = clscast(pNodeTitle:getUserObject(), 'CCNode')
    if nil ~= pTxtNode then 
        _.addChild(pTxtNode, pBMFont) 
    end
    -- 加入图标
    local pImgNode = clscast(pNodeIcon:getUserObject(), 'CCNode')
    if nil ~= pImgNode then
        _.addChild(pImgNode, pImgIcon)
    end

    -- 调整坐标，显示
    local pLayout = self.pHudLayer.pLayout
    local winSize = _.getContentSize(pLayout)
    pEffect:autoRemoveAnimation(true)
    _.setPosition(pEffect, ccp(winSize.width * 0.5, winSize.height * 0.5))
    _.addNode(pLayout, pEffect)

    local callback = function() self:lInitElements() end
    pEffect:registerEndHandler(callback)

    --3秒后必须触发初始化元素
    _.scheduleOnce(self, callback, 3);
end

-- 加载随机点坐标
function LBattleElements:lLoadPos()
    if "" == self.params.pos or "0" == self.params.pos then return end

    local path = UI_PATH_MAP .. self.params.pos .. ".json"
    local pLayout = clscast(GUIReader:shareReader():widgetFromJsonFile(path), 'Layout')

    if nil ~= pLayout then
        local count = pLayout:getChildrenCount()
        local pWidgets = pLayout:getChildren()
        local pWidget = nil

        for i = 0, count - 1 do
            pWidget = clscast(pWidgets:objectAtIndex(i), 'Widget')
            --保存位置坐标
            table.insert(self.tPos, _.getPosition2(pWidget))
        end
    end
end

function LBattleElements:lGetPos(iSeed)
    local len = #self.tPos
    local index = self.pBattleGlobal:lGetRandomInTable(self.tRandomTable, iSeed) % len
    if index <= 0 then index = 1 end
    local pos = self.tPos[index]
    -- 移除已取得的坐标
    table.remove(self.tPos, index)
    return pos
end

function LBattleElements:lGetFarPosNotIn(posArr, iSeed)
    local len = #self.tPos
    local index = self.pBattleGlobal:lGetRandomInTable(self.tRandomTable, iSeed) % len
    if index <= 0 then index = 1 end

    local pos = nil;
    for i = index, len do
        pos = self.tPos[index];
        if pos == nil then
            cclog("lGetFarPosNotIn pos is null, index="..index);
            --cclog(tostringex(self.tPos));
        end
        if pos ~= nil then
            for k, v in pairs(posArr) do
                local x = pos.x;
                if v.x < x + 400 and v.x > x - 400 then
                    pos = nil;
                    break;
                end
            end
        end
        if pos ~= nil then
            break; 
        end
    end

    if pos == nil and index >= 2 then
        for i = 1, index - 1 do
            pos = self.tPos[index];
            if pos ~= nil then
                for k, v in pairs(posArr) do
                    local x = pos.x;
                    if v.x < x + 400 and v.x > x - 400 then
                        pos = nil;
                        break;
                    end
                end
            end
            if pos ~= nil then
                break; 
            end
        end 
    end

    if pos == nil then
        pos = self.tPos[index];
    end

    -- 移除已取得的坐标
    table.remove(self.tPos, index)
    return pos
end

function LBattleElements:lGetPosBetweenOn(pTarget1, pTarget2)
    local targetPosX1, targetPosY1 = _.getPosition(pTarget1)
    local targetPosX2, targetPosY2 = _.getPosition(pTarget2)

    local pos = {x=0, y=0};
    --[[
    if targetPosX1 > targetPosX2 then
        pos.x = math.random(targetPosX2, targetPosX1);
    else
        pos.x = math.random(targetPosX1, targetPosX1);
    end
    --]]
    local r = 0;
    for i = 1, 100 do

       if pos.x > 0 and pos.y > 0 then
           break;
       end

       local rNum = self.pBattleGlobal:lGetRandomInTable(self.tRandomTable, i);
       if pos.x == 0 then
           r =  rNum % 2400; 
           if i > 10 then
                if i % 2 == 1 then
                    r = r + 4 * i;
                else
                    r = r - 4 * i;
                end
           end
           --cclog("lGetPosBetweenOn xr="..r);
           if targetPosX1 > targetPosX2 then--x1 stand right
                if r > targetPosX1 then
                    local fix = r - targetPosX1;
                    if fix > 100 and fix < 300 then
                        pos.x = targetPosX1 - fix;
                    end
                else
                    local fix = targetPosX1 - r;
                    if fix > 100 and fix < 300 then
                        pos.x = r;
                    end
                end
           else
                if r > targetPosX1 then --left
                    local fix = r - targetPosX1;
                    if fix > 100 and fix < 300 then
                        pos.x = r;
                    end
                else
                    local fix = targetPosX1 - r;
                    if fix > 100 and fix < 300 then
                        pos.x = targetPosX1 + fix;
                    end
                end
           end
       end

       if pos.y == 0 then
           r = rNum % 1600;

           if i > 10 then
                if i % 2 == 1 then
                    r = r + 4 * i;
                else
                    r = r - 4 * i;
                end
           end

           --cclog("lGetPosBetweenOn yr="..r);
           if targetPosY1 > 1600 then
                if r > targetPosY1 then
                    local fix = r - targetPosY1;
                    if fix > 100 and fix < 400 then
                        pos.y = targetPosY1 - fix;
                    end
                else
                    local fix = targetPosY1 - r;
                    if fix > 100 and fix < 400 then
                        pos.y = r;
                    end 
                end
           else
               if r > targetPosY1 then
                    local fix = r - targetPosY1;
                    if fix > 100 and fix < 400 then
                        pos.y = targetPosY1 + fix;
                    end
                else
                    local fix = targetPosY1 - r;
                    if fix > 100 and fix < 400 then
                        pos.y = targetPosY1 + fix;
                    end 
                end 
           end
       end
    end

    if pos.x == 0 then
        if targetPosX1 > targetPosX2 then--x1 stand right
            pos.x = targetPosX1 - 200;
        else
            pos.x = targetPosX1 + 200;
        end
    end

    if pos.y == 0 then
        targetPosY1 = targetPosY1 + 100; 
    end

    --cclog("between pos.x"..pos.x.." y"..pos.y .." x1="..targetPosX1.." y1="..targetPosY1.." x2="..targetPosX2.." y2="..targetPosY2);
    
    return ccp(pos.x, pos.y);
end

function LBattleElements:lGetPosNearBy(pTarget)
    local targetPosX, targetPosY = _.getPosition(pTarget)
    local dis = 99999
    local index = 1

    for k, v in pairs(self.tPos) do
        local d = _.getDistance(v.x, v.y, targetPosX, targetPosY)
        if dis > d then
            dis = d
            index = k
        end
    end

    local pos = self.tPos[index]
    -- 移除已取得的坐标
    table.remove(self.tPos, index)

    return pos
end

function LBattleElements:lOnEffectAttack(pEffect, hurtRate, isUseHitLayer)
    if nil == pEffect or hurtRate <= 0 then return end
    -- 获取英雄
    local heroList = self.pBattleGlobal:getHeroList()
    local pChara = nil
    local lenAll = heroList:count()

    local pHitNode = nil;
    --[[
    if nil ~= isUseHitLayer then
        local pGetHitLayer = CCNode:create()
        pEffect:registerCCBNodeObject("hit_layer", pGetHitLayer)
        pHitNode = pGetHitLayer:getUserObject()
        if nil == pHitNode then
            cclog("null---------------------------");
        end
    end
    --]]

    for i = 0, lenAll - 1 do
        pChara = clscast(heroList:objectAtIndex(i), 'DNDCharacter')

        if self.pBattleGlobal:lCanBeAttack(pChara) then 
            local rs = false;
            if pHitNode ~= nil then 
                rs = self.pBattleGlobal:lCheckCollisionNode(pChara, pHitNode);
            else
                rs = self.pBattleGlobal:lCheckCollisionEffect(pChara, pEffect);
            end
            if true == rs then
                --pChara:beShootedAfterCalcHurt(pChara, hurt, -1, nil)
                local hurt = pChara:getMaxHP() * hurtRate * 0.0001
                pChara:sendSkillHurt(pChara:getPlayerId(), hurt, DNDNumberAni.E_HURT_SPLIT)
            end
        end
    end
end

-- 炮弹分裂
-- b2Vec2 startPos
-- b2Vec2 speed
function LBattleElements:lSplitBullet(pBulletChara, pSkillParams, startPos, speed, splitNum, heigtRandom)
    local startPosX, startPosY = startPos.x, startPos.y
    local power = _.getLength(speed)
    local b2v = b2Vec2(0, 0)
    local bTran, spLen, sp
    local angle = 16
    if nil == heigtRandom then heigtRandom = 0 end

    if speed.x > 0 then
        bTran = b2Math.b2Transform(b2v, _.degreesToRadians(-angle * splitNum * 0.5))
        speed = b2Math.b2MulByTransform(bTran, speed)
        bTran.Set(b2v, _.degreesToRadians(angle))
    else
        bTran = b2Math.b2Transform(b2v, _.degreesToRadians(angle * splitNum * 0.5))
        speed = b2Math.b2MulByTransform(bTran, speed)
        bTran.Set(b2v, _.degreesToRadians(-angle))
    end

    local pNewBullet = nil
    local explodeRadius = pBulletChara:getExplodeRadius()
    local iBattleId = pBulletChara:getBattleId()
    local tmpPos = nil
    local isQuakeScreen = false
    local isBigSkill = false

    if nil ~= pSkillParams then 
        if nil ~= pSkillParams.isQuakeScreen then
            isQuakeScreen = pSkillParams.isQuakeScreen
        end

        if nil ~= pSkillParams.isBigSkill then
            isBigSkill = pSkillParams.isBigSkill
        end
    end

    for i = 0, splitNum - 1 do
        pBulletChara:onBeforeBuildBullet(i)
        
        -- 随机散射炮弹
        if heigtRandom > 0 then
            local r = self.pBattleGlobal:lGetRandomInTable(self.tRandomTable,i)
            if r > 5000 then speed.x = speed.x * -1 end
            local tmpY = startPosY + (self.pBattleGlobal:lGetRandomInTable(self.tRandomTable,i) % heigtRandom)
            tmpPos = b2Vec2(startPosX, tmpY)
        else
            tmpPos = startPos
        end

        sp = speed
        spLen, sp = _.b2Normalize(sp)
        sp = b2Vec2(sp.x * power, sp.y * power)
        pNewBullet = DNDBullet:buildBullet(tmpPos, sp, self.pGameLayer, pBulletChara,
                                            explodeRadius, isBigSkill, nil, iBattleId, pSkillParams, isQuakeScreen)

        pNewBullet.isSplit = true
        _.setScale(pNewBullet:getBulletAni(), 1.3)
        _.addChild(self.pGameLayer, pNewBullet, DEF_ZORDER_BULLET)
        speed = b2Math.b2MulByTransform(bTran, speed)
        pBulletChara:onAfterBuildBullet(pNewBullet, i)
    end
end

function LBattleElements:lZoomOutScreen()
    _.setScale(self.pGameLayer, self.pGameLayer:getZoomOutLimit())
    self.pGameLayer:getZoomController():centerOnPoint(self.centerPoint, 0.1)
end

function LBattleElements:lOnMsgNextRound()
    -- 间隔0回合表示一直存在
    if self.maxLastRound <= 0 then return end

    self.iRound = self.iRound + 1
    local lastRound = self.params.lastRound
    self.params.lastRound = lastRound + 1

    -- 回合数满后移除元素
    if lastRound >= self.maxLastRound then
        self.params.lastRound = 1
        if self.iType == self.TYPE_WIND then
            self.pBattleGlobal:setIsShowWind(false)
            self:lOnEnd()
        elseif self.iType == self.TYPE_EARTH_QUAKE then
            --地震一回合后必须结束
            self:lOnEnd();
        elseif self.iType == self.TYPE_THUNDER then
            self:lThunderAttack()
        elseif self.iType == self.TYPE_TIMESPACE_DOOR
                or self.iType == self.TYPE_MAGIC_BALL
                or self.iType == self.TYPE_TORNADO_ANGLE 
                or self.iType == self.TYPE_TORNADO_SPLIT then
            self:lOnEnd()
        end
    end
end

--------------------------- 风力元素 ---------------------------
function LBattleElements:lOnWind()
    -- 开始风力元素
    self.pBattleGlobal:setIsShowWind(true)
    -- 设置最大风力
    self.pBattleGlobal:lSetMaxWindLevel(self.params.param3)
    -- 防止第一回合时机问题
    if self.iRound == 1 then self.pGameLayer:setWindLevel() end

    local callback = function() 
        if nil ~= self.completeCallback then self.completeCallback() end
    end
    _.scheduleOnce(self, callback, 0.6)
end


--------------------------- 地震元素 ---------------------------
function LBattleElements:lOnEarthQuake()
    self:lZoomOutScreen()
    self.iSpringCount = 12

    local callback = function(dt)
        self:lSpringScreen(dt)
    end
    self.iSpringScheduler = self.pScheduler:scheduleScriptFunc(callback, 0.16, false)
end

function LBattleElements:lSpringScreen(dt)
    if self.iSpringCount > 0 then
        
        -- 随机位置与特效显示
        if self.iSpringCount == 8 then
            local pHero = nil
            local pHeroSprite = nil
            local pHeroList = self.pBattleGlobal:getHeroList()
            local len = pHeroList:count()
            -- 已随到的坐标不能再随
            local pos0, pos1, currPos = nil

            for i = 0, len - 1 do
                pHero = clscast(pHeroList:objectAtIndex(i), 'DNDCharacter')
                --如果英雄被黑洞吸住，不允许切换位置
                if pHero:getWSLastNoMove() == 0 then
                    pHeroSprite = clscast(pHero, "DNDSprite")
                    currPos = _.getPosition2(pHero)
                    -- 随机位置
                    local b2v = self.pGameLayer:lGetLandingPosition(pos0, pos1, currPos)
                    if nil ~= b2v then
                        pHeroSprite:setMoverPosition(b2v)
                        pHeroSprite:setMoverPrePosition(b2v)
                        _.setPosition(pHero, ccp(b2v.x, b2v.y))
                        if i == 0 then 
                            pos0 = b2v
                        elseif i == 1 then
                            pos1 = b2v
                        end
                    end
                    -- 特效
                    pHero:ShowEffect(LDNDCharacter.T_EFFECT_DIZHEN)
                    -- 造成目标血量n%的伤害
                    local hurt = pHero:getMaxHP() * self.params.param3 * 0.0001
                    pHero:sendSkillHurt(pHero:getPlayerId(), hurt, DNDNumberAni.E_HURT_SPLIT)
                end
            end

            --如果有时空之门，那么更新时空之门的位置
            local pBattleGlobal = g_lglobal:lGetBattleGlobal();
            local doorElement = pBattleGlobal.tBattleElements[LBattleElements.TYPE_TIMESPACE_DOOR];
            if nil ~= doorElement then
                doorElement:lResetTimespaceDoorPosition();
            end
        end

        self.iSpringCount = self.iSpringCount - 1
        self.pGameLayer:setPropSpring()
    else
        if nil ~= self.completeCallback then 
            self.completeCallback() 
        end
        self:lOnEnd()
    end
end

function LBattleElements:lSpringUnschedule()
    if self.iSpringScheduler > 0 then
        self.pScheduler:unscheduleScriptEntry(self.iSpringScheduler)
    end
end

--------------------------- 雷电元素 ---------------------------
function LBattleElements:lOnThunder()
    self.tThunderEffect = {}

    -- 雷电出现的个数
    local thunderNum = self.params.param3
    local pHero = nil
    local pHeroSprite = nil
    local pHeroList = self.pBattleGlobal:getHeroList()
    local len = pHeroList:count()
    if len > thunderNum then len = thunderNum end

    local posArr = {};--已经生成雷电的位置
    for i = 0, len - 1 do
        pHero = clscast(pHeroList:objectAtIndex(i), 'DNDCharacter')
        local x, y= _.getPosition(pHero)
        self:lCreateThunderEffect(ccp(x, y))
        table.insert(posArr, {x=x, y=y});--保存雷电位置，后面生成的雷电尽量不在位置范围内
    end

    thunderNum = thunderNum - len
    for i = 1, thunderNum do
        self:lCreateThunderEffect(self:lGetFarPosNotIn(posArr, i))
    end

    if nil ~= self.completeCallback then self.completeCallback() end
end

function LBattleElements:lCreateThunderEffect(pos)
    local eff = DNDUiHelper:createCCBEffect("tt_leiyun.ccbi")
    eff:retain()
    _.setPosition(eff, pos)
    _.addChild(self.pGameLayer, eff, DEF_ZORDER_LABEL)
    table.insert(self.tThunderEffect, eff)
end

function LBattleElements:lThunderAttack()
    local checkAttack = function(eff, isEnd)

        local callback = function()
            -- 移除特效
            _.removeFromParentAndCleanup(eff)
            if true == isEnd then self:lOnEnd() end
        end

        -- 特效碰撞攻击
        self:lOnEffectAttack(eff, self.params.param5, true)
        eff:registerEndHandler(callback)
    end

    if self.tThunderEffect == nil then
        self:lOnEnd();
    else
        local len = #self.tThunderEffect
        for k, v in pairs(self.tThunderEffect) do
            v:runAnimationsForSequenceNamed("b")
            checkAttack(v, k == len)
        end
    end
end

function LBattleElements:lCheckThunderAttack(pChara)
    if nil ~= self.tThunderEffect and nil ~= pChara then
        for k, v in pairs(self.tThunderEffect) do
            if true == self.pBattleGlobal:lCheckCollisionEffect(pChara, v) then
                return true;
            end
        end 
    end
    return false;
end

--------------------------- 魔法球元素 ---------------------------
function LBattleElements:lOnMagicBall()
    self.tMagicBallEffect = {}
    local pEffect = nil
    local ballNum = self.params.param3
    local pHeroList = self.pBattleGlobal:getHeroList()
    local heroNum = pHeroList:count()
    local pHero = nil
    local pos = nil

    local contentSize = _.getContentSize(self.pGameLayer)
    local h = contentSize.height
    local offsetX = contentSize.width / 4

    for i = 0, ballNum - 1 do
        if i < heroNum then
            pHero = clscast(pHeroList:objectAtIndex(i), 'DNDCharacter')
            pos = self:lGetPosNearBy(pHero)
        else
            pos = self:lGetPos(i)
        end

        local pEffect = DNDUiHelper:createCCBEffect("tt_mofaqiu.ccbi")
        pEffect:retain()
        _.setPosition(pEffect, pos)
        _.addChild(self.pGameLayer, pEffect, DEF_ZORDER_BULLET)
        table.insert(self.tMagicBallEffect, pEffect)
    end

    if nil ~= self.completeCallback then self.completeCallback() end
end

-- 检测炮弹与魔法球的碰撞
function LBattleElements:lCheckMagicBallCollision(pBullet)
    if nil == self.tMagicBallEffect or false == pBullet:isBullet() then return end

    local isCollision = false

    for k, v in pairs(self.tMagicBallEffect) do
        if (nil == pBullet.isSplit or false == pBullet.isSplit)
                and (nil == v.isCollision or false == pBullet.isCollision)
                and true == self.pBattleGlobal:lCheckCollisionEffect(pBullet, v, self.BULLET_RADIUS) then

            local pChara = pBullet:getChara()
            local pSkillParams = pBullet:getSkillParams()
            local pBulletSprite = clscast(pBullet, 'DNDSprite')
            local speed = pBulletSprite:getMoverSpeed()
            pSkillParams.isQuakeScreen = pBullet:getIsQuakeScreen()
            _.setVisible(pBullet, false)

            isCollision = true
            pBullet.isSplit = true
            v.isCollision = true
            local posX, posY = _.getPosition(v)
            self:lSplitBullet(pChara, pSkillParams, b2Vec2(posX, posY), speed, 3)
            self:lMagicBallCollisionComplete(v, k)
        end
    end

    if true == isCollision then
        pBullet:lPlayExplode()
        pBullet:lOnFinishExplode()
    end
end

function LBattleElements:lMagicBallCollisionComplete(pEff, index)
    local onComplete = function() 
        _.removeFromParentAndCleanup(pEff)
        table.remove(self.tMagicBallEffect, index) 
    end

    pEff:runAnimationsForSequenceNamed("b")
    pEff:registerEndHandler(onComplete)
end


--------------------------- 时空门元素 ---------------------------
function LBattleElements:lGetNearDoorPos(pHero)
   local x, y = _.getPosition(pHero);
   local maxDis = 99999999;
   local dis = 0;
   local retX, retY = 0;
   for k, v in pairs(self.tTimespaceEffect) do
        local pt = _.convertToWorldSpace(v, ccp(0, 0));
        pt = _.convertToNodeSpace(_.getParent(pHero), pt);
        local ptX = pt.x;
        local ptY = pt.y;
        if ptY > y then
            dis = _.getDistance(x, y, ptX, ptY);
            if maxDis > dis then
                retX = ptX;
                retY = ptY;
                maxDis = dis;
            end
        end
   end
   return retX, retY;
end

function LBattleElements:lGetNearDoorOffsetPos(pHero)
    local doorX, doorY = self:lGetNearDoorPos(pHero);
    local heroX, heroY = _.getPosition(pHero);
    return doorX - heroX, doorY - heroY;
end

function LBattleElements:lResetTimespaceDoorPosition()
    local pHeroList = self.pBattleGlobal:getHeroList()
    local heroNum = pHeroList:count()
    local pHero = nil
    local pos = nil
    local pHero1 = clscast(pHeroList:objectAtIndex(0), 'DNDCharacter')
    local pHero2 = clscast(pHeroList:objectAtIndex(1), 'DNDCharacter')
    local i = 0;
    for k, v in pairs(self.tTimespaceEffect) do
        if i == 0 then
            pos = self:lGetPosBetweenOn(pHero1, pHero2)
        else
            pos = self:lGetPosBetweenOn(pHero2, pHero1)
        end
        _.setPosition(v, pos)
        i = i + 1;
    end 
end

function LBattleElements:lOnTimespaceDoor()
    self.tTimespaceEffect = {}
    local pEffect = nil
    local doorNum = 2;
    local pHeroList = self.pBattleGlobal:getHeroList()
    local heroNum = pHeroList:count()
    local pHero = nil
    local pos = nil

    local pHero1 = clscast(pHeroList:objectAtIndex(0), 'DNDCharacter')
    local pHero2 = clscast(pHeroList:objectAtIndex(1), 'DNDCharacter')
    for i = 0, doorNum - 1 do
        if i == 0 then
            pos = self:lGetPosBetweenOn(pHero1, pHero2)
        else
            pos = self:lGetPosBetweenOn(pHero2, pHero1)
        end
        pEffect = DNDUiHelper:createCCBEffect("tt_shikongmen.ccbi")
        pEffect:retain()
        _.setPosition(pEffect, pos)
        _.addChild(self.pGameLayer, pEffect, DEF_ZORDER_BULLET)
        table.insert(self.tTimespaceEffect, pEffect)
    end

    if nil ~= self.completeCallback then self.completeCallback() end
end

function LBattleElements:lCheckTimespaceDoorCollision(pBullet)
    if nil == self.tTimespaceEffect or false == pBullet:isBullet() then return end
    local enterIndex = -1
    local offsetY = 0;
    for k, v in pairs(self.tTimespaceEffect) do
        if (nil == pBullet.isSplit or false == pBullet.isSplit)
                and true == self.pBattleGlobal:lCheckCollisionEffect(pBullet, v, self.BULLET_RADIUS) then
            pBullet.isSplit = true
            -- 记录炮弹进入的时空门
            enterIndex = k


            --计算进入偏移量
            local pt = _.convertToWorldSpace(v, ccp(0, 0))
            pt = _.convertToNodeSpace(_.getParent(pBullet), pt);
            local x, y = _.getPosition(pBullet);
            offsetY = pt.y - y;
            break
        end
    end

    -- 炮弹出来的时空门
    if enterIndex > 0 then
        local pSkillParams = pBullet:getSkillParams()
        -- 只处理第一颗炮弹
        --if false == pSkillParams.isLeader then return end

        local pChara = pBullet:getChara()
        local pBulletSprite = clscast(pBullet, 'DNDSprite')
        local speed = pBulletSprite:getMoverSpeed()
        local attack = (nil ~= pSkillParams and pSkillParams.attack > 0) and pSkillParams.attack or pChara:getAttack()
        pSkillParams.attack = attack + attack * self.params.param5 * 0.0001

        --[[
        -- 是否震屏
        local isQuakeScreen = pBullet:getIsQuakeScreen()
        pSkillParams.isQuakeScreen = isQuakeScreen
        -- 攻击加成n%
        local attack = (nil ~= pSkillParams and pSkillParams.attack > 0) and pSkillParams.attack or pChara:getAttack()
        pSkillParams.attack = attack + attack * self.params.param5 * 0.0001
        -- 是否大招
        pSkillParams.isBigSkill = pBullet:getIsBigSkill()
        _.setVisible(pBullet, false)

        for k, v in pairs(self.tTimespaceEffect) do
            if enterIndex ~= k then
                local posX, posY = _.getPosition(v)
                self:lSplitBullet(pChara, pSkillParams, b2Vec2(posX, posY), speed, 1)
            end
        end

        pBullet:lPlayExplode()
        pBullet:lOnFinishExplode()
        --]]

        
        --直接修改现在炮弹位置
        for k, v in pairs(self.tTimespaceEffect) do
            if enterIndex ~= k then
                local pos = _.getPosition2(v);
                --加上偏移量
                local y = pos.y;
                y = y - offsetY;
                pos.y = y;
                _.setPosition(pBullet, pos);
                pBullet:setMoverPosition(b2Vec2(pos.x, pos.y));
                break;
            end
        end
    end
end


--------------------------- 龙卷风元素 ---------------------------
function LBattleElements:lOnTornado()
    self.tTornadoEffect = {}
    local effName = self.iType == self.TYPE_TORNADO_ANGLE and "tt_ljfeng_zi.ccbi" or "tt_ljfeng_jin.ccbi"

    local pEffect = nil
    local tornadoNum = self.params.param3
    local pHeroList = self.pBattleGlobal:getHeroList()
    local heroNum = pHeroList:count()
    local pHero = nil
    local pos = nil

    for i = 0, tornadoNum - 1 do
        if i < heroNum then
            pHero = clscast(pHeroList:objectAtIndex(i), 'DNDCharacter')
            pos = self:lGetPosNearBy(pHero)
        else
            pos = self:lGetPos(i)
        end

        pEffect = DNDUiHelper:createCCBEffect(effName)
        pEffect:retain()
        _.setPosition(pEffect, pos)
        _.addChild(self.pGameLayer, pEffect, DEF_ZORDER_BULLET)
        table.insert(self.tTornadoEffect, pEffect)
    end

    if nil ~= self.completeCallback then self.completeCallback() end
end

function LBattleElements:lCheckTornadoCollision(pBullet)
    if nil == self.tTornadoEffect or false == pBullet:isBullet() then return end

    local needExplode = false

    for k, v in pairs(self.tTornadoEffect) do
        if (nil == pBullet.isSplit or false == pBullet.isSplit)
                and true == self.pBattleGlobal:lCheckCollisionEffect(pBullet, v, self.BULLET_RADIUS) then

            pBullet.isSplit = true
            local pBulletSprite = clscast(pBullet, 'DNDSprite')
            local speed = pBulletSprite:getMoverSpeed()
            local s = _.getEffectContentSize(v)
            local effWidth, effHeight = s.width, s.height

            -- 斜45度炮弹
            if self.iType == self.TYPE_TORNADO_ANGLE then
                local moverPos = pBulletSprite:getMoverPosition()
                local mX, mY = moverPos.x, moverPos.y
                local nX = speed.x > 0 and 1 or -1
                local nY = -1
                speed = b2Vec2(nX * 8, nY * 8)
                mX = speed.x > 0 and (mX + effWidth) or (mX - effWidth)
                local pos = ccp(mX, mY)
                _.setPosition(pBullet, pos)
                pBulletSprite:setMoverPosition(b2Vec2(mX, mY))
                pBulletSprite:setMoverSpeed(speed)

                local pBaoEffect = DNDUiHelper:createCCBEffect('tt_ljfeng_zbao.ccbi')
                pBaoEffect:autoRemoveAnimation(true)
                _.setPosition(pBaoEffect, pos)
                _.addChild(self.pGameLayer, pBaoEffect, DEF_ZORDER_BULLET)
            -- 随机散射炮弹
            else 
                needExplode = true
                _.setVisible(pBullet, false)
                local pChara = pBullet:getChara()
                local pSkillParams = pBullet:getSkillParams()
                local posX, posY = _.getPosition(v)
                     
                self:lSplitBullet(pChara, pSkillParams, b2Vec2(posX, posY), speed, 5, effHeight)
            end
        end
    end

    if true == needExplode then
        pBullet:lPlayExplode()
        pBullet:lOnFinishExplode()
    end
end


--------------------------- 创建元素接口 ---------------------------
-- 触发元素
function LBattleElements.trigger(params, pHudLayer, callback)
    local pBattle = LBattleElements.new()    
    pBattle:lCreate(params, pHudLayer, callback)
    return pBattle
end

--endregion
