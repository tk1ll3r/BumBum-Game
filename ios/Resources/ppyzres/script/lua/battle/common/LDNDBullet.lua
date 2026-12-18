-- region LDNDBullet.lua
-- Author : sheng
-- Date   : 2015/12/28
-- 炮弹类

LDNDBullet = class("LDNDBullet", function()
    return DNDBullet:create()
end )

local m = LDNDBullet
m.iBulletUpdateSchedule = 0
-- 被结界反弹的次数
m.iReboundCount = 0
-- 连锁攻击存留时间
m.iChainTime = 0

m.pSelfNode = nil
m.pSelfSprite = nil
m.pChara = nil
m.iCharaType = -1
m.isMe = false
m.pSkillParams = nil
m.isCollisionEarth = false
m.iSpecialType = -1
m.iExplodeRadius = 0
m.isBigSkill = false
m.isFallDown = false
-- 风力大小
m.fWind = 0
-- 炮弹一开始的发射方向
m.isLeft = false

m.DEF_WB_TRACK_DISTANCE = 240

m.DEF_NORMAL = 0 -- 一般飞行
m.DEF_EXPLODE = 1 -- 爆炸
m.DEF_FREEZE = 2 -- 冰冻

m.E_FLYMODE_NORMAL = 0      -- 普通飞行模式
m.E_FLYMODE_TRACK = 1       -- 追踪飞行模式
m.E_FLYMODE_STRAINT = 2     -- 直线飞行模式
m.E_FLYMODE_STAY = 3        -- 保持

m.E_TYPE_NORMAL = -1   -- 普通
m.E_TYPE_FREEZE = 0    -- 冰冻
m.E_TYPE_TRACK = 1    -- 追踪
m.E_TYPE_GRENADE = 2    -- 手雷
m.E_TYPE_GAS = 3    -- 毒气瓶
m.E_TYPE_SMOKE = 4    -- 烟雾弹
m.E_TYPE_BLACK_HOLE = 5    -- 黑洞
m.E_TYPE_POISON_GAS = 6    -- 毒气
m.E_TYPE_SELF_BURNING = 7    -- 自爆
m.E_TYPE_TRACK_FIRE = 8    -- 散射+火堆
m.E_TYPE_RANGE_ATTACK = 9    -- 范围伤害
m.E_TYPE_TOTEM = 10   -- 神技图腾


