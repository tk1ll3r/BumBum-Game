--region LDNDBox.lua
--Author : sheng
--Date   : 2016/1/16
--场景中弹出来的金币、碎片、宝箱等

LDNDBox = class("LDNDBox", function()
    return DNDMonster:create()
end)

LDNDBox = LDNDBox.extend(LDNDMonster)

local m = LDNDBox
m.isSetTimeScale = false

m.DEF_TAG_EFFECT = 10

function LDNDBox:lOnEnter()
    self.pSelfNode = clscast(self, 'CCNode')
    self.pSelfSprite = clscast(self, 'DNDSprite')
end

function LDNDBox:lOnExit()
end

function LDNDBox:lSt_normal()
    local pGameLayer = g_lglobal:getGameFrontLayer()
    local pHudLayer = pGameLayer:getGameScene():getHudLayer()

    if nil == pGameLayer
            or nil == pGameLayer:getGameScene()
            or nil == pHudLayer then return end

    local iStep = self:getStep()

    if iStep == STEP0 or false == self:getIsTaked() then
        local tmpEndPos = ccp(0, 0)

        if self:getItemId() == g_lglobal.tConstant.ITEM_ID_GOLD then
            tmpEndPos = _.convertToWorldSpace(pHudLayer:getCoinsNum(), ccp(0, 0))
            tmpEndPos = _.convertToNodeSpace(pHudLayer, tmpEndPos)
        else
            tmpEndPos = _.convertToWorldSpace(pHudLayer:getBoxNum(), ccp(0, 0))
            tmpEndPos = _.convertToNodeSpace(pHudLayer, tmpEndPos)
        end

        -- 解决目标坐标变化，飞向的位置出错
        local endPos = self:getEndPos()
        if endPos.x ~= tmpEndPos.x or endPos.y ~= tmpEndPos.y then
            self:setEndPos(tmpEndPos)
            self:lOnMoveToTarget()
        end

        return
    end

    if true == g_lglobal:lGetBattleGlobal().isTimeScale then
        if false == self.isSetTimeScale then
            self.isSetTimeScale = true
            local startSpeed = self:getStartSpeed()
            local sx, sy = startSpeed.x, startSpeed.y
            sx = sx * .12
            sy = sy * .12
            self:setStartSpeed(b2Vec2(sx, sy))
            local customGravity = self:getCustomGravity()
            customGravity.x = customGravity.x * .005
            customGravity.y = customGravity.y * .005
            self:setCustomGravity(customGravity)
        end
    else
        if true == self.isSetTimeScale then
            self.isSetTimeScale = false
            local startSpeed = self:getStartSpeed()
            local sx, sy = startSpeed.x, startSpeed.y
            sx = sx / .12
            sy = sy / .12
            self:setStartSpeed(b2Vec2(sx, sy))
            local customGravity = self:getCustomGravity()
            customGravity.x = customGravity.x / .005
            customGravity.y = customGravity.y / .005
            self:setCustomGravity(customGravity)
        end
    end

    local moverPos = self.pSelfSprite:getMoverPosition()
    local startSpeed = self:getStartSpeed()

    if iStep == STEP1 then
        self.pSelfSprite:setMoverPosition(b2Vec2(moverPos.x, moverPos.y + 2))
        self.pSelfSprite:setMoverSpeed(b2Vec2(startSpeed.x, startSpeed.y * 2.3))
        iStep = iStep + 1
    elseif iStep == STEP2 then
        self.pSelfSprite:setMoverPosition(b2Vec2(moverPos.x, moverPos.y + 2))
        self.pSelfSprite:setMoverSpeed(b2Vec2(startSpeed.x * .8, startSpeed.y * 1.0))
        iStep = iStep + 1
    elseif iStep == STEP3 then
        self.pSelfSprite:setMoverPosition(b2Vec2(moverPos.x, moverPos.y + 2))
        self.pSelfSprite:setMoverSpeed(b2Vec2(startSpeed.x * .6, startSpeed.y * .8))
        iStep = iStep + 1
    elseif iStep == STEP4 then
        self.pSelfSprite:setMoverPosition(b2Vec2(moverPos.x, moverPos.y + 1))
        self.pSelfSprite:setMoverSpeed(b2Vec2(startSpeed.x * .4, startSpeed.y * .6))
        iStep = iStep + 1
    elseif iStep == STEP5 then
        self.pSelfSprite:setMoverPosition(b2Vec2(moverPos.x, moverPos.y + 1))
        self.pSelfSprite:setMoverSpeed(b2Vec2(startSpeed.x * .2, startSpeed.y * .4))
        iStep = iStep + 1
    elseif iStep > STEP5 then
        local moverSpeed = self.pSelfSprite:getMoverSpeed()
        if moverSpeed.x ~= 0 then
            self.pSelfSprite:setMoverSpeed(b2Vec2(0, moverSpeed.y))
        end

        iStep = iStep + 1
    end

    self:setStep(iStep)

    moverPos = self.pSelfSprite:getMoverPosition()
    _.setPosition(self, ccp(moverPos.x, moverPos.y))
    -- 在checkCollision之前记录speed.x
    local speedX = self.pSelfSprite:getMoverSpeed().x
    local cs = _.strtocollisionstatus(self:lCheckCollision(false))

    if true == cs.isCollision then
        if iStep > STEP5 then
            -- do nothing
        elseif iStep > STEP4 then
            iStep = STEP5
        elseif iStep > STEP3 then
            iStep = STEP4
        elseif iStep > STEP2 then
            iStep = STEP3
        elseif iStep > STEP1 then
            iStep = STEP2
        end

        self:setStep(iStep)
    end

    -- 在checkCollision之后取speed.y
    self.pSelfSprite:setMoverSpeed(b2Vec2(speedX, self.pSelfSprite:getMoverSpeed().y))

    local sceneSize = _.getContentSize(pGameLayer)
    local isRun = (iStep > STEP5 + 40) or (moverPos.y < -100)
                    or (moverPos.x < -100) or (moverPos.x > (sceneSize.width + 100))

    if true == isRun then
        self:setStep(STEP0)
        local newPoint = _.convertToWorldSpace(self, ccp(0, 0))
        newPoint = _.convertToNodeSpace(pHudLayer, newPoint)
        _.setScale(self, _.getScale(pGameLayer))
        _.setPosition(self, newPoint)
        self.pSelfNode:removeFromParentAndCleanup(false)
        _.addChild(pHudLayer, self)

        -- 由于removeFromParentAndCleanup(false)会把特效隐藏，这里要显示出来
        if self:getItemId() == g_lglobal.tConstant.ITEM_ID_GOLD then
            local pNode = self.pSelfNode:getChildByTag(self.DEF_TAG_EFFECT)
            local pEffect = clscast(pNode, 'DNDSprite')
            _.setVisible(pEffect, true)
            pEffect:runAnimationsForSequenceNamed(DEF_CCBI_DEFAULT_SEQ)
        end

        -- 移动
        self:lOnMoveToTarget()
    end
