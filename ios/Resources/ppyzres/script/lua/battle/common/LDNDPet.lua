--region LDNDPet.lua
--Author : sheng
--Date   : 2016/1/4
--宠物类

LDNDPet = class("LDNDPet", function()
    return DNDPet:create()
end)

LDNDPet = LDNDPet.extend(LDNDMonster)

local m = LDNDPet
m.iUpdateSchedule = 0
m.serialId = 0
m.iStep = 0
m.iFlyAngle = 0
m.isCheckingSkill = false
m.fMoveTimer = 0.0
m.isSetSTEP = false
m.isTouch = false       -- 点击准备
m.isFlying = false      -- 飞行撞击中
m.isShooting = false    -- 射击中
m.normalPos = ccp(0, 0)
m.attackPos = ccp(0, 0)
m.selfNode = nil
m.selfSprite = nil
m.selfChara = nil
m.pHero = nil

m.tNormalPos = {
    ccp(-150, 68),
    ccp(95, 95)
}

m.tAttackPos = {
    ccp(-120, 76),
    ccp(92, 80)
}

function LDNDPet:lOnEnter()
    self.selfNode = clscast(self, 'CCNode')
    self.selfSprite = clscast(self, 'DNDSprite')
    self.selfChara = clscast(self, 'DNDCharacter')
    -- 取消C++的update事件
    self:stop()

    if self.iUpdateSchedule > 0 then
       CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule)
       self.iUpdateSchedule = 0;
       self.bCUpdate = false;
    end
    self.bCUpdate = true;
    local callback = function(dt) self:lUpdate(dt) end
    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(callback, 0.01, false)
end

function LDNDPet:lOnExit()
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule)
    end
end

-- 创建宠物动画
function LDNDPet:lCreate(petId, level)
    -- 星星数
    local starLevel = g_lglobal:getPetStarLevel(petId, level)
    return LDNDPet:lCreateByIdAndStarLevel(petId, starLevel)
end

function LDNDPet:lCreateWithHero(pHero, petId, petLevel, serialId)
    -- 宠物信息 ORIGINALGOODS*
    local pInfo = g_lglobal:getOriginalGoodsById(petId)
    if nil == pInfo or pInfo.type ~= g_lglobal.tConstant.ITEM_TYPE_PET then return nil end

    local pPet = LDNDPet:lCreate(petId, petLevel)
    pPet.serialId = serialId
    pPet.pHero = pHero
    pPet:setHero(pHero)
    pPet:setExplodeRadius(60.0)
    pPet:setCharaType(DEF_WB_PET)
    pPet:setCamp(pHero:getCamp())
    pPet:setOrgCamp(pPet:getCamp())
    -- 随机数种子
    math.randomseed(tostring(os.time()):reverse():sub(1, 6))
    pPet.iFlyAngle = math.random(0, 720)
    -- 待机时的位置
    -- pPet:setNormalPosition(serialId == 0 ? pPet:m_normalPos[0] : pPet:m_normalPos[1])
    pPet.normalPos = pPet.tNormalPos[1]
    -- 攻击时的位置
    -- pPet:setAttackPosition(serialId == 0 ? pPet:m_attackPos[0] : pPet:m_attackPos[1])
    pPet.attackPos = pPet.tAttackPos[1]
    -- 获取强化属性 EQUIPMENTINFO
    local equInfo = g_lglobal:getEquipmentAttrInfo(petLevel, pInfo.type, pInfo.quality, pInfo.role)
    pPet:setAttack(equInfo.attack)
    pPet:setOrgAttack(pPet:getAttack())
    pPet:setReduceHurtRate(equInfo.reduce_hurt_rate * 0.0001)
    -- 星星数
    local starLevel = equInfo.advanced_level + equInfo.quality
    -- 获取队长技能 SKILLINFO*
    local pSkillInfo = g_lglobal:getCaptainPetSkill(petId, starLevel)

    if nil ~= pSkillInfo then
        pPet:setSkillId(pSkillInfo.id)
    end

    return pPet
end