function LDNDBullet:lBuildBullet(b2Vec2Pos,
        b2Vec2Speed,
        pGameFrontLayer,
        pChara,
        explodeRadius,
        isBigSkill,
        pReGuai,
        battleId,
        pNewSkillParams,
        isQuakeScreen)

    --[[ 这个函数还没有地方调用，先注释以防止在作用时混淆
    local pBullet = LDNDBullet.new()
    pBullet:autorelease()
    pBullet:setGameFrontLayer(pGameFrontLayer)
    pBullet:setChara(pChara)
    -- SKILL_PARAMS*
    local pSkillParams = nil
    -- 初始化技能参数
    if nil == pNewSkillParams then
        pSkillParams = DNDItemSkill:newSkillParams()
    else
        pSkillParams = DNDItemSkill:cloneSkillParams(pNewSkillParams)
    end

    pChara:setSkillLastRound(math.max(pSkillParams.lastRound, pSkillParams.explodeRound) + 3)
    -- 炮弹类型
    pBullet:setSpecialType(pSkillParams.bulletSpecialType)
    local aniName = pChara:getBulletInfo().aniName
    local explodeName = pChara:getBulletInfo().explodeName

    -- 炮弹信息
    if false == (pSkillParams.isLeader and pSkillParams.subType == LDNDItemSkill.E_SUBTYPE_SJ_MORE_BULLET) then
        if pSkillParams.bulletAniName ~= "" then aniName = pSkillParams.bulletAniName end
        if pSkillParams.bulletExplodeName ~= "" then explodeName = pSkillParams.bulletExplodeName end
    end

    pBullet:getBulletInfo().aniName = aniName
    pBullet:getBulletInfo().explodeName = explodeName
    pBullet:getBulletInfo().angryAniName = pChara:getBulletInfo().angryAniName
    -- 保存技能参数
    pBullet:setSkillParams(pSkillParams)
    pBullet:setShootType(1)
    pBullet:setBuildGuai(pReGuai)   -- 怪物
    pBullet:setBuildGuaiBattleId(battleId)
    pBullet:setIsBigSkill(isBigSkill)
    pBullet:setMoverSpeed(b2Vec2Speed)
    -- 判断炮弹落下状态
    pBullet:setIsFallDown(b2Vec2Speed.x == 0.0 and b2Vec2Speed.y ~= 0.0)
    pBullet:setStShootSpeed(ccp(b2Vec2Speed.x, b2Vec2Speed.y))

    if false == isBigSkill then
        -- 爆炸范围
        pBullet:setExplodeRadius(pSkillParams.explodeRadius > 0 and pSkillParams.explodeRadius or explodeRadius)
        pBullet:addAnimationToDict(DNDBullet.DEF_NORMAL, CCNode:create())

        -- 如果当前技能是信号弹，播放信号弹特效
        if false == pSkillParams.isLeader and LDNDItemSkill.E_SUBTYPE_SIGNAL_FlARE == pSkillParams.subType then
            pBullet:getSkillParams().bulletSpecialType = self.E_TYPE_NORMAL
            pBullet:setSpecialType(self.E_TYPE_NORMAL)
            pBullet:showSignalEffect()
        else
            pBullet:showEffect()
        end

    else
        -- 大招爆炸范围 SKILLINFO*
        local skillInfo = g_lglobal:getSkillById(pChara:getDNDItem(0).getId())
        -- 大招爆炸范围倍数
        local bigRadiusRate = 1.0

        if g_lglobal:getBattleGlobal():getCurrMapInfo().type ~= DEF_MAP_TYPE_NORMAL then
            bigRadiusRate = g_lglobal:lGetConfig('pveRadiusRateForBigskill')
        end

        pBullet:setExplodeRadius(nil == skillInfo and explodeRadius * 2.2 or skillInfo.param2 * bigRadiusRate)
        pBullet:showEffect(true)
    end

    pBullet:addAnimationToDict(DNDBullet.DEF_EXPLODE, CCNode:create())
    pBullet:setAnimation(DNDBullet.DEF_NORMAL)
    pBullet:playRepeat()
    local center = b2Vec2(pBullet:boundingBox().size.width * 0.5, pBullet:boundingBox().size.height * 0.5)
    pBullet:setMoverCenter(center)
    pBullet:setMoverRadius((pBullet:boundingBox().size.width) * 0.5)
    pBullet:setMoverPosition(b2Vec2Pos)
    pBullet:setPosition(ccp(b2Vec2Pos.x, b2Vec2Pos.y))
    pBullet:setIsQuakeScreen(isQuakeScreen)

    -- 追踪技能、强攻
    if pSkillParams.subType == LDNDItemSkill.E_SUBTYPE_FOLLOW or pChara:getWSAddHurt() > 0 then
        pBullet:getBulletAni():setScale(pBullet:getBulletAni():getScale() * 1.8)
        pBullet:setExplodeRadius(pBullet:getExplodeRadius() * pBullet:getBulletAni():getScale())
        pBullet:setScale(pBullet:getBulletAni():getScale())
    else
        pBullet:setScale(1.0)
    end

    pBullet.pSkillParams = pSkillParams
    pBullet.pSkillSubType = pSkillParams.subType
    return pBullet
    --]]
    return nil
end

function LDNDBullet:lOnEnterFromC()
    -- cclog("LDNDBullet.lOnEnterFromC");
    self.pSelfSprite = nil;
    self.iBulletUpdateSchedule = 0;
    --[[
    if self.pSelfSprite ~= nil then
        return g_lglobal.tConstant.NOT_IMPL
    end
    --]]

    self:lOnEnter();

    return g_lglobal.tConstant.NOT_IMPL
end

