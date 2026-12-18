--region LDNDBossB023.lua
--Author : sheng
--Date   : 2016/1/28
--红龙王

LDNDBossB023 = class("LDNDBossB023", function()
    return DNDMonster:create()
end )

LDNDBossB023 = LDNDBossB023.extend(LDNDMonster)

local m = LDNDBossB023
-- 检测镰刀攻击时间
m.fLiandaoTimer = 0
-- 刀光特效
m.pEffDaoguang = nil

-- 侦测范围：喷火
m.DIS_SPURT_FIRE = 1300


function LDNDBossB023:lOnEnter()
    self.pSelfSprite = clscast(self, 'DNDSprite')
end

function LDNDBossB023:lOnExit()
end

function LDNDBossB023:lCreate(aniName)
    local pGuai = LDNDBossB023.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite')

    pGuai:setIconName(aniName)
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName)
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "action")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_START, "gongji1")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_END, "action1")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_CALL_MONSTER, "zhaohuan")

    pGuai:setAnimation(DNDMonster.DEF_NORMAL)
    pGuaiSprite:playRepeat()
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20))
    pGuaiSprite:setMoverRadius(10)
    pGuai:setIsInit(true)
    return pGuai
end

function LDNDBossB023:lProcessStatusPre()
    local re = true
    local iRunStatus = self:getRunStatus()

    if iRunStatus == DNDMonster.DEF_ST_SPURT_FIRE then
        if self.pSelfSprite:getPlayingAniID() == DNDMonster.DEF_SHOOT_START
            and true == self.pSelfSprite:isCurrentAnimationDone() then
            
            self:setAnimation(DNDMonster.DEF_SHOOT_END)
        else
            self.iAttackCount = self.iAttackCount + 1

            if self.iAttackCount == 90 then
                local tTargets = self:lGetSpurtFireTargets()
                for k, v in pairs(tTargets) do
                    if nil ~= v then
                        self:onAttackTarget(v:getPlayerId(), -1, DNDNumberAni.E_HURT_SPLIT)
                    end
                end
            end

            if true == self.pSelfSprite:isCurrentAnimationDone() then
                self.iAttackCount = 0
                self:lEndCurrentEvent()
                self:SendMsgNormal()
            end
        end

    elseif iRunStatus == DNDMonster.DEF_ST_BIGSKILL then
        self:lOnLiandao()

    else
        re = false
    end

    return re
end

function LDNDBossB023:lProcessMessage(iMsgType)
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
        
        if self.iCurrToolSkill == self.TOOL_BIGSKILL_1 then
            self:lEndCurrentEvent()
            self:setMeleeRunning(false)
            self:SendMsgBIGSKILL()
        end

    elseif iMsgType == DNDMonster.DEF_ST_SPURT_FIRE then
        self:setAnimation(DNDMonster.DEF_SHOOT_START, true)
      
    -- 镰刀  
    elseif iMsgType == DNDMonster.DEF_ST_BIGSKILL then
        self:setAnimation(DNDMonster.DEF_SHOOT_BIG_START, true)
        -- 设置攻击的伤害
        local param1 = self:getToolsParam1(self.TOOL_BIGSKILL_1)
        self:setAttack(self:getOrgAttack() * param1 * 0.0001)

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

    else
        re = false
    end

    return re
end

-- 镰刀
function LDNDBossB023:lOnLiandao()
    -- 攻击
    if self.pSelfSprite:getCurrentAniId() == DNDMonster.DEF_SHOOT_BIG_START then

        if true == self.pSelfSprite:isCurrentAnimationDone() and nil == self.pEffDaoguang then
            self:setAnimation(DNDMonster.DEF_SHOOT_BIG_END)

            local callback = function()
                self:lOnXuanfengzanComplete()
            end
            
            self.pEffDaoguang = DNDUiHelper:createCCBEffect("eff_b023_daoguang")
            self.pEffDaoguang:retain()
            self.pEffDaoguang:registerEndHandler(callback)
            local pt = self:lGetBonePointAtTarget("eff_b023_daoguang", self:getGameFrontLayer())
            _.addChild(self:getGameFrontLayer(), self.pEffDaoguang, DEF_ZORDER_BULLET)
            _.setPosition(self.pEffDaoguang, pt)

            local dis = self:getFace() == DEF_FACE_LEFT and -3000 or 3000
            local pMoveBy = CCMoveBy:create(1.0, ccp(dis, 0))
            clscast(self.pEffDaoguang, 'CCNode'):runAction(pMoveBy)
        end

    -- 攻击结束
    elseif self.pSelfSprite:getCurrentAniId() == DNDMonster.DEF_SHOOT_BIG_END then
        if true == self.pSelfSprite:isCurrentAnimationDone() then
            -- 清除特效
            _.removeFromParentAndCleanup(self.pEffDaoguang)
            CC_SAFE_RELEASE(self.pEffDaoguang)
            self.pEffDaoguang = nil
            -- 结束当前事件
            self:lEndCurrentEvent()
            self:SendMsgNormal()
        end
    end

    if nil ~= self.pEffDaoguang then
        self.fLiandaoTimer = self.fLiandaoTimer + 0.04
        if self.fLiandaoTimer > 0.06 then
            self.fLiandaoTimer = 0
            self:onEffectAttack(self.pEffDaoguang)
        end
    end
end

-- 获取喷火的目标
function LDNDBossB023:lGetSpurtFireTargets()
    local tTarget = {}
    local dis = 0
    local x1, y1 = _.getPosition(self)
    local x2, y2 = 0
    local pHero = nil
    local isAttack = false
    local pBattleGlobal = g_lglobal:getBattleGlobal()
    local heroList = pBattleGlobal:getHeroList()

    for i = 0, heroList:count() - 1 do
        pHero = clscast(heroList:objectAtIndex(i), 'DNDHero')

        if true == pBattleGlobal:lCanBeAttack(pHero) then
            -- 计算和龙的位置
            x2, y2 = _.getPosition(pHero)
            dis = _.getDistance(x1, y1, x2, y2)
            -- 喷火技能侦测范围
            if dis <= self.DIS_SPURT_FIRE then
                table.insert(tTarget, pHero)
            end
        end
    end

    return tTarget
end

function LDNDBossB023:lAiCtrl()
    if self:getAiStatus() ~= 0 then return end

    local toolId = self:getRandomToolId()
--    toolId = self.TOOL_BIGSKILL_1

    -- 在检测范围外，喷火技能不可用
    if toolId == self.TOOL_SPURT_FIRE and #self:lGetSpurtFireTargets() <= 0 then
        toolId = self.TOOL_BIGSKILL_1
    end

    -- 镰刀
    if toolId == self.TOOL_BIGSKILL_1 then
        self:lOnShootAttack(0, toolId)
        self:setAiStatus(1)

    -- 喷火
    elseif toolId == self.TOOL_SPURT_FIRE then
        self:lOnShootAttack(0, toolId)
        self:setAiStatus(1)

    elseif toolId == self.TOOL_GEN_CALL_MONSTER then
        local isSucceed = self:createGuais()
        if false == isSucceed then self:lOnShootAttack(0, self.TOOL_TENTACLE_ATTACK) end
        self:setAiStatus(1)

    else
        self:lOnShootAttack(0, self.TOOL_BIGSKILL_1)
        self:setAiStatus(1)
    end
end


--endregion
