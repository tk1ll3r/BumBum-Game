-- region LDNDWeaponSkill.lua
-- Author : sheng
-- Date   : 2016/1/13
-- 被动技能

LDNDWeaponSkill = class("LDNDWeaponSkill", function()
    return DNDWeaponSkill:create()
end )

local m = LDNDWeaponSkill
-- 技能参数
m.pSkillParams = nil
-- 触发时机
T_FINISH_EXPLODE_S = 1  -- 爆炸之后，马上触发
T_FINISH_EXPLODE_O = 2  -- 爆炸之后，触发到别人的身上
T_BEFORE_CALC_HURT = 3  -- 计算伤害之前触发


m.E_WEAPONSKILL_TYPE_NO = 0
-- 火枪技
m.E_WEAPONSKILL_TYPE_GUN_FIRE_1 = 1    -- 有n%几率追加n次n攻击的火爆伤害
m.E_WEAPONSKILL_TYPE_GUN_FIRE_2 = 2    -- 有n%几率追加n次n攻击的火爆伤害
m.E_WEAPONSKILL_TYPE_GUN_FIRE_3 = 3    -- 有n%几率追加n次n攻击的火爆伤害
-- 火剑技
m.E_WEAPONSKILL_TYPE_SWORD_FIRE_1 = 4    -- 吸怒：有n%几率降低敌方n%怒气
m.E_WEAPONSKILL_TYPE_SWORD_FIRE_2 = 5    -- 吸怒：有n%吸取敌方n%怒气
m.E_WEAPONSKILL_TYPE_SWORD_FIRE_3 = 6    -- 吸怒：击中后有n%几率吸取敌方n%怒气，并造成相当于怒气值的伤害
-- 毒枪技
m.E_WEAPONSKILL_TYPE_GUN_POISON_1 = 7    -- 攻击时有n%几率给击中目标造成n点伤害持续n回合
m.E_WEAPONSKILL_TYPE_GUN_POISON_2 = 8    -- 攻击时有n%几率给击中目标后对n范围内形成毒雾并造成n点伤害持续n回合
m.E_WEAPONSKILL_TYPE_GUN_POISON_3 = 9    -- 击中目标后n%几率爆发新星对n范围内形成n点伤害持续n回合
-- 毒剑技
m.E_WEAPONSKILL_TYPE_SWORD_POISON_1 = 10   -- 击中后，n%几率降低目标n%攻击力,持续n回合
m.E_WEAPONSKILL_TYPE_SWORD_POISON_2 = 11   -- 击中后，n%几率降低目标n%攻击,增加自身n%攻击持续n回合
m.E_WEAPONSKILL_TYPE_SWORD_POISON_3 = 12   -- 击中后，n%几率降低目标n%攻击,增加自身n%攻击持续n回合,并造成相当于攻击力差值伤害
-- 冰枪技
m.E_WEAPONSKILL_TYPE_GUN_ICE_1 = 13   -- 冰球：击中后，n%几率创造n个冰封球,对n范围内的敌人随机攻击造成n伤害
m.E_WEAPONSKILL_TYPE_GUN_ICE_2 = 14   -- 冰球：击中后，n%几率创造n个冰封球,对n范围内的敌人随机攻击造成n伤害
m.E_WEAPONSKILL_TYPE_GUN_ICE_3 = 15   -- 冰球：击中后，n%几率创造n个冰封球,对n范围内的敌人随机攻击造成n伤害
-- 冰剑技
m.E_WEAPONSKILL_TYPE_SWORD_ICE_1 = 16   -- 霜冻：击中后，n%几率使目标不能移动持续n回合
m.E_WEAPONSKILL_TYPE_SWORD_ICE_2 = 17   -- 霜冻：击中后，n%几率使目标不能移动和使用技能持续n回合
m.E_WEAPONSKILL_TYPE_SWORD_ICE_3 = 18   -- 霜冻：击中后，n%几率使目标冰封不能进行任何操作持续n回合
-- 电枪技
m.E_WEAPONSKILL_TYPE_GUN_LIGHTNING_1 = 19   -- 雷击：击中后，n%几率追加n次n点雷劈伤害
m.E_WEAPONSKILL_TYPE_GUN_LIGHTNING_2 = 20   -- 雷击：击中后，n%几率追加n次随机n范围内n点雷劈伤害
m.E_WEAPONSKILL_TYPE_GUN_LIGHTNING_3 = 21   -- 雷击：击中后，n%几率追加n次随机n范围内n点雷劈伤害
-- 电剑技
m.E_WEAPONSKILL_TYPE_SWORD_LIGHTNING_1 = 22  -- 破防：击中后，n%几率降低目标防御n点
m.E_WEAPONSKILL_TYPE_SWORD_LIGHTNING_2 = 23  -- 破防：击中后，n%几率降低目标防御n点,增加自身防御n点
m.E_WEAPONSKILL_TYPE_SWORD_LIGHTNING_3 = 25  -- 破防：击中后，n%几率降低目标防御n点,增加自身防御n点，并造成防御差值伤害

