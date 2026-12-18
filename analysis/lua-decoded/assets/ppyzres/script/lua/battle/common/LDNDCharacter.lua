-- region LDNDCharacter.lua
-- Author : sheng
-- Date   : 2015/9/7
-- 角色类

LDNDCharacter = class("LDNDCharacter", function()
    return DNDCharacter:create()
end )

local m = LDNDCharacter
m.dt = 0
m.isInit = false
m.iCurFlyHit = 0
-- AI攻击目标随机落点范围
m.iRandomPlace = 0
m.isResetRandomPlace = true
-- 连续回合没有击中敌人次数
m.iMissHitCount = 0
-- 当前回合是否击中敌人
m.isHitEnemy = false
-- 保存上一次的爆炸贴图，防止多次调用 createBrokenMark()
m.brokenMark = ""
m.pCurrEvent = nil
m.pClothSkillNumber = nil   -- 当前外装技能恢复的回合数字
m.pSelfChara = nil          -- 转为DNDCharacter 只有onEnter初始化后才能用
m.pSelfSprite = nil         -- 转为DNDSprite 只有onEnter初始化后才能用
m.pSelfNode = nil           -- 转为CCNode 只有onEnter初始化后才能用
m.tAttackInfo = nil
m.isAIShowFace = false
m.isSetTimeScale = false
m.iPlayerId = 0;

-- 定义当前飞行撞击次数上限
m.MAX_FLY_HIT = 5
m.TAG_ACTION_RESET_COLOR = 10
m.DEF_FLY_COLLISION_TIME = 0.1
m.DEF_WEAPON_SKILL_TIME = 0.6

-- 英雄身上播放特效
m.tEffects = nil
m.T_EFFECT_DIZHEN = 61 -- 战斗元素：地震特效
m.tSkillEffects = nil;
--Saber全屏攻击动画TAG
m.SABER_EFFECT_TAG_C = 387684;

function LDNDCharacter:lOnEnter()
    self.tEffects = { }
    self.tSkillEffects = {};
    self.tEffects[self.T_EFFECT_DIZHEN] = "tt_dizhen_q.ccbi,tt_dizhen_h.ccbi"
end

function LDNDCharacter:lOnExit()
    CC_SAFE_RELEASE(self.pClothSkillNumber)
    self.pClothSkillNumber = nil
    self.tAttackInfo = nil
    self.tSkillEffects = {};
    -- 清空队列
    self:ClearEventQueue()
end

function LDNDCharacter:lGetPlayerId()
    if self.iPlayerId == 0 and self:getIsInit() == true then
        self.iPlayerId = self:getPlayerId();
    end
    return self.iPlayerId;
end

function LDNDCharacter:lShowEffectBySkillType(bIsShow, iSkillType, pContainer, ...)
    local bHaveEffect = self:lIsShowEffectBySkillType(iSkillType);
    if bIsShow == true and bHaveEffect == true then
        return;
    end

    if true == bIsShow then
        local tEffects = {...};

        if nil ~= tEffects then
            if pContainer == nil then
                pContainer = self;
            end
            for k, v in pairs(tEffects) do
                _.addChild(pContainer, v);
            end
            self.tSkillEffects[iSkillType] = tEffects;
        end
    else
        if bHaveEffect == true then
            local tEffects = self.tSkillEffects[iSkillType];
            if pContainer == nil then
                pContainer = self;
            end
            pContainer = clscast(pContainer, "CCNode");
            if nil ~= tEffects then
                for k, v in pairs(tEffects) do
                    pContainer:removeChild(v, true);
                end
            end
            self.tSkillEffects[iSkillType] = nil;
        end
    end
end

function LDNDCharacter:lGetEffectBySkillType(iSkillType)
    if self.tSkillEffects[iSkillType] ~= nil then
        return unpack(self.tSkillEffects[iSkillType]);
    end
    return nil;
end

function LDNDCharacter:lIsShowEffectBySkillType(iSkillType)
    if self.tSkillEffects[iSkillType] ~= nil then
        return true;
    end
    return false;
end

