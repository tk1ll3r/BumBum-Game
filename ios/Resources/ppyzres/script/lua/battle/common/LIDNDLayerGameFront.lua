--region LIDNDLayerGameFront.lua
--Author : sheng
--Date   : 2016/1/7
--GameFrontLayer基类

LIDNDLayerGameFront = class("LIDNDLayerGameFront", function()
    return IDNDLayerGameFront:create()
end)


local m = LIDNDLayerGameFront
-- 每次召唤怪累计
m.iCountBuildGuai = 0
m.AI_BASE_SHOOT_POWER = 30
-- 地形同步
m.tBreakenDatas = nil
m.isSyncBreakenData = false
m.tUpdateBrokenData = nil
m.isUpdateBrokenMark = false
m.iTriggerCount = 0
m.tChangeHero = {};

m.iAIStatus = 0
m.iMoveTime = 0
m.iUseItemStep = 0
m.iRandUseItemPlan = 1
m.iUseItemTime = 0
m.itemIndex = 1
m.iStattime = 1
m.iDelayMoveTime = 0
m.isLogic5 = false
m.isLogic6 = false
m.isLogic7 = false
-- 散射技能ID
m.iDivideSkillId = 0
--AI的攻击目标
m.pAiTarget = nil
m.gravityFly = nil
m.pTouches = nil

m.iDt = 0.033
m.MOVE_COUNT = 15

-- TOUCH事件
m.E_TS_NONE           = 0
m.E_TS_ZOOM           = 1
m.E_TS_MOVE_SCREAN    = 2
m.E_TS_MOVE_PLAYER    = 3
m.E_TS_PLAYER_SHOOT   = 4
m.E_TS_DONT_TOUCH     = 5
-- 事件
m.EVENT_ERROR                       = -1
m.EVENT_MOVE_PLAYER                 = 0
m.EVENT_DEATH                       = 1
m.EVENT_USE_SKILL_ITEM              = 2
m.EVENT_SHOOT                       = 3
m.EVENT_FLY                         = 4
m.EVENT_BIGSKILL                    = 5
m.EVENT_ROUND_PASS                  = 6
m.EVENT_NEXT_ROUND                  = 7
m.EVENT_UPDATE_ANGRYVALUE           = 8
m.EVENT_WAITNEXTROUND               = 9
m.EVENT_GAMEOVER                    = 10
m.EVENT_PLAYER_LOST                 = 11
m.EVENT_WAIT_NEW_SQUE               = 12
m.EVENT_SCR_NORMAL                  = 13
m.EVENT_SCR_ZOOM_TO_HERO            = 14
m.EVENT_SCR_FOLLOW_BULLET           = 15
m.EVENT_SCR_FOLLOW_HERO             = 16
m.EVENT_SCR_FOLLOW_CURRENT_CHARA    = 17
m.EVENT_SCR_CENTER_TO_HERO_NOW      = 18
m.EVENT_SCR_ZOOM_OUT                = 19
m.EVENT_SCR_STATUS_MAX              = 20
-- screen 事件
m.E_SCR_NORMAL                  = 0
m.E_SCR_SHOOTTING               = 1
m.E_SCR_WAIT_FOR_NEXT_ROUND     = 2
m.E_SCR_ZOOM_TO_HERO            = 3
m.E_SCR_FOLLOW_BULLET           = 4
m.E_SCR_FOLLOW_HERO             = 5
m.E_SCR_FOLLOW_CURRENT_CHARA    = 6
m.E_SCR_SPRING                  = 7
m.E_SCR_CENTER_TO_HERO_NOW      = 8
m.E_SCR_ZOOM_OUT                = 9
m.E_SCR_NONE                    = 10
m.E_SCR_STATUS_MAX              = 11

function LIDNDLayerGameFront:lOnEnter()
    self.tChangeHero = {};
end

function LIDNDLayerGameFront:lOnExit()
    self.iCountBuildGuai = 0
end

function LIDNDLayerGameFront:lAddChangeHero(pHero, iPretendIndex, iDeadPretendId)
    table.insert(self.tChangeHero, {pHero = pHero, iPretendIndex = iPretendIndex, iDeadPretendId = iDeadPretendId});
end

function LIDNDLayerGameFront:lCheckChangeHero(iPlayerId, iDeadPretendId)
    for k, v in pairs(self.tChangeHero) do
        if v.pHero:getPlayerId() == iPlayerId  and v.iDeadPretendId == iDeadPretendId then
            return false;
        end
    end
    return true;
end

function LIDNDLayerGameFront:lRecvCheckNetSpeed(buf)
    --[[
    local pHudLayer = self:lGetHudLayer()
    if nil == pHudLayer then return end

    if pHudLayer.iCheckSignalTime > 0 then
        local diffTime = os.time() - pHudLayer.iCheckSignalTime
        local iStatus = 1
        local isShow = false
        -- 比较网络时间，大于1秒算是网络卡顿
        if diffTime > 1 then
            iStatus = 0
            isShow = true
        end
        -- 显示自己的网络状态
        pHudLayer:lShowNetSpeed(isShow)
        -- 告诉服务器当前网络状态
        local sendData = LNetUpdateNetSpeed.new()
        sendData.iStatus = iStatus
        lSend(sendData, nil, false)
    end
    --]]
end

function LIDNDLayerGameFront:lRecvUpdateNetSpeed(buf)
    --[[
    local pNotScaleLayer = self:lGetNotScaleLayer()
    if nil == pNotScaleLayer then return end

    local myPlayerId = g_lglobal:lGetBattleGlobal():getMyHero():getPlayerId()
    for k, v in pairs(buf.tPlayerIds) do
        -- 过滤自己
        if v ~= myPlayerId then
            local isShow = buf.tStatus[k] == 0
            pNotScaleLayer:lShowNetSpeed(v, isShow)
        end
    end
    --]]
end

function LIDNDLayerGameFront:lSendEventToQueue(pEvent)
    local sceneId = g_lglobal:getNowSceneTag()
    --if pEvent:getType() ~= 7 or g_lglobal.SCENEID_PVPGAMESCENE == sceneId then
        clscast(pEvent, "CCObject"):autorelease()
    --end
    return g_lglobal.tConstant.NOT_IMPL
end

function LIDNDLayerGameFront:lBuildHero()
    local pHeroList = g_lglobal:lGetBattleGlobal():getHeroList()
    local pHero = nil

    for i = 0, pHeroList:count() - 1 do
        local pHero = clscast(pHeroList:objectAtIndex(i), 'DNDHero')
        if pHero:getCtrlType() == DEF_WB_CTRL_AI then
            local vMultBuildInfo = pHero:getVMultBuildInfo()
            for i = 0, vMultBuildInfo:size() - 1 do
                local buildInfo = vMultBuildInfo[i]
                local pSkillParams = buildInfo.pPretendSkillParams
                if nil ~= pSkillParams then
                    -- 两颗星才能使用技能
                    if buildInfo.pretendStar > 1 then
                        -- 外装技能参数信息
                        pSkillParams.skillCount = 10
                    end
                end --pSkillParams
            end
        end
    end

    return g_lglobal.tConstant.NOT_IMPL
end

function LIDNDLayerGameFront:lRandomMove()
    local randMove = math.random(0, 100)
    if randMove < 50 then
        self.iAIStatus = DEF_AI_MOVE_LEFT
        self.iMoveTime = math.random(0, self.MOVE_COUNT)
    else
        self.iAIStatus = DEF_AI_MOVE_RIGHT
        self.iMoveTime = math.random(0, self.MOVE_COUNT)
    end
end

