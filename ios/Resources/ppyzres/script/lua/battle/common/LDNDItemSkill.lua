-- region LDNDItemSkill.lua
-- Author : sheng
-- Date   : 2015/12/19

LDNDItemSkill = class("LDNDItemSkill", function()
    return DNDItemSkill:create()
end )

local m = LDNDItemSkill
m.id = 0

---------------------------------- STA 定义subtype ----------------------------------
m.E_SUBTYPE_FLY = 1    -- 飞行
m.E_SUBTYPE_TIMESADD = 2    -- 连发
m.E_SUBTYPE_BLOODS = 3    -- 单体治疗
m.E_SUBTYPE_BLOODT = 4    -- 群体治疗
m.E_SUBTYPE_ATTACKUP = 5    -- 强攻
m.E_SUBTYPE_SIGNAL_FlARE = 6    -- 神枪、鬼剑召唤
m.E_SUBTYPE_HIDES = 7    -- 隐身
m.E_SUBTYPE_FOLLOW = 8    -- 追踪
m.E_SUBTYPE_DIVIDE = 9    -- 散射
m.E_SUBTYPE_ADD_RANGE = 10   -- 神枪之力：增加距离伤害加成，距离越远伤害越大
m.E_SUBTYPE_CHAIN_ATTACK = 11   -- 连锁攻击
m.E_SUBTYPE_SWORD_POWER = 12   -- 鬼剑之力：增加距离加成，距离越近伤害越大
m.E_SUBTYPE_ANGRYUP = 14   -- 增加xx点怒气
m.E_SUBTYPE_POWERUP = 15   -- 增加xx点精力（能量、体力）
m.E_SUBTYPE_THOUSAND_SHOT = 16   -- 万箭齐发：对一个扇形区发动攻击，每次击中造成n%的攻击伤害
m.E_SUBTYPE_MAGNET = 17   -- 吸铁石：吸引附近的金币，增加n%的收益
m.E_SUBTYPE_GRENADE = 19   -- 手雷：下个回合爆炸造成xx点伤害
m.E_SUBTYPE_GAS = 20   -- 毒气瓶：产生的毒气每回合造成x点伤害，持续n回合
m.E_SUBTYPE_SHIELD = 21   -- 保护盾：吸收x点伤害
m.E_SUBTYPE_CLOCK = 22   -- 闹钟：获得一次额外攻击
m.E_SUBTYPE_BLACK_HOLE = 23   -- 黑洞：附近的目标受到黑洞的影响无法离开，每个回合造成x点伤害，持续n回合
m.E_SUBTYPE_SMOKE = 24   -- 烟雾弹：周围烟雾环绕，被笼罩下的友军伤害降低n%
m.E_SUBTYPE_SHOCK_WAVE = 25   -- 冲击波：击退周围所有目标，对等级x级以下有效，同时造成x点伤害

m.E_SUBTYPE_MR_BLACK_HOLE = 26   -- 鸣人：漩涡黑洞
m.E_SUBTYPE_CURE_SONG = 27   -- 初音：治愈之歌
m.E_SUBTYPE_FOLLOW_IRONMAN = 28   -- 钢铁侠：追踪导弹
m.E_SUBTYPE_FIREDANCE = 29   -- 火舞：地火之舞（散射+火堆效果）
m.E_SUBTYPE_AL_POWERUP = 30   -- 艾伦：增加能量值
m.E_SUBTYPE_MN_MAGNET = 31   -- 猫女：吸星镖
m.E_SUBTYPE_CK = 32   -- 刺客：潜行术，隐身并减少所受伤害n%持续n回合，且行走不消化体力
m.E_SUBTYPE_BN = 33   -- 冰女：使用后获得一个冰箱护盾，吸收n点伤害，最多持续n个回合
m.E_SUBTYPE_ZS = 34   -- 怒火：回合内使用马上增加怒气（战神）
m.E_SUBTYPE_AS_FROZEN = 35   -- 艾莎：冰封
m.E_SUBTYPE_BFX = 36   -- 蝙蝠侠：身边范围回合伤害
m.E_SUBTYPE_PHL = 37   -- 炮火兰：万箭齐发
m.E_SUBTYPE_DD = 38   -- 但丁：超级冲击波：全屏受伤害，击退范围比现在的冲击波大一倍
m.E_SUBTYPE_JW = 39   -- 九尾：迷惑：使用后，下个回合敌方随机互相攻击
m.E_SUBTYPE_LS = 56   -- 雷神：闪电链
m.E_SUBTYPE_LF = 57   -- 路飞：反弹结界
m.E_SUBTYPE_WT = 58   -- 悟天：元气弹
m.E_SUBTYPE_SB = 62   -- Saber:风王结界
m.E_SUBTYPE_LBL = 63   -- 凌波丽技能，神圣钉刺

m.E_SUBTYPE_POWER_LIMIT = 40   -- 天赋能量：增加能量值上限
m.E_SUBTYPE_WALL = 41   -- 反弹结界：血量低于n%的时候，触发反弹结界，结界外的攻击的导弹反弹出去，结界内不受影响，持续n回合。
m.E_SUBTYPE_BIGSKILL_DEFENCE = 42   -- 冷静护盾：进入战斗时有n%概率触抵御一次大招攻击，一场战斗中最多可以触发一次。
m.E_SUBTYPE_SELF_BURNING = 43   -- 火神附身：血量低于n%的时候，自己就变成了一个自爆火人，n个回合后自爆对n范围造成n伤害
m.E_SUBTYPE_RELIVE = 44   -- 复活：死亡后宠物可以让你复活，拥有自身n%的血量
m.E_SUBTYPE_ATTACK_ALL = 45   -- 叠影重重：开场时候召唤多个影子对场景所有敌方照成一次宠物总攻击的n%伤害。
m.E_SUBTYPE_LARGER = 46   -- 变大攻击
m.E_SUBTYPE_TO_SHEEP = 47   -- 把击中的目标变成雪球
m.E_SUBTYPE_LASER_ATTACK = 48   -- 点击后播放激光造成伤害
m.E_SUBTYPE_Z_ATTACK = 49   -- "z"字砍
m.E_SUBTYPE_MAKE_PROP = 59   -- 随机生成道具
m.E_SUBTYPE_THUNDER_AND_NO_SKILL = 60   -- 闪电加沉默
m.E_SUBTYPE_YT_ATTACK_ALL = 61   -- 月光闪耀：开场时候召唤月亮对场景所有敌方照成一次宠物总攻击的n%伤害。 

m.E_SUBTYPE_SJ_BLOODUP = 50   -- 神技 - 回血
m.E_SUBTYPE_SJ_MORE_BULLET = 51   -- 神技 - 追加武器（炮弹）
m.E_SUBTYPE_SJ_POWERUP = 52   -- 神技 - 回精力
m.E_SUBTYPE_SJ_TOTEM = 53   -- 神技 - 火焰图腾
m.E_SUBTYPE_SJ_ANGRYUP = 54   -- 神技 - 回怒气
m.E_SUBTYPE_SJ_RANGE_ATTACK = 55   -- 神技 - 全屏伤害

m.E_SUBTYPE_HIDET = 104
---------------------------------- END 定义subtype ----------------------------------


function LDNDItemSkill:lInit()
end