m.E_WEAPONSKILL_TYPE_SWORDMAN_MURDEROUS = 26   -- 杀气（每斩杀一个敌人增加自身攻击5%,上限30%）
m.E_WEAPONSKILL_TYPE_DEATH_TO_GOD = 27   -- 死神（攻击时，有n%几率秒直接秒杀血量少于n%的敌人）
m.E_WEAPONSKILL_TYPE_GUN_AZRAEL_ADDHURT = 28   -- 邪神（死神直接夺走目标n%血量）
m.E_WEAPONSKILL_TYPE_GUN_ACCUMULATE_ATTACK = 29   -- 累怒（每次击中目标后n%几率增加攻击n%，上限n%）
m.E_WEAPONSKILL_TYPE_GETHURTTOBLOOD = 30   -- 吸血（几率把对目标造成的伤害转为自己的生命）
m.E_WEAPONSKILL_TYPE_SETPBACK = 31   -- 击退
m.E_WEAPONSKILL_TYPE_SWORDMAN_ASSASSINATE = 32   -- 刺杀（n%几率对目标造成n倍致命一击伤害）
m.E_WEAPONSKILL_TYPE_SWORDMAN_BLOOD_SARIFICE = 33   -- 气盾（复仇，自身血量少于25%则100%减少所受伤害20%）
m.E_WEAPONSKILL_TYPE_GUN_BLOOD_SARIFICE = 34   -- 血祭（被攻击时，有1%的几率增加自身攻击2%）
m.E_WEAPONSKILL_TYPE_GUN_BEAT_BACK = 35   -- 反刺（被攻击时10%几率反弹20%伤害）
m.E_WEAPONSKILL_TYPE_IMMUNE = 36   -- 净化，被攻击时，n%几率免疫所有技能效果（只受普通伤害）
m.E_WEAPONSKILL_TYPE_SELF_HEALING = 37   -- 自愈
m.E_WEAPONSKILL_TYPE_RAISE_ANGERY = 38   -- 怒气
m.E_WEAPONSKILL_TYPE_SABER = 45   --- SABER

-- 宠物技能
m.E_WEAPONSKILL_TYPE_PET_ADD_BLOOD = 39   -- 增加主人生命
m.E_WEAPONSKILL_TYPE_PET_ADD_DEFENSE = 40   -- 增加主人防御
m.E_WEAPONSKILL_TYPE_PET_ADD_ATTACK = 41   -- 增加主人攻击
m.E_WEAPONSKILL_TYPE_PET_ADD_CRIT = 42   -- 增加主人暴击
m.E_WEAPONSKILL_TYPE_PET_ADD_LUCK = 43   -- 增加主人幸运
m.E_WEAPONSKILL_TYPE_PET_SHIELD = 44   -- 护盾

m.E_WEAPONSKILL_TYPE_ADDATTACK = 200  -- 攻击
m.E_WEAPONSKILL_TYPE_ADDHURT = 201  -- 伤害
m.E_WEAPONSKILL_TYPE_ADDCRITICALRATE = 202  -- 暴击
m.E_WEAPONSKILL_TYPE_LASTHURT = 203  -- 灼伤
m.E_WEAPONSKILL_TYPE_LOSETIREDVALUE = 204  -- 疲劳
m.E_WEAPONSKILL_TYPE_GRAVITY = 205  -- 重力
m.E_WEAPONSKILL_TYPE_SEAL = 206  -- 封印
m.E_WEAPONSKILL_TYPE_CAROM = 207  -- 连击
m.E_WEAPONSKILL_TYPE_FOLLOW = 208  -- 引导
m.E_WEAPONSKILL_TYPE_ATOM = 209  -- 核弹
m.E_WEAPONSKILL_TYPE_ICE = 210  -- 寒冰
m.E_WEAPONSKILL_TYPE_NOHOLE = 211  -- 免坑
m.E_WEAPONSKILL_TYPE_ABSORB = 212  -- 吸收