function LDNDBullet:lOnEnter()
    if self.pSelfSprite ~= nil then
        return;
    end
    self.pSelfNode = clscast(self, 'CCNode')
    self.pSelfSprite = clscast(self, 'DNDSprite')
    self.pChara = self:getChara()
    self.iCharaType = self.pChara:getCharaType()
    self.iSpecialType = self:getSpecialType()
    self.fWind = self:lGetGameLayer():getWind().x
    self.isLeft = self.pSelfSprite:getMoverSpeed().x < 0
    self.iExplodeRadius = self:getExplodeRadius()
    self.isMe = g_lglobal:lIsMe(self.pChara:getPlayerId())
    self.isBigSkill = self:getIsBigSkill()
    self.isFallDown = self:getIsFallDown()

    local pSkillParams = self:lGetSkillParams()
    if pSkillParams.type == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_GUN_LIGHTNING_3 and pSkillParams.bulletAniName == "" then
        local pAni = self:getBulletAni()
        _.setVisible(pAni, false)
    end

    -- 追踪技能、强攻
    if pSkillParams.subType == LDNDItemSkill.E_SUBTYPE_FOLLOW or self.pChara:getWSAddHurt() > 0 then
        local pAni = self:getBulletAni()
        local pNewScale = 1.3
        pAni:setScale(pNewScale)
        self:setExplodeRadius(self:getExplodeRadius() * pNewScale)
        self:setScale(pNewScale)
    else
        self:setScale(1.0)
    end

    -- 如果处理隐身状态，记录发射坐标
    if true == self.pChara:getIsHide() then
        local playerId = self.pChara:getPlayerId()
        if nil == g_lglobal:getBattleGlobal().tHideShootPos[playerId] then
            g_lglobal:getBattleGlobal().tHideShootPos[playerId] = _.getPosition2(self.pChara)
        end
    end

    if self.iBulletUpdateSchedule == 0 then
        local iBulletUpdateSchedule = 0;
        local callback = function(dt)
            if self.lUpdate ~= nil then
                self:lUpdate(dt)
            elseif iBulletUpdateSchedule > 0 then
                CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(iBulletUpdateSchedule)
                cclog("error DNDBullet lUpdate is nil");
            end
        end
        iBulletUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(callback, .01, false);
        self.iBulletUpdateSchedule = iBulletUpdateSchedule;
    end
end

function LDNDBullet:lOnExit()
    if self.iBulletUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iBulletUpdateSchedule)
        self.iBulletUpdateSchedule = 0;
    end
end

function LDNDBullet:lOnExitFromC()
   self:lOnExit();
   return g_lglobal.tConstant.NOT_IMPL;
end

--[[
@desc 判断该子弹是否常规子弹，毒气，火堆等爆炸前，是常规炸弹
--]]
function LDNDBullet:lIsBullet()
    if self.isCollisionEarth == false then
        return true
    end

    return g_lglobal.tConstant.NOT_IMPL
end

--[[
@desc 添加检测子弹是否爆炸
--]]
function LDNDBullet:lShowExplodeMarkEffect()
    self.isCollisionEarth = true
    return g_lglobal.tConstant.NOT_IMPL
end

function LDNDBullet:lShowEffect(bIsAngry)
    return g_lglobal.tConstant.NOT_IMPL;
end

function LDNDBullet:lUpdate(dt)
    self.iChainTime = self.iChainTime + dt
    local pSkillParams = self:lGetSkillParams()
    local iSubType = pSkillParams.subType
    if self.iChainTime > 1 and nil ~= pSkillParams and false == pSkillParams.isLeader and
        (iSubType == LDNDItemSkill.E_SUBTYPE_CHAIN_ATTACK or iSubType == LDNDItemSkill.E_SUBTYPE_LS) then
        self:lPlayExplode()
        self:lOnFinishExplode()
    end

    local pBattleGlobal = g_lglobal:lGetBattleGlobal()
    local tEl = pBattleGlobal.tBattleElements
    local pDoor = tEl[LBattleElements.TYPE_TIMESPACE_DOOR]
    local pMagicBall = tEl[LBattleElements.TYPE_MAGIC_BALL]
    local pTornadoAngle = tEl[LBattleElements.TYPE_TORNADO_ANGLE]
    local pTornadoSplit = tEl[LBattleElements.TYPE_TORNADO_SPLIT]

    -- 检测与时空门的碰撞
    if nil ~= pDoor and false == self.isFallDown then
        pDoor:lCheckTimespaceDoorCollision(self)
        -- 与魔法球的碰撞
    elseif nil ~= pMagicBall and false == self.isBigSkill and false == self.isFallDown then
        pMagicBall:lCheckMagicBallCollision(self)

        -- 与龙卷风的碰撞
    elseif nil ~= pTornadoAngle and false == self.isFallDown then
        pTornadoAngle:lCheckTornadoCollision(self)
    elseif nil ~= pTornadoSplit and false == self.isBigSkill and false == self.isFallDown then
        pTornadoSplit:lCheckTornadoCollision(self)
    end