-- parameter: DNDCharacter* pChara 被击的角色
--            int radiusm
--            SKILL_PARAMS* pSkillParams
function LDNDCharacter:lGetHurt(pChara, radiusm, pSkillParams)
    self:setFireCount(self:getFireCount() + 1)
    -- MAP_INFO*
    local mapInfo = g_lglobal:getBattleGlobal():getCurrMapInfo()
    local hurt = 0
    local hurtRate =((1.0 + pChara:getWSHaloDefense_s() * 0.0001) - pChara:getWSReduceDefenseRate())
    local defend = pChara:getDefence() * hurtRate
    local attack =(nil ~= pSkillParams and pSkillParams.attack > 0) and pSkillParams.attack or self:getAttack()

    -- 但丁冲击波
    local pShockWaveSkillParams = self:getShockWaveSkillParams()
    if nil ~= pShockWaveSkillParams and
        pShockWaveSkillParams.subType == LDNDItemSkill.E_SUBTYPE_DD and
        pShockWaveSkillParams.attack > 0 then

        attack = pShockWaveSkillParams.attack
    end

    -- 枪手刺杀
    if self:getWSHaloAttact_s() > 0 then
        attack = self:getWSHaloAttact_s()
        self:setWSHaloAttact_s(0)
    end

    if attack < 0 then attack = 0 end
    if defend <= 0 then defend = 1 end

    if pChara:getPlayerId() ~= self:getPlayerId() then
        -- ************************************************************************
        -- 幸运值到暴击的转化公式
        -- c = （幸运值/缩小值）*0.99^对方等级+0.2*N，这个c值是0~1的一个数(C最大值0.9)，*100作为暴击的百分比
        -- N（对方等级）：10级以下1 10级-30级 0.5 30级0
        -- ***********************************************************************
        local iRandom = g_lglobal:getBattleGlobal():lGetRandom(self:getFireCount()) / 100.0
        local critbaseN = g_lglobal:lGetConfig('critBaseN')
        local N = .0

        if pChara:getLevel() < 10 then
            N = 1.0
        elseif N < 30 then
            N = .5
        end

        local fCritRate =(self:getLuckyValue() / critbaseN) * math.pow(0.99, pChara:getLevel()) + 0.2 * N
        if fCritRate > .9 then fCritRate = .9 end

        if self:getLuckyValue() > 0 and iRandom < fCritRate * 100 then
            self:setIsCriticalHit(true)
            attack = attack + self:getCrit()
        end

    end

    -- 大招伤害系数
    if nil ~= pSkillParams and pSkillParams.isBigSkill and pSkillParams.hurtRate > 0 then
        attack = attack * pSkillParams.hurtRate
    end

    -- 攻击值减少
    attack = attack - self:getWSReduceAttackValueRound_s()
    -- 攻击值增加
    attack = attack + self:getWSRaiseAttackValueRound_s()
    attack = attack + self:getSkillAdddupAttackValue_s()
    -- 强攻
    attack = attack + self:getWSAddHurt()
    -- 取系数
    local baseLevel = self:getCharaType() == DEF_WB_GUAI and self:getLevel() or pChara:getLevel()
    -- LEVELUPINFO* 怪物的 pChara:getJobType() 为 1
    local levelInfo = g_lglobal:getPlayerLevelInfo(baseLevel, pChara:getJobType())
    local N = levelInfo.attackN
    -- 伤害=攻击*N/(被攻方防御)
    local baseN = N / defend
    -- 保证伤害不能超过攻击
    baseN = baseN > 1.0 and 1.0 or baseN
    hurt = attack * baseN
    if nil ~= pSkillParams then
        hurt = pSkillParams.attackMultiple * hurt
        hurt = hurt + pSkillParams.addHurt
    end
    -- 叠加伤害
    hurt = self:getAttackMultiple() * hurt

    -- 自身血量少于30%则减少所受伤害50%（护盾）
    if pChara:getWSSkinReduceHurtValue_s() > 0 then
        pChara:ShowEffect(DNDCharacter.DEF_SE_SWORDMAN_BLOOD_SARIFICE)
        hurt = hurt * pChara:getWSSkinReduceHurtValue_s()
    end

    -- （攻击+暴伤）参与攻防计算后 * 系数
    if true == self:getIsCriticalHit() then
        hurt = hurt * tonumber(g_lglobal:lGetConfig('critN'))
    end

    if nil ~= pSkillParams and
        (pSkillParams.subType == LDNDItemSkill.E_SUBTYPE_LF
        or pSkillParams.subType == LDNDItemSkill.E_SUBTYPE_WALL)
        and pChara:getCharaType() == DEF_WB_GUAI and pChara:isBoss() and mapInfo.type ~= DEF_MAP_TYPE_PVE then
        -- 对BOSS的伤害需要上限：反弹伤害不能超过攻击上限
        local maxN = g_lglobal:lGetConfig("maxReboundN")
        local maxHurt = self:getOrgAttack() * maxN
        hurt = hurt > maxHurt and maxHurt or hurt
    end

    -- （邪神）直接夺走n%的血量
    if self:getWSTakeBloodRate_s() > 0 then
        pChara:ShowSpecialEffect(DNDCharacter.DEF_SE_GUN_AZRAEL_ADDHURT)
        local orgAttack = self:getOrgAttack()
        local takeBlood = pChara:getMaxHP() * self:getWSTakeBloodRate_s()
        -- 对BOSS的伤害需要上限：不能超过攻击人普通伤害n倍
        if pChara:getCharaType() == DEF_WB_GUAI and pChara:isBoss() and mapInfo.type ~= DEF_MAP_TYPE_PVE then
            local maxN = g_lglobal:lGetConfig("maxTakeBloodN")
            takeBlood = takeBlood > orgAttack * maxN and orgAttack * maxN or takeBlood
        end
        -- 重置
        self:setWSTakeBloodRate_s(0)

        -- 扣血量高于普通伤害时，取扣血量的值
        if takeBlood > hurt then hurt = takeBlood end
    end

    if radiusm < self:getExplodeRadius() * 0.3 then
        -- 不作处理
    elseif radiusm < self:getExplodeRadius() * 0.6 then
        hurt = hurt * 0.7
    else
        hurt = hurt * 0.3
    end

    -- 造成xx点伤害
    if self:getWSHurt() > 0 then hurt = self:getWSHurt() end
    -- 技能xx点伤害
    if nil ~= pSkillParams and pSkillParams.hurt > 0 then
        hurt = pSkillParams.hurt
    end

    -- 隐身后，减少所受伤害n%
    if nil ~= pChara:getHideSkillParams() then
        hurt = hurt *(1 - pChara:getHideSkillParams().reduceHurtRate)
    end

    -- 主动技 - 护盾
    local pShieldSkillParams = pChara:getShieldSkillParams()
    if nil ~= pShieldSkillParams then
        local defenceHurt = hurt - pShieldSkillParams.shieldDefence
        hurt = defenceHurt

        -- 伤害值大于吸收值，护盾消亡
        if defenceHurt >= 0 then
            pChara:clearShieldEffect()
        else
            -- 更新吸收伤害值
            pShieldSkillParams.shieldDefence = pShieldSkillParams.shieldDefence + defenceHurt
            pChara:setShieldSkillParams(pShieldSkillParams)
        end
    end

    if nil ~= pChara:getSmokeSkillParams() then
        hurt = hurt *(1.0 - pChara:getSmokeSkillParams().reduceHurtRate)
    end

    -- 冲击波
    if nil ~= pShockWaveSkillParams and pShockWaveSkillParams.subType == LDNDItemSkill.E_SUBTYPE_SHOCK_WAVE then
        hurt = pShockWaveSkillParams.hurt
    end

    -- 宠物护盾，吸收伤害
    local pPetShieldSkillParams = pChara:getPetShieldSkillParams()
    if nil ~= pPetShieldSkillParams then
        local defenceHurt = hurt - pPetShieldSkillParams.shieldDefence
        hurt = defenceHurt

        -- 伤害值大于吸收值，护盾消亡
        if defenceHurt >= 0 then
            pChara:clearPetShieldEffect()
        else
            -- 更新吸收伤害值
            pPetShieldSkillParams.shieldDefence = pPetShieldSkillParams.shieldDefence + defenceHurt
            pChara:setPetShieldSkillParams(pPetShieldSkillParams)
        end
    end

    -- 打到自己，伤害减半
    if pChara:getPlayerId() == self:getPlayerId() then
        if mapInfo.type == DEF_MAP_TYPE_PVE then
            hurt = hurt * g_lglobal:lGetConfig('hurtSelfRate')
        else
            hurt = hurt * .5
        end
        -- 同阵形，伤害减少
    elseif pChara:getCamp() == self:getCamp() then
        hurt = hurt * g_lglobal:lGetConfig('hurtCampRate')
    end

    hurt = math.floor(hurt)
    if hurt <= 0 then hurt = 1 end

    -- testing...
    --[[
    --if g_lglobal:getBattleGlobal():getMyHero() == self then
    if g_lglobal:lGetBattleGlobal():getMyHero():getCamp() == self:getCamp() then
        hurt = 10
    else
        hurt = 10
    end
    --]]
    local isPet = self:getCharaType() == DEF_WB_PET
    local playerId = true == isPet and clscast(self, 'DNDPet'):getHero():getPlayerId() or self:getPlayerId()

    -- 宠物伤害统计
    if true == isPet and g_lglobal:lIsMe(playerId) then
        g_lglobal:getBattleGlobal():setAllPetHurt(g_lglobal:getBattleGlobal():getAllPetHurt() + hurt)
    end

    -- 好友伤害统计
    if nil ~= g_lglobal:getBattleGlobal():getFriendAssist() and
        g_lglobal:getBattleGlobal():getFriendAssist():getPlayerId() == self:getPlayerId() then

        g_lglobal:getBattleGlobal():setAllFriendHurt(g_lglobal:getBattleGlobal():getAllFriendHurt() + hurt)
    end

    -- 统计总伤害和暴击伤害
    if playerId == self:getPlayerId() then
        self:getCountHurtInfoPtr().totalHurt = self:getCountHurtInfoPtr().totalHurt + hurt

        if true == self:getIsCriticalHit() then
            self:getCountHurtInfoPtr().critHurt = self:getCountHurtInfoPtr().critHurt + hurt
        end
    end

    return hurt