function LIDNDLayerGameFront:lAICtrlNone(isPVP)
    local pCurrHero = self:GetCurrentHero()
    local isShootMe = false
    -- 找目标
    self.pAiTarget, isShootMe = self:lGetAiTarget(pCurrHero)
    local isShowNoSkill = false;
    if pCurrHero.lIsShowEffectBySkillType ~= nil then
        isShowNoSkill = pCurrHero:lIsShowEffectBySkillType(LDNDWeaponSkill.E_WEAPONSKILL_TYPE_THUNDER_AND_NO_SKILL);
    end

    if true == isPVP then
        --如果当前有雷电，机器人应该优先飞行
        if false == isShowNoSkill then
            local pBattleGlobal = g_lglobal:lGetBattleGlobal();
            local thunderElement = pBattleGlobal.tBattleElements[LBattleElements.TYPE_THUNDER];
            if nil ~= thunderElement then
                if true == thunderElement:lCheckThunderAttack(pCurrHero) then
                    self.iAIStatus = DEF_AI_FLY;
                    self.iUseItemStep = 0;
                    return;
                end
            end
        end

        -- 如果机器人被击中，对方能力比较强，下一回合50%移动位置
        if true == isShootMe then
            local isPowerful = self:lIsPowerfulEnemy(pCurrHero, self.pAiTarget)
            local randMove = math.random(0, 100)
            if true == isPowerful and randMove > 50 then
                self:lRandomMove()
                return
            end
        end

        -- 如果机器人处理隐身状态，优先移动或飞行
        -- 机器人三回合后打不到敌人，优先移动或飞行
        if true == pCurrHero:getIsHide() or pCurrHero.iMissHitCount > 2 then
            local r = math.random(0, 100)
        
            if r < 80 or true == isShowNoSkill then
                self:lRandomMove()
            else
                self.iAIStatus = DEF_AI_FLY
                self.iUseItemStep = 0
            end

            if pCurrHero.iMissHitCount > 3 then pCurrHero.iMissHitCount = 0 end
            return
        end
    end

    local dis = 10 
    self.isLogic5 = false
    self.isLogic6 = false
    self.isLogic7 = false
    -- L7：玩家跟玩家距离太近的时候，需要100%打中
    if nil ~= self.pAiTarget then
        local distance = ccpDistance(_.getPosition2(pCurrHero), _.getPosition2(self.pAiTarget))
        if distance < 600 then
            self.isLogic7 = true
        end
    end

    -- L6：如果机器人打中了玩家，下一次子弹直接攻击上一次的攻击点，并且在一定范围内自动调整攻击点，调整到最靠近玩家站点，
    --   ：如果被攻击的玩家或者机器人移动了，取消这个逻辑
    if nil ~= pCurrHero.tAttackInfo then
        -- 根据被攻击的角色，获取当前最新位置
        local pChara = self:getCharaById(pCurrHero.tAttackInfo[1])
        if nil ~= pChara then
            local pos = _.getPosition2(pChara)
            -- 上次击中时的位置
            local prevPos = pCurrHero.tAttackInfo[2]
            -- 没移动过
            if (pos.x > prevPos.x - dis and pos.x < prevPos.x + dis) and (pos.y > prevPos.y - dis and pos.y < prevPos.y + dis) then
                self.isLogic6 = true
            else
                pCurrHero.isResetRandomPlace = true
            end
        end
                
        pCurrHero.tAttackInfo = nil
    end

    -- L5：如果机器人发射子弹，发射点在爆炸范围内，并且子弹爆炸后伤害到机器人
    --   ：如果敌方在机器人垂直下方(下方一定范围内)优先飞行或者移动,否则选择高抛
    if false == isShowNoSkill then
        if false == self.isLogic6 then
            if nil ~= self.pAiTarget then
                local targetPos = _.getPosition2(self.pAiTarget)
                local currHeroPos = _.getPosition2(pCurrHero)
                if targetPos.x > currHeroPos.x - 200 and targetPos.x < currHeroPos.x + 200 then
                    self.isLogic5 = true
                    if targetPos.y < currHeroPos.y - 200 then
                        -- 优先飞行
                        self.iAIStatus = DEF_AI_FLY
                        self.iUseItemStep = 0
                        return
                    end
                end
            end
        else
            self.iAIStatus = DEF_AI_SKILL
            self.iUseItemStep = 0
            return
        end
    end

    local isMeSkill = false
    local itemids = nil
    local isPretendSkills = nil

    if true == isPVP and false == isShowNoSkill then
        -- 有场景道具，就用
        local pHudLayer = self:getGameScene():getHudLayer()
        local isMe = g_lglobal:lIsMe(pCurrHero:getPlayerId())
        -- 公会战
        local isGuildBattle = g_lglobal:lGetBattleGlobal():isGuildPvp()
        -- 天梯战
        local isKingPvp = g_lglobal:lGetBattleGlobal():isKingPvp()
        local skillId = DEF_NULL_SKILL_ID
        local isPretendSkill = 0
        local pSkillInfo = nil
        local vPropSkillIds = pCurrHero:getPropSkillIds()
        local propSkillIdsCount = vPropSkillIds:size()
        itemids = LShortVector.new()
        isPretendSkills = LByteVector.new()

        for i = 0, propSkillIdsCount - 1 do
            while true do
                isPretendSkill = (i == DEF_CLOTH_PROP_INDEX) and 1 or 0
                skillId = vPropSkillIds[i]
                pSkillInfo = g_lglobal:getSkillById(skillId)

                if nil == pSkillInfo then break end

                -- 单体治疗道具
                if pSkillInfo.subtype == LDNDItemSkill.E_SUBTYPE_BLOODS then
                    local nHp = pCurrHero:getMaxHP() - pCurrHero:getHP()
                    -- 回血有超出就先不出治疗
                    if pSkillInfo.param1 > nHp then break end
                end

                -- 如果是外装技能，技能数量减1
                if isPretendSkill > 0 and false == isMe then
                    local pSkillParams = pCurrHero:getCurrClothSkill()

                    if nil == pSkillParams 
                        --or false == pCurrHero:getIsUsePretendSkill() 
                        or pSkillParams.skillCount <= 0
                        or (self:getRoundNum() ~= 1 and pSkillParams.currCd > 0 and false == pSkillParams.isNew) then 
                            
                        break --continue
                    else
                        -- 30%使用英雄外装技能
                        local iRandom = math.random(0, 10000)
                        if iRandom > 2000 then break end
                    end

                    -- 公会战，是自己的小伙伴，就扣除自己的外装技能数量
                    if (true == isGuildBattle or true == isKingPvp) and pCurrHero:getCamp() == g_lglobal:getBattleGlobal():getMyHero():getCamp() then
                        g_lglobal:getAccount():refreshBagItemByItemId(pCurrHero:getWaiClothInfo().ref_item_id, -1)
                    end

                    pSkillParams.skillCount = pSkillParams.skillCount - 1
                    pSkillParams.isNew = false -- 标志为使用状态
                end

                if true == isMe then
                    local imgProps = clscast(pHudLayer:getPropsAry():objectAtIndex(i), 'ImageView')

                    if nil ~= imgProps and true == imgProps:isTouchEnabled() then
                        isMeSkill = true
                        pHudLayer:lOnPropsItemClick(imgProps, TOUCH_EVENT_ENDED)
                    end
                else
                    if true == isPVP then
                        self:lSendMsgUseSkill(pCurrHero:getCharaType(), pCurrHero:getPlayerId(), skillId)
                    else
                        self:SendMsgUseSkill(pCurrHero:getCharaType(), pCurrHero:getPlayerId(), skillId)
                    end

                    itemids:push_back(skillId)
                    isPretendSkills:push_back(isPretendSkill)
                end

                if 0 == isPretendSkill then 
                    vPropSkillIds[i] = DEF_NULL_SKILL_ID
                    pCurrHero:setPropSkillIds(vPropSkillIds)
                end

                break --跳出while
            end --while
        end --for

        vPropSkillIds:delete()
    end --true == isPVP

    if true == isMeSkill then
        self.iAIStatus = DEF_AI_SKILL
    elseif nil ~= itemids and itemids:size() > 0 then
        self:sendProtocalSkillEquip(itemids, isPretendSkills, true, pCurrHero, 0)
        self.iAIStatus = DEF_AI_SKILL
    elseif isPVP == true then
        local r = math.random(0, 100)

        if r < 10 then
            self:lRandomMove()
        elseif r < 90 or true == isShowNoSkill then
            self.iAIStatus = DEF_AI_SKILL
            self.iUseItemStep = 0
        else
            self.iAIStatus = DEF_AI_FLY
            self.iUseItemStep = 0
        end
    else
        self.iAIStatus = DEF_AI_SKILL
        self.iUseItemStep = 0
    end

    if nil ~= itemids then
        itemids:delete()
        isPretendSkills:delete()
    end
end