end

function LDNDBullet:lUpdateBulletPosition()
    if self:getShootType() ~= 0 then
        local seqName = '';
        local pBulletAni = self:getBulletAni();
        if nil ~= pBulletAni then
            seqName = pBulletAni:getAniManager():getRunningSequenceName();
        end
        -- 手雷
        if self.iSpecialType == self.E_TYPE_GRENADE and seqName == 'c' then
            self.pSelfNode:setRotation(0)
        else
            local isFall = false
            local speed = self.pSelfSprite:getMoverSpeed()
            local speedX, speedY = speed.x, speed.y

            if false == self.isFallDown then
                local moverSpeed = self.pSelfSprite:getMoverSpeed()
                local mspeedX, mspeedY = moverSpeed.x, moverSpeed.y
                local iAngle = 0

                if speedX < 0 then
                    -- 解决风力影响炮弹翻转
                    if false == self.isLeft and self.fWind < 0 then
                        iAngle = - _.radiansToDegrees(ccpToAngle(ccp(mspeedX, mspeedY)))
                    else
                        iAngle = 180 - _.radiansToDegrees(ccpToAngle(ccp(mspeedX, mspeedY)))
                    end

                    self.pSelfNode:setRotation(iAngle)

                elseif speedX > 0 then
                    -- 解决风力影响炮弹翻转
                    if self.isLeft and self.fWind > 0 then
                        iAngle = 180 - _.radiansToDegrees(ccpToAngle(ccp(mspeedX, mspeedY)))
                    else
                        iAngle = - _.radiansToDegrees(ccpToAngle(ccp(mspeedX, mspeedY)))
                    end

                    self.pSelfNode:setRotation(iAngle)

                elseif speedY ~= 0.0 then
                    isFall = true
                end

            elseif speedY ~= 0.0 then
                isFall = true
            end

            if true == isFall and self.iCharaType == DEF_WB_GUAI then
                local rotation = .0

                if seqName == "a" then
                    rotation = speedY > 0 and -90.0 or 90.0
                elseif seqName == "b" then
                    rotation = speedY > 0 and 90.0 or -90.0
                end
                if seqName ~= "c" then self.pSelfNode:setRotation(rotation) end
            end
        end
    end

    local sceneSize = _.getContentSize(self:lGetGameLayer())
    local moverPos = self.pSelfSprite:getMoverPosition()
    local moverPosX, moverPosY = moverPos.x, moverPos.y

    if moverPosX < -100 or moverPosX >(sceneSize.width + 100)
        or moverPosY < -100 or moverPosY >(sceneSize.height + 2000) then
        if nil ~= self.pChara and self.isBigSkill then
            clscast(self.pChara, 'DNDHero'):onCancelBigSkill()
        end

        _.removeFromParentAndCleanup(self)
    end

    self.pSelfNode:setPosition(ccp(moverPosX, moverPosY))
    self.pSelfSprite:setMoverAcceleration(b2Vec2(0, 0))
end