end

-- 当前外装技能恢复的回合数字
function LDNDCharacter:lInitClothSkillNumber(pImgProps)
    if nil == self.pClothSkillNumber then
        self.pClothSkillNumber = DNDNum:create(UI_PATH_COCOUINEW .. "nlb/nlbjinbi.png", 10, 0, 0)
        self.pClothSkillNumber:retain()
        self.pClothSkillNumber:setScale(1.6)
        pImgProps:addNode(self.pClothSkillNumber, 9)
    end
end

-- SKILL_PARAMS* 
function LDNDCharacter:lUpdateWeaponSkillForOther(pSkillParams)

    if nil == pSkillParams then return g_lglobal.tConstant.NOT_IMPL end
    local iType = pSkillParams.type

    if iType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_VERTIGO
        or iType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_TO_SHEEP
        or iType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SWORD_ICE_3 then

        local iPlayerId = self:getPlayerId()
        -- 检测技能回合数
        if pSkillParams.lastRound > 0 then
            -- 回合更新
            pSkillParams.lastRound = pSkillParams.lastRound - 1

            if pSkillParams.lastRound <= 0 then
                self:clearTAttackParamsByOther(iType)
                self:lClearWeaponSkill()

                if iType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_TO_SHEEP then
                    self.pSelfSprite:getArmature():setVisible(true)
                end

                if g_lglobal:lIsMe(iPlayerId) then
                    self:lGetHudLayer():lSetIsEnable(true)
                end
            else
                -- 伤害
                local iFrozenAttack = self:getWSFrozenAttack()
                if iFrozenAttack > 0 then
                    self:sendSkillHurt(iPlayerId, iFrozenAttack, 0)
                end

                self:setWSLastVertigo(1)

                if g_lglobal:lIsMe(iPlayerId) then
                    self:lGetHudLayer():lSetIsEnable(false)
                end
            end
        end
    elseif iType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_LBL then
        if pSkillParams.lastRound > 0 then
            -- 回合更新
            pSkillParams.lastRound = pSkillParams.lastRound - 1

            if pSkillParams.lastRound <= 0 then
                self:clearTAttackParamsByOther(iType)
                self:lShowEffectBySkillType(false, iType);
                self:lClearWeaponSkill()
            else
                -- 伤害
                local iFrozenAttack = pSkillParams.hurt;
                if iFrozenAttack > 0 then
		            local iPlayerId = self:lGetPlayerId()
                    self:sendSkillHurt(iPlayerId, iFrozenAttack, 0)
                end

                self:setWSLastNoMove(1);
                self:setWSLastVertigo(1)
            end
        end

    elseif iType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_THUNDER_AND_NO_SKILL then
        if pSkillParams.lastRound > 0 then
            -- 回合更新
            pSkillParams.lastRound = pSkillParams.lastRound - 1

            if pSkillParams.lastRound <= 0 then
                self:clearTAttackParamsByOther(iType)
                self:lShowEffectBySkillType(false, iType);
                if g_lglobal:lIsMe(self.iPlayerId) then
                    -- 恢复技能，道具槽
                    self:lGetHudLayer():lEnableAllItem(true)
                end
            else
                -- 伤害
                --[[
                local iFrozenAttack = self:getWSFrozenAttack()
                if iFrozenAttack > 0 then
                    self:sendSkillHurt(iPlayerId, iFrozenAttack, 0)
                end
                self:setWSLastVertigo(1)
                --]]

                if g_lglobal:lIsMe(self.iPlayerId) then
                    -- 紧拥恢复技能，道具槽
                    self:lGetHudLayer():lEnableAllItem(false)
                end
            end
        end
    elseif iType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_GUN_POISON_1
        or iType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_GUN_POISON_3 then

        if pSkillParams.lastRound > 0 then
            pSkillParams.lastRound = pSkillParams.lastRound - 1

            if pSkillParams.lastRound <= 0 then
                self:clearTAttackParamsByOther(iType)

                local pEff = self:getEffectGunPoison()
                if nil ~= pEff and nil ~= pEff:getParent() then
                    pEff:retain()
                    _.removeFromParentAndCleanup(pEff)
                    self:setEffectGunPoison(nil)
                end
            end
        end

        if pSkillParams.lastRound > 0 then
            self:sendSkillHurt(self:getPlayerId(), pSkillParams.hurt, 0)
        end

    elseif iType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SWORD_POISON_1 then
        if pSkillParams.lastRound > 0 then
            pSkillParams.lastRound = pSkillParams.lastRound - 1

            if pSkillParams.lastRound <= 0 then
                self:clearTAttackParamsByOther(iType)

                local pEff = self:getEffectSwordPoison()
                if nil ~= pEff and nil ~= pEff:getParent() then
                    pEff:retain()
                    _.removeFromParentAndCleanup(pEff)
                    self:setEffectSwordPoison(nil)
                end
            end
        end

        if pSkillParams.lastRound > 0 then
            local attack = self:getOrgAttack() *(1.0 - pSkillParams.hurtRate)
            self:setAttack(attack)
        end
    elseif iType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SABER then
        local pGameLayer = clscast(self:lGetGameLayer(), 'CCNode')
        if 0 == pSkillParams.attackCount and pSkillParams.signalFlareRange > 0 and pSkillParams.signalFlareTimes >= pSkillParams.explodeRound then
            pSkillParams.attackCount = 1;
            -- pGameLayer不转成CCNode这里会出问题
            --local pSaberEffectA = pGameLayer:getChildByTag(self.SABER_EFFECT_TAG_A);
            --local pSaberEffectB = pGameLayer:getChildByTag(self.SABER_EFFECT_TAG_B);
            local pSaberEffectA,pSaberEffectB = self:lGetEffectBySkillType(LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SABER);
            if (pSaberEffectA ~= nil and pSaberEffectB ~= nil) then
                pSaberEffectA:getEffectSprite():runAnimationsForSequenceNamed("c");
                pSaberEffectB:getEffectSprite():runAnimationsForSequenceNamed("c");
            end
            -- local spEffect = DNDUiHelper:createCCBEffect("t_wai_017sb_bao.ccbi")

            local callback = function()
                local pGameLayer = clscast(self:lGetGameLayer(), 'CCNode')
                local pHudLayer = self:lGetHudLayer();
                local pSaberEffectC = pHudLayer:getChildByTag(self.SABER_EFFECT_TAG_C);
                if pSaberEffectC ~= nil then
                    -- 不能直接使用pGameLayer:getZoomOutLimit,因为pGameLayer已经转成CCNode了
                    pGameLayer:setScale(self:lGetGameLayer():getZoomOutLimit())
                    local x, y = clscast(self, 'CCNode'):getPosition()
                    self:lGetGameLayer():getZoomController():centerOnPoint(ccp(x, y), 0.1)

                    local winSize = _.getContentSize(pHudLayer:getLayout())
                    pSaberEffectC:setPosition(ccp(winSize.width * 0.5, winSize.height * 0.5))
                    pSaberEffectC:setVisible(true);
                    pSaberEffectC:playOnce();
                    _.autoRemoveInAniCompleted(pSaberEffectC);
                    
                    self:setAttack(pSkillParams.signalFlareCount)
                    self:rangeAttackHurt(0, -1, LDNDItemSkill.E_SUBTYPE_SB);
                    self:setAttack(self:getOrgAttack())
                    --pGameLayer:removeChildByTag(self.SABER_EFFECT_TAG_A, true);
                    --pGameLayer:removeChildByTag(self.SABER_EFFECT_TAG_B, true);
                    self:lShowEffectBySkillType(false,LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SABER,pGameLayer);
                end
                --移除Saber技能
                self:clearTAttackParamsByOther(LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SABER);
            end
            _.scheduleOnce(self, callback, 2)
        end

        -- 回合数小于0取消技能
        if pSkillParams ~= nil and 0 == pSkillParams.attackCount and pSkillParams.signalFlareRange <= 1 then
            pSkillParams.attackCount = 1;
            --pGameLayer:removeChildByTag(self.SABER_EFFECT_TAG_A, true);
            --pGameLayer:removeChildByTag(self.SABER_EFFECT_TAG_B, true);
            self:lGetHudLayer():removeChildByTag(self.SABER_EFFECT_TAG_C, true);
            self:lShowEffectBySkillType(false,LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SABER,pGameLayer);
            --移除Saber技能
            self:clearTAttackParamsByOther(LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SABER);
            return;
        end
        pSkillParams.signalFlareRange = pSkillParams.signalFlareRange - 1;
    end