function LDNDItemSkill:lProcessSkillOrItem(pChara)
    local pBattleGlobal = g_lglobal:lGetBattleGlobal();
    local pGameLayer = g_lglobal:lGetBattleGlobal():lGetGameLayer();
    if nil == pGameLayer then return end

    local isPlayer = pChara:getCharaType() == DEF_WB_PLAYER
    if true == isPlayer and true == pChara:getIsBigSkill() then return end

    local isNeedDelete = false
    local isNeedZoomScreen = false
    -- 如果是好友助战攻击，相关技能都加上追踪效果
    local isFriendAssist = pChara:getCtrlType() == DEF_WB_CTRL_ASSIST
    self.id = self:getId()

    -- 记录当前使用的技能ID
    if true == isPlayer then
        pChara = clscast(pChara, 'DNDHero');
        pChara:getUsingSkillIds():push_back(self.id)
    end

    if false == g_lglobal:lIsMe(pChara:getPlayerId()) then
        pChara:setPF(pChara:getPF() - self:getConsumePower())
    end

    local fontImgName = self:getIconName() .. "_TXT"
    --self:setSubtype(self.E_SUBTYPE_LBL);
    local iSubType = tonumber(self:getSubtype())

    -- 技能参数 SKILL_PARAMS*
    local pParam = DNDItemSkill:newSkillParams()
    pParam.id = self.id
    pParam.type = self:getType()
    pParam.subType = iSubType
    pParam.attackType = self:getAttackType()
    pParam.bulletBrokenMark = self:getBrokenMark()
    -- 参数
    local param1 = self:getParam1()
    local param2 = self:getParam2()
    local param3 = self:getParam3()

    -- 飞行
    if iSubType == self.E_SUBTYPE_FLY then
        isNeedDelete = true

        pChara:setFly(true)
        pChara:setIsItemFly(true)
        pChara:setAttack(pChara:getOrgAttack() * param1 * 0.0001)
        -- pChara:setWSHurt(param1)    -- 造成n点伤害
    elseif iSubType == self.E_SUBTYPE_LBL then
        -- 定身+毒伤
        pParam.bulletExplodeName = "t_wai_018lbl_beiji"
        pParam.bulletSpecialType = self.E_SUBTYPE_LBL;
        pChara:getItemSkillParams():push_back(pParam)


        local pEffect = DNDUiHelper:createCCBEffect("t_wai_018lbl_shifang.ccbi")
        pEffect:autoRemoveAnimation(true)
        local x, y = _.getPosition(pChara);
        pEffect:setPosition(ccp(x, y))
        clscast(pGameLayer, 'CCNode'):addChild(pEffect, DEF_ZORDER_LABEL)

        local attack = param2 * .0001 * pChara:getOrgAttack()
        -- weaponskill
        local pWeaponSkill = DNDWeaponSkill:create()
        pWeaponSkill:setSkillType(LDNDWeaponSkill.E_WEAPONSKILL_TYPE_LBL)
        pWeaponSkill:setItemSkillType(self.E_SUBTYPE_LBL)
        pWeaponSkill:setSkillChance(10000)
        pWeaponSkill:setSkillParam1(param1);
        pWeaponSkill:setSkillParam2(attack);
        pWeaponSkill:lProcessParams(pChara)
        -- 连发
    elseif iSubType == self.E_SUBTYPE_TIMESADD then
        -- 技能参数
        pParam.attackTimes = param1
        pParam.attackMultiple = param2 * 0.0001

        if true == isFriendAssist then
            pParam.range = 500
            pParam.bulletSpecialType = LDNDBullet.E_TYPE_TRACK
        end

        pChara:getItemSkillParams():push_back(pParam)

        -- 单体治疗
    elseif iSubType == self.E_SUBTYPE_BLOODS then
        isNeedDelete = true

        pChara:setHP(pChara:getHP() + param1)
        pBattleGlobal:lGetHudLayer():updateHud();
        -- 飘字动画
        LDNDItemSkill:lShowBloodNumAni(pChara, param1)

        -- 群体治疗
    elseif iSubType == self.E_SUBTYPE_BLOODT then
        isNeedDelete = true

        local pHeroList = pGameLayer:getHeros()
        local heroCount = pHeroList:count()

        for i = 0, heroCount - 1 do
            local pTmpHero = pHeroList:objectAtIndex(i)
            if pTmpHero:getCamp() == pChara:getCamp() and false == pChara:getIsDead() then
                fontImgName = "imgFontQTZL"
            end
        end
        return

        -- 强攻
    elseif iSubType == self.E_SUBTYPE_ATTACKUP then
        isNeedDelete = true

        fontImgName = fontImgName .. "2"
        local attack = pChara:getOrgAttack() * param1 * 0.0001
        pChara:setWSAddHurt(attack)
        pChara:ShowSpecialEffect(DNDCharacter.DEF_SE_ASSAULT)

        -- 散射
    elseif iSubType == self.E_SUBTYPE_DIVIDE then
        -- 技能参数
        pParam.attackMultiple = param2 * 0.0001
        pParam.attackDivideNum = param1
        pParam.range = param3
        -- 追踪范围
        pParam.bulletSpecialType = LDNDBullet.E_TYPE_TRACK
        pChara:getItemSkillParams():push_back(pParam)

        -- 信号弹（神枪召唤、鬼剑召唤）
    elseif iSubType == self.E_SUBTYPE_SIGNAL_FlARE then
        -- 技能参数
        pParam.signalFlareTimes = 1
        pParam.signalFlareCount = param3
        -- 炮弹数量
        pParam.signalFlareRange = param1
        -- 下落范围
        pParam.attackMultiple = param2 * 0.0001
        -- 攻击力

        if true == isFriendAssist then
            pParam.range = 500
            pParam.bulletSpecialType = LDNDBullet.E_TYPE_TRACK
        end

        pChara:getItemSkillParams():push_back(pParam)

        -- 隐身
    elseif iSubType == self.E_SUBTYPE_HIDES then
        pParam.lastRound = param2
        -- 隐身回合数
        pParam.reduceHurtRate = param1 * 0.0001
        -- 减少所受伤害n%
        local x, y = _.getPosition(pChara);
        pParam.signalStartPos = ccp(x, y)
        -- 记录隐藏时的坐标
        pChara:setHideSkillParams(pParam)
        pChara:ShowSpecialEffect(DNDCharacter.DEF_SE_INVISIBLE)

        -- 连锁攻击
    elseif iSubType == self.E_SUBTYPE_CHAIN_ATTACK then
        -- 技能参数
        pParam.bulletAniName = "T_Z_017_Fei"
        pParam.bulletExplodeName = "T_Z_017_Bao"
        pParam.range = param1
        pParam.hurtRate = param2 * .0001
        pParam.maxAttackCount = param3
        pParam.explodeRadius = 30

        if true == isFriendAssist then
            pParam.bulletSpecialType = LDNDBullet.E_TYPE_TRACK
        end

        pChara:getItemSkillParams():push_back(pParam)

        -- 追踪
    elseif iSubType == self.E_SUBTYPE_FOLLOW then
        -- 技能参数
        pParam.addHurt = param1
        -- 增加xx点伤害
        pParam.range = param2
        -- 追踪范围
        pParam.bulletSpecialType = LDNDBullet.E_TYPE_TRACK
        -- 追踪弹类型
        pChara:getItemSkillParams():push_back(pParam)
        pChara:setTrackSkillParams(DNDItemSkill:cloneSkillParams(pParam))
        pChara:ShowSpecialEffect(DNDCharacter.DEF_SE_TRACKING_GUN)

        -- 增加怒气
    elseif iSubType == self.E_SUBTYPE_ANGRYUP then
        isNeedDelete = true

        local val = pChara:getSP() + param1
        val = val > pChara:getMaxSP() and pChara:getMaxSP() or val
        pChara:setSP(val)
        pBattleGlobal:lGetHudLayer():updateHud();

        -- 增加能量
    elseif iSubType == self.E_SUBTYPE_POWERUP then
        isNeedDelete = true

        local val = pChara:getPF() + param1
        val = val > pChara:getMaxPF() and pChara:getMaxPF() or val
        pChara:setPF(val)
        pBattleGlobal:lGetHudLayer():updateHud();
        -- pGameLayer:getGameScene():getHudLayer():updateHud()

        -- 万箭齐发
    elseif iSubType == self.E_SUBTYPE_THOUSAND_SHOT then
        -- 技能参数
        pParam.isHurtSelf = false
        pParam.bulletAniName = "T_R_007_J_Fei"
        pParam.bulletExplodeName = "T_R_007_J_Bao"
        pParam.range = param1
        -- 追踪范围
        pParam.attackMultiple = param2 * 0.0001
        -- 造成n%的攻击伤害
        pParam.attackDivideNum = param3
        -- 子弹数量
        pParam.bulletSpecialType = LDNDBullet.E_TYPE_TRACK
        pChara:getItemSkillParams():push_back(pParam)

        -- 吸铁石
    elseif iSubType == self.E_SUBTYPE_MAGNET then
        -- 技能参数
        pParam.bulletAniName = "T_R_008_Fei"
        pParam.bulletExplodeName = "T_R_008_Bao"
        pParam.magnetAddRate = param1 * 0.0001
        pParam.range = param2
        pChara:getItemSkillParams():push_back(pParam)

        -- 手雷
    elseif iSubType == self.E_SUBTYPE_GRENADE then
        -- 技能参数
        pParam.bulletAniName = "T_R_009_Fei"
        pParam.bulletExplodeName = "T_R_009_Bao"
        pParam.hurt = param1
        pParam.explodeRound = 1
        pParam.explodeRadius = param2
        pParam.bulletSpecialType = LDNDBullet.E_TYPE_GRENADE
        pChara:getItemSkillParams():push_back(pParam)

        -- 毒气瓶
    elseif iSubType == self.E_SUBTYPE_GAS then
        -- 技能参数
        pParam.bulletAniName = "T_R_010_Fei"
        pParam.bulletExplodeName = "T_R_010_Bao"
        pParam.bulletHoldAniName = "T_R_010_Chi"
        pParam.hurt = param1
        -- 伤害
        pParam.explodeRound = param2
        -- 持续回合数
        pParam.explodeRadius = param3
        -- 伤害范围
        pParam.bulletSpecialType = LDNDBullet.E_TYPE_GAS
        pChara:getItemSkillParams():push_back(pParam)

        -- 保护盾
    elseif iSubType == self.E_SUBTYPE_SHIELD then
        -- 技能参数
        pParam.shieldDefence = param1
        pParam.lastRound = param2

        CC_SAFE_DELETE(pChara:getShieldSkillParams())
        pChara:setShieldSkillParams(pParam)
        -- 特效
        pChara:clearShieldEffect(false)
        local spEffect = DNDUiHelper:createCCBEffect("T_R_011")
        spEffect:setPositionY(40.0)
        pChara:setShieldEffect(spEffect)
        pChara:getShieldEffect():retain()
        _.addChild(pChara, pChara:getShieldEffect());
        -- 闹钟(服务器处理)
    elseif iSubType == self.E_SUBTYPE_CLOCK then
        isNeedDelete = true

        -- 加体力，客户端处理（服务器下一轮补上）
        local iPF = pChara:getPF() + param1
        iPF = iPF > pChara:getMaxPF() and pChara:getMaxPF() or iPF
        pChara:setPF(iPF)

        pBattleGlobal:lGetHudLayer():updateHud();
        -- pGameLayer:getGameScene():getHudLayer():updatePlayerHud()

        -- 黑洞
    elseif iSubType == self.E_SUBTYPE_BLACK_HOLE then
        -- 技能参数
        pParam.bulletAniName = "T_R_013_Fei"
        pParam.bulletExplodeName = "T_R_013_Bao"
        pParam.bulletHoldAniName = "T_R_013"
        pParam.hurt = param1
        -- 每个回合的固定伤害
        pParam.explodeRound = param2
        -- 持续回合数
        pParam.range = param3
        -- 作用范围
        pParam.explodeRadius = 60
        pParam.bulletSpecialType = LDNDBullet.E_TYPE_BLACK_HOLE
        pChara:getItemSkillParams():push_back(pParam)

        -- 烟雾弹
    elseif iSubType == self.E_SUBTYPE_SMOKE then
        -- 技能参数
        pParam.explodeRound = param1
        -- 持续回合
        pParam.reduceHurtRate = param2 * 0.0001
        -- 降低伤害的百分比
        pParam.range = param3
        -- 作用范围
        -- 创建一个烟雾弹
        pParam.bulletAniName = "T_R_014"
        pParam.bulletSpecialType = LDNDBullet.E_TYPE_SMOKE
        local pBullet = DNDBullet:buildBullet(clscast(pChara, "DNDSprite"):getMoverPosition(), b2Vec2(.1, .0), pGameLayer,
        pChara, 0, false, nil, pChara:getBattleId(), pParam)
        clscast(pGameLayer, 'CCNode'):addChild(pBullet, DEF_ZORDER_BULLET)
        pBullet:showExplodeMarkEffect()
        pBullet:setShootType(0)
        -- 手动调一次更新，使数据生效
        pBullet:updatePerBigRound()
        CC_SAFE_DELETE(pParam)

        -- 冲击波
    elseif iSubType == self.E_SUBTYPE_SHOCK_WAVE then
        -- 技能参数
        pParam.hurt = param1
        -- 造成的伤害
        pParam.stepBack = param2
        -- 击退距离
        pParam.range = param3
        -- 作用范围
        pParam.byPlayerId = pChara:getPlayerId()
        self:lOnShockWave(pChara, pParam)

        -- 鸣人黑洞
    elseif iSubType == self.E_SUBTYPE_MR_BLACK_HOLE then
        fontImgName = ""
        -- 技能参数
        pParam.bulletAniName = "T_WAI_001MR_Fei"
        pParam.bulletExplodeName = "T_WAI_001MR_Bao"
        pParam.bulletHoldAniName = "T_WAI_001MR"
        pParam.hurtRate = param1 * .0001
        -- 造成百分比伤害
        pParam.explodeRound = param2
        -- 持续回合数
        pParam.range = param3
        -- 作用范围
        pParam.explodeRadius = 80
        pParam.bulletSpecialType = LDNDBullet.E_TYPE_BLACK_HOLE
        pChara:getItemSkillParams():push_back(pParam)

        -- 群体治疗：治愈之歌（初音）
    elseif iSubType == self.E_SUBTYPE_CURE_SONG then
        fontImgName = ""
        isNeedZoomScreen = true
        pParam.addHurt = pChara:getMaxHP() * param1 * .0001
        -- 回血量
        -- 发招人头上的特效
        local pEffect = DNDUiHelper:createCCBEffect("T_WAI_002CY.ccbi")
        pEffect:autoRemoveAnimation(true)
        local x, y = _.getPosition(pChara);
        pEffect:setPosition(ccp(x, y + clscast(pChara, "DNDSprite"):getArmature():boundingBox():getMaxY() + 220.0))
        clscast(pGameLayer, 'CCNode'):addChild(pEffect, DEF_ZORDER_LABEL)

        -- 延时显示每个人身上的特效
        local callback = function()
            self:lOnCureSongEffect(pChara, pParam)
        end
        _.scheduleOnce(pChara, callback, 0.3)

        -- 追踪导弹（钢铁侠）
    elseif iSubType == self.E_SUBTYPE_FOLLOW_IRONMAN then
        fontImgName = ""
        -- 技能参数
        pParam.isHurtSelf = false
        pParam.bulletAniName = "T_WAI_003GTX_Fei"
        pParam.bulletExplodeName = "T_WAI_003GTX_Bao"
        pParam.attackMultiple = param1 * .0001
        -- 追加伤害百分比
        pParam.explodeRadius = param2
        pChara:getItemSkillParams():push_back(pParam)
        pChara:ShowSpecialEffect(DNDCharacter.DEF_SE_TRACKING_GUN)

        -- 不知火舞 散射+火堆效果 (15.3.24 wm)
    elseif iSubType == self.E_SUBTYPE_FIREDANCE then
        fontImgName = ""
        -- 技能参数
        pParam.isHurtSelf = false
        pParam.bulletAniName = "T_WAI_004HW_Fei"
        pParam.bulletHoldAniName = "T_WAI_004HW_Bao"
        pParam.attack = pChara:getOrgAttack() * param1 * .0001
        -- 自身攻击百分比
        pParam.attackDivideNum = 3
        -- 炮弹数量
        pParam.explodeRound = param2
        -- 持续回合数
        pParam.explodeRadius = param3
        -- 伤害范围
        pParam.bulletSpecialType = LDNDBullet.E_TYPE_GAS
        pChara:getItemSkillParams():push_back(pParam)

        -- 增加能量，外装技能
    elseif iSubType == self.E_SUBTYPE_AL_POWERUP then
        fontImgName = ""
        isNeedDelete = true

        local val = pChara:getPF() + param1
        val = val > pChara:getMaxPF() and pChara:getMaxPF() or val
        pChara:setPF(val)

        pBattleGlobal:lGetHudLayer():updateHud();
        -- pGameLayer:getGameScene():getHudLayer():updateHud()

        -- 吸铁石，外装技能（猫女）
    elseif iSubType == self.E_SUBTYPE_MN_MAGNET then
        fontImgName = ""
        -- 镜头拉远
        isNeedZoomScreen = true
        -- 技能参数
        pParam.magnetAddRate = param1 * 0.0001

        -- 延时显示每个人身上的特效
        local callback = function()
            self:lOnTakeAllProps(pChara, pParam)
        end
        _.scheduleOnce(pChara, callback, 0.3)

        -- 刺客：隐身，且行走不消化体力
    elseif iSubType == self.E_SUBTYPE_CK then
        fontImgName = ""
        isNeedZoomScreen = true
        -- 参数
        pParam.lastRound = param2
        -- 隐身回合数
        pParam.reduceHurtRate = param1 * .0001
        -- 减少所受伤害n%
        -- param3 = 10000
        pChara:setAttack(pChara:getOrgAttack() * param3 * .0001)
        local x, y = _.getPosition(pChara)
        pParam.signalStartPos = ccp(x, y)
        -- 记录隐藏时的坐标
        pParam.isUsePF = false
        pChara:setHideSkillParams(pParam)
        pChara:ShowEffect(DNDCharacter.DEF_SE_WAI_007CK)
        -- 延时伏击伤害
        local callback = function()
            self:lOnDelaySkill(pChara, pParam)
        end
        _.scheduleOnce(pChara, callback, 0.3)

        -- 冰女：给全部队友增加一个防御护盾
    elseif iSubType == self.E_SUBTYPE_BN then
        fontImgName = ""
        isNeedZoomScreen = true
        -- 技能参数
        pParam.shieldDefence = pChara:getMaxHP() * param1 * .0001
        -- 最大吸收伤害
        pParam.lastRound = param2
        -- 持续回合数
        -- 特效
        pChara:ShowEffect(DNDCharacter.DEF_SE_WAI_008BN)
        -- 延时处理
        local callback = function()
            self:lDelaySkillBN(pChara, pParam)
        end
        _.scheduleOnce(pChara, callback, 0.6)

        -- 怒火：回合内使用马上增加怒气（战神）
    elseif iSubType == self.E_SUBTYPE_ZS then
        fontImgName = ""
        isNeedDelete = true

        local val = pChara:getSP() + param1
        val = val > pChara:getMaxSP() and pChara:getMaxSP() or val
        pChara:setSP(val)

        pBattleGlobal:lGetHudLayer():updateHud();
        -- pGameLayer:getGameScene():getHudLayer():updateHud()
        self:lShowAngerNumAni(pChara, param1)

        -- 全屏冰冻（艾莎）
    elseif iSubType == self.E_SUBTYPE_AS_FROZEN then
        fontImgName = ""
        isNeedDelete = true

        isNeedZoomScreen = true
        local attack = param2 * .0001 * pChara:getOrgAttack()
        pChara:setAttack(attack)
        pChara:setWSFrozenAttack_S(attack)
        local pWeaponSkill = DNDWeaponSkill:create()
        pWeaponSkill:setSkillType(DNDWeaponSkill.E_WEAPONSKILL_TYPE_SWORD_ICE_3)
        pWeaponSkill:setItemSkillType(self.E_SUBTYPE_AS_FROZEN)
        pWeaponSkill:setSkillChance(10000)
        pWeaponSkill:setSkillParam1(param1)
        pWeaponSkill:setSkillParam2(0)
        pWeaponSkill:lProcessParams(pChara)

        local callback = function()
            self:lOnFrozenRangeAttack(pChara)
        end
        _.scheduleOnce(pChara, callback, 0.3)

        -- 身边范围回合伤害（蝙蝠侠）
    elseif iSubType == self.E_SUBTYPE_BFX then
        fontImgName = ""
        isNeedZoomScreen = true
        local effName = 'T_WAI_011BFX_Xu'
        -- 取特效范围
        local iExplodeRadius = 600
        local pTmpEffect = DNDUiHelper:createCCBEffect(effName .. '.ccbi')
        local pNode = pTmpEffect:getCCBNodeObject()
        if nil ~= pNode then
            iExplodeRadius = _.getContentSize(pNode).width * _.getScale(pTmpEffect) * .5
        end
        -- 技能参数
        pParam.explodeRound = param2
        -- 持续回合
        pParam.explodeRadius = iExplodeRadius
        -- 伤害范围
        pParam.attack = pChara:getOrgAttack() * param3 * .0001
        -- 攻击
        pParam.isHurtSelf = false
        pParam.isHurtTeammate = false
        pParam.bulletAniName = effName
        pParam.bulletSpecialType = LDNDBullet.E_TYPE_RANGE_ATTACK
        -- 特效
        local pBulletQ = DNDBullet:buildBullet(clscast(pChara, "DNDSprite"):getMoverPosition(), b2Vec2(.1, .0), pGameLayer,
        pChara, 0, false, nil, pChara:getBattleId(), pParam, true)
        pBulletQ:setShootType(0)
        clscast(pGameLayer, 'CCNode'):addChild(pBulletQ, DEF_ZORDER_HOOK)
        pBulletQ:showExplodeMarkEffect()

        if nil ~= pChara:getRangeHurtBullet() and nil ~= pChara:getRangeHurtBullet():getParent() then
            pChara:getRangeHurtBullet():removeFromParent()
        end

        CC_SAFE_RELEASE(pChara:getRangeHurtBullet())
        pChara:setRangeHurtBullet(pBulletQ)
        pChara:getRangeHurtBullet():retain()
        -- 手动调一次更新，使数据生效
        pBulletQ:updatePerBigRound()
        -- 回血
        local addBlood = pChara:getMaxHP() * param1 * .0001
        pChara:setHP(pChara:getHP() + addBlood)

        pBattleGlobal:lGetHudLayer():updateHud();
        -- pGameLayer:getGameScene():getHudLayer():updateHud()
        -- 飘字动画
        self:lShowBloodNumAni(pChara, addBlood)

        -- 万箭齐发（炮火兰）
    elseif iSubType == self.E_SUBTYPE_PHL then
        fontImgName = ""
        -- 技能参数
        pParam.isHurtSelf = false
        pParam.bulletAniName = "t_wai_012phl_fei"
        pParam.bulletExplodeName = "t_wai_012phl_bao"
        pParam.range = param1
        -- 追踪范围
        pParam.attackTimes = 2
        pParam.attack = pChara:getOrgAttack() * param2 * .0001
        -- 攻击
        pParam.attackDivideNum = param3
        -- 子弹数量
        pParam.bulletSpecialType = LDNDBullet.E_TYPE_TRACK
        pChara:getItemSkillParams():push_back(pParam)

        -- 但丁：超级冲击波：全屏受伤害，击退范围比现在的冲击波大一倍
    elseif iSubType == self.E_SUBTYPE_DD then
        fontImgName = ""
        isNeedZoomScreen = true
        -- 技能参数
        pParam.attack = pChara:getOrgAttack() * param1 * .0001
        -- 造成的伤害
        pParam.stepBack = param2
        -- 击退距离
        pParam.range = 99999
        -- 作用范围
        pParam.byPlayerId = pChara:getPlayerId()
        -- 特效
        pChara:ShowEffect(DNDCharacter.DEF_SE_WAI_013DD)
        -- 延时处理
        local callback = function()
            self:lOnShockWave(pChara, pParam)
        end
        _.scheduleOnce(pChara, callback, 1.0)

        -- 九尾：迷惑：使用后，下个回合敌方随机互相攻击
    elseif iSubType == self.E_SUBTYPE_JW then
        fontImgName = ""
        isNeedZoomScreen = true
        -- 回复精力
        local iPF = pChara:getPF() + param1
        iPF = iPF > pChara:getMaxPF() and pChara:getMaxPF() or iPF
        pChara:setPF(iPF)
        self:lShowPowerNumAni(pChara, param1)
        -- 技能参数
        pParam.lastRound = param2
        -- 持续回合数
        -- 延时处理
        local callback = function()
            self:lDelaySkillJW(pChara, pParam)
        end
        _.scheduleOnce(pChara, callback, 0.6)

        -- 雷神：闪电链
    elseif iSubType == self.E_SUBTYPE_LS then
        fontImgName = ""
        -- 技能参数
        pParam.isHurtSelf = false
        pParam.bulletAniName = "t_wai_015ls_fei"
        pParam.bulletExplodeName = "t_wai_015ls_bao"
        pParam.range = 99999
        pParam.attack = pChara:getOrgAttack() * param1 * .0001
        -- 自身攻击百分比
        pParam.maxAttackCount = 100
        pParam.explodeRadius = 30
        -- 特效
        pChara:ShowEffect(DNDCharacter.DEF_SE_WAI_015LS)

        if true == isFriendAssist then
            pParam.bulletSpecialType = LDNDBullet.E_TYPE_TRACK
        end

        pChara:getItemSkillParams():push_back(pParam)

        -- 路飞：反弹结界
    elseif iSubType == self.E_SUBTYPE_LF then
        fontImgName = ""
        -- 技能参数
        pParam.cd = param3
        pParam.attack = pChara:getOrgAttack() * param1 * .0001
        -- 自身攻击百分比
        pParam.attackRateMax = param2
        -- 不能超过攻击人的攻击上限（倍数）
        pParam.bulletAniName = "t_wai_016lf_fei"
        pParam.bulletExplodeName = "t_wai_016lf_bao"
        pParam.bulletHoldAniName = "t_wai_016lf_buff"
        pParam.bulletBrokenMark = "t_wai_016lf_fantan"
        -- 特效
        pChara:clearShieldEffect(false)
        -- DNDSkillSprite*
        local spEffect = DNDSkillSprite:buildProp(pParam)
        spEffect:setChara(pChara)
        spEffect:setAtCharaBody(true)
        local x, y = _.getPosition(pChara)
        spEffect:setPosition(ccp(x, y))
        clscast(pGameLayer, 'CCNode'):addChild(spEffect, DEF_ZORDER_LABEL)
        local pAry = pGameLayer:getAreaSkills()
        pAry:addObject(spEffect)

        -- 悟天：元气弹
    elseif iSubType == self.E_SUBTYPE_WT then
        fontImgName = ""
        isNeedZoomScreen = true
        -- 技能参数
        pParam.lastRound = 1
        -- 用于定义动作步骤
        -- 特效
        local winSize = _.getContentSize(pGameLayer:getGameScene():getHudLayer():getLayout())
        local spEffect = DNDUiHelper:createCCBEffect("t_wai_020wt_yanqidan")
        spEffect:autoRemoveAnimation(true)
        spEffect:setPosition(ccp(winSize.width / 2, winSize.height / 2))
        local rotationY = pChara:getFace() == DEF_FACE_LEFT and 180 or 0
        clscast(spEffect, 'CCSprite'):setRotationY(rotationY)
        pGameLayer:getGameScene():getHudLayer():addChild(spEffect, DEF_ZORDER_LABEL)
        -- 延时处理
        local callback = function()
            self:lOnDelaySkill(pChara, pParam)
        end
        _.scheduleOnce(pChara, callback, .2)

        -- 增加能量值上限
    elseif iSubType == self.E_SUBTYPE_POWER_LIMIT then
        isNeedDelete = true
        self:lOnPetEffect(pChara)

        -- 反弹结界
    elseif iSubType == self.E_SUBTYPE_WALL then
        self:lOnPetEffect(pChara)
        -- 技能参数
        pParam.cd = param1
        pParam.bulletHoldAniName = "t_cw_jj"
        -- 特效
        pChara:clearShieldEffect(false)
        local spEffect = DNDSkillSprite:buildProp(pParam)
        spEffect:setChara(pChara)
        local x, y = _.getPosition(pChara)
        spEffect:setPosition(ccp(x, y))
        clscast(pGameLayer, 'CCNode'):addChild(spEffect, DEF_ZORDER_LABEL)
        local pAry = pGameLayer:getAreaSkills()
        pAry:addObject(spEffect)

        -- 冷静护盾：可以抵御一次大招攻击，一场战斗中最多可以触发一次
    elseif iSubType == self.E_SUBTYPE_BIGSKILL_DEFENCE then
        isNeedDelete = true

        self:lOnPetEffect(pChara)
        CC_SAFE_RELEASE(pChara:getBigskillDefenceSprite())
        local spEffect = DNDUiHelper:createCCBEffect("t_cw_hd.ccbi")
        pChara:setBigskillDefenceSprite(spEffect)
        pChara:getBigskillDefenceSprite():retain()
        clscast(pChara, 'CCNode'):addChild(pChara:getBigskillDefenceSprite())

        -- 火神附身（自焚）
    elseif iSubType == self.E_SUBTYPE_SELF_BURNING then
        self:lOnPetEffect(pChara)
        -- 技能参数
        pParam.explodeRound = param1
        -- 持续回合
        pParam.explodeRadius = param2
        -- 伤害范围
        pParam.hurt = param3
        -- 伤害
        pParam.bulletAniName = "T_CW_ZB_kai"
        pParam.bulletExplodeName = "T_CW_ZB_bao"
        pParam.bulletSpecialType = LDNDBullet.E_TYPE_SELF_BURNING
        -- 特效
        local pBulletQ = DNDBullet:buildBullet(clscast(pChara, "DNDSprite"):getMoverPosition(), b2Vec2(.1, .0), pGameLayer,
        pChara, 0, false, nil, pChara:getBattleId(), pParam, true)
        pBulletQ:showExplodeMarkEffect()
        pBulletQ:setShootType(0)
        clscast(pGameLayer, 'CCNode'):addChild(pBulletQ, DEF_ZORDER_BULLET)
        CC_SAFE_RELEASE(pChara:getSelfBurningBullet())
        pChara:setSelfBurningBullet(pBulletQ)
        pChara:getSelfBurningBullet():retain()

        -- 复活
    elseif iSubType == self.E_SUBTYPE_RELIVE then
        self:lOnPetEffect(pChara)
        -- 这里参数"hurt"用来表示恢复的血量
        pParam.hurt = param1 * .01 * pChara:getMaxHP()
        pChara:setReliveSkillParams(pParam)

        -- 叠影重重：召唤多个影子对场景所有敌方照成一次宠物总攻击的n%伤害
    elseif iSubType == self.E_SUBTYPE_ATTACK_ALL then
        isNeedDelete = true

        self:lOnPetEffect(pChara)
        -- 宠物总攻击n%
        local pPet = clscast(pChara:getPet(), 'DNDPet')

        if nil ~= pPet then
            -- 镜头拉远
            isNeedZoomScreen = true
            pPet:setAttack(pChara:getOrgAttack() * param1 * .0001)
            local winSize = pGameLayer:getGameScene():getHudLayer():getContentSize()
            -- 特效
            local spEffect = DNDUiHelper:createCCBEffect("T_CW_YS.ccbi")
            spEffect:autoRemoveAnimation(true)
            spEffect:setPosition(ccp(winSize.width * .5, winSize.height * .5))
            pGameLayer:getGameScene():getHudLayer():addChild(spEffect, DEF_ZORDER_LABEL)
            -- 延时处理
            local callback = function()
                self:lOnRangeAttack(pPet)
            end
            _.scheduleOnce(pChara, callback, .8)
        end
        -- 月光闪耀：开场时候召唤月亮对场景所有敌方照成一次宠物总攻击的n%伤害。
    elseif iSubType == self.E_SUBTYPE_YT_ATTACK_ALL then
        isNeedDelete = true

        self:lOnPetEffect(pChara)
        -- 宠物总攻击n%
        local pPet = clscast(pChara:getPet(), 'DNDPet')

        if nil ~= pPet then
            -- 镜头拉远
            isNeedZoomScreen = true
            pPet:setAttack(pChara:getOrgAttack() * param1 * .0001)
            local winSize = pGameLayer:getGameScene():getHudLayer():getContentSize()
            -- 特效
            local spEffect = DNDUiHelper:createCCBEffect("t_cw_yt.ccbi")
            spEffect:autoRemoveAnimation(true)
            spEffect:setPosition(ccp(winSize.width * .5, winSize.height * .5))
            pGameLayer:getGameScene():getHudLayer():addChild(spEffect, DEF_ZORDER_LABEL)
            -- 延时处理
            local callback = function()
                self:lOnRangeAttackYt(pPet)
            end
            _.scheduleOnce(pChara, callback, .8)
        end
        -- 变大攻击
    elseif iSubType == self.E_SUBTYPE_LARGER then
        local pPet = clscast(pChara:getPet(), 'DNDPet')

        if nil ~= pPet then
            local pPetNode = clscast(pPet, 'CCNode')
            pParam.lastRound = param2
            pPet:setSkillParams(pParam)
            -- 变大
            local pScale = CCScaleTo:create(.5, 1.5)
            local pEase = CCEaseElasticOut:create(pScale)
            local arr = CCArray:create()
            arr:addObject(pEase)
            pPetNode:runAction(CCSequence:create(arr))
            -- 攻击增加
            pPet:setAttack(param1 * .0001 * pChara:getOrgAttack())
            -- 特效
            local pEffect = DNDUiHelper:createCCBEffect("T_CW_QB")
            local x, y = pPetNode:getPosition()
            pEffect:setPosition(ccp(x, y))
            clscast(pGameLayer, 'CCNode'):addChild(pEffect, pPetNode:getZOrder() + 1)
        else
            isNeedDelete = true
        end

        -- 把击中的目标变成雪球
    elseif iSubType == self.E_SUBTYPE_TO_SHEEP then
        isNeedDelete = true
        isNeedZoomScreen = true
        self:lOnToSheep(pChara, param1)

        -- 点击后播放激光造成伤害
    elseif iSubType == self.E_SUBTYPE_LASER_ATTACK then
        isNeedDelete = true
        local pPet = clscast(pChara:getPet(), 'DNDPet')

        if nil ~= pPet then
            isNeedZoomScreen = true
            pPet:setAttack(param1 * .0001 * pChara:getOrgAttack())
            pPet:lOnLaserAttack()
        end

        -- "z"字杀
    elseif iSubType == self.E_SUBTYPE_Z_ATTACK then
        isNeedDelete = true
        local pPet = clscast(pChara:getPet(), 'DNDPet')

        if nil ~= pPet then
            isNeedZoomScreen = true
            pPet:setAttack(param1 * .0001 * pChara:getOrgAttack())
            pPet:onZAttack()
        end

    elseif iSubType == self.E_SUBTYPE_THUNDER_AND_NO_SKILL then
        fontImgName = ""
        isNeedDelete = true

        isNeedZoomScreen = true
        local attack = param1 * .0001 * pChara:getOrgAttack()
        pChara:setAttack(pChara:getOrgAttack() * param1 * .0001)

        local pWeaponSkill = DNDWeaponSkill:create()
        pWeaponSkill:setSkillType(LDNDWeaponSkill.E_WEAPONSKILL_TYPE_THUNDER_AND_NO_SKILL)
        pWeaponSkill:setItemSkillType(self.E_SUBTYPE_THUNDER_AND_NO_SKILL)
        pWeaponSkill:setSkillChance(10000)
        pWeaponSkill:setSkillParam1(param2 + 1)
        pWeaponSkill:setSkillParam2(0)
        pWeaponSkill:lProcessParams(pChara)

        local callback = function()
            pChara:rangeAttackHurt(DNDNumberAni.E_HURT_SPLIT, -1, self.E_SUBTYPE_THUNDER_AND_NO_SKILL)
            local x, y = _.getPosition(pChara)
            pGameLayer:setSpring(ccp(x, y))
            -- 还原攻击
            pChara:setAttack(pChara:getOrgAttack());
        end
        _.scheduleOnce(pChara, callback, 0.3)

        -- 宠物播放特效
        local pPet = clscast(pChara:getPet(), 'CCNode');
        self:lShowPetEffect(pChara, pPet, "t_cw_hq");
        -- 随机生成道具
    elseif iSubType == self.E_SUBTYPE_MAKE_PROP then
        isNeedDelete = true
        isNeedZoomScreen = true
        -- 随机生成道具 BATTLEPROPINFO*
        local pPropInfos = g_lglobal:getPropInfo()
        local pPropInfo = nil
        local iCount = 100
        local len = pPropInfos:size()

        for i = 0, iCount do
            -- 最多循环次数
            local iRandom = tonumber(g_lglobal:getBattleGlobal():lGetRandom(i))
            local index = iRandom % len
            pPropInfo = pPropInfos[index]

            if nil ~= pPropInfo and pPropInfo.type == DEF_TYPE_RANDOM
                and pPropInfo.skillUniqueId > 0 and "" ~= pPropInfo.icon
            then
                -- SKILLINFO*
                local pSkillInfo = g_lglobal:getSkillByUuidAndLevel(pPropInfo.skillUniqueId, pChara:getLevel())

                if nil ~= pSkillInfo then
                    pPropInfo.skillId = pSkillInfo.id
                    local unLockMapProgress = g_lglobal:getUnlockSkillProrMapProgress(pSkillInfo.id)

                    if unLockMapProgress <= 0 then
                        iCount = 0
                        break
                    end
                end
                -- if nil ~= pSkillInfo
            end
        end

        if iCount > 0 then return end

        local pHudLayer = pGameLayer:getGameScene():getHudLayer()
        local winSize = _.getContentSize(pHudLayer:getLayout())
        local centerPos = ccp(winSize.width * .5, winSize.height * .5)
        centerPos = clscast(pHudLayer:getLayout(), 'CCNode'):convertToWorldSpace(centerPos)
        centerPos = clscast(pGameLayer, 'CCNode'):convertToNodeSpace(centerPos)
        local pProp = DNDBattleProp:buildProp(pPropInfo)
        pProp:setIsDead(false)
        pProp:setPosition(centerPos)
        pProp:setMoverPosition(b2Vec2(pProp:getPositionX(), pProp:getPositionY()))
        pProp:setScale(0)
        local pScaleTo = CCScaleTo:create(1.0, 1.0)
        local pEase = CCEaseElasticOut:create(pScaleTo)
        clscast(pProp, 'CCNode'):runAction(pEase)
        clscast(pGameLayer, 'CCNode'):addChild(pProp, DEF_ZORDER_PROPS)
        pProp:collision(nil, pChara)

        -- 神技 - 回血
    elseif iSubType == self.E_SUBTYPE_SJ_BLOODUP then
        pChara:ShowEffect(DNDCharacter.DEF_SE_SQ_002)
        pParam.addHurt = param1
        -- 延时处理
        local callback = function()
            self:lOnDelaySkill(pChara, pParam)
        end
        _.scheduleOnce(pChara, callback, .4)

        -- 神技 - 追加武器（炮弹）
    elseif iSubType == self.E_SUBTYPE_SJ_MORE_BULLET then
        -- 技能参数
        pParam.bulletExplodeName = "Eff_Shenqi_001_Bao"
        pParam.bulletAniName = "Eff_Shenqi_001_Fei"
        pParam.attackTimes = 2
        -- 加多一个炮弹
        pParam.attackMultiple = param1 * 0.0001
        -- 造成自身百分比伤害
        pChara:getItemSkillParams():push_back(pParam)

        -- 神技 - 回精力
    elseif iSubType == self.E_SUBTYPE_SJ_POWERUP then
        pChara:ShowEffect(DNDCharacter.DEF_SE_SQ_004)
        pParam.addHurt = param1
        -- 延时处理
        local callback = function()
            self:lOnDelaySkill(pChara, pParam)
        end
        _.scheduleOnce(pChara, callback, .4)

        -- 神技 - 火焰图腾
    elseif iSubType == self.E_SUBTYPE_SJ_TOTEM then
        -- 技能参数
        pParam.bulletAniName = "Eff_Shenqi_003_Fei"
        pParam.bulletExplodeName = "Eff_Shenqi_003_Bao"
        pParam.bulletHoldAniName = "Eff_Shenqi_003_Tuteng"
        pParam.attackMultiple = param1 * 0.0001
        -- 造成自身百分比伤害
        pParam.explodeRound = 3
        -- 持续回合数
        pParam.explodeRadius = 400
        -- 伤害范围
        pParam.bulletSpecialType = LDNDBullet.E_TYPE_TOTEM
        pParam.isHurtSelf = false
        pChara:getItemSkillParams():push_back(pParam)

        -- 神技 - 回怒气
    elseif iSubType == self.E_SUBTYPE_SJ_ANGRYUP then
        pChara:ShowEffect(DNDCharacter.DEF_SE_SQ_006)
        pParam.addHurt = param1
        -- 延时处理
        local callback = function()
            self:lOnDelaySkill(pChara, pParam)
        end
        _.scheduleOnce(pChara, callback, .4)

        -- 神技 - 全屏伤害
    elseif iSubType == self.E_SUBTYPE_SJ_RANGE_ATTACK then
        -- 镜头拉远
        isNeedZoomScreen = true
        pChara:ShowEffect(DNDCharacter.DEF_SE_SQ_005)
        pChara:setAttack(pChara:getOrgAttack() * param1 * .0001)
        -- 延时处理
        local callback = function()
            self:lOnDelaySkill(pChara, pParam)
        end
        _.scheduleOnce(pChara, callback, .8)

        -- Saber 风王结界
    elseif iSubType == self.E_SUBTYPE_SB then
        fontImgName = ""
        -- 技能参数
        pParam.bulletExplodeName = "t_wai_017sb_bao"
        pParam.bulletHoldAniName = "t_wai_017sb_buff_q"
        pParam.bulletBrokenMark = "t_wai_017sb_beiji"

        local pParamBack = DNDItemSkill:newSkillParams()
        pParamBack.id = self.id
        pParamBack.type = self:getType()
        pParamBack.subType = self.E_SUBTYPE_SB;
        pParamBack.bulletHoldAniName = "t_wai_017sb_buff_h"

        local spEffect = DNDSkillSprite:buildProp(pParam)
        local spEffectBack = DNDSkillSprite:buildProp(pParamBack)
        local spEffectBao = DNDUiHelper:createCCBEffect("t_wai_017sb_bao.ccbi")

        spEffect:setChara(pChara)
        spEffect:setAtCharaBody(true)
        spEffectBack:setChara(pChara)
        spEffectBack:setAtCharaBody(true)
        local x, y = _.getPosition(pChara)
        spEffect:setPosition(ccp(x, y))
        spEffectBack:setPosition(ccp(x, y))


        spEffectBao:setTag(LDNDCharacter.SABER_EFFECT_TAG_C);
        spEffectBao:setVisible(false);
        spEffectBao:autoRemoveAnimation(false);
        

        pChara:lShowEffectBySkillType(true,LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SABER,pGameLayer,spEffectBack,spEffect);
        spEffect:setZOrder(DEF_ZORDER_LABEL);
        spEffectBack:setZOrder(DEF_ZORDER_LABEL);

        local pHudLayer = g_lglobal:lGetBattleGlobal():lGetHudLayer();
        pHudLayer:addChild(spEffectBao,DEF_ZORDER_LABEL);


        local pWeaponSkill = DNDWeaponSkill:create()
        pWeaponSkill:setSkillType(LDNDWeaponSkill.E_WEAPONSKILL_TYPE_SABER)
        pWeaponSkill:setItemSkillType(self.E_SUBTYPE_SB)
        -- saber全屏攻击时释放的伤害
        pWeaponSkill:setSkillParam1(pChara:getOrgAttack() * param1 * .0001)
        -- 回合数
        pWeaponSkill:setSkillParam2(param2)
        -- 触发此技能所需最大伤害承受值
        pWeaponSkill:setSkillParam3(param3)
        pWeaponSkill:lProcessParams(pChara)
    else
        isNeedDelete = true
    end

    if true == isNeedZoomScreen then
        -- 镜头拉远（注：上面不能同时调用震屏方法，会引发地图层次错乱）
        clscast(pGameLayer, 'CCNode'):setScale(pGameLayer:getZoomOutLimit())
        local x, y = _.getPosition(pChara)
        pGameLayer:getZoomController():centerOnPoint(ccp(x, y), 0.1)
    end

    if pChara:getCharaType() == DEF_WB_PLAYER then
        -- 记录当前使用的技能ID
        pGameLayer:getCurrRoundSkillIds():push_back(self.id)
        self:lShowFontImgName(fontImgName, pChara, iSubType)
    end

    if true == isNeedDelete then
        CC_SAFE_DELETE(pParam)
    end