-- b2Vec2
function LDNDBullet:lExplode(strPos)
    local newPosition = _.strtob2v(strPos)

    self:onBeforeExplode()
    self.pSelfSprite:setMoverPosition(newPosition)
    self.pSelfSprite:setMoverPrePosition(newPosition)
    self.pSelfSprite:setMoverSpeed(b2Vec2(0, 0))
    self:playEquiAudioExplode()

    local mapType = g_lglobal:lGetBattleGlobal():getCurrMapInfo().type

    if mapType == DEF_MAP_TYPE_NORMAL and nil ~= self.pChara and self.iSpecialType ~= self.E_TYPE_FREEZE then
        local playerId = self.pChara:getPlayerId()
        self:lGetGameLayer():drawBrokenMark(newPosition, self.iExplodeRadius, playerId)
        -- 地形同步
        self:lGetGameLayer():sendSynBrokenMark(newPosition, self.iExplodeRadius, playerId)
    end

    self:calcHurt(newPosition)

    if self.iSpecialType ~= 0 then
        self.pChara:hideSpecialEffect()
        local pChara = nil
        local hurtCharaAry = self:getHurtCharaAryPtr()
        local hurtCharaValAry = self:getHurtCharaValAryPtr()
        local hurtLen = hurtCharaAry:size()

        for i = 0, hurtLen - 1 do
            pChara = hurtCharaAry[i]
            break
        end

        if true == self.isBigSkill then
            local pHero = clscast(self.pChara, 'DNDHero')
            local pBigSkillLayer = pHero:getBigSkillLayer()

            if nil ~= pChara
                and(false == g_lglobal:getBattleGlobal():lCanBeAttack(pChara) or pChara:getHP() > 0)
                and nil ~= pBigSkillLayer then
                -- 大招开始
                pBigSkillLayer:hit(hurtCharaAry, hurtCharaValAry)
            else
                -- 取消大招暗屏
                pHero:onCancelBigSkill()
            end
        end

        self:lPlayExplode()
        local pSkillParams = self:lGetSkillParams()

        -- 连锁攻击
        if false == pSkillParams.isLeader and
            (pSkillParams.subType == LDNDItemSkill.E_SUBTYPE_CHAIN_ATTACK or pSkillParams.subType == LDNDItemSkill.E_SUBTYPE_LS) then
            local posX, posY = _.getPosition(self)
            _.setPosition(self, ccp(posX - 180.0, posY))
        else
            if nil ~= pChara then
                local posX, posY = _.getPosition(self)
                _.setPosition(self, ccp(posX, posY - 40))
            end
        end

        -- 如果是宠物攻击，打中了播放高兴，未打中播放沮丧
        if clscast(self.pChara, 'CCNode'):getTag() == DEF_OBJ_TYPE_PET then
            local pPet = clscast(self.pChara, 'DNDPet')
            pPet:sendMsgToPet(hurtLen > 0 and DNDMonster.DEF_ST_SUREWIN or DNDMonster.DEF_ST_LOSE, false)
        end
    else
        self.pSelfSprite:setAnimation(self.DEF_FREEZE)
    end

    self.pSelfNode:setRotation(0)
    self.pSelfSprite:playOnce()

    if true == self:getIsQuakeScreen() then
        self:lGetGameLayer():setSpring(_.getPosition2(self.pChara))
    end
end

-- ************************************
-- Method:    beforeExplode
-- Returns:   void
-- Desc 爆炸前预处理
-- ************************************
function LDNDBullet:lOnBeforeExplode()
    local pChara = self:getChara()

    if nil ~= pChara then
        pChara:onBeforeExplodeBullet(self)

        local mapType = g_lglobal:getBattleGlobal():getCurrMapInfo().type

        if mapType == DEF_MAP_TYPE_NORMAL or mapType == DEF_CHAPTER_TYPE_GUILPWAR then
            -- 设置爆炸贴图
            local changeMark = self:getChara():getBulletInfo().brokenMark
            local pSkillParams = self:getSkillParams()

            if pSkillParams and pSkillParams.bulletBrokenMark ~= "" and pSkillParams.subType ~= self.E_SUBTYPE_LF then
                changeMark = pSkillParams.bulletBrokenMark
            end

            if nil == pChara.brokenMark or pChara.brokenMark ~= changeMark then
                -- 保存当前brokeMark
                pChara.brokenMark = changeMark
                pChara:createBrokenMark(changeMark)
            end

        end
    end

end


function LDNDBullet:lPlayExplode()
    self.isCollisionEarth = true
    local bulletInfo = self:getBulletInfo()
    self.pSelfSprite:setAnimation(self.DEF_EXPLODE)
    self.pSelfNode:setRotation(0)
    self.pSelfNode:removeAllChildrenWithCleanup(true)
    local isExist = DNDUiHelper:isCCBEffectExist(bulletInfo.explodeName)

    -- 修正读不到资源时，炮弹不释放的问题
    if true == isExist then
        local pEffect = DNDUiHelper:createCCBEffect(bulletInfo.explodeName)
        pEffect:autoRemoveAnimation(true)

        local pBullet = self:getBulletAni()
        if nil ~= pBullet then
            _.setScale(pEffect, _.getScale(pBullet))
        end
        _.addChild(self, pEffect)

        local callback = function()
            self:lOnFinishExplode()
        end
        pEffect:registerEndHandler(callback)
        _.scheduleOnce(self, callback, 1);
    else
        self:lOnFinishExplode()
    end