end



function LDNDCharacter:lUpdateWeaponSkillPerRound()
    return false
end

function LDNDCharacter:lUpdatePerRound()
    -- 每回合记录一次，连续没有击中敌人次数加1
    if false == self.isHitEnemy then
        self.iMissHitCount = self.iMissHitCount + 1
    else
        self.isHitEnemy = false
        self.iMissHitCount = 0
    end

    -- 重置发表情状态
    self.isAIShowFace = false
end

-- ************************************
-- Method:    updateBodySkill
-- FullName:  DNDCharacter::updateBodySkill
-- Access:    public
-- Returns:   void
-- Qualifier: 每回合更新外装技能
-- ************************************
function LDNDCharacter:lUpdateClothSkill()
    self:updateFriendAssist()
    self:lCheckPetSkillTouchOff()

    if self:getCharaType() ~= DEF_WB_PLAYER then return end

    local pHudLayer = self:getGameFrontLayer():getGameScene():getHudLayer()
    local pHero = clscast(self, 'DNDHero')
    -- 初始化其它几个外装技能
    self:initPretendSkillCd()

    if self:getGameFrontLayer():getRoundNum() > 1 then
        -- 更新所有技能CD SKILL_PARAMS*
        local pOtherSkillParams = nil
        local vMultBuildInfo = self:getVMultBuildInfo()

        for i = 0, vMultBuildInfo:size() -1 do
            pOtherSkillParams = vMultBuildInfo[i].pPretendSkillParams

            -- 用了才开始计算CD
            if nil ~= pOtherSkillParams and false == pOtherSkillParams.isNew then
                pOtherSkillParams.currCd = pOtherSkillParams.currCd - 1
            end
        end

    end

    -- BUILDNEWHEROINFO
    local pBuildInfo = self:getCurrBuildInfo()
    -- SKILL_PARAMS*
    local pSkillParams = pBuildInfo.pPretendSkillParams
    if nil == pSkillParams then return end

    local starLimit = g_lglobal:lGetConfig('pretendPropStarLimit')
    local hasClothSkill =(pBuildInfo.pretendStar >= starLimit)
    -- SKILLINFO*
    local pSkillInfo = g_lglobal:getSkillById(pSkillParams.id)
    if false == hasClothSkill or nil == pSkillInfo then return end

    -- 外装技能槽 cocos2d::ui::UIImageView*
    local imgProps = clscast(pHudLayer:lGetClothImgProps(), 'ImageView')

    -- 如果是自己
    if true == g_lglobal:lIsMe(self:getPlayerId()) and nil ~= imgProps then
        clscast(imgProps, 'CCNode'):setVisible(true)

        if nil == imgProps:getNodeByTag(DEF_TAG_PROPS) then
            -- 创建图标
            local imgSkill = CCSprite:create(UI_PATH_HEAD .. pSkillInfo.icon)

            if nil == imgSkill then
                imgSkill = CCSprite:create(UI_GOODS_PATH .. "nomal.png")
            end

            imgSkill:setOpacity(0)
            local pFadeIn = CCFadeIn:create(1.0)
            imgSkill:runAction(pFadeIn)
            -- 定义tag，用于寻找该节点
            imgSkill:setTag(DEF_TAG_PROPS)
            imgProps:addNode(imgSkill)
            -- 设置技能ID
            local pParam = DNDParams:create()
            pParam:setInt(pSkillInfo.id)
            imgProps:setUserObject(pParam)
        end

        if pSkillParams.skillCount <= 0 then
            pHudLayer:lSetTouchEnabledImgProps(false, imgProps)
            imgProps:setTouchEnabled(true)
        end
    end

    if (self:getGameFrontLayer():getRoundNum() == 1 or pSkillParams.isNew) and pSkillParams.skillCount > 0 then
        if nil ~= self.pClothSkillNumber then
            _.removeFromParentAndCleanup(self.pClothSkillNumber)
            CC_SAFE_RELEASE(self.pClothSkillNumber)
            self.pClothSkillNumber = nil
        end

        local pNode = CCNode:create()
        local pImgNode = CCNode:create()
        local pEffect = DNDSprite:create()
        pEffect:registerCCBNodeObject("imgIcon", pNode)
        pEffect:registerCCBNodeObject("imgTxt", pImgNode)
        DNDUiHelper:createCCBEffect("UI_Xwaizhuang_a", pEffect)
        pEffect:autoRemoveAnimation(true)
        clscast(self, 'CCNode'):addChild(pEffect)
        -- 设置图标
        local iconNode = clscast(pNode:getUserObject(), 'CCNode')
        if nil ~= iconNode then
            local imgIcon = CCSprite:create(UI_PATH_HEAD .. pSkillInfo.icon)

            if nil == imgIcon then
                imgIcon = CCSprite:create(UI_GOODS_PATH .. "nomal.png")
            end

            imgIcon:setScale(1.2)
            iconNode:addChild(imgIcon)
        end

        -- 设置名称
        local pNameNode = clscast(pImgNode:getUserObject(), 'CCNode')
        if nil ~= pNameNode then
            local imgIcon = CCSprite:create(UI_PATH_ICON .. "imgFontWZJN.png")
            imgIcon:setScale(1.2)
            pNameNode:addChild(imgIcon)
        end

        -- 如果是自己，在道具槽要显示出来
        if true == g_lglobal:lIsMe(self:getPlayerId()) then
            if self:getGameFrontLayer():getCurrentChara() == self then
                -- 打开道具栏
                if true == pHudLayer:getIsSkillPanelClose() then
                    pHudLayer:lOpenPropsPanel(true)
                end

                local callback = function()
                    self:onFocusClothSkill()
                end
                _.scheduleOnce(self, callback, 0.8)
            else
                pHudLayer:lSetTouchEnabledImgProps(true, imgProps)
            end
        end

    else
        -- 如果是自己
        if true == g_lglobal:lIsMe(pHero:getPlayerId()) then
            -- 外装技能槽
            local imgProps = pHudLayer:lGetClothImgProps()

            if nil ~= imgProps and false == imgProps:isTouchEnabled() then
                self:lInitClothSkillNumber(imgProps)

                -- 显示还需要等待多少回合才能再用
                if pSkillParams.currCd <= -1 then
                    _.removeFromParentAndCleanup(self.pClothSkillNumber)
                    CC_SAFE_RELEASE(self.pClothSkillNumber)
                    self.pClothSkillNumber = nil
                else
                    self.pClothSkillNumber:setNum(pSkillParams.currCd + 1)
                end
            end

        end
        -- if
    end