function LIDNDLayerGameFront:lAICtrlMove(isPVP)
    local onMoveComplete = function()
        local r = math.random(0, 100)

        if r < 90 then
            self.iAIStatus = DEF_AI_SKILL
        else
            self.iAIStatus = DEF_AI_FLY
            self.iUseItemStep = 0
        end
    end

    if self.iMoveTime > 0 then
        self.iDelayMoveTime = self.iDelayMoveTime + self.iDt
                              
        if self.iDelayMoveTime > 0.25 then
            local isLeft = self.iAIStatus == DEF_AI_MOVE_LEFT
            local leftOrRight = true == isLeft and 1 or 0
            local pCurrHero = self:GetCurrentHero()
            local startPos = clscast(pCurrHero, 'DNDSprite'):getMoverPosition()
            local isCanMove = self:lCheckCanMove(startPos, isLeft)
            --cclog("isCanMove:" .. (isCanMove and "true" or "false") .. " isLeft:" .. (isLeft and "true" or "false"))

            if true == isCanMove then
                local moveCount = 5
                self:lSendMsgMove(pCurrHero:getCharaType(), pCurrHero:getPlayerId(), startPos, leftOrRight, moveCount)
                local sendData = LNetPVPPlayerMove.new()
                sendData.iBattleId = g_lglobal:getBattleGlobal():getBattleId()
                sendData.iPlayerId = pCurrHero:getPlayerId()
                sendData.iMoveCount = moveCount
                sendData.iCurPositionX = startPos.x
                sendData.iCurPositionY = startPos.y
                local tMoveStep = { leftOrRight }
                sendData.tMoveStep = tMoveStep
                lSend(sendData, nil, false)

                self.iMoveTime = self.iMoveTime - 1
                self.iDelayMoveTime = 0
            else
                onMoveComplete()
            end
        end
    else
        onMoveComplete()
    end
end

function LIDNDLayerGameFront:lAICtrlBigSkill(isPVP)
    if self.iUseItemStep == 0 then
        local pCurrHero = self:GetCurrentHero()

        if pCurrHero:getSP() >= pCurrHero:getMaxSP() then
            if true == isPVP then
                self:lSendMsgUseBigSkill()
                local sendData = LNetPVPBigSkill.new()
                sendData.iBattleId = g_lglobal:getBattleGlobal():getBattleId()
                sendData.iPlayerId = pCurrHero:getPlayerId()
                lSend(sendData, nil, false)
            else
                self:SendMsgUseBigSkill()
                local sendData = LNetPVEBigSkill.new()
                sendData.iBattleId = g_lglobal:getBattleGlobal():getBattleId()
                sendData.iPlayerOrGuai = pCurrHero:getCharaType()
                sendData.iPlayerId = pCurrHero:getPlayerId()
                lSend(sendData, nil, false)
            end
        end

        self.iUseItemStep = 1
        self.iUseItemTime = 1.0

    elseif self.iUseItemStep == 1 then
        self.iUseItemTime = self.iUseItemTime - self.iDt
            
        if self.iUseItemTime < 0 then
            self.iAIStatus = DEF_AI_SHOOT
        end
    end
end

function LIDNDLayerGameFront:lAICtrlFly(isPVP)
    local pCurrHero = self:GetCurrentHero()
    local flyRound = pCurrHero:getFlyLockLastRound()
        
    if self.iUseItemStep == 0 and flyRound > 0 then
        pCurrHero:setFlyLockLastRound(flyRound - 1)

        if true == self.isLogic5 and true == isPVP then
            self:lRandomMove()
        else
            self.iAIStatus = DEF_AI_SHOOT
        end
        return
    end

    if self.iUseItemStep == 0 then            
        pCurrHero:setFlyLockLastRound(2)
        pCurrHero:setFly(true)
          
        if true == isPVP then
            local sendData = LNetPVPUseFly.new()
            sendData.iBattleId = g_lglobal:getBattleGlobal():getBattleId()
            sendData.iPlayerId = g_lglobal:getBattleGlobal():getMyHero():getPlayerId()
            sendData.iCurrentPlayerId = pCurrHero:getPlayerId()
            lSend(sendData, nil, false)
        else
            local sendData = LNetPVEUseFly.new()
            sendData.iBattleId = g_lglobal:getBattleGlobal():getBattleId()
            sendData.iPlayerId = pCurrHero:getPlayerId()
            sendData.iPlayerOrGuai = pCurrHero:getCharaType()
            lSend(sendData, nil, false)
        end

        self.iUseItemStep = 1
        self.iUseItemTime = 1

    elseif self.iUseItemStep == 1 then
        self.iUseItemTime = self.iUseItemTime - self.iDt

        if self.iUseItemTime < 0.5 then
            self:lAICtrlForFly(isPVP)
            self.iAIStatus = DEF_AI_NONE
            --self.iStattime = 4
        end
    end
end

function LIDNDLayerGameFront:lAICtrlForFly(isPVP)
    local pCurrHero = self:GetCurrentHero()
    local pCurrHeroSprite = clscast(pCurrHero, 'DNDSprite')
    local moverPos = pCurrHeroSprite:getMoverPosition()
    local moverPrePos = pCurrHeroSprite:getMoverPrePosition()
    local dis = _.getDistance(moverPos.x, moverPos.y, moverPrePos.x, moverPrePos.y)
    if dis > 0.5 then return end

    local p = clscast(pCurrHero, 'CCNode'):getAnchorPoint()
    local pHero = nil
    local pHeros = self:getHeros()
    local heroCount = pHeros:count()

    -- 保证不飞行到敌方身边
    local expPos = nil ~= self.pAiTarget and _.getPosition2(self.pAiTarget) or nil
    local landingPos = self:lGetLandingPosition(expPos, moverPos)
    local ePos = b2Vec2(landingPos.x, landingPos.y)
    local face = 0
    local angle = 0
    local pCurrHeroPosX = _.getPosition(pCurrHero)

    if ePos.x <= pCurrHeroPosX then
        face = DEF_FACE_LEFT
        angle = -math.random(40, 60) - 90
        p.x = p.x - 40
        p.y = p.y + 30 * 2
    else
        face = DEF_FACE_RIGHT
        angle = - math.random(40, 60)
        p.x = p.x + 40
        p.y = p.y + 30 * 2
    end

    local power = (1 + math.random(0, 3)) * _.getScale(self)
    local speed = ccpForAngle(_.degreesToRadians(-angle))
    -- CCAffineTransform
    local tranf = clscast(pCurrHero, 'CCNode'):nodeToParentTransform()
    local startPos = p
    startPos = CCPointApplyAffineTransform(startPos, tranf)
    tranf.tx = 0
    tranf.ty = 0
    speed = CCPointApplyAffineTransform(speed, tranf)
    local dis, speedNormal = _.b2Normalize(b2Vec2(speed.x, speed.y))
    local sPos = b2Vec2(startPos.x, startPos.y)
    local isGet = false
    speedNormal = self:lGetStartSpeedNormal2(sPos, ePos, speedNormal)
    isGet, power = self:lGetStartSpeedPowerWithSpeedNormal(speedNormal, sPos, ePos, power)
    speedNormal.x = speedNormal.x * power
    speedNormal.y = speedNormal.y * power

    self:lSendProtocolFly(pCurrHero, startPos, speedNormal, face, isPVP)
end