end

function LDNDBullet:lOnFinishExplode()
    self.isCollisionEarth = true
    local pChara = self:getChara()

    if nil ~= pChara then
        pChara:onFinishExplodeBullet(self)
    end
    _.removeFromParentAndCleanup(self)
end

-- 检测结界
function LDNDBullet:lCheckAreaSkills()
    if self.iReboundCount > 2 then
        self:explode(self.pSelfSprite:getMoverPosition())
        return
    end

    local pGameLayer = g_lglobal:getGameFrontLayer()
    if nil == pGameLayer then return end

    local pSkillAreas = pGameLayer:getAreaSkills()
    local pAreaSkill = nil
    local distance = .0
    local pChara = self:getChara()
    local pSkillParams = self:getSkillParams()
    local pCharaPos = _.getPosition2(pChara)
    local selfPos = _.getPosition2(self)

    for i = 0, pSkillAreas:count() -1 do
        pAreaSkill = clscast(pSkillAreas:objectAtIndex(i), 'DNDSkillSprite')
        local pParams = clscast(pAreaSkill:getSkillParams(), 'SKILL_PARAMS')
        -- 判断发射炮弹的角色是否在结界内
        distance = ccpDistance(pCharaPos, _.getPosition2(pAreaSkill))

        repeat
            -- 在结界内，发射不受影响
            if distance < pParams.range then break end

            -- 角色不在结界内，则判断炮弹与结界的碰撞
            distance = ccpDistance(selfPos, _.getPosition2(pAreaSkill))

            if distance <= pParams.range then
                if true == self.isBigSkill then
                    -- 取消大招暗屏
                    clscast(pChara, 'DNDHero'):onCancelBigSkill()
                    _.setVisible(self, false)
                    self:lPlayExplode()
                    return
                else
                    self.iReboundCount = self.iReboundCount + 1

                    -- 设置参数
                    pSkillParams.subType = pParams.subType
                    pSkillParams.attackRateMax = pParams.attackRateMax

                    if pParams.hurtRate > 0 then
                        -- 增加n%的伤害
                        local attack = pChara:getOrgAttack() *(1.0 + pParams.hurtRate)
                        -- 攻击上限
                        local attackLimit = pParams.attackRateMax * pAreaSkill:getChara():getOrgAttack()
                        attack = attack > attackLimit and attackLimit or attack
                        pSkillParams.attack = attack
                    else
                        pSkillParams.attack = pChara:getAttack()
                    end

                    local speed = pChara:getShootSpeed(pCharaPos, selfPos, 1, nil)
                    self:setChara(pAreaSkill:getChara())
                    self.pSelfSprite:setMoverSpeed(speed)
                    self:setStShootSpeed(ccp(speed.x, speed.y))

                    local bulletInfo = self:getBulletInfo()
                    -- 更换炮弹表现
                    if pParams.bulletAniName ~= "" then
                        bulletInfo.aniName = pParams.bulletAniName
                        _.removeFromParentAndCleanup(self:getBulletAni())
                        CC_SAFE_RELEASE(self:getBulletAni())
                        self:setBulletAni(nil)
                    end

                    -- 更换炮弹爆炸时的表现
                    if pParams.bulletExplodeName ~= "" then
                        bulletInfo.explodeName = pParams.bulletExplodeName
                    end

                    -- 炮弹撞到结界时显示一个特效
                    if pParams.bulletBrokenMark ~= "" then
                        local pEff = DNDUiHelper:createCCBEffect(pParams.bulletBrokenMark)
                        pEff:autoRemoveAnimation(true)
                        pEff:setPosition(selfPos)
                        _.addChild(pGameLayer, pEff)
                    end

                    self:showEffect()
                end

            end
            -- if
        until true



    end
    -- for
end

