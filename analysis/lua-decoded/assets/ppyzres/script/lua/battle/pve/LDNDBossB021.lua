--region LDNDBossB021.lua
--Author : sheng
--Date   : 2016/1/27
--蝎子王

LDNDBossB021 = class("LDNDBossB021", function()
    return DNDMonster:create()
end )

LDNDBossB021 = LDNDBossB021.extend(LDNDMonster)

local m = LDNDBossB021
m.isAttacking = false
-- 地刺出现的坐标位置
m.tAttackPoint = nil

function LDNDBossB021:lOnEnter()
    self.pSelfSprite = clscast(self, 'DNDSprite')
end

function LDNDBossB021:lOnExit()
end

function LDNDBossB021:lCreate(aniName)
    local pGuai = LDNDBossB021.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite')

    pGuai:setIconName(aniName)
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName)
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "action")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_START, "dazhao")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_END, "action1")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_CALL_MONSTER, "zhaohuan")

    pGuai:setAnimation(DNDMonster.DEF_NORMAL)
    pGuaiSprite:playRepeat()
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20))
    pGuaiSprite:setMoverRadius(10)
    pGuai:setIsInit(true)
    return pGuai
end

function LDNDBossB021:lProcessStatusPre()
    local re = true
    local iRunStatus = self:getRunStatus()

   if iRunStatus == DNDBossOctopus.DEF_ST_TENTACLE_ATTACK then
        if false == self.isAttacking and true == self.pSelfSprite:isCurrentAnimationDone() then
            self.isAttacking = true
            self:lTentacleAttack()
        end

    elseif iRunStatus == DNDMonster.DEF_ST_SHAKE_SCREEN then
        if self.pSelfSprite:getCurrentAniId() == DNDMonster.DEF_SHOOT_BIG_START then
            if true == self.pSelfSprite:isCurrentAnimationDone() then
                self:setAnimation(self.DEF_SHOOT_BIG_END)
                self:shakeScreenAttack()
                self:rangeAttackHurt(-1, -1, -1)
            end

        else
            if true == self.pSelfSprite:isCurrentAnimationDone() then
                -- 结束当前事件
                self:lEndCurrentEvent()
                self:SendMsgNormal()
            end
        end
    else
        re = false
    end

    return re
end

function LDNDBossB021:lProcessMessage(iMsgType)
    if nil == iMsgType then return g_lglobal.tConstant.NOT_IMPL end
    local re = true

    if iMsgType == DNDMonster.DEF_ST_SHOOT then
        local pData = clscast(self:getCurrentEvent():getData(), 'SHOOT_OR_FLY_STRUCT')
        self:setStShootStartPos(pData.startPos)
        self:setStShootSpeed(ccp(pData.speed.x, pData.speed.y))
        self:setStShootType(pData.shootType)
        self:SetLeftRight(pData.face)

        if pData.shootType == self.TOOL_TENTACLE_ATTACK then
            self:endCurrentEvent()
            self:setMeleeRunning(false)
            self:lSendMsgTentacleAttack()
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

    -- 地刺攻击
    elseif iMsgType == DNDBossOctopus.DEF_ST_TENTACLE_ATTACK then
        self:setAnimation(self.DEF_SHOOT_START)

        local pTarget = self:getRandHero()
        if nil == pHero then return end

        -- 设定触手出现次数
        local len = 1
        local targetPos = _.getPosition2(pTarget)
        targetPos.y = targetPos.y - 40
        self.tAttackPoint = {}

        for i = 0, len - 1 do
            table.insert(self.tAttackPoint, targetPos)
        end

    -- 地震
    elseif iMsgType == DNDMonster.DEF_ST_SHAKE_SCREEN then
        self:setAnimation(self.DEF_SHOOT_BIG_START)
    else
        re = false
    end

    return re
end

function LDNDBossB021:lTentacleAttack()
    local iLen = #self.tAttackPoint
    if iLen <= 0 then
        self.isAttacking = false
        self:lEndCurrentEvent()
        self:SendMsgNormal()
        return
    end

    local r = g_lglobal:getBattleGlobal():lGetRandom()
    local index = r % iLen
    if index == 0 then index = 1 end
    local pt = table.remove(self.tAttackPoint, index)
    -- 触手特效
    local spEffect = DNDUiHelper:createCCBEffect("Eff_b021_chuo")
    _.setPosition(spEffect, pt)
    spEffect:autoRemoveAnimation(true)
    r = math.random(80, 110)
    _.setScale(spEffect, r / 100.0)
    _.addChild(self:getGameFrontLayer(), spEffect, DEF_ZORDER_LABEL)
    self:lOnEffectAttack(spEffect, false)

    local callback = function() self:lTentacleAttack() end
    _.scheduleOnce(self, callback, 0.3)
end

function LDNDBossB021:lAiCtrl()
    if self:getAiStatus() ~= 0 then return end

    local toolId = self:getRandomToolId()
--     toolId = self.TOOL_TENTACLE_ATTACK

    -- 全屏震动攻击
    if toolId == self.TOOL_SHAKE_SCREEN_ATTACK then
        self:lOnShootAttack(0, toolId)
        self:setAiStatus(1)

    -- 地刺
    elseif toolId == self.TOOL_TENTACLE_ATTACK then
        self:lOnShootAttack(0, self.TOOL_TENTACLE_ATTACK)
        self:setAiStatus(1)

    elseif toolId == self.TOOL_GEN_CALL_MONSTER then
        local isSucceed = self:createGuais()
        if false == isSucceed then self:lOnShootAttack(0, self.TOOL_TENTACLE_ATTACK) end
        self:setAiStatus(1)

    else
        self:lSendMsgTentacleAttack()
        self:setAiStatus(1)
    end
end

--endregion