m.E_WEAPONSKILL_TYPE_GUN_MORE_EXPLODE = 214  -- 连爆
m.E_WEAPONSKILL_TYPE_GUN_REVENGE = 215  -- 复仇
-- 光环技能
m.E_WEAPONSKILL_TYPE_HALO_ATTACK = 216  -- 攻击光环：上场时增加同阵型玩家的攻击力10%
m.E_WEAPONSKILL_TYPE_HALO_DEFENSE = 217  -- 防御光环：上场时增加同阵型玩家的防御力10%
m.E_WEAPONSKILL_TYPE_HALO_LUCKY = 218  -- 幸运光环：上场时增加同阵型玩家的幸运10%
m.E_WEAPONSKILL_TYPE_HALO_LIFE = 219  -- 生命光环：上场时增加同阵型玩家的血量10%

m.E_WEAPONSKILL_TYPE_NOMOVE = 900  -- 击中后，n%几率使目标不能移动持续n回合
m.E_WEAPONSKILL_TYPE_VERTIGO = 901  -- 眩晕
m.E_WEAPONSKILL_TYPE_TO_SHEEP = 902  -- 变羊
m.E_WEAPONSKILL_TYPE_THUNDER_AND_NO_SKILL = 903; -- 雷电和静默
m.E_WEAPONSKILL_TYPE_LBL = 904;

m.DEF_EFF_THUNDER = "t_cw_hq_da.ccbi";
m.DEF_EFF_NO_SKILL = "t_cw_hq_mo.ccbi";
m.DEF_EFF_LBL = 't_wai_018lbl_ci.ccbi';


function LDNDWeaponSkill:lOnExit()
end

--[[
@desc 处理技能攻击时候触发
--]]
function LDNDWeaponSkill:lProcessSkillBeAttack(pChara)
    local iSkillType = self:getSkillType()
    if iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_THUNDER_AND_NO_SKILL then
        -- 播放雷电，增加沉默图标
        if pChara:isHaveTAttackParamsByOther(iSkillType) then return end;
        local pCharaSprite = pChara;
        local iCharaType = pChara:getCharaType();
        if iCharaType == DEF_WB_PLAYER then
            pChara = clscast(pChara, 'DNDHero');
        else
            pChara = clscast(pChara, 'DNDMonster');
        end
        local pGameLayer = g_lglobal:lGetBattleGlobal():lGetGameLayer();
        local pEffect = DNDUiHelper:createCCBEffect(self.DEF_EFF_THUNDER);
        pEffect:autoRemoveAnimation(true);
        local x, y = pCharaSprite:getPosition();
        pEffect:setPosition(ccp(x, y))
        clscast(pGameLayer, 'CCNode'):addChild(pEffect, DEF_ZORDER_LABEL);

        if pChara.lShowEffectBySkillType ~= nil then
            local pEffect = DNDUiHelper:createCCBEffect(self.DEF_EFF_NO_SKILL);
            pEffect:setPositionY(55.0);
            pChara:lShowEffectBySkillType(true, iSkillType, nil, pEffect);
        end

        

        pChara:clearTAttackParamsByOther(iSkillType);
        local vParams = pChara:getTAttackParamsByOther()
        vParams:push_back(DNDItemSkill:cloneSkillParams(self:getSkillParams()));
        pChara:setTAttackParamsByOther(vParams);
        vParams:delete();
        return true;
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_LBL then
        if pChara:isHaveTAttackParamsByOther(iSkillType) then return end;
        local pCharaSprite = pChara;
        local iCharaType = pChara:getCharaType();
        if iCharaType == DEF_WB_PLAYER then
            pChara = clscast(pChara, 'DNDHero');
        else
            pChara = clscast(pChara, 'DNDMonster');
        end        
        local pGameLayer = g_lglobal:lGetBattleGlobal():lGetGameLayer();
        if pChara.lShowEffectBySkillType ~= nil then
            local pEffect = DNDUiHelper:createCCBEffect(self.DEF_EFF_LBL);
            pEffect:setPositionY(55.0);
            --_.addChild(pChara, pEffect);
            pChara:lShowEffectBySkillType(true, iSkillType, nil, pEffect);
        end

        pChara:setWSLastNoMove(1);
        pChara:setWSLastVertigo(1);

        pChara:clearTAttackParamsByOther(iSkillType);
        local vParams = pChara:getTAttackParamsByOther()
        vParams:push_back(DNDItemSkill:cloneSkillParams(self:getSkillParams()));
        pChara:setTAttackParamsByOther(vParams);
        vParams:delete();
        return true;
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SWORD_ICE_3 then
        if g_lglobal:lGetBattleGlobal():lGetRealMapInfo().id == 9007 and pChara:getCharaType() == DEF_WB_GUAI then
            local pGuaiObj = clscast(pChara, "DNDMonster");
            if pGuaiObj:getGuaiIdInDB() == 225 then
                return true;
            end
        end
    end
    return g_lglobal.tConstant.NOT_IMPL