end

function LDNDBox:lOnMoveToTarget()
    self.pSelfNode:stopAllActions()
    local move = CCMoveTo:create(.5, self:getEndPos())
    local scale = CCScaleTo:create(.5, 0.5)
    local fadeOut = CCFadeOut:create(0.6)
    local updateBoxCountCallBack = CCCallFunc:create(self:lUpdateBoxCount())
    local ary0 = CCArray:create()
    ary0:addObject(move)
    ary0:addObject(scale)
    ary0:addObject(fadeOut)
    local spawn = CCSpawn:create(ary0)
    local ary = CCArray:create()
    ary:addObject(spawn)
    ary:addObject(updateBoxCountCallBack)
    self.pSelfNode:runAction(CCSequence:create(ary))
end

function LDNDBox:lUpdateBoxCount()
    return function()
        local pHudLayer = g_lglobal:getGameFrontLayer():getGameScene():getHudLayer()

        if self:getItemId() == g_lglobal.tConstant.ITEM_ID_GOLD then
            -- 更新金币数
            pHudLayer:showCoins(self:getItemCount())
        else
            -- 更新宝箱数
            pHudLayer:updateBoxCount()
        end

        self:stop()
        self.pSelfNode:removeFromParentAndCleanup(false)
        self:setIsTaked(false)
    end
end

--endregion