function LDNDBullet:lCheckBlackHoleSkill(isClear)
    if self.iSpecialType ~= self.E_TYPE_BLACK_HOLE then return end

    local pBattleGlobal = g_lglobal:lGetBattleGlobal()
    local pMapInfo = pBattleGlobal:getCurrMapInfo()
    local pSkillParams = self:lGetSkillParams()
    -- PVE才显示
    local iMapType = nil ~= pMapInfo and pMapInfo.type or 0
    local range = pSkillParams.range > 0 and pSkillParams.range or self.DEF_WB_TRACK_DISTANCE
    local distance = 0.0
    -- 角色列表
    local heroList = pBattleGlobal:getHeroList()
    local guaiList = pBattleGlobal:getGuaiList()
    local len1 = heroList:count()
    local len2 = guaiList:count()
    local lenAll = len1 + len2
    local pChara = nil

    for i = 0, lenAll - 1 do
        if i < len1 then
            pChara = clscast(heroList:objectAtIndex(i), 'DNDCharacter')
        else
            pChara = clscast(guaiList:objectAtIndex(i - len1), 'DNDCharacter')
        end

        local isBigBoss = iMapType == DEF_MAP_TYPE_PVE and pBattleGlobal:lIsBigBoss(pChara) or pChara:isBoss()

        if false == isBigBoss and true == pBattleGlobal:lCanBeAttack(pChara) and pChara:getCamp() ~= self.pChara:getCamp() then
            local posX, posY = _.getPosition(self)
            distance = ccpDistance(ccp(posX, posY), _.getPosition2(pChara))

            if distance < range then
                if true == isClear then
                    pChara:onRemoveBlackHoleSkill(0)
                else
                    -- 设置不能移动
                    if pChara:getWSLastNoMoveRound() <= 0 then
                        local pSprite = clscast(pChara, 'DNDSprite')
                        local x, y = _.getPosition(self)
                        local mover = b2Vec2(x, y)
                        local r = pSkillParams.explodeRound + 1
                        pChara:setWSSkillType(LDNDWeaponSkill.E_WEAPONSKILL_TYPE_NOMOVE)
                        pChara:setWSLastFlyLock(r)
                        -- n回合不能移动
                        pChara:setFlyLockLastRound(r)
                        pChara:setWSLastNoMove(r)
                        pChara:setWSLastNoMoveRound(r)
                        pSprite:setMoverPosition(mover)
                        pSprite:setMoverPrePosition(mover)
                        local iSeed = 6 * i
                        local randomX = pBattleGlobal:lGetRandom(- iSeed, iSeed)

                        if randomX < -28 then
                            randomX = -28
                        elseif randomX > 28 then
                            randomX = 28
                        end
                        self:lCheckMoveByBlackHole(pChara, posX + randomX, posY + 15)

                        if true == g_lglobal:lIsMe(pChara:getPlayerId()) then
                            self:lGetHudLayer():disabledFlyItem(true)
                        end
                    end
                end
            end
        end
    end
end

function LDNDBullet:lCheckMoveByBlackHole(pChara, targetX, targetY)

    local completeCallback = function()
        _.setPosition(pChara, ccp(targetX, targetY))
        local p = clscast(pChara, 'DNDSprite')
        local b2v = b2Vec2(targetX, targetY)
        p:setMoverPosition(b2v)
        p:setMoverPrePosition(b2v)
        pChara:setIsAroundAttack(true)
    end

    local pComplateFunc = CCCallFunc:create(completeCallback)
    local pMove = CCMoveTo:create(.2, ccp(targetX, targetY))

    -- 移动到目标点
    local pMoveAry = CCArray:create()
    pMoveAry:addObject(pMove)
    pMoveAry:addObject(pComplateFunc)
    -- action事件
    pChara:runAction(CCSequence:create(pMoveAry))
end

function LDNDBullet:lGetGameLayer()
    return g_lglobal:lGetBattleGlobal():lGetGameLayer();
end

function LDNDBullet:lGetHudLayer()
    return g_lglobal:lGetBattleGlobal():lGetHudLayer();
end

function LDNDBullet:lGetSkillParams()
    if nil == self.pSkillParams then
        self.pSkillParams = self:getSkillParams()
    end

    return self.pSkillParams
end
-- endregion