-- 创建宠物动画
function LDNDPet:lCreateByIdAndStarLevel(petId, starLevel)
    -- 宠物信息 ORIGINALGOODS*
    pInfo = g_lglobal:getOriginalGoodsById(petId)
    if nil == pInfo then return nil end

    local pPet = LDNDPet.new()
    local pPetSprite = clscast(pPet, 'DNDSprite')

    pPet:setId(petId)
    pPet:setShowInfo(g_lglobal:getPetShowInfoByPetId(petId))
   
    --动作名称
    local aniName = pInfo.suitName

    if nil ~= pPet:getShowInfo() then
        if starLevel >= pPet:getShowInfo().evoLevel then
            aniName = pPet:getShowInfo().evoIcon == "" and aniName or pPet:getShowInfo().evoIcon
        end
    end

    --aniName = "Pet_059" --testing
    pPet:setIconName(aniName)
    pPetSprite:initArmature(UI_PATH_PET .. aniName)

    --飞行特效
    if nil ~= pPet:getShowInfo() then
        pPet:showBoneEffect(pPet:getShowInfo().effFly, "flypoint", nil)
    end

    --动作绑定
    pPetSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji")
    pPetSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk")
    pPetSprite:addAnimationToDict(DNDMonster.DEF_FLY, "fly")
    pPetSprite:addAnimationToDict(DNDMonster.DEF_WIN, "win")
    pPetSprite:addAnimationToDict(DNDMonster.DEF_LOSE, "lose")
    pPetSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji_fashe")
    pPetSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "gongji_over")
    pPetSprite:addAnimationToDict(DNDPet.DEF_SHOOT_CANCEL, "gongji_quxiao")
    pPetSprite:addAnimationToDict(DNDPet.DEF_SHOOT_HOLD, "gongji_chixu")

    --特殊特效
    if aniName == "Pet_029" or aniName == "Pet_030" then
        local effName = string.gsub(aniName, "_", "")
        effName = "Eff_" .. effName .. "_Fire"
        pPet:showBoneEffect(effName, "fire", nil)
    end

    local center = b2Vec2(0, pPetSprite:getArmature():getContentSize().height * 0.25)
    pPet:setCollisionDomain(center, .8)
    pPet:setIsInit(true)
    pPet.isInit = true
    --初始化动作
    pPet:setAnimation(DNDMonster.DEF_NORMAL)
    pPetSprite:playRepeat()
    return pPet
end

function LDNDPet:lUpdate(dt)
    if false == self.isInit or false ==self:getIsActived() then return end

    self.dt = dt
    self:setFlyCollisionTime(self:getFlyCollisionTime() + dt)
    self:lUpdatePosition()
    self:setDetaTime(dt)
    self:lProcessMessage()
    self:lProcessStatus()
end

function LDNDPet:lUpdatePosition()
    if self:getRunStatus() == DNDMonster.DEF_ST_ANGRY_FLY then return end

    -- 重置发射状态
    local iCurrAniId = self.selfSprite:getCurrentAniId()
    if iCurrAniId == DNDMonster.DEF_SHOOT_END 
        or iCurrAniId == DNDMonster.DEF_SHOOT_2_END 
        or iCurrAniId == DNDMonster.DEF_SHOOT_3_END then
        self.isShooting = false
    end

    -- 移动平台处理
    if true == self.isTouch and self:getRunStatus() ~= DNDMonster.DEF_ST_MOVE then
        local x, y = clscast(self.pHero, 'CCNode'):getPosition()
        self.selfNode:setPosition(ccpAdd(ccp(x, y), self.attackPos))
        self.selfSprite:setMoverPosition(b2Vec2(self.selfNode:getPositionX(), self.selfNode:getPositionY()))
    end

    self:setFlipX(self.pHero:getFace() == DEF_FACE_LEFT)
end