end

function LDNDCharacter:lOnFocusClothSkill()
    local pHero = clscast(self, 'DNDHero')
    -- SKILL_PARAMS*
    local pSkillParams = pHero:getCurrClothSkill()
    if nil == pSkillParams or pSkillParams.skillCount <= 0 then return end

    -- SKILLINFO*
    local pSkillInfo = g_lglobal:getSkillById(pSkillParams.id)
    if nil == pSkillInfo then return end

    local pHudLayer = self:getGameFrontLayer():getGameScene():getHudLayer()
    -- 外装技能槽
    local imgProps = pHudLayer:lGetClothImgProps()
    if nil == imgProps then return end

    if nil == imgProps:getNodeByTag(DEF_TAG_PROPS) then
        -- 创建图标
        local imgSkill = CCSprite:create(UI_PATH_HEAD .. pSkillInfo.icon)
        imgSkill:setOpacity(0)
        local pFadeIn = CCFadeIn:create(1.0)
        imgSkill:runAction(pFadeIn)
        -- 定义tag，用于寻找该节点
        imgSkill:setTag(DEF_TAG_PROPS)
        imgProps:addNode(imgSkill)
    else
        pHudLayer:lSetTouchEnabledImgProps(true, imgProps)
    end

    -- 播放光球特效
    local spEffect = DNDUiHelper:createCCBEffect("UI_Xwaizhuang_b")
    clscast(pHudLayer, 'CCNode'):addChild(spEffect)
    local targetPos = pHudLayer:convertToNodeSpace(imgProps:getParent():convertToWorldSpace(imgProps:getPosition()))
    -- 道具栏的y坐标（关闭、打开道具栏定位不准确问题）
    targetPos.y = 50 - DNDUtil:getYEdgeCut()
    spEffect:setPosition(targetPos)
    -- 保存道具槽对象
    spEffect:setUserObject(imgProps)
    -- 外装技能引导
    pHudLayer:showTeachPropSkill(true, DEF_CLOTH_PROP_INDEX)
    -- 重置道具栏
    local callback = function()
        self:lOnUpdatePropsPanel()
    end
    _.scheduleOnce(self, callback, 0.3)
end

function LDNDCharacter:lOnUpdatePropsPanel()
    local pHudLayer = g_lglobal:getGameFrontLayer():getGameScene():getHudLayer()

    -- 重置道具栏
    if true == pHudLayer:getIsSkillPanelClose() then
        pHudLayer:lOpenPropsPanel(false)
    end
end

function LDNDCharacter:lOnBeforeBuildBullet(bulletIndex)
    return false
end

function LDNDCharacter:lOnAfterBuildBullet(pBullet, bulletIndex)
    return false
end

function LDNDCharacter:lOnBeforeExplodeBullet(pBulletSprite)
    return false
end

function LDNDCharacter:lOnFinishExplodeBullet(pBulletSprite)
    return false
end

function LDNDCharacter:lOnEffectAttack(pObj, isHurtSplit)
    if nil == pObj then return end

    local pBattleGlobal = g_lglobal:lGetBattleGlobal()
    local pEffect = clscast(pObj, 'DNDSprite')

    -- 获取英雄
    local heroList = pBattleGlobal:getHeroList()
    -- 获取怪
    local guaiList = pBattleGlobal:getGuaiList()
    local pChara = nil
    local len1 = heroList:count()
    local len2 = guaiList:count()
    local lenAll = len1 + len2

    for i = 0, lenAll - 1 do
        if i < len1 then
            pChara = clscast(heroList:objectAtIndex(i), 'DNDCharacter')
        else
            pChara = clscast(guaiList:objectAtIndex(i - len1), 'DNDCharacter')
        end

        if pBattleGlobal:lCanBeAttack(pChara)
            and pChara:getCamp() ~= self:getCamp() then
            local rs = pChara:checkCollisionEffect(pEffect);

            if true == rs then
                local hurt = self:lGetHurt(pChara, 0)
                pChara:beShootedAfterCalcHurt(self, hurt, -1, nil)
                -- 飘血动画
                local iType = DNDNumberAni.E_HURT_NORMAL
                if nil == isHurtSplit or true == isHurtSplit then
                    iType = DNDNumberAni.E_HURT_SPLIT
                end
                self:sendSkillHurt(pChara:getPlayerId(), hurt, iType)
            end
        end
    end
