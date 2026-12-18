-- region LDNDBossB016b.lua
-- Author : sheng
-- Date   : 2016/1/21
-- 娜迦女王2

LDNDBossB016b = class("LDNDBossB016b", function()
    return DNDMonster:create()
end )

LDNDBossB016b = LDNDBossB016b.extend(LDNDMonster)

local m = LDNDBossB016b

function LDNDBossB016b:lOnEnter()

end

function LDNDBossB016b:lOnExit()
end

function LDNDBossB016b:lCreate(aniName)
    local pGuai = LDNDBossB016b.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite')

    pGuai:setIconName(aniName)
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName)
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_REPEAT, "gongji")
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

function LDNDBossB016b:lProcessStatusPre()
    local re = true
    local iRunStatus = self:getRunStatus()

    if iRunStatus == DNDBossNagaQueen.DEF_NAGA_ATTACK then
        self:st_bigSkill(true)
    else
        re = false
    end

    return re
end

function LDNDBossB016b:lProcessMessage(iMsgType)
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
    else
        re = false
    end

    return re
end

function LDNDBossB016b:lAiCtrl()
    if self:getAiStatus() ~= 0 then return end

    local toolId = self:getRandomToolId()

    if toolId == self.TOOL_NAGA_QUEEN then
        self:lOnShootAttack(0, self.TOOL_NAGA_QUEEN)
        self:setAiStatus(1)

    elseif toolId == self.TOOL_GEN_CALL_MONSTER then
        local isSucceed = self:createGuais()
        if false == isSucceed then self:lOnShootAttack(0, self.TOOL_NAGA_QUEEN) end
        self:setAiStatus(1)

    else
        self:lOnShootAttack(3)
        self:setAiStatus(1)
    end
end
-- endregion