function LDNDPet:lProcessMessage()
    local pCurrEvent = self:getCurrentEvent()
    if nil ~= pCurrEvent then
        if false == pCurrEvent:isOver() then
            local pEvent = clscast(DNDQueueManager:shareQuene():getCurQueue(self:getPszQueueKey()), 'DNDBattleEvent')

            if nil ~= pEvent then
                if pEvent:getType() == DNDMonster.DEF_ST_REBORN then
                    self:lEndCurrentEvent()
                elseif pEvent:getType() == DNDMonster.DEF_ST_HURT and pCurrEvent:getType() == DNDMonster.DEF_ST_HURT then
                    self:lEndCurrentEvent()
                end

                return
            end
        end

        CC_SAFE_RELEASE(clscast(pCurrEvent, 'CCObject'))
        self:setCurrentEvent(nil)
    end

    pCurrEvent = clscast(DNDQueueManager:shareQuene():getNextQueue(self:getPszQueueKey()), 'DNDBattleEvent')
    if nil == pCurrEvent then return end

    self:setCurrentEvent(pCurrEvent)
    clscast(pCurrEvent, 'CCObject'):retain()
    local iEventType = pCurrEvent:getType()
    self:setRunStatus(iEventType)

    if true == self:getIsDead() and false == self:hasTool(DNDMonster.TOOL_GEN_SUMMON_GUAI)
            and (self:getBossId() == LDNDMonster.DEF_BOSSID_REVENGE_KING and self:getIsSucceedSummonGuai())
            and iEventType ~= DNDMonster.DEF_ST_HURT and iEventType ~= DNDMonster.DEF_ST_DEATH then
        self:lEndCurrentEvent()
        return
    end

    if iEventType == DNDMonster.DEF_ST_NORMAL then
        self:setAnimation(DNDMonster.DEF_NORMAL)
        self.selfSprite:playRepeat()
        self:lEndCurrentEvent()

    elseif iEventType == DNDMonster.DEF_ST_SUREWIN then
        self:setAnimation(DNDMonster.DEF_WIN)

    elseif iEventType == DNDMonster.DEF_ST_LOSE then
        self:setAnimation(DNDMonster.DEF_LOSE)

    elseif iEventType == DNDPet.DEF_ST_MOVE then
        if self.selfSprite:getPlayingAniID() ~= DNDMonster.DEF_MOVE then
            self:setAnimation(DNDMonster.DEF_MOVE)
            self.selfSprite:playRepeat()
        end

    elseif iEventType == DNDPet.DEF_ST_FLY then
        if self.selfSprite:getPlayingAniID() ~= DNDMonster.DEF_MOVE then
            self:setAnimation(DNDMonster.DEF_MOVE)
            self.selfSprite:playRepeat()
        end

        self:lOnMove()

    elseif iEventType == DNDPet.DEF_ST_ANGRY_FLY then
        self.isFlying = true
        self:setIsFlying(true)
        self.isSetSTEP = false
        -- 重置飞行撞击上限
        self.iCurFlyHit = 0
        self:setFlyCollisionTime(1.0)
        self.iStep = STEP0
        self.selfChara:setAnimation(DNDMonster.DEF_FLY, false)
        self.selfSprite:playRepeat()
        local ps = clscast(pCurrEvent:getData(), 'SHOOT_OR_FLY_STRUCT')
        self:setStShootStartPos(ps.startPos)
        self:setStShootSpeed(ccp(ps.speed.x, ps.speed.y))
        self:SetLeftRight(ps.face)
        self.selfSprite:setMoverPosition(b2Vec2(ps.startPos.x, ps.startPos.y))
        clscast(self, 'CCSprite'):setPosition(ccp(ps.startPos.x, ps.startPos.y))
        clscast(self, 'CCSprite'):setRotation(0)
        self.selfSprite:setMoverSpeed(ps.speed)
        -- 音效
        DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_FLY)

    elseif iEventType == DNDPet.DEF_ST_SHOOT_READY then
        self:setAnimation(DNDPet.DEF_SHOOT_HOLD)

    elseif iEventType == DNDPet.DEF_ST_SHOOT_CANCEL then
        self:setAnimation(DNDPet.DEF_SHOOT_CANCEL)

    elseif iEventType == DNDPet.DEF_ST_TOUCH_START then
            self.isTouch = true
            self:sendMsgToPet(DNDPet.DEF_ST_MOVE)

    elseif iEventType == DNDPet.DEF_ST_TOUCH_END then
            self.isTouch = false
            -- 攻击状态
            local pShootType = clscast(pCurrEvent:getData(), 'DNDParams')
            self.isShooting  = pShootType:getBool()
            if false == self.isShooting then self:SendMsgNormal() end
            
    elseif iEventType == DNDMonster.DEF_ST_FLASH then
        local pBlink = CCBlink:create(1.0, 6)
        pBlink:retain()
        self:setBlink(pBlink)
        self.selfNode:runAction(pBlink)
    end
--    default:
--            re = false
--            return DNDMonster::ProcessMessage(msgType)
end