end

-- ************************************
-- Method:    processParams
-- Returns:   void
-- Qualifier:
-- Parameter: DNDCharacter * pCharaSprite     触发该技能的人
-- ************************************
function LDNDWeaponSkill:lProcessParams(pCharaSprite)
    local pChara = clscast(pCharaSprite, 'DNDCharacter')
    -- 技能参数
    CC_SAFE_DELETE(self.pSkillParams)
    self.pSkillParams = DNDItemSkill:newSkillParams()
    self.pSkillParams.id = self:getID()
    self.pSkillParams.type = self:getSkillType()
    self.pSkillParams.isHurtSelf = false
    local hasSkill = true
    local isBeAttack = false
    -- 被击中时触发
    local iSkillType = self:getSkillType()
    local iTriggerType = 0
    -- 触发时机
    local iSkillParam1 = self:getSkillParam1()
    local iSkillParam2 = self:getSkillParam2()
    local iSkillParam3 = self:getSkillParam3()

    if iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_GUN_ICE_3 then
        iTriggerType = T_FINISH_EXPLODE_S
        -- 冰封球个数
        self.pSkillParams.signalCount = iSkillParam1
        -- 伤害范围
        self.pSkillParams.signalFlareRange = iSkillParam2
        -- 伤害值
        self.pSkillParams.hurt = iSkillParam3
        -- 霜冻
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_VERTIGO or
        iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_TO_SHEEP or
        iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SWORD_ICE_3 then
        iTriggerType = T_FINISH_EXPLODE_O
        self.pSkillParams.lastRound = iSkillParam1
        -- 冰封敌方的个数
        self.pSkillParams.signalCount = iSkillParam2 > 0 and iSkillParam2 or 100

        -- 雷轰
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_GUN_LIGHTNING_3 then
        iTriggerType = T_FINISH_EXPLODE_S
        self.pSkillParams.signalCount = iSkillParam1
        self.pSkillParams.signalFlareRange = iSkillParam2
        self.pSkillParams.hurt = iSkillParam3
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_LBL then
        iTriggerType = T_FINISH_EXPLODE_O
        self.pSkillParams.lastRound = iSkillParam1;
        self.pSkillParams.hurt = iSkillParam2;
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_THUNDER_AND_NO_SKILL then
        iTriggerType = T_FINISH_EXPLODE_O
        self.pSkillParams.lastRound = iSkillParam1;
        self.pSkillParams.signalCount = 100;
        -- 护盾
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SWORDMAN_BLOOD_SARIFICE then
        local percent = pChara:getHP() / pChara:getMaxHP()
        local lessHp = iSkillParam1 * .0001

        if percent < lessHp then
            pChara:setWSSkinReduceHurtValue_s(iSkillParam2 * .0001)
        end
        -- 破防
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SWORD_LIGHTNING_2 then
        iTriggerType = T_BEFORE_CALC_HURT
        -- 降低目标防御xx点
        self.pSkillParams.reduceDefence = iSkillParam1

        -- 死神
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_DEATH_TO_GOD then
        iTriggerType = T_FINISH_EXPLODE_S
        self.pSkillParams.hurtRate = iSkillParam1 * .0001

        -- 刺杀
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SWORDMAN_ASSASSINATE then
        iTriggerType = T_FINISH_EXPLODE_S
        local attack = pChara:getOrgAttack() * iSkillParam1 * .0001
        -- （找一个不再使用的参数）保存刺杀攻击力
        pChara:setWSHaloAttact_s(attack)

        -- 自愈
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SELF_HEALING then
        iTriggerType = T_FINISH_EXPLODE_S
        isBeAttack = true
        -- 增加自身血量n%
        self.pSkillParams.hurtRate = iSkillParam1 * .0001

        -- 中毒
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_GUN_POISON_1 then
        iTriggerType = T_FINISH_EXPLODE_S
        self.pSkillParams.lastRound = iSkillParam1 + 1
        -- 持续回合
        self.pSkillParams.hurt = iSkillParam2
        -- 造成xx点伤害

        -- 淬毒
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_GUN_POISON_3 then
        iTriggerType = T_FINISH_EXPLODE_O
        self.pSkillParams.lastRound = iSkillParam1 + 1
        -- 持续回合
        self.pSkillParams.range = iSkillParam2
        -- 范围
        self.pSkillParams.hurt = iSkillParam3
        -- 造成xx点伤害

        -- 虚弱
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SWORD_POISON_1 then
        iTriggerType = T_FINISH_EXPLODE_O
        -- 降低目标n%攻击力
        self.pSkillParams.hurtRate = iSkillParam1 * .0001
        -- 持续回合数
        self.pSkillParams.lastRound = iSkillParam2 + 1

        -- 血祭
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_GUN_BLOOD_SARIFICE then
        iTriggerType = T_FINISH_EXPLODE_S
        isBeAttack = true
        -- 被攻击时，增加自身攻击n%
        self.pSkillParams.hurtRate = iSkillParam1 * .0001
        -- 杀气
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_GUN_ACCUMULATE_ATTACK then
        iTriggerType = T_FINISH_EXPLODE_S
        self.pSkillParams.hurtRate = iSkillParam1 * .0001
        self.pSkillParams.attackRateMax = iSkillParam2 * .0001
        -- 吸血
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_GETHURTTOBLOOD then
        iTriggerType = T_FINISH_EXPLODE_S
        pChara:setWSGetHurtToBloodRate(iSkillParam1 * .0001)
        -- 吸怒
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SWORD_FIRE_2 then
        iTriggerType = T_FINISH_EXPLODE_S

        -- 反刺
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_GUN_BEAT_BACK then
        iTriggerType = T_FINISH_EXPLODE_O
        isBeAttack = true
        self.pSkillParams.hurtRate = iSkillParam1 * .0001
        -- 邪神
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_GUN_AZRAEL_ADDHURT then
        iTriggerType = T_FINISH_EXPLODE_S
        pChara:setWSTakeBloodRate_s(iSkillParam1 * .0001)
        -- saber技能
    elseif iSkillType == LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SABER then 
        isBeAttack = true;
       local pCloneSkillParams = DNDItemSkill:cloneSkillParams(self.pSkillParams);
       
       --伤害量计算
        pCloneSkillParams.signalFlareTimes = 0;
        --全屏攻击时的攻击力
        pCloneSkillParams.signalFlareCount = iSkillParam1;
        --回合数
        pCloneSkillParams.signalFlareRange =  iSkillParam2;
        --护盾变红所需伤害值
        pCloneSkillParams.signalCount = iSkillParam3 * 0.3;
        --触发全屏攻击所需伤害值
        pCloneSkillParams.explodeRound = iSkillParam3;
        --atStepB
        pCloneSkillParams.shieldDefence = 0;
        --atStepC 不用了
        --pCloneSkillParams.maxAttackCount = 0;
        --bSkillReleased
        pCloneSkillParams.attackCount = 0;
--        pCloneSkillParams.iHurtCount = 0;
--        --全屏攻击时的攻击力
--        pCloneSkillParams.attack = iSkillParam1;
--        --回合数
--        pCloneSkillParams.lastRound =  iSkillParam2;
--        --护盾变红所需伤害值
--        pCloneSkillParams.iHurtStepA = iSkillParam3 * 0.3;
--        --触发全屏攻击所需伤害值
--        pCloneSkillParams.iHurtStepB = iSkillParam3;
--        pCloneSkillParams.atStepB = false;
--        pCloneSkillParams.atStepC = false;
--        pCloneSkillParams.bSkillReleased = false;

        local vParams = pChara:getTAttackParamsByOther()
        vParams:push_back(pCloneSkillParams);
        pChara:setTAttackParamsByOther(vParams);
        vParams:delete();
    else
        hasSkill = false
    end

    self:setTriggerType(iTriggerType)
    self:setSkillParams(self.pSkillParams)

    if true == hasSkill then
        if true == isBeAttack then
            pChara:getTBeAttackParams():addObject(self)
        else
            pChara:getTAttackParams():addObject(self)
        end
    end
end

-- endregion