end

function LDNDCharacter:lCheckPetSkillTouchOff()
    if self:getCharaType() == DEF_WB_PLAYER then
        -- 检测宠物技能
        local pHero = clscast(self, 'DNDHero')

        for i = 0, pHero:getPetAry():count() -1 do
            local pPet = clscast(pHero:getPetAry():objectAtIndex(i), 'CCNode')
            local pParam = clscast(pPet:getUserObject(), 'DNDParams')

            if nil ~= pPet and 'isPet' == pParam:getString() then
                pPet = clscast(pPet, 'DNDPet')
                pPet:lCheckPetSkill()
            end
        end
        -- for
    end
end

-- ************************************
-- Method:    checkPetSkill
-- FullName:  DNDCharacter::checkPetSkill
-- Access:    public
-- Returns:   void
-- Qualifier: 检测宠物技能
-- ************************************
function LDNDCharacter:lCheckPetSkill()
    local pRoundHero = self:getGameFrontLayer():GetCurrentHero()
    if self:getCharaType() ~= DEF_WB_PET or nil == pRoundHero then return end

    local pPet = clscast(self, 'DNDPet')

    if pPet:getSkillId() > 0 and pPet:getHero():getPlayerId() == pRoundHero:getPlayerId() then
        -- 系统自动使用
        if pPet:getIsActived() and pPet:getIsCanUsingSkill() then
            -- 技能信息 SKILLINFO*
            local pSkillInfo = g_lglobal:getSkillById(pPet:getSkillId())

            -- 如果是自己
            if nil ~= pRoundHero and g_lglobal:lIsMe(pRoundHero:getPlayerId()) and nil ~= pSkillInfo then
                local pHudLayer = self:lGetHudLayer()
                local pImgProps = pHudLayer:lGetPetImgProps()
                pHudLayer:lSetTouchEnabledImgProps(true, pImgProps)

                -- 自动使用
                if true == pPet:isAutoUsingSkill(pSkillInfo.subtype) then
                    pHudLayer:lOnPropsItemClick(pImgProps, TOUCH_EVENT_ENDED, true)
                    pPet:setIsCanUsingSkill(false)
                    pHudLayer:lSetTouchEnabledImgProps(false, pImgProps)
                end
            end
        end
    end
end

function LDNDCharacter:lCheckIsCollisionHook()
    return false
end

-- ************************************
-- Method:    checkStepBack
-- FullName:  DNDCharacter::checkStepBack
-- Access:    public
-- Returns:   void
-- Qualifier: GS
-- Parameter: DNDCharacter* pChara 发起攻击的角色
-- Parameter: int stepBack
-- Desc: 被击退的效果
-- ************************************
function LDNDCharacter:lCheckStepBack()
    local pParams = self:getShockWaveSkillParams()
    local moverPos = self.pSelfSprite:getMoverPosition()
    local moverPosX, moverPosY = moverPos.x, moverPos.y

    if nil ~= pParams
        and pParams.byPlayerId ~= self:getPlayerId()
        and pParams.stepBack > 0
        and moverPosX <=(_.getContentSize(self:lGetGameLayer()).width - 50)
        and moverPosX >= 50 then

        local pChara = g_lglobal:lGetBattleGlobal():getPlayerCharaById(pParams.byPlayerId)
        if nil ~= pChara then
            local leftOrRight = self:getFaceToTarget(_.getPosition2(self), _.getPosition2(pChara))
            local ac = self.pSelfSprite:getMoverAcceleration()

            if leftOrRight == DEF_FACE_LEFT then
                self.pSelfSprite:setMoverAcceleration(b2Vec2(ac.x - 30.0, 0.05))
            else
                self.pSelfSprite:setMoverAcceleration(b2Vec2(ac.x + 30.0, 0.05))
            end

            self:checkCollision(false)
            pParams.stepBack = pParams.stepBack - 50
        end
    else
        CC_SAFE_DELETE(pParams)
        self:setShockWaveSkillParams(nil)
    end
end

-- ************************************
-- Method:    checkIsArriveWinPlacePoint
-- FullName:  DNDCharacter::checkIsArriveWinPlacePoint
-- Access:    public
-- Returns:   bool
-- Qualifier: czd
-- Parameter: CCPoint pos 胜利位置
-- Parameter: int distance 距离
-- Desc:      检测是否在胜利位置
-- ************************************
function LDNDCharacter:lCheckIsArriveWinPlacePoint(pos, distance)
    local hasPoint = g_lglobal:getBattleGlobal():getHasArriveWinPlacePoint()

    if true == hasPoint then
        local dis = distance + _.getContentSize(self).width / 2
        local x, y = _.getPosition(self)
        if math.abs(x - pos.x) <= dis--[[ and math.abs(y - pos.y) <= dis ]] then
            -- 发送胜利协议
            local sendData = LNetArriveWinPlace.new()
            lSend(sendData, self, false)
            g_lglobal:getBattleGlobal():setHasArriveWinPlacePoint(false)
        end
    end

    return hasPoint
end

--[[
-- pSkill : DNDWeaponSkill*
function LDNDCharacter:lProcessWeaponSkill(pSkill)
    if nil == pSkill then return end
end
--]]

function LDNDCharacter:lOnHitback(pHurtData)
    local playerId = pHurtData.playerId

    if playerId ~= self:getPlayerId()
        and false == self.isAIShowFace
        and self:getCtrlType() == DEF_WB_CTRL_AI
        and false == self:lGetGameLayer():getIsUsingBigSkill() then

        self:lGetGameLayer():lAISendChatMsg(self, LSceneFace.AI_CHAT_BEHIT)
        self.isAIShowFace = true
    end

    return g_lglobal.tConstant.NOT_IMPL
end

function LDNDCharacter:lOnShootHit(isHit)
    -- 打不中，AI机率发表情
    local pCurrChara = self:lGetGameLayer():GetCurrentHero()
    local pCurrPlayerId = nil ~= pCurrChara and pCurrChara:getPlayerId() or 0

    if false == isHit
        and nil ~= pCurrChara
        and pCurrChara:getCtrlType() == DEF_WB_CTRL_AI
        and pCurrPlayerId == self:getPlayerId()
        and false == self:lGetGameLayer():getIsUsingBigSkill() then

        if false == pCurrChara.isAIShowFace then
            self:lGetGameLayer():lAISendChatMsg(pCurrChara, LSceneFace.AI_CHAT_NOTHIT)
            pCurrChara.isAIShowFace = true
        end
    end