function LDNDPet:lProcessStatus()
    local iRunStatus = self:getRunStatus()
    
    if iRunStatus == DNDMonster.DEF_ST_NORMAL then
        if false == self.isTouch and false == self.isShooting then
            self:lStNormal()
        end

    elseif iRunStatus == DNDPet.DEF_ST_MOVE then
        self.fMoveTimer = self.fMoveTimer + self.dt
        self:lOnMove()

    elseif iRunStatus == DNDPet.DEF_ST_FLY then
        self.fMoveTimer = self.fMoveTimer + self.dt

        if self.pHero:getRunStatus() ~= DNDHero.DEF_ST_FLY then
            self:lOnMove()
        end

    elseif iRunStatus == DNDPet.DEF_ST_ANGRY_FLY then
        self:lCheckCollisionInFly()

    elseif iRunStatus == DNDMonster.DEF_ST_SUREWIN then
        self:st_win()

    elseif iRunStatus == DNDMonster.DEF_ST_LOSE then
        self:st_lose()

    elseif iRunStatus == DNDMonster.DEF_ST_FLASH then
        self:lStNormal()
        self:st_flash()

    elseif iRunStatus == DNDPet.DEF_ST_SHOOT_READY then
        if true == self.selfSprite:isCurrentAnimationDone() then
            self:lEndCurrentEvent()
        end

    elseif iRunStatus == DNDPet.DEF_ST_SHOOT_CANCEL then
        if true == self.selfSprite:isCurrentAnimationDone() then
            self:lEndCurrentEvent()
            self:SendMsgNormal()
        end

    elseif iRunStatus == DNDPet.DEF_ST_TOUCH_START then
         self:lEndCurrentEvent()

    elseif iRunStatus == DNDPet.DEF_ST_TOUCH_END then
        self:lEndCurrentEvent()
    end

end

function LDNDPet:lCheckCollisionInFly()
    if false == self:getIsActived() then return end

    local collsionStatus = nil

    for i = 0, 1 do
        collsionStatus = self:lCheckCollision()
        if collsionStatus.isCollision then break end
    end
end

