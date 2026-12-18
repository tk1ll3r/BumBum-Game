--region LDNDBossB022.lua
--Author : sheng
--Date   : 2016/1/28
--水晶龙

LDNDBossB022 = class("LDNDBossB022", function()
    return DNDMonster:create()
end )

LDNDBossB022 = LDNDBossB022.extend(LDNDMonster)

local m = LDNDBossB022


function LDNDBossB022:lOnEnter()
    self.pSelfSprite = clscast(self, 'DNDSprite')
end

function LDNDBossB022:lOnExit()
end

function LDNDBossB022:lCreate(aniName)
    local pGuai = LDNDBossB022.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite')

    pGuai:setIconName(aniName)
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName)
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "action")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_START, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_END, "action")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_CALL_MONSTER, "zhaohuan")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_ST_EAT, "xixue")

    pGuai:setAnimation(DNDMonster.DEF_NORMAL)
    pGuaiSprite:playRepeat()
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20))
    pGuaiSprite:setMoverRadius(10)
    pGuai:setIsInit(true)
    return pGuai
end

function LDNDBossB022:lProcessStatusPre()
    local re = true
    local iRunStatus = self:getRunStatus()

    if iRunStatus == DNDMonster.DEF_ST_BIGSKILL then
        -- 光柱
        if self.iCurrToolSkill == self.TOOL_BIGSKILL_2 then
            self:st_bigSkill()
        
        -- 喷火
        elseif self.iCurrToolSkill == self.TOOL_BIGSKILL_5 then
            if self.pSelfSprite:getPlayingAniID() == DNDMonster.DEF_SHOOT_START
                and true == self.pSelfSprite:isCurrentAnimationDone() then

                self:setAnimation(DNDMonster.DEF_SHOOT_END)
                self:lOnFlaming()
            end

        -- 吸血
        elseif self.iCurrToolSkill == self.TOOL_SUCK_BLOOD then
            if true == self.pSelfSprite:isCurrentAnimationDone() then
                self:calcMeleeHurt()
                self:lEndCurrentEvent()
                self:SendMsgNormal()
            end
        end

    else
        re = false
    end

    return re
end

function LDNDBossB022:lProcessMessage(iMsgType)
    if nil == iMsgType then return g_lglobal.tConstant.NOT_IMPL end
    local re = true

    if iMsgType == DNDMonster.DEF_ST_SHOOT then
        local pData = clscast(self:getCurrentEvent():getData(), 'SHOOT_OR_FLY_STRUCT')
        self:setStShootStartPos(pData.startPos)
        self:setStShootSpeed(ccp(pData.speed.x, pData.speed.y))
        self:setStShootType(pData.shootType)
        self:SetLeftRight(pData.face)
        -- 记录当前的技能ID
        self.iCurrToolSkill = pData.shootType
        
        if self.iCurrToolSkill == self.TOOL_BIGSKILL_2 
            or self.iCurrToolSkill == self.TOOL_BIGSKILL_5 
            or self.iCurrToolSkill == self.TOOL_SUCK_BLOOD then
            
            self:lEndCurrentEvent()
            self:setMeleeRunning(false)
            self:SendMsgBIGSKILL()

        end
        
    elseif iMsgType == DNDMonster.DEF_ST_BUILD_GUAI then
        self:setAnimation(DNDMonster.DEF_CALL_MONSTER)
        local pData = clscast(self:getCurrentEvent():getData(), 'BUILD_GUAI')
        local tBuildData = {}
        tBuildData.guaiBattleId = pData.guaiBattleId
        tBuildData.mapGuaiKey = pData.mapGuaiKey
        tBuildData.targetPos = b2Vec2(pData.targetPos.x, pData.targetPos.y)

        local callback = function()
            self:lOnDelayBuildGuai(tBuildData)
        end

        _.scheduleOnce(self, callback, 0.5)

    elseif iMsgType == DNDMonster.DEF_ST_BIGSKILL then
        -- 光柱
        if self.iCurrToolSkill == self.TOOL_BIGSKILL_2 then
            -- 定义攻击频率
            self.tAttackFrames = {15, 20, 30}
            -- 设置攻击的伤害
            self:setAttack(self:getOrgAttack() * 2);
            self:setAnimation(DNDMonster.DEF_SHOOT_BIG_START);

        -- 喷火
        elseif self.iCurrToolSkill == self.TOOL_BIGSKILL_5 then
            -- 设置攻击的伤害
            local param1 = self:getToolsParam1(self.TOOL_BIGSKILL_5)
            self:setAttack(self:getOrgAttack() * param1 * 0.0001)
            -- 前奏特效
            local effName = "eff_b022_dazhao_a"
            self:showBoneEffect(effName, "Eff_B022_Gongji", nil)
            self:setAnimation(DNDMonster.DEF_SHOOT_START)

        -- 吸血
        elseif self.iCurrToolSkill == self.TOOL_SUCK_BLOOD then
            self:setAnimation(DNDMonster.DEF_ST_EAT)
            -- 计算吸取多少血
            local param1 = self:getToolsParam1(self.TOOL_BIGSKILL_5)
            local fRate = param1 * .0001;
            fRate = .5;
            self:setWSGetHurtToBloodRate(fRate);
        end

    else
        re = false
    end

    return re