end

-- ************************************
-- Method:    shootedAfterCalcHurt
-- FullName:  DNDCharacter::shootedAfterCalcHurt
-- Access:    public
-- Returns:   void
-- Qualifier: 击中了，计算伤害后调用
-- Parameter:
-- ************************************
function LDNDCharacter:lOnShootedAfterCalcHurt(pBulletSprite)
    local curBullet = clscast(pBulletSprite, 'DNDBullet')
    -- SKILL_PARAMS*
    local pParams = curBullet:getSkillParams()
    local pBulletChara = curBullet:getChara()
    local pHurtCharaAry = curBullet:getHurtCharaAryPtr()
    local len = pHurtCharaAry:size()
    local pCurrChara = self:lGetGameLayer():GetCurrentHero()
    local pCurrPlayerId = nil ~= pCurrChara and pCurrChara:getPlayerId() or 0
    local pTmpChara = nil

    for i = 0, len - 1 do
        -- 记录打中的一个敌人
        if pBulletChara:getCamp() ~= pHurtCharaAry[i]:getCamp() then
            pTmpChara = pHurtCharaAry[i]
            self.tAttackInfo = { pTmpChara:getPlayerId(), _.getPosition2(pTmpChara) }
            self.isHitEnemy = true

            -- 打中了，AI机率发表情
            if nil ~= pCurrChara
                and pCurrChara:getCtrlType() == DEF_WB_CTRL_AI
                and pCurrPlayerId == self:getPlayerId()
                and false == self:lGetGameLayer():getIsUsingBigSkill() then

                if false == pCurrChara.isAIShowFace then
                    self:lGetGameLayer():lAISendChatMsg(pCurrChara, LSceneFace.AI_CHAT_HIT)
                    pCurrChara.isAIShowFace = true
                end
            end
            break
        end
    end

    if pParams.isLeader and(pParams.subType == LDNDItemSkill.E_SUBTYPE_CHAIN_ATTACK or pParams.subType == LDNDItemSkill.E_SUBTYPE_LS) then
        for i = 0, len - 1 do
            -- 如果打中的第一个是自己或者队友，连锁将无效
            if pBulletChara:getPlayerId() == pHurtCharaAry[0]:getPlayerId()
                or pBulletChara:getCamp() == pHurtCharaAry[0]:getCamp() then
                return
            end

            pParams.vChainId:push_back(pHurtCharaAry[i]:getUniquedId())
            self:chainAttackSkill(curBullet)
        end
    end
end

-- 复活
function LDNDCharacter:lOnRelive()
    local params = self:getReliveSkillParams()

    if nil ~= params then
        local pEff = DNDUiHelper:createCCBEffect("t_cw_fh")
        pEff:autoRemoveAnimation(true)
        _.addChild(self, pEff)
        local hp = params.hurt
        self:setHP(hp)
        self:lGetHudLayer():updateHud()
        CC_SAFE_DELETE(params)
        self:setReliveSkillParams(nil)
    end
end

function LDNDCharacter:lShowEffect(iEffect)
    if iEffect > DNDCharacter.DEF_SE_END then
        local strName = self.tEffects[iEffect]
        if nil == strName or "" == strName then return end

        local tNames = string.split(strName, ",")
        local frontName, behindName = tNames[1], tNames[2]

        if nil ~= frontName and "" ~= frontName then
            local pEff = DNDUiHelper:createCCBEffect(frontName)
            pEff:autoRemoveAnimation(true)
            _.addChild(self, pEff, 2)
        end

        if nil ~= behindName and "" ~= behindName then
            local pEff = DNDUiHelper:createCCBEffect(behindName)
            pEff:autoRemoveAnimation(true)
            _.addChild(self, pEff, -10)
        end

        return true
    end

    return g_lglobal.tConstant.NOT_IMPL
end

function LDNDCharacter:lRecoverBulletInfo()
    -- 回合结束，更新同步地形
    self:lGetGameLayer():lOnDelayUpdateBrokenMark()

    return g_lglobal.tConstant.NOT_IMPL
end

-- 获取骨骼坐标
function LDNDCharacter:lGetBonePointAtTarget(boneName, target)
    local pt = ccp(0, 0)
    local bone = clscast(self, 'DNDSprite'):getArmature():getBone(boneName)

    if nil ~= bone then
        -- 转为世界坐标
        pt = _.convertToWorldSpace(bone, ccp(0, 0))
        if nil ~= target then
            pt = _.convertToNodeSpace(self:getGameFrontLayer(), pt)
        end
    end

    return pt
end

-- ************************************
--  Method:    popTBeAttackParams
--  Returns:   void
--  Qualifier: 天赋技队列：自己被击中时触发
--  Parameter: CCNode * pSender 攻击的人
--  Parameter: DNDSkillTriggerInfo * pTriggerType 触发类型
-- ************************************
function LDNDCharacter:lPopTBeAttackParams(pSender, pTriggerType)
    if self:getTBeAttackParams():count() <= 0 then return end

    local pWeaponSkill = clscast(self:getTBeAttackParams():objectAtIndex(0), 'DNDWeaponSkill')
    pWeaponSkill:setAttackChara(clscast(pSender, 'DNDSprite'))
    local skillType = pWeaponSkill:getSkillType();
    local mapInfo = g_lglobal:getBattleGlobal():getCurrMapInfo()
    if skillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_GUN_BEAT_BACK and
        pSender:getCharaType() == DEF_WB_GUAI and
        pSender:isBoss() and
        mapInfo.type ~= DEF_MAP_TYPE_PVE then

        local pSkillParams = pWeaponSkill:getSkillParams();
        local hurt = self:getBeShootHurt() * pSkillParams.hurtRate;

        local maxN = g_lglobal:lGetConfig("maxReboundN")
        local maxHurt = self:getOrgAttack() * maxN
        if hurt > maxHurt then
            hurt = maxHurt;
        end
        hurt = hurt / pSkillParams.hurtRate;
        if hurt > maxHurt then
            hurt = maxHurt;
        end
        self:setBeShootHurt(hurt);
    end

    pWeaponSkill:processSkillBeAttack(clscast(self, 'DNDSprite'))
    self:getTBeAttackParams():removeObject(pWeaponSkill)

    if self:getTBeAttackParams():count() > 0 then
        local callback = function()
            self:lPopTBeAttackParams(pSender, pTriggerType)
        end
        _.scheduleOnce(self, callback, self.DEF_WEAPON_SKILL_TIME)
    end
end