function LDNDPet:lCheckCollision()
    local b2vX = 0
    local b2vY = 0
    local moverPos = self.selfSprite:getMoverPosition()

    if self.iStep > STEP0 and self.iStep ~= STEP5 then
        local b2Vec2Mover = self.selfSprite:getMoverAcceleration()
        local b2Vec2Wind = self:getGameFrontLayer():getWind()
        local b2Vec2Fly = self:getGameFrontLayer():getGravityFly()
        self.selfSprite:setMoverAcceleration(b2Vec2(b2Vec2Mover.x + b2Vec2Wind.x + b2Vec2Fly.x, b2Vec2Mover.y + b2Vec2Wind.y + b2Vec2Fly.y))

        local stShootSpeed = self:getStShootSpeed()

        if self.iStep == STEP1 then
            local x, y = self.selfNode:getPosition()
            
            self.selfNode:setPosition(ccp(x + stShootSpeed.x, y + 60))
            x, y = self.selfNode:getPosition()
            self.selfSprite:setMoverPosition(b2Vec2(x, y))
            self.selfSprite:setMoverSpeed(b2Vec2(stShootSpeed.x * .4, stShootSpeed.y * .8))
            self.iStep = self.iStep + 1

        elseif self.iStep == STEP2 then
            self.selfSprite:setMoverPosition(b2Vec2(moverPos.x, moverPos.y + 2))
            self.selfSprite:setMoverSpeed(b2Vec2(stShootSpeed.x * .3, stShootSpeed.y * .6))
            self.iStep = self.iStep + 1

        elseif self.iStep == STEP3 then
            self:setAnimation(DNDMonster.DEF_NORMAL)
            self.selfSprite:setMoverPosition(b2Vec2(moverPos.x, moverPos.y + 2))
            self.selfSprite:setMoverSpeed(b2Vec2(stShootSpeed.x * .2, stShootSpeed.y * .5))
            self.iStep = self.iStep + 1

        elseif self.iStep == STEP4 then
            self.selfSprite:setMoverPosition(b2Vec2(moverPos.x, moverPos.y + 2))
            self.selfSprite:setMoverSpeed(b2Vec2(stShootSpeed.x * .1, stShootSpeed.y * .2))
            self.iStep = self.iStep + 1

        elseif self.iStep > STEP4 then
            local moverSpeed = self.selfSprite:getMoverSpeed()
            if moverSpeed.x ~= 0 then
                self.selfSprite:setMoverSpeed(b2Vec2(0, moverSpeed.y))
            end

            self.iStep = self.iStep + 1

        end
    end

    -- 值已经改变，需要重新获取
    moverPos = self.selfSprite:getMoverPosition()
    local tempPosition = b2Vec2(0, 0)
    local tempTangent = b2Vec2(0, 0)
    local newPosition = b2Vec2(0, 0)
    local tangent = b2Vec2(0, 0)
    local isInSide = false
    local sceneSize = _.getContentSize(self:getGameFrontLayer())
    b2vX = self.selfSprite:getMoverAcceleration().x + self:getGameFrontLayer():getGravityFly().x
    b2vY = self.selfSprite:getMoverAcceleration().y + self:getGameFrontLayer():getGravityFly().y
    self.selfSprite:setMoverAcceleration(b2Vec2(b2vX, b2vY))
    self.selfSprite:updatePostion()
    local iCollsion = 0
    self.selfSprite:setMoverCollisionType(DNDSprite.E_COLLISION_CIRCLE)

    if true == self:getGameFrontLayer():getPixelByte():CheckCollision(self.selfSprite, tempPosition, tempTangent, isInSide, false) then
        newPosition = b2Vec2(newPosition.x + tempPosition.x, newPosition.y + tempPosition.y)
        iCollsion = iCollsion + 1
    elseif true == self:getGameFrontLayer():checkMoveCollision(self.selfSprite, tempPosition, tempTangent, isInSide, false) then
        newPosition = b2Vec2(newPosition.x + tempPosition.x, newPosition.y + tempPosition.y)
        iCollsion = iCollsion + 1
    end

    self.selfSprite:setMoverCollisionType(DNDSprite.E_COLLISION_POINT)
    local isCollsion = iCollsion > 0

    if true == isCollsion then
        if false == self.isSetSTEP then
            self.iStep = STEP1
            self.isSetSTEP = true
            self:setAnimation(DNDMonster.DEF_SHOOT_END)
        end

        newPosition.x = newPosition.x / iCollsion
        newPosition.y = newPosition.y / iCollsion
        self.selfSprite:setMoverPosition(newPosition)
        self.selfSprite:setMoverPrePosition(newPosition)
        self.selfSprite:setMoverSpeed(b2Vec2(0, 0))
        self.selfSprite:setMoverRotate(0)
        clscast(self, 'CCSprite'):setRotation(0)

    elseif moverPos.x < -100 or moverPos.x > (sceneSize.width + 100) or moverPos.y < -100 then
        self:lOnShowing()
        self:lEndCurrentEvent()
        self:SendEventToQueue(DNDBattleEvent:create(DNDMonster.DEF_ST_FLASH, 0))
        self:setAnimation(self:getIsHurtEnemy() and DNDMonster.DEF_WIN or DNDMonster.DEF_LOSE)

    elseif self.iStep < STEP1 then
        local speed = self.selfSprite:getMoverSpeed()
        if speed.x < 0 then
            local angle = 180 - _.radiansToDegrees(ccpToAngle(ccp(speed.x, speed.y)))
            clscast(self, 'CCSprite'):setRotation(angle)
        elseif speed.x > 0 then
            clscast(self, 'CCSprite'):setRotation(-_.radiansToDegrees(ccpToAngle(ccp(speed.x, speed.y))))
        end
    end

    -- 值已经改变，需要重新获取
    moverPos = self.selfSprite:getMoverPosition()
    self.selfNode:setPosition(ccp(moverPos.x, moverPos.y))
    self.selfSprite:setMoverAcceleration(b2Vec2(0, 0))

    if true == isCollsion then
        if self.iStep > STEP4 then
            -- self.iStep = STEP5
        elseif self.iStep > STEP3 then
            self.iStep = STEP4
        elseif self.iStep > STEP2 then
            self.iStep = STEP3
        elseif self.iStep > STEP1 then
            self.iStep = STEP2
        end
    end

    if self.iStep > STEP4 and isCollsion then
        if self.iStep < STEP4 + 30 and false == self:getIsShowEffect() then
            self:setIsShowEffect(true)

            if nil ~= self:getShowInfo() then
                -- 闪隐特效
                local pEffect = DNDUiHelper:createCCBEffect(self:getShowInfo().effHide)
                pEffect:autoRemoveAnimation(true)
                pEffect:setPosition(self:getBodyPoint())
                self.selfNode:addChild(pEffect)
            end

            DNDUiHelper:fadeOut(clscast(self, 'CCObject'), 0.2)

        elseif self.iStep > STEP4 + 30 then
            self:lOnShowing()
            self.iStep = STEP0
            self:lEndCurrentEvent()
            self:sendMsgToPet(self:getIsHurtEnemy() and DNDMonster.DEF_ST_SUREWIN or DNDMonster.DEF_ST_LOSE, false)
        end
    end

    if self.iStep < STEP4 and self.iCurFlyHit < self.MAX_FLY_HIT then
        local hasCollision = self:checkCollisionChara()
        if true == hasCollision then
            self.iCurFlyHit = self.iCurFlyHit + 1
            -- 播放击中的音效
            local soundPath = DEF_SOUND_PATH_BATTLE .. "fight_pet"
            DNDAudioManager:shareAudio():PlaySound(soundPath)
        end
    end

    -- 检测道具碰撞
    self:checkCollisionProps()
    -- 碰撞信息
    local collisionStatus = {}
    collisionStatus.xPos = moverPos.x
    collisionStatus.yPos = moverPos.y
    collisionStatus.isNeedMove = self:getNeedCheckCollsion()
    collisionStatus.isCollision = isCollsion
    return collisionStatus