end

function LDNDBossB022:lSt_bigskill_calc()
    local pTarget = self:getBigskillToChara()
    if nil == pTarget then return end

    local iCount = self:getAttackCount()
    iCount = iCount + 1
    self:setAttackCount(iCount)

    for k, v in pairs(self.tAttackFrames) do
        if iCount == v then
            self:onAttackTarget(pTarget:getPlayerId(), -1, -1)
            break
        end
    end

    -- 清空体力
    pTarget:setPF(0)
    self:getGameFrontLayer():getGameScene():getHudLayer():updatePlayerHud()
    -- 通知服务器
    local itemids = LShortVector.new()
    local isPretendSkills = LByteVector.new()
    itemids:push_back(self.TOOL_BIGSKILL_2)
    isPretendSkills:push_back(0)
    self:getGameFrontLayer():sendProtocalSkillEquip(itemids, isPretendSkills, true, self, pTarget:getPlayerId())
    
    item:delete()
    isPretendSkills:delete()
end

function LDNDBossB022:lOnFlaming()
    local pHero = self:getRandHero()

    if nil ~= pHero then
        local pEffect = DNDUiHelper:createCCBEffect("eff_b022_dazhao_b")
        local x, y = _.getPosition(pHero)
        _.setPosition(pEffect, ccp(x, y))
        _.addChild(self:getGameFrontLayer(), pEffect, DEF_ZORDER_LABEL)

        -- 发起攻击
        local callback = function()
            self:lOnFlamingShoot(pHero)
        end
        _.scheduleOnce(self, callback, 0.1)

        -- 计算特效攻击坐标
        local thatPos = ccp(0, 0)
        local bone = self.pSelfSprite:getArmature():getBone("Eff_B022_Gongji")
        local thisPos = bone:convertToWorldSpace(ccp(0, 0))
        thisPos = _.convertToNodeSpace(self:getGameFrontLayer(), thisPos)
        local angle = 90 - _.radiansToDegrees(ccpAngle(thisPos, thatPos))
        pEffect:setRotation(angle)
    end
end

function LDNDBossB022:lOnFlamingShoot(pHero)
    local callback = function() self:onBigskillComplete() end
    local pEffect = DNDUiHelper:createCCBEffect("eff_b022_dazhao_c")
    local x, y = _.getPosition(pHero)
    _.setPosition(pEffect, ccp(x, y))
    pEffect:registerEndHandler(callback)
    pEffect:autoRemoveAnimation(true)
    _.addChild(self:getGameFrontLayer(), pEffect, DEF_ZORDER_LABEL)
    self:rangeAttackHurt(-1, -1, -1)
    -- 创建毒气
    local param2 = self:getToolsParam2(self.TOOL_BIGSKILL_5)
    local pParams = self:getPoisonGasSkillParams()
    CC_SAFE_DELETE(pParams)
    pParams = DNDItemSkill:newSkillParams()
    pParams.isLeader = false
    pParams.bulletAniName = "T_G_DU_001"
    pParams.attack = param2
    pParams.explodeRound = 3
    self:setPoisonGasSkillParams(pParams)
    self:onCallPoisonGasSkill()
    param2:delete()
end

function LDNDBossB022:lAiCtrl()
    if self:getAiStatus() ~= 0 then return end

    local toolId = self:getRandomToolId()
    --toolId = self.TOOL_SUCK_BLOOD

    -- 光柱
    if toolId == self.TOOL_BIGSKILL_2 then
        self:lOnShootAttack(0, toolId)
        self:setAiStatus(1)

    -- 喷火
    elseif toolId == self.TOOL_BIGSKILL_5 then
        self:lOnShootAttack(0, toolId)
        self:setAiStatus(1)

    -- 吸血
    --[[
    elseif toolId == self.TOOL_SUCK_BLOOD then
        self:lOnShootAttack(0, toolId)
        self:setAiStatus(1)
    --]]

    elseif toolId == self.TOOL_GEN_CALL_MONSTER then
        local isSucceed = self:createGuais()
        if false == isSucceed then self:lOnShootAttack(0, self.TOOL_TENTACLE_ATTACK) end
        self:setAiStatus(1)

    else
        self:lOnShootAttack(0, self.TOOL_BIGSKILL_5)
        self:setAiStatus(1)
    end
end

--endregion