function LIDNDLayerGameFront:lOnAiShoot(pCurrHero, isPVP)
    local pCurrHeroSprite = clscast(pCurrHero, 'DNDSprite')

    if true == isPVP then
        local moverPos = pCurrHeroSprite:getMoverPosition()
        local moverPrePos = pCurrHeroSprite:getMoverPrePosition()
        local dis = _.getDistance(moverPos.x, moverPos.y, moverPrePos.x, moverPrePos.y)
        if dis > 0.5 then return end
    end

    local p = clscast(pCurrHero, 'CCNode'):getAnchorPoint()
    
    if nil == self.pAiTarget then
        -- 找目标
        self.pAiTarget = self:lGetAiTarget(pCurrHero)
    end
    local pHero = self.pAiTarget
    if nil == pHero then return end
    self.pAiTarget = nil

    local targetPos = nil;
    local currHeroPos = _.getPosition2(pCurrHero)

    --如果当前有时空之门,那么机器人瞄准的位置需要通过时空之门计算
    --找到敌方最近的时空之门,计算偏移位置,根据自己最近的时空之门，算出目标位置
    local pBattleGlobal = g_lglobal:lGetBattleGlobal();
    local doorElement = pBattleGlobal.tBattleElements[LBattleElements.TYPE_TIMESPACE_DOOR];
    local isDoorAngle = false;
    local doorMinAngle, doorMaxAngle = 0;
    if nil ~= doorElement then
       local targetOffsetX, targetOffsetY = doorElement:lGetNearDoorOffsetPos(pHero); 
       local currDoorX, currDoorY = doorElement:lGetNearDoorPos(pCurrHero);
       if currDoorX > currHeroPos.x then
           doorMinAngle = _.radiansToDegrees(ccpToAngle(ccpSub(currHeroPos, ccp(currDoorX, currDoorY - 115))));
           doorMaxAngle = _.radiansToDegrees(ccpToAngle(ccpSub(currHeroPos, ccp(currDoorX, currDoorY + 115))));
       else
           doorMinAngle = _.radiansToDegrees(ccpToAngle(ccpSub(ccp(currDoorX, currDoorY - 115), currHeroPos)));
           doorMaxAngle = _.radiansToDegrees(ccpToAngle(ccpSub(ccp(currDoorX, currDoorY + 115), currHeroPos)));
       end

       if doorMinAngle < 0 then
            doorMinAngle = 180 + doorMinAngle;
            doorMaxAngle = 180 + doorMaxAngle; 
       end

       if doorMinAngle > 90 then
           doorMinAngle = 180 - doorMinAngle;
           doorMaxAngle = 180 - doorMaxAngle; 
       end

       targetPos = ccp(currDoorX - targetOffsetX, currDoorY - targetOffsetY);
       isDoorAngle = true;
    else
       targetPos = _.getPosition2(pHero)
    end

    
    local pHeros = self:getHeros()
    local heroCount = pHeros:count()
    -- 根据智商计算命中率（0 ~ 100）
    local hitRate = pCurrHero:getIQ()
    -- 落点半径范围
    local hitRadius = (100 - hitRate) * 6
    local iRandomPlace = 0
    
    if true == pCurrHero.isResetRandomPlace then
        iRandomPlace = 200
    else
        iRandomPlace = pCurrHero.iRandomPlace - 25
        if iRandomPlace < 0 then iRandomPlace = 0 end
    end
    -- 更新数值
    pCurrHero.iRandomPlace = iRandomPlace
    pCurrHero.isResetRandomPlace = false

    hitRadius = hitRadius + iRandomPlace
    
    local offsetX = math.random((-hitRadius), hitRadius)
    local ePos = nil
    -- 对方隐身后，攻击原来的位置，如果对方开炮了，攻击发炮的位置
    if true == pHero:getIsHide() then
        -- 取敌方的坐标
        local pHideSkillParams = pHero:getHideSkillParams()
        -- 上次射击过
        local hideShootPos = g_lglobal:getBattleGlobal().tHideShootPos[pHero:getPlayerId()]

        if nil ~= hideShootPos then
            pHideSkillParams.signalStartPos = hideShootPos
            g_lglobal:getBattleGlobal().tHideShootPos[pHero:getPlayerId()] = nil
        end
        ePos = b2Vec2(pHideSkillParams.signalStartPos.x, pHideSkillParams.signalStartPos.y)

    else
        ePos = b2Vec2(targetPos.x, targetPos.y + 35)
    end                  

    if true == self.isLogic6 then 
        offsetX = 0 
        self.isLogic6 = false
    elseif true == self.isLogic7 then
        offsetX = 0 
        self.isLogic7 = false
    end
    
    ePos.x = ePos.x + offsetX

    local sA, eA = 40, 60
    -- 有风时，角度要偏低些
    local w = self:getWind()
    if w.x ~= 0 or w.y ~= 0 then sA, eA = 10, 30 end

    if true == isDoorAngle then
        sA = doorMinAngle;
        eA = doorMaxAngle; 
    end

    local face = 0
    local angle = 0
    if ePos.x <= currHeroPos.x then
        face = DEF_FACE_LEFT
        angle = - math.random(sA, eA) - 90
        p.x = p.x - 40
        p.y = p.y + 30 * 2
    else
        face = DEF_FACE_RIGHT
        angle = - math.random(sA, eA)
        p.x = p.x + 40
        p.y = p.y + 30 * 2

        -- 新手关卡固角度，处理机器人会打到主角的问题
        local pHudLayer = self:getGameScene():getHudLayer()
        if true == pHudLayer.isNoviceMap then
            angle = -45
        end
    end

    -- 高抛
    if true == self.isLogic5 then
        angle = angle - 15
    end

    local power = (1 + math.random(0, 3)) * _.getScale(self) * 0.9
    local speed = ccpForAngle(_.degreesToRadians(-angle))
    -- CCAffineTransform
    local tranf = clscast(pCurrHero, 'CCNode'):nodeToParentTransform()
    local startPos = p
    startPos = CCPointApplyAffineTransform(startPos, tranf)
    tranf.tx = 0
    tranf.ty = 0
    speed = CCPointApplyAffineTransform(speed, tranf)
    local dis, speedNormal = _.b2Normalize(b2Vec2(speed.x, speed.y))
    local sPos = b2Vec2(startPos.x, startPos.y)
    local isGet = false
    isGet, power = self:lGetStartSpeedPowerWithSpeedNormal(speedNormal, sPos, ePos, power)

    if false == isGet then
        speedNormal = self:lGetStartSpeedNormal(sPos, ePos, speedNormal)
        isGet, power = self:lGetStartSpeedPowerWithSpeedNormal(speedNormal, sPos, ePos, power)
    end

    if power > LIDNDLayerGameFront.AI_BASE_SHOOT_POWER then 
        power = LIDNDLayerGameFront.AI_BASE_SHOOT_POWER 
    end

    speedNormal.x = speedNormal.x * power
    speedNormal.y = speedNormal.y * power
    local currPretendId = pCurrHero:getCurrBuildInfo().pretendId
    self:lSendProtocolShoot(pCurrHero, startPos, speedNormal, face, currPretendId, isPVP)
end

-- ai获取攻击目标
function LIDNDLayerGameFront:lGetAiTarget(pCurrHero)
    local pHero = nil
    local pHeros = self:getHeros()
    local heroCount = pHeros:count()
    local isShootMe = false

    if heroCount == 2 then
        for i = 0, heroCount - 1 do
            pHero = clscast(pHeros:objectAtIndex(i), 'DNDHero')

            if pHero:getCamp() ~= pCurrHero:getCamp() and false == pHero:getIsDead() and false == pHero:getLoseNet() then
                break
            end

            pHero = nil
        end
    else
        -- 反击第一个攻击我的人
        pHero = pCurrHero:getFirstCharaShootedMe()
        if nil == pHero then 
            pHero = pCurrHero:getCanBeShootedChara() 
        else
            isShootMe = true
        end
    end

    if nil == pHero then
        pHero = pCurrHero:getOneGuai()
    end

    return pHero, isShootMe
end

-- 获取敌方血量最少的角色
function LIDNDLayerGameFront:lGetHpLessVsChara(myHero)
    local pHero = self:lGetHpLessVsHero(myHero)
    local pGuai = self:lGetHpLessVsGuai(myHero)
    local pChara = nil

    if nil == pGuai then
        pChara = pHero
    elseif nil == pHero then
        pChara = pGuai
    elseif nil ~= pHero and nil ~= pGuai then
        pChara = pHero:getHP() > pGuai:getHP() and pGuai or pHero
    end

    return pChara
end

-- 获取敌方血量最少的英雄
function LIDNDLayerGameFront:lGetHpLessVsHero(myHero)
    local pHero = nil
    local pHPLessHero = nil
    local iHp = 999999999
    local pHeros = self:getHeros()

    for i = 0, pHeros:count() - 1 do
        pHero = clscast(pHeros:objectAtIndex(i), 'DNDHero')

        if pHero:getCamp() ~= myHero:getCamp()
                and g_lglobal:getBattleGlobal():lCanBeAttack(pHero) and pHero:getHP() < iHp then
            pHPLessHero = pHero
            iHp = pHero:getHP()
        end
    end

    return pHPLessHero
end

-- 获取敌方血量最少的怪
function LIDNDLayerGameFront:lGetHpLessVsGuai(myHero)
    local pGuai = nil
    local pHPLessGuai = nil
    local iHp = 999999999
    local pGuais = self:getMonsters()

    for i = 0, pGuais:count() - 1 do
        pGuai = clscast(pGuais:objectAtIndex(i), 'DNDMonster')

        if pGuai:getCamp() ~= myHero:getCamp()
                and g_lglobal:getBattleGlobal():lCanBeAttack(pGuai) and pGuai:getHP() < iHp then
            pHPLessGuai = pGuai
            iHp = pGuai:getHP()
        end
    end

    return pHPLessGuai
end

-- b2Vec2, b2Vec2, b2Vec2
function LIDNDLayerGameFront:lGetStartSpeedNormal(startPos, endPos, speedNormal)
    local g = self:getGravityFly()
    local w = self:getWind()

    local a = b2Vec2(g.x + w.x, g.y + w.y)
    local reA = b2Vec2(-a.x, -a.y)
    local sNormal = _.b2Sub(startPos, endPos)
    local l0, reA = _.b2Normalize(reA)
    local l1, sNormal = _.b2Normalize(sNormal)
    local v = b2Vec2(reA.x - sNormal.x, reA.y - sNormal.y)
    local lenth = _.b2Normalize(v)
    local r = 2 + math.random(0, 100) % 2
    lenth = lenth / r
    speedNormal = b2Vec2(sNormal.x + v.x * lenth, sNormal.y + v.y * lenth)
    lenth, speedNormal = _.b2Normalize(speedNormal)
    return speedNormal