end

function LDNDItemSkill:lOnDelaySkill(pHero, pParam)
    local pGameLayer = g_lglobal:lGetBattleGlobal():lGetGameLayer();
    local pHudLayer = g_lglobal:lGetBattleGlobal():lGetHudLayer();
    -- 参数
    local param1 = self:getParam1()
    local param2 = self:getParam2()
    local param3 = self:getParam3()
    local iSubType = pParam.subType

    if iSubType == self.E_SUBTYPE_SJ_BLOODUP then
        self:lShowBloodNumAni(pHero, pParam.addHurt)

    elseif iSubType == self.E_SUBTYPE_SJ_POWERUP then
        local iPF = pHero:getPF() + pParam.addHurt
        iPF = iPF > pHero:getMaxPF() and pHero:getMaxPF() or iPF
        pHero:setPF(iPF)
        pHudLayer:updatePlayerHud()
        self:lShowPowerNumAni(pHero, pParam.addHurt)

    elseif iSubType == self.E_SUBTYPE_SJ_ANGRYUP then
        local val = pHero:getSP() + pParam.addHurt
        val = val > pHero:getMaxSP() and pHero:getMaxSP() or val
        pHero:setSP(val)
        pHudLayer:updateHud()
        self:lShowAngerNumAni(pHero, pParam.addHurt)

    elseif iSubType == self.E_SUBTYPE_SJ_RANGE_ATTACK then
        local winSize = pHudLayer:getContentSize()
        -- 特效
        local spEffect = DNDUiHelper:createCCBEffect("Eff_Shenqi_005_Luo")
        spEffect:autoRemoveAnimation(true)
        spEffect:setPosition(ccp(winSize.width * .5, winSize.height * .5))
        pHudLayer:addChild(spEffect, DEF_ZORDER_LABEL)
        -- 延时处理
        local callback = function()
            self:lDelaySJRangeAttack(pHero)
        end
        _.scheduleOnce(pHero, callback, .3)

    elseif iSubType == self.E_SUBTYPE_CK then
        -- 对场上血量最少的敌人造成伏击伤害
        local pHpLessChara = pGameLayer:lGetHpLessVsChara(pHero)
        if nil ~= pHpLessChara then
            local pEff = DNDUiHelper:createCCBEffect("t_wai_007ck_yinshen")
            pEff:autoRemoveAnimation(true)
            pHero:onAttackTarget(pHpLessChara:getPlayerId(), -1, DNDNumberAni.E_HURT_SPLIT)
            _.addChild(pHpLessChara, pEff)
        end
        -- 还原攻击
        pHero:setAttack(pHero:getOrgAttack())

    elseif iSubType == self.E_SUBTYPE_WT then

        local pHeroList = g_lglobal:getBattleGlobal():getHeroList()
        local pGuaiList = g_lglobal:getBattleGlobal():getGuaiList()
        local pTmpChara = nil

        -- 1.扣敌方能量，增加自身能量
        if pParam.lastRound == 1 then
            local power = 0
            local totalPower = 0
            local iPF = 0
            local iMapPF = 0
            local pBattleGlobal = g_lglobal:getBattleGlobal()

            -- 扣除敌方的能量
            for i = 0, pHeroList:count() -1 do
                pTmpChara = clscast(pHeroList:objectAtIndex(i), 'DNDCharacter')

                if pTmpChara:getCamp() ~= pHero:getCamp() and true == pBattleGlobal:lCanBeAttack(pTmpChara) then
                    iPF = pTmpChara:getPF()
                    iMapPF = pTmpChara:getMaxPF()
                    -- 计算扣除能量
                    power = iMapPF * param1 * .0001
                    -- 身上能量是否足够
                    power = power > iMapPF and iMapPF or power
                    power = power > iPF and iPF or power
                    -- 更新身上的能量
                    pTmpChara:setPF(iPF - power)
                    -- 扣除能量表现
                    self:lShowPowerNumAni(pTmpChara, - power)
                    -- 累计扣除所有敌人的能量
                    totalPower = totalPower + power
                end
            end

            for i = 0, pGuaiList:count() -1 do
                pTmpChara = clscast(pGuaiList:objectAtIndex(i), 'DNDCharacter')

                if pTmpChara:getCamp() ~= pHero:getCamp() and true == pBattleGlobal:lCanBeAttack(pTmpChara) then
                    iMapPF = pTmpChara:getMaxPF()
                    -- 计算扣除能量
                    power = pTmpChara:getMaxPF() * param1 * .0001
                    -- 身上能量是否足够
                    power = power > iMapPF and iMapPF or power
                    -- 更新身上的能量
                    pTmpChara:setPF(0)
                    -- 扣除能量表现
                    self:lShowPowerNumAni(pTmpChara, - power)
                    -- 累计扣除所有敌人的能量
                    totalPower = totalPower + power
                end
            end

            -- 把敌人的能量加到自身
            local prevPF = pHero:getPF()
            local maxPF = pHero:getMaxPF()
            power = prevPF + totalPower
            power = power > maxPF and maxPF or power
            -- 更新自身的能量
            pHero:setPF(power)
            pGameLayer:getGameScene():getHudLayer():updateHud()
            -- 加能量表现
            self:lShowPowerNumAni(pHero, power - prevPF)
            -- 计算攻击：自身攻击百分比 + 追加伤害[(吸取的精力值/玩家精力上限）*系数]
            local attack = pHero:getOrgAttack() * param3 * .0001
            pParam.attack = attack +(totalPower / pHero:getMaxPF()) * param2
            -- 下一步
            pParam.lastRound = 2
            -- 延时处理
            local callback = function()
                self:lOnDelaySkill(pHero, pParam)
            end
            _.scheduleOnce(pHero, callback, 1.0)

            -- 2.攻击敌方
        elseif pParam.lastRound == 2 then
            local gameSize = _.getContentSize(pGameLayer)
            local isFaceLeft = pHero:getFace() == DEF_FACE_LEFT
            local halfWidth = gameSize.width * .5
            local charaX, charaY = 0
            local pBattleGlobal = g_lglobal:getBattleGlobal()

            -- 获取英雄
            for i = 0, pHeroList:count() -1 do
                pTmpChara = clscast(pHeroList:objectAtIndex(i), 'DNDHero')
                charaX, charaY = _.getPosition(pTmpChara)

                if pHero:getCamp() ~= pTmpChara:getCamp()
                    and true == pBattleGlobal:lCanBeAttack(pTmpChara)
                    and((true == isFaceLeft and charaX <= halfWidth) or(false == isFaceLeft and charaX >= halfWidth))
                then
                    pHero:onAttackTarget(pTmpChara:getPlayerId(), -1, DNDNumberAni.E_HURT_SPLIT)
                end
            end

            -- 获取怪
            for i = 0, pGuaiList:count() -1 do
                pTmpChara = clscast(pGuaiList:objectAtIndex(i), 'DNDMonster')
                charaX, charaY = _.getPosition(pTmpChara)

                if pHero:getCamp() ~= pTmpChara:getCamp()
                    and true == pBattleGlobal:lCanBeAttack(pTmpChara)
                    and((true == isFaceLeft and charaX <= halfWidth) or(false == isFaceLeft and charaX >= halfWidth))
                then
                    pHero:onAttackTarget(pTmpChara:getPlayerId(), -1, DNDNumberAni.E_HURT_SPLIT)
                end
            end
        end

    end
    -- end if iSubType
end

function LDNDItemSkill:lDelaySJRangeAttack(pChara)
    local x, y = _.getPosition(pChara)
    pChara:getGameFrontLayer():setSpring(ccp(x, y))
    pChara:rangeAttackHurt(DNDNumberAni.E_HURT_SPLIT, -1, -1)
end

function LDNDItemSkill:lOnShockWave(pHero, pParam)
    -- 处理发起攻击的角色
    pHero:setShockWaveSkillParams(pParam)
    -- 特效
    local spEffect = DNDUiHelper:createCCBEffect("T_R_015")
    spEffect:autoRemoveAnimation(true)
    local x, y = clscast(pHero, 'CCNode'):getPosition()
    spEffect:setPosition(ccp(x, y - 20.0))
    clscast(pHero:getGameFrontLayer(), 'CCNode'):addChild(spEffect, DEF_ZORDER_LABEL)
    -- 获取英雄
    local charaList = pHero:getHeroNearby(pParam.range)
    -- 获取怪
    charaList:addObjectsFromArray(pHero:getGuaiNearby(pParam.range))
    local pharaLen = charaList:count()
    local pChara = nil
    -- MAP_INFO*
    local pMapInfo = g_lglobal:getBattleGlobal():getCurrMapInfo()
    local isPVP = nil ~= pMapInfo and pMapInfo.type == DEF_MAP_TYPE_NORMAL

    for i = 0, pharaLen - 1 do
        pChara = clscast(charaList:objectAtIndex(i), 'DNDCharacter')

        -- 击退效果(PVE中，除了BOSS，任何怪物都能被推开；PVP中，可以推开比自己等级低的玩家)
        if pParam.subType ~= self.E_SUBTYPE_DD and true == isPVP then
            if pHero:getLevel() > pChara:getLevel() and pChara:getCamp() ~= pHero:getCamp() then
                -- 处理被攻击的角色
                pChara:setShockWaveSkillParams(DNDItemSkill:cloneSkillParams(pParam))
            end

        elseif pChara:getBossId() <= 0 and pChara:getCamp() ~= pHero:getCamp() then
            -- 处理被攻击的角色
            pChara:setShockWaveSkillParams(DNDItemSkill:cloneSkillParams(pParam))
        end
    end

    -- 范围伤害
    pHero:rangeAttackHurt(DNDNumberAni.E_HURT_SPLIT, pParam.range, -1)
end

-- 治愈之歌特效，群疗
function LDNDItemSkill:lOnCureSongEffect(pChara, pParam)
    local pCampHero = nil
    local heroLen = g_lglobal:getBattleGlobal():getHeroList():count()

    for i = 0, heroLen - 1 do
        pCampHero = clscast(g_lglobal:getBattleGlobal():getHeroList():objectAtIndex(i), 'DNDCharacter')

        if pCampHero:getCamp() == pChara:getCamp() and false == pCampHero:getIsDead() then
            -- 特效
            pCampHero:ShowSpecialEffect('T_WAI_002CY_Q.ccbi')
            -- 飘数字
            self:lShowBloodNumAni(pCampHero, pParam.addHurt)
        end
    end
end

function LDNDItemSkill:lOnTakeAllProps(pChara, pParam)
    pChara:takeAllProps(pParam)
end

function LDNDItemSkill:lOnFrozenRangeAttack(pChara)
    pChara:rangeAttackHurt(0, -1, self.E_SUBTYPE_AS_FROZEN)
    local x, y = _.getPosition(pChara)
    pChara:getGameFrontLayer():setSpring(ccp(x, y))
    pChara:setAttack(pChara:getOrgAttack())
end

-- 冰女 - 冰箱护盾
function LDNDItemSkill:lDelaySkillBN(pChara, pParam)
    -- 找队友
    local pAry = CCArray:create()
    -- 获取英雄
    local heroList = g_lglobal:getBattleGlobal():getHeroList()
    -- 获取怪
    local guaiList = g_lglobal:getBattleGlobal():getGuaiList()
    local pTmpChara = nil
    local len1 = heroList:count()
    local len2 = guaiList:count()
    local lenAll = len1 + len2 - 1

    for i = 0, lenAll do
        if i < len1 then
            pTmpChara = clscast(heroList:objectAtIndex(i), 'DNDCharacter')
        else
            pTmpChara = clscast(guaiList:objectAtIndex(i - len1), 'DNDCharacter')
        end

        if true == g_lglobal:getBattleGlobal():lCanBeAttack(pTmpChara) and pTmpChara:getCamp() == pChara:getCamp() then
            pTmpChara:setShieldSkillParams(DNDItemSkill:cloneSkillParams(pParam))
            -- 特效
            pTmpChara:clearShieldEffect(false)
            local spEffect = DNDUiHelper:createCCBEffect("T_WAI_008BN_Xu")
            spEffect:setPositionY(40.0)
            pTmpChara:setShieldEffect(spEffect)
            pTmpChara:getShieldEffect():retain()
            clscast(pTmpChara, 'CCNode'):addChild(pTmpChara:getShieldEffect())
        end
    end

    CC_SAFE_DELETE(pParam)
end

-- 九尾 - 迷惑
function LDNDItemSkill:lDelaySkillJW(pHero, pParam)
    -- MAP_INFO*
    local pMapInfo = g_lglobal:getBattleGlobal():getCurrMapInfo()
    local isPVP = nil ~= pMapInfo and pMapInfo.type == DEF_MAP_TYPE_NORMAL
    local pChara = nil
    local pEnemyList = pHero:getEnemyList()
    local len = pEnemyList:count()

    for i = 0, len - 1 do
        pChara = clscast(pEnemyList:objectAtIndex(i), 'DNDCharacter')

        if pChara:getCharaType() ~= DEF_WB_GUAI
            or true == clscast(pChara, 'DNDMonster'):lIsBattleMonster() then

            if true == isPVP and g_lglobal:lIsMe(pChara:getPlayerId()) then
                pChara:setCtrlType(DEF_WB_CTRL_AI)
                pChara:setAiCtrlId(0)
                pChara:buildAiCombination()
            end

            pChara:setCamp(g_lglobal:getBattleGlobal():lGetRandom(i))
            pChara:setConfuseSkillParams(DNDItemSkill:cloneSkillParams(pParam))

            -- 特效
            if nil == pChara:getConfuseEffect() then
                local pEffect = DNDUiHelper:createCCBEffect("T_WAI_014JW_Xu")
                pChara:setConfuseEffect(pEffect)
                pChara:getConfuseEffect():retain()
                clscast(pChara, 'CCNode'):addChild(pChara:getConfuseEffect())
            end
        end
    end

    CC_SAFE_DELETE(pParam)
end

function LDNDItemSkill:lOnPetEffect(pChara)
    local pPet = clscast(pChara:getPet(), 'CCNode')

    if nil ~= pPet then
        local pEff = DNDUiHelper:createCCBEffect("T_CW_ji")
        pEff:autoRemoveAnimation(true)
        local x, y = pPet:getPosition()
        pEff:setPosition(ccp(x, y))
        clscast(pChara:getGameFrontLayer(), 'CCNode'):addChild(pEff, DEF_ZORDER_PET)
    end
end

function LDNDItemSkill:lShowPetEffect(pChara, pPet, effName)
    if nil ~= pPet then
        local pEff = DNDUiHelper:createCCBEffect(effName);
        pEff:autoRemoveAnimation(true)
        local x, y = pPet:getPosition()
        pEff:setPosition(ccp(x, y))
        local pGameLayer = g_lglobal:lGetBattleGlobal():lGetGameLayer();
        clscast(pGameLayer, 'CCNode'):addChild(pEff, DEF_ZORDER_PET)
    end
end

function LDNDItemSkill:lOnRangeAttack(pChara)
    pChara:rangeAttackHurt(DNDNumberAni.E_HURT_SPLIT, -1, self.E_SUBTYPE_ATTACK_ALL)
    local x, y = _.getPosition(pChara)
    local pGameLayer = g_lglobal:lGetBattleGlobal():lGetGameLayer();
    pGameLayer:setSpring(ccp(x, y))
end

-- 月兔
function LDNDItemSkill:lOnRangeAttackYt(pChara)
    pChara:rangeAttackHurt(DNDNumberAni.E_HURT_SPLIT, -1, self.E_SUBTYPE_YT_ATTACK_ALL)
    local x, y = _.getPosition(pChara)
    local pGameLayer = g_lglobal:lGetBattleGlobal():lGetGameLayer();
    pGameLayer:setSpring(ccp(x, y))
end


-- 使目标变羊
function LDNDItemSkill:lOnToSheep(pAttackChara, lastRound)
    if pAttackChara:getCharaType() == DEF_WB_PLAYER then
        local pPet = clscast(pAttackChara:getPet(), 'DNDPet')

        if nil ~= pPet then
            -- 宠物身上的特效
            local pEffect = DNDUiHelper:createCCBEffect("T_CW_XQ")
            pEffect:autoRemoveAnimation(true)
            clscast(pPet, 'CCNode'):addChild(pEffect, -1)
        end
    end

    -- 随机找目标
    local enemyList = CCArray:create()
    -- 获取英雄
    local heroList = g_lglobal:getBattleGlobal():getHeroList()
    -- 获取怪
    local guaiList = g_lglobal:getBattleGlobal():getGuaiList()
    local pChara = nil
    local len1 = heroList:count()
    local len2 = guaiList:count()
    local lenAll = len1 + len2 - 1

    for i = 0, lenAll do
        if i < len1 then
            pChara = clscast(heroList:objectAtIndex(i), 'DNDCharacter')
        else
            pChara = clscast(guaiList:objectAtIndex(i - len1), 'DNDCharacter')
        end

        if true == g_lglobal:getBattleGlobal():lCanBeAttack(pChara)
            and pChara:getBossId() <= 0
            and pChara:getCamp() ~= pAttackChara:getCamp() and true == pChara:getArmature():isVisible()
        then
            enemyList:addObject(pChara)
        end
    end

    local iCount = enemyList:count()

    if iCount > 0 then
        local mapType = g_lglobal:getBattleGlobal():getCurrMapInfo().type
        local iRandom = 0
        local iRandomLen = 0
        local pEnemy = nil

        -- PVP只随机一个
        if mapType == DEF_MAP_TYPE_NORMAL then
            iRandomLen = 1
        else
            local halfCount = math.ceil(iCount / 2.0)
            -- 随机取目标数
            iRandomLen = g_lglobal:getBattleGlobal():lGetRandom() % halfCount

            if iRandomLen == 0 then iRandomLen = 1 end
        end

        for i = 0, iRandomLen - 1 do
            iRandom = g_lglobal:getBattleGlobal():lGetRandom(i) % iCount
            pEnemy = clscast(enemyList:objectAtIndex(iRandom), 'DNDCharacter')
            pAttackChara:toASnowman(lastRound, pAttackChara, pEnemy)
        end

        pAttackChara:setWSSkillType_s(-1)
    end

end

-- ************************************
-- Method:    showBloodNumAni
-- Access:    public static
-- Returns:   void
-- Qualifier: 回血飘字动画
-- Parameter: DNDCharacter * pChara
-- Parameter: int val
-- ************************************
function LDNDItemSkill:lShowBloodNumAni(pChara, val)
    if val <= 0 then return end
    local pNodeChara = clscast(pChara, "CCNode");
    local pt = pNodeChara:convertToWorldSpace(ccp(0, 0));
    local pNotScaleLayer = g_lglobal:lGetBattleGlobal():lGetGameLayer():lGetNotScaleLayer();
    pt = pNotScaleLayer:convertToNodeSpace(pt)
    pt.y = pt.y + 90
    -- DNDNumberAni*
    local pNumberAni = DNDNumberAni:create(pt, val, DNDNumberAni.E_BLOOD_UP)
    local iOpacity = pNodeChara:getOpacity()
    pNumberAni:setOpacity(iOpacity)
    clscast(pNumberAni, 'CCNode'):setVisible(pNodeChara:isVisible())
    pNotScaleLayer:getSkillNameLayer():addChild(pNumberAni, DEF_ZORDER_LABEL)
end

-- ************************************
-- Method:    showAngerNumAni
-- Access:    public static
-- Returns:   void
-- Qualifier: 回怒气头顶飘字动画
-- Parameter: DNDCharacter * pChara
-- Parameter: int val
-- ************************************
function LDNDItemSkill:lShowAngerNumAni(pChara, val)
    if val <= 0 then return end

    local pNodeChara = clscast(pChara, "CCNode");
    local pt = pNodeChara:convertToWorldSpace(ccp(0, 0));
    local pNotScaleLayer = g_lglobal:lGetBattleGlobal():lGetGameLayer():lGetNotScaleLayer();
    pt = pNotScaleLayer:convertToNodeSpace(pt)
    pt.y = pt.y + 90
    local pNumberAni = DNDNumberAni:create(pt, val, DNDNumberAni.E_ANGER_UP)
    local iOpacity = pNodeChara:getOpacity()
    pNumberAni:setOpacity(iOpacity)
    clscast(pNumberAni, 'CCNode'):setVisible(pNodeChara:isVisible())
    pNotScaleLayer:getSkillNameLayer():addChild(pNumberAni, DEF_ZORDER_LABEL)
end

-- ************************************
-- Method:    showPowerNumAni
-- Access:    public
-- Returns:   void
-- Qualifier: 回体力（精力）头顶飘字动画
-- Parameter: DNDCharacter * pChara
-- Parameter: int val
-- ************************************
function LDNDItemSkill:lShowPowerNumAni(pChara, val)
    if val == 0 then return end

    local pNodeChara = clscast(pChara, "CCNode");
    local pt = pNodeChara:convertToWorldSpace(ccp(0, 0));
    local pNotScaleLayer = g_lglobal:lGetBattleGlobal():lGetGameLayer():lGetNotScaleLayer();
    pt = pNotScaleLayer:convertToNodeSpace(pt)
    pt.y = pt.y + 90
    local iAniType = val > 0 and DNDNumberAni.E_POWER_UP or DNDNumberAni.E_POWER_DOWN
    local pNumberAni = DNDNumberAni:create(pt, math.abs(val), iAniType)
    local iOpacity = pNodeChara:getOpacity()
    pNumberAni:setOpacity(iOpacity)
    clscast(pNumberAni, 'CCNode'):setVisible(pNodeChara:isVisible())
    pNotScaleLayer:getSkillNameLayer():addChild(pNumberAni, DEF_ZORDER_LABEL)
end

function LDNDItemSkill:lShowFontImgName(name, pChara, subType)
    if name == "" then return end

    local pCharaNode = clscast(pChara, 'CCNode')
    local pCharaSprite = clscast(pChara, 'DNDSprite')
    -- DNDNotScaleLayer*
    local pLayer = pChara:getGameFrontLayer():getGameScene():getNotScaleLayer()
    local x, y = pCharaNode:getPosition()
    local pt = clscast(pCharaNode:getParent(), 'CCNode'):convertToWorldSpace(ccp(x, y))
    pt = clscast(pLayer, 'CCNode'):convertToNodeSpace(pt)
    local h = pCharaSprite:getArmature():getScale() * pCharaSprite:getArmature():boundingBox().size.height
    -- DNDFadeOutSprite*
    local pSprite = DNDFadeOutSprite:create(ccpAdd(pt, ccp(0, h)), h, name)
    pSprite:setChara(pChara)

    -- 强攻，显示增加攻击力
    if subType == self.E_SUBTYPE_ATTACKUP then
        local pNumbers = DNDNum:create(UI_PATH_HUD .. "imgShugongji.png", 10, -10.0, 0)
        clscast(pNumbers, 'CCNode'):setScale(0.84)
        clscast(pNumbers, 'CCNode'):setPosition(ccp(48.0, -12.0))
        pNumbers:setNum(pChara:getWSAddHurt())
        pSprite:addChild(pNumbers)
    end

    pLayer:getSkillNameLayer():addChild(pSprite, DEF_ZORDER_FONT)
end

-- 检测是否可以使用
function LDNDItemSkill:lCheckCanUse()
    return self:getCurrTimes() < self:getUseTimes()
end

-- endregion