-- ************************************
-- Method:    clearWeaponSkill
-- FullName:  DNDCharacter::clearWeaponSkill
-- Access:    virtual public
-- Returns:   void
-- Qualifier:
-- Desc: 第一次被攻击，清空相关属性值,或者每一round更新，判断是否需要清空
-- ************************************
function LDNDCharacter:lClearWeaponSkill()

    if nil == self:getHideSkillParams() then
        self:setIsHide(false)
        clscast(self, 'DNDSprite'):setOpacity(255)
    end

    if nil ~= self:getGameFrontLayer() then
        self:getGameFrontLayer():getGameScene():getNotScaleLayer():clearBuffIcon(self, self:getWSSkillType())
    end

    self:setWSSkillType(-1)
    self:setWSLatHurt(0)
    self:setWSLastHurtRound(0)
    self:setWSLastTired(0)
    self:setWSLastTiredRound(0)
    self:setWSLastSeal(0)
    self:setWSLastSealRound(0)
    self:setFlyLockLastRound(0)
    self:setWSLastFlyLockRound(0)
    self:setWSLastFlyLock(0)
    self:setWSLatHurtIce(0)
    self:setWSLastHurtIceRound(0)
    self:setWSLastNoMove(0)
    self:setWSLastNoMoveRound(0)
    self:setWSLastVertigo(0)
    self:setWSLastVertigoRound(0)
    self:setWSFrozenAttack(0)
    self:setWSBetweenHurt(0)
    self:setWSReduceAttack(0)

    local pEff = self:getEffectSwordIce()
    if nil ~= pEff and nil ~= pEff:getParent() then
        pEff:retain()
        -- 由于之前代码没引用加1，会报错，这里需要加上。
        _.removeFromParentAndCleanup(pEff)
        self:setEffectSwordIce(nil)
    end
end

function LDNDCharacter:lBeShootedAfterCalcHurt(pChara, hurt, itemSkillType, pBulletSprite)
    self:lSaberSkillHurtCount(pChara, hurt, itemSkillType, pBulletSprite);
    return g_lglobal.tConstant.NOT_IMPL;
end

-- Saber技能计算受到的伤害总和&播放受到伤害时的动画 lzy
function LDNDCharacter:lSaberSkillHurtCount(pChara, hurt, itemSkillType, pBulletSprite)
    -- 被Saber全屏攻击击中时播发被击中的特效
    if itemSkillType == LDNDItemSkill.E_SUBTYPE_SB then
        local bisMe = false;
        local iCharaPlayerId = -1;
        if pChara ~= nil then
            iCharaPlayerId = pChara:getPlayerId();
            if iCharaPlayerId == self.iPlayerId then
                bisMe = true;
            end
        end
        if bisMe == true and iCharaPlayerId ~= self.iPlayerId then
            -- 自己受到敌方saber的全屏攻击伤害时获取自己的位置播放被saber技能击中的动画
            local selfPos = _.getPosition2(self);
            local pEff = DNDUiHelper:createCCBEffect("t_wai_017sb_beiji")
            --pEff:autoRemoveAnimation(true)
            pEff:setPosition(selfPos)
            _.addChild(self:lGetGameLayer(), pEff)
            _.autoRemoveInAniCompleted(pEff);
        end
    end

    -- 拿到Saber技能的pSkillParams
    local pSkillParams = self:lGetSkillParamsFromAttackParamsByOther(LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SABER);
    if pSkillParams ~= nil then
        local bIsMe = false;
        if pChara ~= nil then
            if self.iPlayerId == pChara:getPlayerId() then
                bIsMe = true;
            end
        end
        -- 如果自己正在开启saber技能,被自己击中时不计算到saber技能承受伤害总量里直接返回
        if true == bIsMe then return; end
        -- 受到敌人伤害,增加saber技能承受伤害总量
        pSkillParams.signalFlareTimes = pSkillParams.signalFlareTimes + hurt;
        -- 如果被敌人的近战攻击击中,在英雄的坐标身上播放被击中的动画
        local pBeHitPosTarget = self;
        if pBulletSprite ~= nil then
            -- 如果自己正在开启saber技能,被敌方子弹击中,在子弹击中自己的位置播放被击中的动画
            pBeHitPosTarget = pBulletSprite;
        end
        local selfPos = _.getPosition2(pBeHitPosTarget);
        local pEff = DNDUiHelper:createCCBEffect("t_wai_017sb_beiji")
        --pEff:autoRemoveAnimation(true)
        pEff:setPosition(selfPos)
        _.addChild(self:lGetGameLayer(), pEff)
        _.autoRemoveInAniCompleted(pEff);
        if 0 == pSkillParams.shieldDefence and pSkillParams.signalFlareTimes >= pSkillParams.signalCount then
            -- 当前承受伤害超过第一阶段伤害承受最大值,护盾转变为红色
            local pGameLayer = clscast(self:lGetGameLayer(), 'CCNode')
            pSkillParams.shieldDefence = 1;
            --local pSaberEffectA = pGameLayer:getChildByTag(self.SABER_EFFECT_TAG_A);
            --local pSaberEffectB = pGameLayer:getChildByTag(self.SABER_EFFECT_TAG_B);
            local pSaberEffectA,pSaberEffectB = self:lGetEffectBySkillType(LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SABER);
            if (pSaberEffectA ~= nil and pSaberEffectB ~= nil) then
                pSaberEffectA:getEffectSprite():runAnimationsForSequenceNamed("b");
                pSaberEffectB:getEffectSprite():runAnimationsForSequenceNamed("b");
            end
        end
    end
end

function LDNDCharacter:lGetGameLayer()
    if nil == self.pGameLayer then
        self.pGameLayer = self:getGameFrontLayer()
    end
    return self.pGameLayer
end

function LDNDCharacter:lGetHudLayer()
    if nil == self.pHudLayer then
        self.pHudLayer = self:lGetGameLayer():getGameScene():getHudLayer()
    end
    return self.pHudLayer
end

-- 根据iSkillType获取TAttackParamsByOther中对应的pWeaponSkill里的pSkillParams lzy
function LDNDCharacter:lGetSkillParamsFromAttackParamsByOther(iSkillType)
    local vAttackParamsByOther = self:getTAttackParamsByOther();
    local iCount = 0;
    if vAttackParamsByOther ~= nil then
        iCount = vAttackParamsByOther:size();
    end
    if iCount == 0 then return nil end;
    for i = 0, iCount - 1 do
        local pSkillParams = vAttackParamsByOther[i];
        if vAttackParamsByOther[i].type == iSkillType then
            return vAttackParamsByOther[i];
        end
    end
    return nil;
end

function LDNDCharacter:lEndCurrentEvent()
    if nil ~= self:getCurrentEvent() then self:getCurrentEvent():setOver() end
    if nil ~= self.pCurrEvent then self.pCurrEvent:setOver() end
end

-- endregion