end

-- b2Vec2, b2Vec2, b2Vec2
function LIDNDLayerGameFront:lGetStartSpeedNormal2(startPos, endPos, SpeedNormal)
    local g = self:getGravityFly()
    local w = self:getWind()

    local a = b2Vec2(g.x + w.x, g.y + w.y)
    local reA = b2Vec2(-a.x, -a.y)
    local sNormal = _.b2Sub(startPos, endPos)
    local l0, reA = _.b2Normalize(reA)
    local l1, sNormal = _.b2Normalize(sNormal)
    local v = b2Vec2(sNormal.x - reA.x, sNormal.y - reA.y)
    local lenth = _.b2Normalize(v)
    local r = 2 + math.random(0, 100) % 2
    lenth = lenth / r
    speedNormal = b2Vec2(reA.x + v.x * lenth, reA.y + v.y * lenth)
    lenth, speedNormal = _.b2Normalize(speedNormal)
    return speedNormal
end

-- b2Vec2, b2Vec2, b2Vec2, float
function LIDNDLayerGameFront:lGetStartSpeedPowerWithSpeedNormal(speedNormal, startPos, endPos, power)
    local g = self:getGravityFly()
    local w = self:getWind()

    local a = b2Vec2(g.x + w.x, g.y + w.y)
    local reA = b2Vec2(-a.x, -a.y)
    local speed = speedNormal
    local s = _.b2Sub(startPos, endPos)
    local distance, sNormal = _.b2Normalize(b2Vec2(s.x, s.y))

    if distance <= 0 then
        power = 0
        return true, power
    end

    local length = _.b2Normalize(reA)

    if length <= 0 then
        local dot = _.b2Dot(speed, sNormal)

        if dot == 0 then
            power = 3.0
            return true, power
        else
            return false, power
        end
    end

    local E_S = _.b2Cross(speed, sNormal)
    local E_A = _.b2Cross(speed, reA)

    if E_S == 0 or E_A == 0 then
        return false, power
    end

    if E_S * E_A < 0.0 then
        local dt = math.sqrt(2.0 * (s.y * speed.x - s.x * speed.y) / (a.y * speed.x - a.x * speed.y))

        if dt <= 0 then
            return false, power
        end

        power = (s.x - 0.5 * a.x * dt * dt) / (speed.x * dt)
    else
        return false, power
    end

    return true, power
end

-- 参数是排除的落点
function LIDNDLayerGameFront:lGetLandingPosition(...)
    local args = {...}
    local pos, pos2
    local flag = false
    local player = DNDSprite:create()
    local inSide = false
    local index = 0
    local pBattleGlobal = g_lglobal:lGetBattleGlobal()
    local contentSize = _.getContentSize(self)
    player:setMoverCollisionType(DNDSprite.E_COLLISION_POINT)
    player:setMoverRadius(50)
    local breakCount = 0;

    repeat
        breakCount = breakCount + 1;
        local w = pBattleGlobal:lGetRandom(index)
        if w > 0 then w = w % 1600 end
        index = index + 1
        pos = b2Vec2(w + 250 + index, contentSize.height - 100)

        local needAgain = false
        for k, v in pairs(args) do
            if nil ~= v then
                if v.x > pos.x - 300 and v.x < pos.x + 300 then
                    needAgain = true
                    break
                end
            end
        end

        if false == needAgain then
            player:setMoverPosition(pos)
            player:setMoverPrePosition(pos)
            flag = self:getPixelByte():CheckCollision(player, nil, nil, inSide, false)

            if true == flag then
                flag = false
            else
                pos2 = pos

                for i = pos.y, 0, -1 do
                    pos2.y = i
                    player:setMoverPosition(pos2)
                    player:setMoverPrePosition(pos2)
                    flag = self:getPixelByte():CheckCollision(player, nil, nil, inSide, false)

                    if true == flag then break end
                end

                if true == flag then break end
            end

        end --if false == needAgain

        if breakCount > 50 then
            flag = false;
            return nil;
        end
        

    until (flag == true)

    return pos
end

function LIDNDLayerGameFront:lCheckCanStand(pos)
    local flag = false
    local inSide = false
    local player = DNDSprite:create()
    player:setMoverCollisionType(DNDSprite.E_COLLISION_POINT)
    player:setMoverRadius(50)
    -- 遍历x轴方向是否有碰撞点
    local posX, posY = pos.x, pos.y
    local pos0 = b2Vec2(posX, posY), nil, nil
    player:setMoverPosition(pos0)
    player:setMoverPrePosition(pos0)
    flag = self:getPixelByte():CheckCollision(player, nil, nil, inSide, false)
    return flag
end

-- CCPoint, boolean
function LIDNDLayerGameFront:lCheckCanMove(startPos, isLeft)
    local flag = false
    local inSide = false
    local player = DNDSprite:create()
    player:setMoverCollisionType(DNDSprite.E_COLLISION_POINT)
    player:setMoverRadius(50)

    local offsetX = true == isLeft and -1 or 1
    local posX, posY = startPos.x, startPos.y
    local pos0, pos1, pos2 = b2Vec2(posX, posY), nil, nil

    pos1 = pos0

    -- 遍历x轴方向是否有碰撞点
    for n = 1, 6 do
        pos1.x = pos1.x + offsetX
        player:setMoverPosition(pos1)
        player:setMoverPrePosition(pos1)
        flag = self:getPixelByte():CheckCollision(player, nil, nil, inSide, false)

        if true == flag then
            if true == flag then break end
        else
            pos2 = pos1

            for i = posY, 0, -1 do
                pos2.y = i
                player:setMoverPosition(pos2)
                player:setMoverPrePosition(pos2)
                flag = self:getPixelByte():CheckCollision(player, nil, nil, inSide, false)

                if true == flag then break end
            end
        end
    end

    return flag
end

function LIDNDLayerGameFront:lIsPowerfulEnemy(pCurrHero, pEnemy)
    if nil == pCurrHero or nil == pEnemy then return end

    if pEnemy:getOrgAttack() > pCurrHero:getOrgAttack() * 3 then
        return true
    end
    return false
end

-- 每局调用更新
function LIDNDLayerGameFront:lUpdatePerRound()
    -- DNDSkillSprite*
    local pSkill = nil
    -- SKILL_PARAMS*
    local pParams = nil
    local pAreaSkills = self:getAreaSkills()

    for i = pAreaSkills:count() - 1, 0, -1 do
        pSkill = clscast(pAreaSkills:objectAtIndex(i), 'DNDSkillSprite')
        pParams = pSkill:getSkillParams()
        pParams.cd = pParams.cd - 1
        pSkill:setSkillParams(pParams)

        -- 更新结界技能回合数
        if pParams.cd <= 0 then
            _.removeFromParentAndCleanup(pSkill)
            pAreaSkills:removeObjectAtIndex(i)
        end
    end

    -- DNDItem*
    local pItem = nil
    local myHero = g_lglobal:getBattleGlobal():getMyHero()

    for i = 0, DEF_SKILL_LEN - 1 do
        pItem = myHero:getSkillItem(i)
        pItem:setUsed(pItem:getOrgUsed())
    end

    local pHeros = self:getHeros()
    local pHero = nil

    for i = 0, pHeros:count() - 1 do
        pHero = clscast(pHeros:objectAtIndex(i), 'DNDHero')
        pHero:lUpdatePerRound()
    end
end

