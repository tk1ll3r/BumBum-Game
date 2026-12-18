-- region LDNDBossB020.lua
-- Author : sheng
-- Date   : 2016/1/21
-- 鲨鱼怪

LDNDBossB020 = class("LDNDBossB020", function()
    return DNDMonster:create()
end )

LDNDBossB020 = LDNDBossB020.extend(LDNDMonster)

local m = LDNDBossB020
-- 检测旋风斩攻击时间
m.fXuanfengTimer = 0
-- 旋风斩特效
m.pEffXuanfeng = nil

function LDNDBossB020:lOnEnter()
    self.pSelfSprite = clscast(self, 'DNDSprite')
end

function LDNDBossB020:lOnExit()
    CC_SAFE_RELEASE(self.pEffXuanfeng)
    self.pEffXuanfeng = nil
end

function LDNDBossB020:lCreate(aniName)
    local pGuai = LDNDBossB020.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite')

    pGuai:setIconName(aniName)
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName)
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_REPEAT, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "action")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_2, "gongji1")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_2_END, "action1")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_START, "dazhao")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_END, "action2")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_CALL_MONSTER, "zhaohuan")

    pGuai:setAnimation(DNDMonster.DEF_NORMAL)
    pGuaiSprite:playRepeat()
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20))
    pGuaiSprite:setMoverRadius(10)
    pGuai:setIsInit(true)
    return pGuai
end

function LDNDBossB020:lProcessStatusPre()
    local re = true
    local iRunStatus = self:getRunStatus()

    if iRunStatus == DNDBossNagaQueen.DEF_NAGA_ATTACK then
        self:st_bigSkill(true)

    elseif iRunStatus == DNDBossTrainConductor.DEF_TRAIN_ATTACK then
        self:lOnXuanfengzan()
    else
        re = false
    end

    return re
end

function LDNDBossB020:lProcessMessage(iMsgType)
    if nil == iMsgType then return g_lglobal.tConstant.NOT_IMPL end
    local re = true

    if iMsgType == DNDMonster.DEF_ST_BUILD_GUAI then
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

    elseif iMsgType == DNDBossNagaQueen.DEF_NAGA_ATTACK then
        local param1 = self:getToolsParam1(self.TOOL_NAGA_QUEEN)
        self:setAttack(self:getOrgAttack() * param1 * .0001)
        -- 定义攻击频率
        local v = LIntVector.new()
        v:push_back(5)
        v:push_back(10)
        v:push_back(15)
        v:push_back(20)
        v:push_back(25)
        self:setAttackFrames(v)
        self:setAnimation(self.DEF_SHOOT_BIG_START)

        v:delete()

   elseif iMsgType == DNDBossTrainConductor.DEF_TRAIN_ATTACK then
        local param1 = self:getToolsParam1(self.TOOL_TRAIN_ATTACK)
        self:setAttack(self:getOrgAttack() * param1 * .0001)
        self:setAnimation(self.DEF_SHOOT_2)
    else
        re = false
    end

    return re
end

-- 旋风斩
function LDNDBossB020:lOnXuanfengzan()
    -- 攻击
    if self.pSelfSprite:getCurrentAniId() == DNDMonster.DEF_SHOOT_2 then

        if true == self.pSelfSprite:isCurrentAnimationDone() and nil == self.pEffXuanfeng then

            local callback = function()
                self:lOnXuanfengzanComplete()
            end
            
            self.pEffXuanfeng = DNDUiHelper:createCCBEffect("eff_b020_xuanfengzan")
            self.pEffXuanfeng:retain()
            self.pEffXuanfeng:registerEndHandler(callback)
            _.addChild(self, self.pEffXuanfeng)

            local dis = self:getFace() == DEF_FACE_LEFT and -1000 or 1000
            local pMoveBy = CCMoveBy:create(1.0, ccp(dis, 0))
            local pMoveByReverse = pMoveBy:reverse()
            local pCallFunc = CCCallFunc:create(self:lOnXuanfengzanComplete())
            local ary = CCArray:create()
            ary:addObject(pMoveBy)
            ary:addObject(pMoveByReverse)
            ary:addObject(pCallFunc)
            clscast(self.pEffXuanfeng, 'CCNode'):runAction(CCSequence:create(ary))
        else
            self.fXuanfengTimer = self.fXuanfengTimer + 0.03
            if self.fXuanfengTimer > 0.2 then
                self.fXuanfengTimer = 0
                self:onEffectAttack(self.pEffXuanfeng)
            end
        end

    -- 攻击结束
    elseif self.pSelfSprite:getCurrentAniId() == DNDMonster.DEF_SHOOT_2_END then
        if true == self.pSelfSprite:isCurrentAnimationDone() then
            -- 清除特效
            _.removeFromParentAndCleanup(self.pEffXuanfeng)
            CC_SAFE_RELEASE(self.pEffXuanfeng)
            self.pEffXuanfeng = nil
            -- 结束当前事件
            self:lEndCurrentEvent()
            self:SendMsgNormal()
        end
    end
end

function LDNDBossB020:lOnXuanfengzanComplete()
    return function()
        _.setVisible(self, true)
        self:setAnimation(DNDMonster.DEF_SHOOT_2_END)
    end
end

function LDNDBossB020:lAiCtrl()
    if self:getAiStatus() ~= 0 then return end

    local toolId = self:getRandomToolId()
    -- toolId = self.TOOL_TRAIN_ATTACK

    -- 大招、旋风斩
    if toolId == self.TOOL_NAGA_QUEEN or
        toolId == self.TOOL_TRAIN_ATTACK then

        self:lOnShootAttack(0, toolId)
        self:setAiStatus(1)

    elseif toolId == self.TOOL_GEN_CALL_MONSTER then
        local isSucceed = self:createGuais()
        if false == isSucceed then self:lOnShootAttack(0, self.TOOL_NAGA_QUEEN) end
        self:setAiStatus(1)

    else
        self:lOnShootAttack(0, self.TOOL_TRAIN_ATTACK)
        self:setAiStatus(1)
    end
end
-- endregion