end

function LDNDPet:lStNormal()
    if false == self:getIsActived() then return end

    self.iFlyAngle = self.iFlyAngle + 1
    self.iFlyAngle = (self.iFlyAngle % 720)
    local r = 10
    local tempX = r + r * math.cos(self.iFlyAngle * math.pi / 120)
    local tempY = r * .1 * math.sin(self.iFlyAngle * math.pi / 120)
    local a = ccpToAngle(ccp(tempX, tempY))
    local x, y = self.selfNode:getPosition()
    local posX, posY = clscast(self.pHero, 'CCNode'):getPosition()
    self.selfNode:setPosition(ccp(posX + tempX + self.normalPos.x, posY + tempY + self.normalPos.y))
    self.selfSprite:setMoverPosition(b2Vec2(x, y))
    self.selfSprite:setMoverPrePosition(b2Vec2(x, y))
end

function LDNDPet:lOnMove()
    if false == self:getIsActived() then return end

    local isNormal = false == self.isTouch
    local dt = true == isNormal and .1 or .01

    if self.fMoveTimer > dt then
        local offsetPos = true == isNormal and self.normalPos or self.attackPos
        -- 目标坐标
        local x, y = clscast(self.pHero, 'CCNode'):getPosition()
        local targetPos = ccp(x + offsetPos.x, y + offsetPos.y)
        -- 相差距离
        x, y = self.selfNode:getPosition()
        local pos = ccpSub(targetPos, ccp(x, y))

        -- 开始减速
        if true == isNormal and ccpLength(pos) < 50 then 
            self.fMoveTimer = self.fMoveTimer - 2 * self.dt
        end

        -- 到达目标
        local isCompleted = false

        if true == isNormal then
            isCompleted = (self.pHero:getFace() == DEF_FACE_RIGHT and pos.x <= 0) or (self.pHero:getFace() == DEF_FACE_LEFT and pos.x >= 0)
        else
            if self.serialId == 0 then
                isCompleted = pos.x <= 0
            else
                isCompleted = pos.x >= 0
            end
        end

        if true == isCompleted then
            self.fMoveTimer = 0.0
            self:lEndCurrentEvent()
            self:SendMsgNormal()
            return
        end

        -- 单位方向
        pos = ccpNormalize(pos)
        -- 加速前进
        pos = ccpMult(pos, math.pow(6, self.fMoveTimer * (true == isNormal and 1 or 5)))
        x, y = self.selfNode:getPosition()
        pos = ccpAdd(ccp(x, y), pos)
        -- 更新坐标
        self.selfNode:setPosition(pos)
        self.selfSprite:setMoverPosition(b2Vec2(pos.x, pos.y))
    end
    
end

-- 闪现特效
function LDNDPet:lOnShowing()
    if false == self:getIsActived() then return end

    if false == self:getIsHide() then
        if nil ~= self:getShowInfo() then
            local pEffect = DNDUiHelper:createCCBEffect(self:getShowInfo().effShow)
            pEffect:autoRemoveAnimation(true)
            pEffect:setPosition(self:getBodyPoint())
            self.selfNode:addChild(pEffect)
        end

        DNDUiHelper:fadeIn(clscast(self, 'CCObject'), 0.2)
    else
        self:setInvisible(true)
    end

    self:lStNormal()
    self.selfSprite:setMoverSpeed(b2Vec2(0, 0))
    clscast(self, 'CCSprite'):setRotation(0)
    self.isFlying = false
    self:setIsFlying(false)
    self.isShooting = false

    if false == self.isCheckingSkill then
        self.isCheckingSkill = true
        _.scheduleOnce(self, function() self:lCheckSkillUsefull() end, 1.0)
    end