function LIDNDLayerGameFront:lOnBtnShoot(isPVP)

    local pCurrHero = clscast(self:getCurrentChara(), 'DNDHero')
    if nil == pCurrHero or pCurrHero:getCtrlType() ~= DEF_WB_CTRL_SELF then return end

    local isShootReady = pCurrHero:getIsShootReady()
    if false == isShootReady then return end

    local _self = self
    if true == isPVP then
        _self = clscast(self, 'DNDGameFrontLayer')
        _self:lSendPlayerBattleAttribute()
    else
        _self = clscast(self, 'DNDLayerPveGameFront')
        _self:SendPlayerBattleAttribute()
    end

    local isShoot = pCurrHero:lIsShoot()    
    pCurrHero:TouchControlEnd(isShoot)

    if false == isShoot then 
        self:getGameScene():getHudLayer():lOpenBar()
    else
        if pCurrHero:getRunStatus() == DNDHero.DEF_ST_NORMAL
                or pCurrHero:getRunStatus() == DNDHero.DEF_ST_SHOOT_READY
                or pCurrHero:getRunStatus() == DNDHero.DEF_ST_ITEMSKILL then
            self:endCurrentEvent()
            self:getGameScene():getHudLayer():disableHud()
            self:getGameScene():getHudLayer():enableChangeHeroIcon(false)

            local speed = b2Vec2(pCurrHero:getStShootSpeed().x, pCurrHero:getStShootSpeed().y)
            local startPos = pCurrHero:getStShootStartPos()
            local face = pCurrHero:getFace()

            if true == pCurrHero:getFly() then
                self:lSendProtocolFly(pCurrHero, startPos, speed, face, isPVP)
            else
                local pretendId = pCurrHero:getCurrBuildInfo().pretendId
                self:lSendProtocolShoot(pCurrHero, startPos, speed, face, pretendId, isPVP)
            end

        else
            getGameScene():getHudLayer():lOpenBar()
        end
    end
end

function LIDNDLayerGameFront:lSendMsgMove(playerOrGuai, playerId, startPos, leftOrRight, times)
    local pSysMsg = g_lglobal:getSysMsg()
    local params = clscast(pSysMsg, 'DNDSysMessage'):getParamsTpl()
    params.sParamG = 'sendMsgMoverPlayer'
    params.iParamA = playerOrGuai
    params.iParamB = playerId
    params.iParamC = leftOrRight
    params.iParamD = times
    params.iParamE = 1 --isUsePF
    params.sParamH = _.ccptostr(startPos)
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_PVP_GAMEFRONTLAYER, params)
end

--DNDHero, CCPoint, b2Vec2, int, false
function LIDNDLayerGameFront:lSendProtocolFly(pCurrHero, startPos, speedNormal, face, isPVP)
    local pHeros = self:getHeros()
    local heroCount = pHeros:count()
    local _self = true == isPVP and clscast(self, 'DNDGameFrontLayer') or clscast(self, 'DNDLayerPveGameFront')

    if true == isPVP then
        _self:lSendMsgFly(startPos, speedNormal, face)

        local sendData = LNetPVPFly.new()
        sendData.iBattleId = g_lglobal:getBattleGlobal():getBattleId()
        sendData.iPlayerId = pCurrHero:getPlayerId()
        sendData.iSpeedX = speedNormal.x * BATTLE_DECIMAL
        sendData.iSpeedY = speedNormal.y * BATTLE_DECIMAL
        sendData.iLeftRight = face
        sendData.iStartX = startPos.x * BATTLE_DECIMAL
        sendData.iStartY = startPos.y * BATTLE_DECIMAL
        sendData.iPlayerCount = heroCount

        local pTmpChara = nil
        local moverPos = nil
        local tPlayerIds = {}
        local tCurrentPosX = {}
        local tCurrentPosY = {}

        for i = 0, heroCount - 1 do
            pTmpChara = clscast(pHeros:objectAtIndex(i), 'DNDHero')
            moverPos = clscast(pTmpChara, 'DNDSprite'):getMoverPosition()
            table.insert(tPlayerIds, pTmpChara:getPlayerId())
            table.insert(tCurrentPosX, moverPos.x * BATTLE_DECIMAL)
            table.insert(tCurrentPosY, moverPos.y * BATTLE_DECIMAL)
        end

        sendData.tPlayerIds = tPlayerIds
        sendData.tCurPositionX = tCurrentPosX
        sendData.tCurPositionY = tCurrentPosY
        lSend(sendData, nil, false)
    else
        _self:SendMsgFly(startPos, speedNormal, face)

        local sendData = LNetPVEFly.new()
        sendData.iBattleId = g_lglobal:getBattleGlobal():getBattleId()
        sendData.iPlayerOrGuai = pCurrHero:getCharaType()
        sendData.iPlayerId = pCurrHero:getPlayerId()
        sendData.iSpeedX = speedNormal.x * BATTLE_DECIMAL
        sendData.iSpeedY = speedNormal.y * BATTLE_DECIMAL
        sendData.iLeftRight = face
        sendData.iStartX = startPos.x * BATTLE_DECIMAL
        sendData.iStartY = startPos.y * BATTLE_DECIMAL
        sendData.iPlayerCount = heroCount

        local pTmpChara = nil
        local moverPos = nil
        local tPlayerIds = {}
        local tCurrentPosX = {}
        local tCurrentPosY = {}

        for i = 0, heroCount - 1 do
            pTmpChara = clscast(pHeros:objectAtIndex(i), 'DNDHero')
            moverPos = clscast(pTmpChara, 'DNDSprite'):getMoverPosition()
            table.insert(tPlayerIds, pTmpChara:getPlayerId())
            table.insert(tCurrentPosX, moverPos.x * BATTLE_DECIMAL)
            table.insert(tCurrentPosY, moverPos.y * BATTLE_DECIMAL)
        end

        sendData.tPlayerIds = tPlayerIds
        sendData.tCurPositionX = tCurrentPosX
        sendData.tCurPositionY = tCurrentPosY

        tPlayerIds = {}
        tCurrentPosX = {}
        tCurrentPosY = {}
        local pGuais = self:getMonsters()

        for i = 0, pGuais:count() - 1 do
            pTmpChara = clscast(pGuais:objectAtIndex(i), 'DNDMonster')

            if pTmpChara:getPlayerId() ~= -1 then
                moverPos = clscast(pTmpChara, 'DNDSprite'):getMoverPosition()
                table.insert(tPlayerIds, pTmpChara:getPlayerId())
                table.insert(tCurrentPosX, moverPos.x * BATTLE_DECIMAL)
                table.insert(tCurrentPosY, moverPos.y * BATTLE_DECIMAL)
            end
        end

        sendData.iGuaiCount = #tPlayerIds
        sendData.tGuaiBattleIds = tPlayerIds
        sendData.tGuaiCurPositionX = tCurrentPosX
        sendData.tGuaiCurPositionY = tCurrentPosY

        lSend(sendData, nil, false)
    end
end

-- DNDHero, CCPoint startPos, b2Vec2 speedNormal, int face, int pretendId, bool isPVP
function LIDNDLayerGameFront:lSendProtocolShoot(pCurrHero, startPos, speedNormal, face, pretendId, isPVP)
    local pHeros = self:getHeros()
    local heroCount = pHeros:count()

    if true == isPVP then
        self:lSendMsgShoot(startPos, speedNormal, face, pretendId)

        local sendData = LNetPVPShoot.new()
        sendData.iBattleId = g_lglobal:getBattleGlobal():getBattleId()
        sendData.iPlayerId = pCurrHero:getPlayerId()
        sendData.iSpeedX = speedNormal.x * BATTLE_DECIMAL
        sendData.iSpeedY = speedNormal.y * BATTLE_DECIMAL
        sendData.iLeftRight = face
        sendData.iStartX = startPos.x * BATTLE_DECIMAL
        sendData.iStartY = startPos.y * BATTLE_DECIMAL
        sendData.iPlayerCount = heroCount

        local pTmpChara = nil
        local moverPos = nil
        local tPlayerIds = {}
        local tCurrentPosX = {}
        local tCurrentPosY = {}

        for i = 0, heroCount - 1 do
            pTmpChara = clscast(pHeros:objectAtIndex(i), 'DNDHero')
            moverPos = clscast(pTmpChara, 'DNDSprite'):getMoverPosition()
            table.insert(tPlayerIds, pTmpChara:getPlayerId())
            table.insert(tCurrentPosX, moverPos.x * BATTLE_DECIMAL)
            table.insert(tCurrentPosY, moverPos.y * BATTLE_DECIMAL)
        end

        sendData.tPlayerIds = tPlayerIds
        sendData.tCurPositionX = tCurrentPosX
        sendData.tCurPositionY = tCurrentPosY
        sendData.iPretendId = pretendId
        lSend(sendData, nil, false)
    else
        self:SendMsgShoot(startPos, speedNormal, face, 1, pCurrHero:getPlayerId(), LDNDMonster.ATK_TYPE_DEFAULT, pretendId)    

        local sendData = LNetPVEShoot.new()
        sendData.iBattleId = g_lglobal:getBattleGlobal():getBattleId()
        sendData.iPlayerOrGuai = pCurrHero:getCharaType()
        sendData.iCurrentId = pCurrHero:getPlayerId()
        sendData.iSpeedX = speedNormal.x * BATTLE_DECIMAL
        sendData.iSpeedY = speedNormal.y * BATTLE_DECIMAL
        sendData.iLeftRight = face
        sendData.iStartX = startPos.x * BATTLE_DECIMAL
        sendData.iStartY = startPos.y * BATTLE_DECIMAL
        sendData.iPlayerCount = heroCount

        local pTmpChara = nil
        local moverPos = nil
        local tPlayerIds = {}
        local tCurrentPosX = {}
        local tCurrentPosY = {}

        for i = 0, heroCount - 1 do
            pTmpChara = clscast(pHeros:objectAtIndex(i), 'DNDHero')
            moverPos = clscast(pTmpChara, 'DNDSprite'):getMoverPosition()
            table.insert(tPlayerIds, pTmpChara:getPlayerId())
            table.insert(tCurrentPosX, moverPos.x * BATTLE_DECIMAL)
            table.insert(tCurrentPosY, moverPos.y * BATTLE_DECIMAL)
        end

        sendData.tPlayerIds = tPlayerIds
        sendData.tCurPositionX = tCurrentPosX
        sendData.tCurPositionY = tCurrentPosY
        tPlayerIds = {}
        tCurrentPosX = {}
        tCurrentPosY = {}
        local pGuais = self:getMonsters()

        for i = 0, pGuais:count() - 1 do
            pTmpChara = clscast(pGuais:objectAtIndex(i), 'DNDMonster')

            if pTmpChara:getPlayerId() ~= -1 then
                moverPos = clscast(pTmpChara, 'DNDSprite'):getMoverPosition()
                table.insert(tPlayerIds, pTmpChara:getPlayerId())
                table.insert(tCurrentPosX, moverPos.x * BATTLE_DECIMAL)
                table.insert(tCurrentPosY, moverPos.y * BATTLE_DECIMAL)
            end
        end

        sendData.iGuaiCount = #tPlayerIds
        sendData.tGuaiBattleIds = tPlayerIds
        sendData.tGuaiCurPositionX = tCurrentPosX
        sendData.tGuaiCurPositionY = tCurrentPosY
        sendData.iPretendId = pretendId
        lSend(sendData, nil, false)
    end
end

function LIDNDLayerGameFront:lSendChangePositionNative()
    local pBattleGlobal = g_lglobal:getBattleGlobal()
    local pCurrChara = self:getCurrentChara()

    if nil == pCurrChara then
        pCurrChara = pBattleGlobal:getMyHero()
    end

    if pCurrChara:getCtrlType() ~= DEF_WB_CTRL_OTHER then
        local mapType = pBattleGlobal:getCurrMapInfo().type
        if mapType ~= DEF_MAP_TYPE_NORMAL and mapType ~= DEF_MAP_TYPE_BOSSMAP then
            return
        end
        local tPlayerIds = {}
        local tPlayerPosXs = {}
        local tPlayerPosYs = {}
        local tPlayerHps = {}
        local tPretendIds = {}
        local tRotation = {}
        local pChara = nil
        local pHeroList = self:getHeros()

        for i = 0, pHeroList:count() - 1 do
            pChara = clscast(pHeroList:objectAtIndex(i), 'DNDCharacter')

            if true == pBattleGlobal:lCanBeAttack(pChara) then
                local posX, poxY = _.getPosition(pChara)
                local r = clscast(pChara, 'CCNode'):getRotation()
                r = _.getIntPart(r * BATTLE_DECIMAL_2)
                local pBuildInfo = pChara:getCurrBuildInfo()
                local pretendId = 0
                if nil ~= pBuildInfo and nil ~= pBuildInfo.pretendId then
                    pretendId = pBuildInfo.pretendId
                end

                table.insert(tPlayerIds, pChara:getPlayerId())
                table.insert(tPlayerPosXs, posX * BATTLE_DECIMAL)
                table.insert(tPlayerPosYs, poxY * BATTLE_DECIMAL)
                table.insert(tPlayerHps, pChara:getHP())
                table.insert(tPretendIds, pretendId)
                table.insert(tRotation, r)
            end
        end

        if mapType == DEF_MAP_TYPE_NORMAL then
            local sendData = LNetPVPChangePosition.new()
            sendData.iBattleId = pBattleGlobal:getBattleId()
            sendData.iCurrentId = pCurrChara:getPlayerId()
            sendData.tPlayerIds = tPlayerIds
            sendData.tPosX = tPlayerPosXs
            sendData.tPosY = tPlayerPosYs
            sendData.tHP = tPlayerHps
            sendData.tPretendIds = tPretendIds
            sendData.tRotation = tRotation
            lSend(sendData, nil, false)
        else
            local tGuaiIds = {}
            local tGuaiPosXs = {}
            local tGuaiPosYs = {}
            local tGuaiHps = {}
            local pGuaiList = self:getMonsters()
            local len = pGuaiList:count()

            for i = 0, len - 1 do
                pChara = clscast(pGuaiList:objectAtIndex(i), 'DNDCharacter')

                if true == pBattleGlobal:lCanBeAttack(pChara) then
                    local posX, poxY = _.getPosition(pChara)
                    table.insert(tGuaiIds, pChara:getPlayerId())
                    table.insert(tGuaiPosXs, posX * BATTLE_DECIMAL)
                    table.insert(tGuaiPosYs, poxY * BATTLE_DECIMAL)
                    table.insert(tGuaiHps, pChara:getHP())
                end
            end

            local sendData = LNetPVEChangePosition.new()
            sendData.iBattleId = pBattleGlobal:getBattleId()
            sendData.iPlayerOrGuai = pCurrChara:getCharaType()
            sendData.iCurrentId = pCurrChara:getPlayerId()
            sendData.tPlayerIds = tPlayerIds
            sendData.tPosX = tPlayerPosXs
            sendData.tPosY = tPlayerPosYs
            sendData.tHP = tPlayerHps
            sendData.tGuaiBattleIds = tGuaiIds
            sendData.tGuaiPosX = tGuaiPosXs
            sendData.tGuaiPoxY = tGuaiPosYs
            sendData.tGuaiHP = tGuaiHps
            sendData.tPretendIds = tPretendIds
            sendData.tRotation = tRotation
            lSend(sendData, nil, false)
        end
    end
end

function LIDNDLayerGameFront:lSendChangePosition()
--[[
    local pBattleGlobal = g_lglobal:getBattleGlobal()
    local mapType = pBattleGlobal:getCurrMapInfo().type
    if mapType == DEF_MAP_TYPE_NORMAL then
        self:lSendChangePositionNative()
    end
    --]]
end


-- 加载当前地图可以触发的场景元素
function LIDNDLayerGameFront:lLoadBattleElements()
    local pBattleGlobal = g_lglobal:lGetBattleGlobal()
    local pMapInfo = pBattleGlobal:lGetRealMapInfo()
    --pMapInfo.id = 14101
    pBattleGlobal.tElementsInfo = g_lglobal.lGetMapElementsByMapId(pMapInfo.id)
end

-- 检测触发场景元素
function LIDNDLayerGameFront:lTriggerBattleElements(callback)
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_NEXT_ROUND)

    local pBattleGlobal = g_lglobal:lGetBattleGlobal()
    local iTrigger = 0    
    local pHudLayer = self:lGetHudLayer()
    local iRandom = 0
    local iNormalRandom = 0;
    local isBreak = false

    local r = pBattleGlobal:lGetRandom(1)
    if r == nil then
        return;
    end

    --获取服务器回合数
    local iPassRound = self:getCanPassRound();
    --cclog("ltriggerBattleElement iPassRound"..iPassRound);

    --cclog("LIDNDLayerGameFront:lTriggerBattleElements----------------------------------------------"..r);
    for k, v in pairs(pBattleGlobal.tElementsInfo) do
        local iType = v.type
        if iType ~= LBattleElements.TYPE_WIND then
            iNormalRandom = iNormalRandom + v.param2
            iRandom = iNormalRandom;
        else
            iRandom = v.param2
        end

        if nil == pBattleGlobal.tBattleElements[iType] then

            if v.startRound == 0 then
                v.startRound = iPassRound;
            end

            --使用服务器回合数来计算当前元素处于第几回合
            v.lastRound = iPassRound - v.startRound;
            --cclog("ltriggerBattleElement element type="..iType.." startRound=".. v.startRound .." lastRound="..v.lastRound);

            local lastRound = v.lastRound
            -- 符合随机数 并且 达到间隔回合数后 触发
            --cclog("LIDNDLayerGameFront:lTriggerBattleElements iType="..iType.." iRandom="..iRandom .. " r"..r .. " lastRound"..lastRound .." " .." intervalRound=".. v.intervalRound);
            if r <= iRandom and r > iRandom - v.param2  and lastRound > v.intervalRound and (false == isBreak or iType == LBattleElements.TYPE_WIND) then
                --cclog("LIDNDLayerGameFront:lTriggerBattleElements iType="..iType.." lastRound="..lastRound .. " intervalRound="..v.intervalRound);
                -- 重置持续回合数
                v.lastRound = 1
                v.startRound = 0;

                local pEl = LBattleElements.trigger(v, pHudLayer, callback)
                pBattleGlobal.tBattleElements[iType] = pEl
                iTrigger = iTrigger + 1

                -- 除了风力，每回合只能触发一种场景元素
                if iType ~= LBattleElements.TYPE_WIND then
                    isBreak = true
                else
                    iRandom = 0
                end
            else
                --如果元素达到了回合数限制,不出现
                if lastRound > v.intervalRound then
                    v.startRound = v.startRound - 2;

                    if v.startRound < 1 then
                        v.startRound = 1;
                    end
                end

                -- 累计间隔回合数
                --v.lastRound = lastRound + 1
            end
        end
    end

    return iTrigger