end

-- 激光攻击（特效）
function LDNDPet:lOnLaserAttack()
    self:lEndCurrentEvent()
    self:setAnimation(DNDMonster.DEF_FLY, true)
    -- 特效
    local callback = function()
        self:lOnLaserAttackComplete()
    end
    local pEffect = DNDUiHelper:createCCBEffect("T_CW_DJS")
    pEffect:autoRemoveAnimation(true)
    pEffect:registerEndHandler(callback)
    _.addChild(self, pEffect)

    if self.pHero:getFace() == DEF_FACE_RIGHT then
        self.normalPos = self.tNormalPos[2]
    else
        self.normalPos = self.tNormalPos[1]
        pEffect:setRotationY(180)
    end

    local effectAttackCallback = function()
        self:onEffectAttack(pEffect)
    end
    _.scheduleOnce(self, effectAttackCallback, 0.1)
end

function LDNDPet:lOnLaserAttackComplete()
    self.normalPos = self.tNormalPos[self.serialId == 0 and 1 or 2]
    self:SendMsgNormal()
end

function LDNDPet:lShootHandler(strStartPos, strSpeed, face, attackDivideNum, shootType)
    if false == self:getIsActived() then return end

    local speed = _.strtoccp(strSpeed)
    local startPos = _.strtoccp(strStartPos)
    self:setIsHurtEnemy(false)
    self:setIsShowEffect(false)
    self:setStShootSpeed(ccp(speed.x, speed.y))
    local bone = self.selfSprite:getArmature():getBone("shootpoint")
    -- 转为世界坐标
    local ptWorld = _.convertToWorldSpaceAR(bone, ccp(0, 0))
    -- 把世界坐标转为gameFrontLayer的坐标系
    local petStartPos = _.convertToNodeSpace(self:getGameFrontLayer(), ptWorld)
    local tShootInfo = {
        startPos = startPos,
        speed = speed,
        face = face,
        attackDivideNum = attackDivideNum,
        shootType = shootType
    }
    
    local callback = function() self:lOnShootHandler(tShootInfo) end
    _.scheduleOnce(self, callback, 0.5)

    if nil ~= self:getShowInfo() then
        -- 跳起特效
        local pEffect = DNDUiHelper:createCCBEffect(self:getShowInfo().effJump)
        pEffect:autoRemoveAnimation(true)
        pEffect:setPosition(self:getBodyPoint())
        _.addChild(self, pEffect)
    end
end

function LDNDPet:lOnShootHandler(tShootInfo)
    if false == self:getIsActived() then return end

    self:lSendMsgFly(tShootInfo.startPos, tShootInfo.speed, tShootInfo.face)
end

function LDNDPet:lCheckSkillUsefull()
    self.isCheckingSkill = false
    if self:getSkillId() <= 0 then return end

    local pSkillParam = self:getSkillParams()
    if nil ~= pSkillParam and pSkillParam.subType == LDNDItemSkill.E_SUBTYPE_LARGER then
        pSkillParam.lastRound = pSkillParam.lastRound - 1
        if pSkillParam.lastRound <= 0 then
            local pScale = CCScaleTo:create(.5, self:getOrgScale())
            local pEase = CCEaseBounceIn:create(pScale)
            clscast(self, 'CCNode'):runAction(pEase)
            self:setAttack(self:getOrgAttack())
            CC_SAFE_DELETE(pSkillParam)
            self:setSkillParams(nil)
        end
    end
end

function LDNDPet:lSendMsgFly(startPos, speed, face)
    if false == self:getIsActived() then return end

    self:setIsClosePhysicalCheck(false)
    -- SHOOT_OR_FLY_STRUCT*
    local pShoot = self:getShootOrFlyStruct()
    pShoot.startPos = startPos
    pShoot.speed = b2Vec2(speed.x, speed.y)
    pShoot.face = face
    local pEvent = DNDBattleEvent:create(DNDPet.DEF_ST_ANGRY_FLY, 0)
    pEvent:setData(pShoot)
    self:SendEventToQueue(pEvent)
end

--endregion