end

-- 发送地形同步
-- b2Vec2 brokenPos, float explodeRadius, int playerId
function LIDNDLayerGameFront:lSendSynBrokenMark(strPos, explodeRadius, playerId)
    local brokenPos = _.strtob2v(strPos)
    local pCurrChara = self:getCurrentChara()

    if nil == pCurrChara then 
        pCurrChara = g_lglobal:getBattleGlobal():getMyHero() 
    end

    if g_lglobal:lGetBattleGlobal():needSendProtocal() then
        local data = {}
        data.breakenPosX = brokenPos.x
        data.breakenPosY = brokenPos.y
        data.explodeRadius = explodeRadius
        data.playerId = playerId

        if false == self.isSyncBreakenData then
            self.isSyncBreakenData = true
            self.tBreakenDatas = {}
            table.insert(self.tBreakenDatas, data)

            local callback = function() self:lOnDelaySendSynBrokenMark() end
            _.scheduleOnce(self, callback, 0.5)
        else
            table.insert(self.tBreakenDatas, data)
        end
    end
end

function LIDNDLayerGameFront:lOnDelaySendSynBrokenMark()
    self.isSyncBreakenData = false
    local tPosX = {}
    local tPoxY = {}
    local tExplodeRaidus = {}
    local tPlayerId = {}

    for i = #self.tBreakenDatas, 1, -1 do
        local data = self.tBreakenDatas[i]
        table.insert(tPosX, data.breakenPosX)
        table.insert(tPoxY, data.breakenPosY)
        table.insert(tExplodeRaidus, data.explodeRadius)
        table.insert(tPlayerId, data.playerId)
        table.remove(self.tBreakenDatas, i)
    end

    local pRet = LNetSynBrokenMark.new()
    pRet.iBattleId = g_lglobal:lGetBattleGlobal():getBattleId()
    pRet.tPosX = tPosX
    pRet.tPosY = tPoxY
    pRet.tRadius = tExplodeRaidus
    pRet.tPlayerId = tPlayerId
    lSend(pRet, nil, false)
end

-- 同步更新地形 BATTLE_SynBrokenMark*
function LIDNDLayerGameFront:lUpdateBrokenMark(pRet)
    local vPosX = pRet:getPosX()
    local vPosY = pRet:getPosY()
    local vPlayerId = pRet:getPlayerId()
    local vRadius = pRet:getRadius()
    local len = vRadius:size()

    for n = 0, len - 1 do
        local data = {}
        data.posX = vPosX[n]
        data.posY = vPosY[n]
        data.radius = vRadius[n]
        data.playerId = vPlayerId[n]

        if false == self.isUpdateBrokenMark then
            self.isUpdateBrokenMark = true
            self.tUpdateBrokenData = {}
            table.insert(self.tUpdateBrokenData, data)
        else
            table.insert(self.tUpdateBrokenData, data)
        end
    end

    CC_SAFE_DELETE(pRet)
    pRet = nil
end

function LIDNDLayerGameFront:lOnDelayUpdateBrokenMark()
    self.isUpdateBrokenMark = false
    if nil == self.tUpdateBrokenData then return end

    local data = nil
    for i = #self.tUpdateBrokenData, 1, -1 do
        data = self.tUpdateBrokenData[i]
        self:drawBrokenMark(b2Vec2(data.posX, data.posY), data.radius, data.playerId)
        table.remove(self.tUpdateBrokenData, i)
    end
end

-- BATTLE_ChangePretend*
function LIDNDLayerGameFront:lRecvChangePretend(pData)
cclog("lRecvChangePretend");
    local pHero = nil
    local pHeroList = self:getHeros()
    local len = pHeroList:count()

    for i = 0, len - 1 do
        pHero = clscast(pHeroList:objectAtIndex(i), 'DNDHero')

        if pHero:getPlayerId() == pData:getPlayerId() then
cclog("lRecvChangePretend pretenid="..pData:getPretendId());
            local index = pHero:getBuildInfoIndex(pData:getPretendId())
cclog("lRecvChangePretend cur index="..pHero.currHeroIndex);
            if index ~= pHero.currHeroIndex then
cclog("lRecvChangePretend change index = "..index);
                pHero:lOnChangeHero(index)
            end
        end
    end
end

-- 机器人AI发表情信息 
-- iRandom：0 ~ 10000
function LIDNDLayerGameFront:lAISendChatMsg(pChara, iSendType, iRandom)
    if pChara:getCharaType() ~= DEF_WB_PLAYER or true == pChara:getIsHide() then return end

    local isSend = false
    local pChat = g_lglobal:lGetBattleGlobal().pBattleChat
    local isGuildBattle = g_lglobal:lGetBattleGlobal():isGuildPvp()
    local isRobBattle = g_lglobal:lGetBattleGlobal():lIsGuildRobBattle()
    local mapType = g_lglobal:lGetBattleGlobal():getCurrMapInfo().type

    if nil ~= pChat and false == isRobBattle and false == isGuildBattle and mapType ~= DEF_MAP_TYPE_BOSSMAP then
        local r = g_lglobal:lGetBattleGlobal():lGetRandom(pChara:getPlayerId()) 
        if nil == iRandom or iRandom < 0 then iRandom = 4000 end

        if r < iRandom then
            local callback = function()
                local pData = LNetSendChatMessage.new()
                pData.iChannel = 1
                pData.sSenderName = pChara:getPlayerName()
                pData.iSendId = pChara:getPlayerId()
                pData.sMessage = pChat:lGetFaceByType(iSendType)
                pChat:showPoaPao(pData)
            end

            _.scheduleOnce(self, callback, (r%3 + 1.5))
            isSend = true
        end
    end

    return isSend
end

function LIDNDLayerGameFront:lSetWindLevel()
    local pBattleGlobal = g_lglobal:lGetBattleGlobal()

    if true == pBattleGlobal:getIsShowWind() then
        local level = pBattleGlobal:getWindLevel()
        local maxWindLevel = pBattleGlobal:lGetMaxWinLevel()

        if level < -maxWindLevel then 
            level = -maxWindLevel
        elseif level > maxWindLevel then
            level = maxWindLevel
        end

        -- 设置风力
        pBattleGlobal:setWindLevel(level)
        self:lGetHudLayer():updateWind(level)
        local fWindPower = g_lglobal.tConfig.fWindPower
        self:setWind(b2Vec2(level * fWindPower, 0))
    else
        pBattleGlobal:setWindLevel(0)
        self:setWind(b2Vec2(0, 0))
        self:lGetHudLayer():updateWind(0)
    end
end

function LIDNDLayerGameFront:lGetGravityFly()
    if nil == self.gravityFly then
        self.gravityFly = b2Vec2(0, g_lglobal:lGetConfig("gravityFly"))
    end
    return self.gravityFly
end

function LIDNDLayerGameFront:lGetTouches()
    if nil == self.pTouches then
        self.pTouches = self:getTouches()
    end

    return self.pTouches
end

function LIDNDLayerGameFront:lGetGameScene()
    if nil == self.pGameScene then
        self.pGameScene = self:getGameScene()
    end
    return self.pGameScene
end

function LIDNDLayerGameFront:lGetHudLayer()
    if nil == self.pHudLayer then
        self.pHudLayer = self:lGetGameScene():getHudLayer()
    end
    return self.pHudLayer
end

function LIDNDLayerGameFront:lGetNotScaleLayer()
    if nil == self.pNotScaleLayer then
        self.pNotScaleLayer = self:lGetGameScene():getNotScaleLayer()
    end
    return self.pNotScaleLayer
end
--endregion
