--region LDNDMonster.lua
--Author : sheng
--Date   : 2015/12/31
--怪物类

LDNDMonster = class("LDNDMonster", function()
    return DNDMonster:create()
end)

LDNDMonster = LDNDMonster.extend(LDNDCharacter)

local m = LDNDMonster
m.iUpdateSchedule = 0
m.zeroCount = 0
-- 当前攻击的技能ID
m.iCurrToolSkill = 0
-- 攻击频率
m.tAttackFrames = nil
-- 攻击计数器
m.iAttackCount = 0
m.bCUpdate = false;

-- 技能默认攻击类型
m.ATK_TYPE_DEFAULT =       -1
-- 用于使用技能时播放动作，不发射炮弹
m.TOOL_USE_SKILL =         -2
-- 吃场景道具(param1:要吃的场景道具类型)
m.TOOL_EAT_PROPS =         13
-- 在范围内冲撞攻击
m.TOOL_RANGE_COLLISION =   14
-- 河豚散射(param1:炮弹数量)
m.TOOL_PUFFER_SCATTERSHOT = 16
-- 怪物技能定义
m.TOOL_GEN_HURT_AFTER_EXPLODE = 20
-- 死亡后召唤怪技能（帐篷）
m.TOOL_GEN_SUMMON_GUAI =  21
-- 火技能
m.TOOL_GEN_FRIE =     22
-- 枪手连发
m.TOOL_GEN_DOUBLE_SHOOT =  23
-- 吸怪(玩家)技能，禁止移动几个回合后消失（黑洞）
m.TOOL_GEN_STOP_MOVE =     24
-- 冰球
m.TOOL_GEN_ICE_BALL =      25
-- 火球
m.TOOL_GEN_FIRE_BALL =     26
-- 冰火球
m.TOOL_GEN_ICE_FIRE_BALL = 27
-- 召唤怪物
m.TOOL_GEN_CALL_MONSTER =  28
-- 击退
m.TOOL_GEN_SETPBACK =      29
-- 群体治疗
m.TOOL_GEN_TREATMENT =     30
-- 增加攻击力（所有回合）
m.TOOL_GEN_ADD_ATTACK_ALWAYS = 31
-- 中毒攻击
m.TOOL_GEN_POISON =        32
-- ************************************
--  来回冲撞
--  parm1 百分比量X（X/10000 * 100% = N）血量小于等于N，怪物来回冲撞
--  parm2 冲撞时的伤害
-- ************************************
m.TOOL_GEN_COLLISION =     33
-- 冰冻(param1:回合数)
m.TOOL_GEN_FREEZE =       34
-- 火堆
m.TOOL_GEN_BONFIRE =       35
-- 增加怒气
m.TOOL_GEN_ADD_ANGER =    36
-- 眩晕
m.TOOL_GEN_VERTIGO =       37
-- ************************************
--  分身
--  parm1 百分比量X（X/10000 * 100% = N）血量小于等于N，触发分身
-- ************************************
m.TOOL_CLONE =             38
-- 清空玩家怒气和体力
m.TOOL_CLEAR_ANGER_POWER = 39
-- 闪到玩家面前攻击，几率暴击伤害
m.TOOL_FLASH_TO_ATTACK =   40
-- 被攻击后变无敌
m.TOOL_BEATTACK_INVINCIBLE = 41
-- 落石
m.TOOL_GEN_ROCK_THROW =    42
-- 来回移动
m.TOOL_MOVE_BACK_AND_FORTH = 43
-- 喷火
m.TOOL_SPURT_FIRE =        44
-- 全屏震动攻击
m.TOOL_SHAKE_SCREEN_ATTACK = 49
-- 潜地在地上随机伸出触手攻击
m.TOOL_TENTACLE_ATTACK =   50
-- 死亡后爆炸伤害
m.TOOL_GEN_DIE_EXPLODE =   51
-- 给自己召唤的怪物加血
m.TOOL_GEN_TREATMENT_OWNER =   52
-- 散弹*N
m.TOOL_GEN_SCATTERSHOT =   53
-- 范围落石攻击xN
m.TOOL_GEN_ROCK_RANGE =    60
-- 同阵营角色死亡时增加自身攻击力
m.TOOL_DEATH_RAISE_ATTACK = 61
-- 同阵营角色死亡时回复自身血量
m.TOOL_DEATH_REBLOOD =     62
-- 减少防御力
m.TOOL_GEN_REDUCE_DEFENSE = 63
-- 机率禁止武器和主角技能
m.TOOL_DISABLE_SKILL =     64
-- 减少攻击力
m.TOOL_REDUCE_ATTACK =     65
-- 增加同阵营所有角色攻击力
m.TOOL_RAISE_CAMP_ATTACK = 66
-- 远程直接对玩家扣减一定血量（群体攻击）
m.TOOL_RANGE_ATTACK =      67
-- 无敌状态
m.TOOL_INVINCIBLE =        68
-- 散射：散射6把剑攻击
m.TOOL_RANGE_SWORD_ATTACK = 69
-- 每隔N回合召唤剑气全屏随机落剑攻击
m.TOOL_SWORD_ALL_SCREEN =  70
-- 沉睡状态
m.TOOL_SLEEPING =          71
-- 来回冲撞攻击（无条件）
m.TOOL_GEN_COLLISION2 =    72
-- 复本2 BOSS加血
m.TOOL_GEN_RESTORE_HP =    73
-- 钢铁之爪：双脚砸地，画面晃动，造成全体玩家xxx伤害
m.TOOL_RANGE_CLAW_ATTACK = 75
-- 横扫
m.TOOL_CLAW_SWEEP =        76
-- 来加移动(param1:范围)
m.TOOL_MOVE_RANGE =        77
-- 女鬼召唤毒气
m.TOOL_CALL_POISON_GAS =   78
-- 上下移动(param1:范围)
m.TOOL_MOVE_UP_AND_DOWN =  79
-- 怪物大招：随机召唤三束光，每束光照成1次普通攻击伤害（伤害分多次表现）
m.TOOL_BIGSKILL_1 =        80
-- 怪物大招：召唤天空一束光，射下来攻击，造成一次2倍普通伤害，并清空体力
m.TOOL_BIGSKILL_2 =        81
-- 怪物大招：召唤空中斜下冰火雨，每个冰火雨造成50%的攻击伤害
m.TOOL_BIGSKILL_3 =        82
-- 怪物大招：随机很大范围内随机出现多个触手攻击，每个触手造成3倍普通攻击伤害
m.TOOL_BIGSKILL_4 =        83
-- 怪物大招：喷射后，大范围产生紫色毒气
m.TOOL_BIGSKILL_5 =        84
-- 怪物大招
m.TOOL_BIGSKILL_0 =        85
-- 冲向目标自爆
m.TOOL_EXPLODE_SELF =      86
-- 在身边召唤怪物
m.TOOL_CALL_MONSTER_SIDE = 87
-- 怪物大招：光束攻击(param1:攻击频率次数)
m.TOOL_BIGSKILL_6 =        88
-- 火技能，回合数不同，其它与上面的一样：22
m.TOOL_GEN_FRIE_2 =        89
-- 随机冰雨，被击中变雪人n回合（前一回合有预警圈）
m.TOOL_ICERAIN_TO_SNOWMAN = 90
-- 随机在配置的出生点瞬间移动
m.TOOL_FLASH_MOVE =        91
-- 随机吃队友，增加属性n%，变大n%，上限100%
m.TOOL_EAT_TEAM =          92
-- 随机选一个洞穴撞过去
m.TOOL_RUSH_TO_CAVE =      93
-- 海妖全屏喷水技能，多条坚向水柱
m.TOOL_SEA_SPRAY_ONE =     94
-- 海妖全屏喷水技能，一条横向水柱
m.TOOL_SEA_SPRAY_MORE =    95
-- 吸血
m.TOOL_SUCK_BLOOD =        96
-- 列车长风力影响技能
m.TOOL_WIND_EFFECT =       97
-- 列车长火车攻击
m.TOOL_TRAIN_ATTACK =      98
-- 两个发射点同时连发发射（P1:攻击百分比；P2:连发炮弹数量）
m.TOOL_M_TIMES_SHOOT =     99
-- (圣诞老人)每回合向目标点移动
m.TOOL_MOVE_TO_WINPLACE =  100
m.TOOL_ATTACK_HERO =  103--攻击进入范围英雄
m.TOOL_ATTACK_MONSTER =  104--攻击进入范围的怪物
-- 被击中后爆金币（物品）
m.TOOL_EXPLODE_GOODS =     101
-- 鱼群奔袭，召唤一万只草泥鱼攻击全屏敌人
m.TOOL_NAGA_QUEEN = 102
--boss
m.GUAI_TYPE_BOSS = 2   
--上帝怪
m.GUAI_TYPE_GOD = 5  

m.DEF_BOSSID_MOGU   = 1
m.DEF_BOSSID_ICE_FIRE = 2
m.DEF_BOSSID_LORDS     = 3
m.DEF_BOSSID_OCTOPUS    = 4
m.DEF_BOSSID_BONE_DRAGON = 5
m.DEF_BOSSID_DOCTOR       = 6
m.DEF_BOSSID_REVENGE_KING  = 7
m.DEF_BOSSID_TURNED_KING    = 8
m.DEF_BOSSID_MECHANICAL_DRAGON  =  9
m.DEF_BOSSID_FIRE_MONSTER   = 10
m.DEF_BOSSID_ICE_KING       = 11
m.DEF_BOSSID_SEA_MONSTER     = 12
m.DEF_BOSSID_TRAIN_CONDUCTOR  = 13
m.DEF_BOSSID_NAGA_QUEEN       = 14
m.DEF_BOSSID_SANTA_CLAUS      = 15

-- 怪物动作定义
m.DEF_NORMAL                  = 0       --待机1
m.DEF_NORMAL_2                = 1       --待机2
m.DEF_WIN                     = 2       --胜利手式
m.DEF_LOSE                    = 3       --输了
m.DEF_ITEMSKILL               = 4       --使用道具动画
m.DEF_MOVE                    = 5       --移动
m.DEF_HURT                    = 6       --受到伤害
m.DEF_SHOOT                   = 7       
m.DEF_SHOOT_2                 = 8       --第二种射击动画
m.DEF_SHOOT_3                 = 9       --第三种射击动画
m.DEF_SHOOT_START             = 10      --开始射击动画
m.DEF_SHOOT_REPEAT            = 11      --重复射击动画
m.DEF_SHOOT_END               = 12      --射击结束 DEF_SHOOT_START
m.DEF_SHOOT_2_END             = 13      --射击结束 DEF_SHOOT_2
m.DEF_SHOOT_3_END             = 14      --射击结束 DEF_SHOOT_3
m.DEF_SHOOT_BIG_START         = 15      --开始射击动画(大招)
m.DEF_SHOOT_BIG_REPEAT        = 16      --重复射击动画(大招)
m.DEF_SHOOT_BIG_END           = 17      --射击结束(大招)
m.DEF_FLY                     = 18      --飞行
m.DEF_ANGRY                   = 19
m.DEF_TOGHOST                 = 20
m.DEF_MELEE_1                 = 21      --进攻1
m.DEF_MELEE_2                 = 22      --进攻2
m.DEF_MELEE_3                 = 23      --进攻3
m.DEF_MELEE_END               = 24      --近攻结束
m.DEF_CALL_MONSTER            = 25      --招唤动画
m.DEF_NORMAL_3                = 26      --待机3
m.DEF_GUAI_ANIMATION_MAX      = 27
m.DEF_TREATMENT               = 28      --治疗动画
m.DEF_RANGE_ATTACK            = 29      --群体攻击
m.DEF_EAT                     = 30      --吃
m.DEF_BE_BORN                 = 31      --出生动作
m.DEF_HURT_AIR                = 32      --被打到悬空
m.DEF_FLASH_ATTACK            = 33      --闪到目标身边攻击
m.DEF_RUSH_TO_CAVE            = 34      --冲到洞穴，准备状态
m.DEF_RUSH_TO_CAVE_START      = 35      --冲到洞穴，开始
m.DEF_RUSH_TO_CAVE_END        = 36      --动画结束
-- 这个一定要放最后              
m.DEF_GUAI_STATUS_MAX         = 37

function LDNDMonster:lOnEnter()
    self.pSelfChara = clscast(self, 'DNDCharacter')
    self.pSelfSprite = clscast(self, 'DNDSprite')
    self.pSelfNode = clscast(self, 'CCNode')
    if true == g_lglobal:lGetBattleGlobal():lIsBigBoss(self) then return end

    self.isInit = true
    self:setIsInit(true)    

    -- 取消C++的update事件
    self:stop()

    if nil ~= self:getGameFrontLayer() and self.iUpdateSchedule <= 0 then
        local callback = function(dt)
            if nil ~= self.lUpdate then self:lUpdate(dt) end
        end
        if g_lglobal:getAccount():getPlayer() == nil or g_lglobal:getNowSceneTag() == g_lglobal.SCENEID_ISLAND then
            self.iUpdateSchedule = g_lglobal:lScheduleScriptFunc(callback);
            self.bCUpdate = false;
        else
            self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(callback, .01, false)
            self.bCUpdate = true;
        end
    end
end

function LDNDMonster:lOnExit()
    if self.iUpdateSchedule > 0 then
        if false == self.bCUpdate then
            g_lglobal:lUnscheduleScriptEntry(self.iUpdateSchedule)
        else
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule)
        end
        self.iUpdateSchedule = 0
    end
end

function LDNDMonster:lCreate(aniName)
    local pGuai = LDNDMonster.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite')
    pGuai:setIconName(aniName)
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName)
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL_2, "daiji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL_3, "daiji01")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_WIN, "win")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_ITEMSKILL, "daoju")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_REPEAT, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "action")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_START, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_REPEAT, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_END, "action")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MELEE_1, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MELEE_2, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MELEE_3, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MELEE_END, "action")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_GUAI_ANIMATION_MAX, "death")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_CALL_MONSTER, "zhaohuan")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_RANGE_ATTACK, "gongji")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TREATMENT, "jiaxue")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_EAT, "eat")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_BE_BORN, "XG")
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_FLASH_ATTACK, "gongji")
   
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20))
    pGuaiSprite:setMoverRadius(10)    
    -- 默认动作
    pGuai:setAnimation(DNDMonster.DEF_NORMAL)
    pGuaiSprite:playRepeat()
    return pGuai
end

function LDNDMonster:lUpdate(dt)
    if false == self.isInit then return end

    self.dt = dt
    self:setDetaTime(dt)
    self:checkStepBack()
    self:onShakingUpdate()
    self:ProcessMessage()
    self:ProcessStatus()
end

function LDNDMonster:lProcessStatusPre()
    local re = true
    local iRunStatus = self:getRunStatus()

    if iRunStatus == DNDMonster.DEF_ST_RUSH_TO_CAVE then
        local pos = _.getPosition2(self)
        self.pSelfSprite:setMoverPosition(b2Vec2(pos.x, pos.y))
        local aniId = self.pSelfSprite:getPlayingAniID()

        if aniId == DNDMonster.DEF_RUSH_TO_CAVE or aniId == DNDMonster.DEF_RUSH_TO_CAVE_END then
            if nil ~= self:getCave() then
                if true == self.pSelfSprite:isCurrentAnimationDone() then
                    self:setAnimation(DNDMonster.DEF_RUSH_TO_CAVE_START)
                    self:setRoundCave(1)    -- 开始记录回合数
                    self:setIsInvincible(true)   -- 设置无敌状态
                    self:SetLeftRight(self:getFaceToTarget(_.getPosition2(self:getCave()), _.getPosition2(self)))
                    self:onRushToCave()
                end
            else
                self:lEndCurrentEvent()
                self:SendMsgNormal()
            end
       
        elseif false == self.pSelfNode:isVisible() then
            self:lEndCurrentEvent()
            self:SendMsgNormal()
        end

        -- 保证只撞击一次
        local iAttackCount = self:getAttackCount()
        if iAttackCount <= 0 then
            self:setFlyCollisionTime(self:getFlyCollisionTime() + self:getDetaTime())

            if true == self:checkCollisionChara() then
                self:setAttackCount(iAttackCount + 1)
                self:setAnimation(DNDMonster.DEF_RUSH_TO_CAVE_END, true)
            end
        end

    else
        re = false
    end

    return re
end

-- 触手攻击
function LDNDMonster:lSendMsgTentacleAttack()
    self:SendEventToQueue(DNDBattleEvent:create(DNDBossOctopus.DEF_ST_TENTACLE_ATTACK, 0))
end

function LDNDMonster:lStNormal()
    if false == self:getIsDead() and false == self:getMeleeRunning() and 
        self:getWSLastNoMoveRound() <= 0 and false == self:getIsBigSkillHurt() then
        self:flashMoveAi()
        self:moveUpAndDownAi()
        self:moveBackAndForthAi()

        -- 检测是否在胜利位置
        if true == self:hasTool(self.TOOL_MOVE_TO_WINPLACE) then
            self:lCheckIsArriveWinPlacePoint(g_lglobal:getBattleGlobal():getArriveWinPlacePoint(), 100)
        end
    end

    self:checkCollision(true)
end

-- 移动到胜利位置
function LDNDMonster:lAiCtrlMoveToWinPlace()
    if false == self:getMeleeRunning() or self:getAiStatus() ~= 0 or false == self:hasTool(self.TOOL_MOVE_TO_WINPLACE) then
        return false
    end

    g_lglobal:getBattleGlobal():setHasArriveWinPlacePoint(true)

    --如果被冰冻，不能走了
    local pChara = clscast(self, 'DNDCharacter');
    if pChara:getWSLastNoMove() > 0 then
        self:setAiStatus(1); 
        return false;
    end

    local bIsAttackHero = false;
    local bIsAttackMonster = false;
    if true == self:hasTool(self.TOOL_ATTACK_HERO) then
        bIsAttackHero = true;
    end

    if true == self:hasTool(self.TOOL_ATTACK_MONSTER) then
        bIsAttackMonster = true;
    end

    if true == bIsAttackHero or true == bIsAttackMonster then
        local ary = nil;
        if true == bIsAttackHero then
            ary = self:getHeroNearby(400);
        else
            ary = self:getGuaiNearby(400);
        end
        -- 进入攻击范围
        if nil ~= ary and ary:count() > 0 then
            self:setBigskillToChara(clscast(ary:objectAtIndex(0), 'DNDCharacter'))
            self:lOnShootAttack(3, self.TOOL_MOVE_TO_WINPLACE)
            self:setAiStatus(1)
        -- 否则向目标点移动
        else
            -- self:RangedAi()
            local callback = function()            
                self:lOnDelayMoveToTarget()
            end
            _.scheduleOnce(self,callback, 1.0)
            self:setAiStatus(1)
            self:setMeleeRunning(false)
        end
    else
        local callback = function()            
            self:lOnDelayMoveToTarget()
        end
        _.scheduleOnce(self,callback, 1.0)
        self:setAiStatus(1)
        self:setMeleeRunning(false) 
    end

    return true
end

function LDNDMonster:lOnDelayBuildGuai(tBuildData)
    self:setMeleeRunning(false)
    local pData = nil == tBuildData and self:getBuildGuaiData() or tBuildData
    local pGuai = nil
    local pCouldBeBuildGuais = g_lglobal:getBattleGlobal():getBossCouldBeBuildGuais()

    for i = 0, pCouldBeBuildGuais:count() - 1 do
        pGuai = clscast(pCouldBeBuildGuais:objectAtIndex(i), 'DNDMonster')

        if pGuai:getMapGuaiKey() == pData.mapGuaiKey then
            break
        end

        pGuai = nil
    end

    if nil == pGuai then return end
    
    local iCountBuildGuai = self:lGetGameLayer().iCountBuildGuai
    if nil == iCountBuildGuai then iCountBuildGuai = 0 end
    local baseRandom = 190 + iCountBuildGuai
    -- 死亡后召唤，坐标要在死亡位置（帐篷不做处理）
    if true == self:hasTool(self.TOOL_GEN_SUMMON_GUAI) and self:lGetIconName() ~= DND_ANI_TENT then
        local x, y = _.getPosition(self)
        local pos = b2Vec2(x, y)
        pos.x = pos.x + g_lglobal:getBattleGlobal():lGetRandom(-baseRandom, baseRandom)
        pData.targetPos = pos

    elseif true == self:hasTool(self.TOOL_CALL_MONSTER_SIDE) then
        local x, y = _.getPosition(self)
        local pos = b2Vec2(x, y)
        pos.x = pos.x + g_lglobal:getBattleGlobal():lGetRandom(-baseRandom, baseRandom)
        pos.y = pos.y + g_lglobal:getBattleGlobal():lGetRandom(-baseRandom, baseRandom)
        pData.targetPos = pos
    end

    self:lGetGameLayer().iCountBuildGuai = iCountBuildGuai + 1
    self:creatOneGuai(pGuai, pData.guaiBattleId, pData.targetPos)
end

function LDNDMonster:lOnDelayMoveToTarget()
    -- MAPGUAIINFO*
    local pMapGuaiInfo = g_lglobal:getMapGuaiById(self:getMapGuaiKey())
    local targetPos = g_lglobal:getBattleGlobal():getArriveWinPlacePoint()
    local x, y = clscast(self, 'CCNode'):getPosition()
    local subPos = ccpSub(ccp(x, y), targetPos)
    -- 移动范围
    local range = (nil ~= pMapGuaiInfo and pMapGuaiInfo.moveArea > 0) and pMapGuaiInfo.moveArea or 150
    local normalizePos = ccpNormalize(subPos)
    targetPos = ccpSub(ccp(x, y), ccp(normalizePos.x * range, normalizePos.y * range))
    self:sendMsgMoveToTarget(b2Vec2(targetPos.x, targetPos.y))
    self:setAiStatus(1)
end

function LDNDMonster:lOnShootAttack(shootCount, shootType)
    if nil == shootType then shootType = self.ATK_TYPE_DEFAULT end

    local pHero = shootType == self.TOOL_MOVE_TO_WINPLACE and self:getBigskillToChara() or self:getRandGuaiOrHero(true)

    if nil == pHero then
        self:setAiStatus(1)
        return
    end

    local random = math.random(0, 10000)
    local pBattleGlobal = g_lglobal:getBattleGlobal()
    -- 获取怪
    local guaiList = pBattleGlobal:getGuaiList()
    local guaiCount = guaiList:count()

    -- 几率给玩家减攻
    if self.TOOL_REDUCE_ATTACK == shootType then
        if random < self:getToolsParam1(TOOL_REDUCE_ATTACK) then
            -- 减少攻击力
            pHero:setWSReduceAttackValueRound_s(self:getToolsParam2(self.TOOL_REDUCE_ATTACK))
        end

    -- 几率给同阵营角色增加攻击
    elseif self.TOOL_RAISE_CAMP_ATTACK == shootType then
        if random < self:getToolsParam1(self.TOOL_RAISE_CAMP_ATTACK) then
            local pGuai = nil

            for i = 0, guaiCount - 1 do
                pGuai = clscast(guaiList:objectAtIndex(i), 'DNDMonster')

                -- 挂掉了或不同阵营不算在里面
                if false == pGuai:getIsDead() and pGuai:getPlayerId() ~= -1 and pGuai:getCamp() == getCamp() then
                    -- 增加攻击力
                    pGuai:setWSRaiseAttackValueRound_s(self:getToolsParam2(self.TOOL_RAISE_CAMP_ATTACK))
                end
            end
        end
    end

    local currPos = _.getPosition2(self)
    local ePos = true == pHero:getIsHide() and pHero:getHideSkillParams().signalStartPos or _.getPosition2(pHero)
     -- 几率击中
    local offsetX = 30
    local startPos = clscast(self, 'CCNode'):getAnchorPoint()
    local face = 0
    local angle = 0

    if ePos.x <= currPos.x then
        face = DEF_FACE_LEFT
        angle = - math.random(30, 50) - 90
        startPos.x = startPos.x -100
        startPos.y = startPos.y + 60 * 2
        offsetX = -offsetX
    else
        face = DEF_FACE_RIGHT
        angle = - math.random(30, 50)
        startPos.x = startPos.x + 100
        startPos.y = startPos.y + 60 * 2
    end

    offsetX = shootCount > 3 and offsetX * shootCount or math.random((-90), 90)
    ePos.x = ePos.x + offsetX

    -- 获取射击点骨骼
    local boneSpt = clscast(self, 'DNDSprite'):getArmature():getBone("shootpoint")

    if nil ~= boneSpt then
        -- 转为世界坐标
        local ptWorld = _.convertToWorldSpace(boneSpt, ccp(0, 0))
        -- 转为gameFrontLayer坐标系
        startPos = _.convertToNodeSpace(self:getGameFrontLayer(), ptWorld)
    end

    if nil == boneSpt then 
        -- CCAffineTransform
        local tranf = clscast(self, 'CCNode'):nodeToParentTransform()
        startPos = CCPointApplyAffineTransform(startPos, tranf) 
    end

    local speedNormal = self:getShootSpeed(ePos, startPos, shootCount, pHero)
    local pretendId = self:getCurrBuildInfo().pretendId

    if true == self:getIsFollowAction() then
        self:SendMsgShoot(startPos, speedNormal, face, shootCount, self:getPlayerId(), shootType, pretendId)
    else
        self:getGameFrontLayer():SendMsgShoot(startPos, speedNormal, face, shootCount, self:getPlayerId(), shootType, pretendId)
    end

    local heroList = pBattleGlobal:getHeroList()
    local sendData = LNetPVEShoot.new()
    sendData.iBattleId = pBattleGlobal:getBattleId()
    sendData.iPlayerOrGuai = self:getCharaType()
    sendData.iCurrentId = self:getPlayerId()
    sendData.iSpeedX = speedNormal.x * BATTLE_DECIMAL
    sendData.iSpeedY = speedNormal.y * BATTLE_DECIMAL
    sendData.iLeftRight = face
    sendData.iStartX = startPos.x * BATTLE_DECIMAL
    sendData.iStartY = startPos.y * BATTLE_DECIMAL
    sendData.iPlayerCount = heroList:count()

    local pTmpChara = nil
    local moverPos = nil
    local tPlayerIds = {}
    local tCurrentPosX = {}
    local tCurrentPosY = {}

    for i = 0, heroList:count() - 1 do
        pTmpChara = clscast(heroList:objectAtIndex(i), 'DNDHero')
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

    for i = 0, guaiCount - 1 do
        pTmpChara = clscast(guaiList:objectAtIndex(i), 'DNDMonster')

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
    sendData.iAttackDivideNum = shootCount
    sendData.iShootType = shootType
    sendData.iPretendId = pretendId
    lSend(sendData, nil, false)

    if shootType == self.TOOL_GEN_POISON then
        -- 中毒技能伤害
        local pWeaponSkill = DNDWeaponSkill:create()
        pWeaponSkill:setSkillType(DNDWeaponSkill.E_WEAPONSKILL_TYPE_GUN_POISON_1)
        pWeaponSkill:setSkillParam1(self:getToolsParam2(self.TOOL_GEN_POISON))  -- 持续回合
        pWeaponSkill:setSkillParam2(self:getAttack() * self:getToolsParam1(self.TOOL_GEN_POISON) * 0.0001) -- 造成xx点伤害
        pWeaponSkill:lProcessParams(self)
        self:setNeedCheckCollsion(true)
    end
end

-- 爆金币与宝箱
function LDNDMonster:lCheckExplodeGoods(attackPlayerId, hurt)
    if self:getHP() <= 0 or false == self:hasTool(self.TOOL_EXPLODE_GOODS) or false == g_lglobal:lIsMe(attackPlayerId) then return end

    local isRobBattle = g_lglobal:lGetBattleGlobal():lIsGuildRobBattle()
    local baseCount = 2 
    local minGold = 100 

    if true == isRobBattle then
        baseCount = 2
        minGold = 100
    end

    local baseGold = 0
    local itemCount = 0
    -- 计算每一点血爆的金币数
    local iGuaiGoldCount = g_lglobal:getBattleGlobal():getBossmapRoomMakePairOk():getGuaiGoldCount()
    local iPerGold = iGuaiGoldCount / self:getMaxHP()
    -- 一共爆的金币数
    local iGoldCount = iPerGold * hurt
--    iGoldCount = iGoldCount > 0 and 1 or 0
    local pBaseGoodsAry = clscast(self:getGameFrontLayer(), 'DNDLayerPveGameFront'):getBaseGoodsAry()
    -- vector<RewardItemsVo>
    local vTotalGoods = g_lglobal:getBattleGlobal():getGoodsToGuais()
    local vGoodsToGuais = self:getGoodsToGuais()
    local goodsLen = vGoodsToGuais:size()
    if goodsLen > 0 then
        local moverPos = self.pSelfSprite:getMoverPosition()
        local pos = ccp(moverPos.x, moverPos.y + _.getContentSize(self.pSelfSprite:getArmature()).height)
        local guaiGood = nil
        local totalGood = nil

        for n = 0, goodsLen - 1 do
            repeat
                guaiGood = vGoodsToGuais[n]
                totalGood = vTotalGoods[n]

                if guaiGood.itemCount <= 0 then break end

                if guaiGood.itemId ~= g_lglobal.tConstant.ITEM_ID_GOLD then
                    local r = g_lglobal:getBattleGlobal():lGetRandom(n)
                    itemCount = (r < 1000) and 1 or 0
                else
                    itemCount = iGoldCount
                end

                if itemCount <= 0 then break end

                -- 更新剩余数量
                guaiGood.itemCount = guaiGood.itemCount - itemCount
                -- 同步更新总的数量
                totalGood.itemCount = totalGood.itemCount - itemCount
                -- 计算显示时数量（最多n个）
                local baseN = itemCount / baseCount

                if baseN <= 0 then 
                    baseGold = 1
                elseif baseN < minGold then
                    baseGold = minGold
                else 
                    baseGold = baseN
                end

                local itemCountLen = math.ceil(itemCount / baseGold)
                local zOrder = guaiGood.itemId == g_lglobal.tConstant.ITEM_ID_GOLD and DEF_ZORDER_PROPS or DEF_ZORDER_BOX

                for m = 0, itemCountLen - 1 do
                    -- 计算最后一次的真实数量
                    if m == itemCountLen - 1 then
                        baseGold = itemCount - m * baseGold
                    end

                    local hasBase = false
                    local pBaseBox = nil

                    for c = 0, pBaseGoodsAry:count() - 1 do
                        local pBaseBox = clscast(pBaseGoodsAry:objectAtIndex(c), 'DNDBox')

                        -- 未被使用
                        if false == pBaseBox:getIsTaked() and pBaseBox:getItemId() == guaiGood.itemId then
                            hasBase = true
                            pBaseBox:setDatas(guaiGood.itemId, baseGold, pos, true)
                            _.addChild(self:getGameFrontLayer(), pBaseBox, zOrder)
                            break
                        end
                    end

                    if false == hasBase then
                        local pBox = DNDBox:createBox(guaiGood.itemId, baseGold, pos)
                        _.addChild(self:getGameFrontLayer(), pBox, zOrder)
                        pBaseGoodsAry:addObject(clscast(pBox, 'CCObject'))
                    end
                end
                
                vGoodsToGuais[n] = guaiGood
                vTotalGoods[n] = totalGood

            until true
        end --for

        g_lglobal:getBattleGlobal():getGoodsToBoss():clear()
        g_lglobal:getBattleGlobal():setGoodsToGuais(vTotalGoods)
    end --if
end

-- left = 0, right = 1
function LDNDMonster:lSetLeftRight(leftRight)
    self:setFace(leftRight)
    self:lSetFlipX(leftRight == DEF_FACE_LEFT)
end

function LDNDMonster:lSetFlipX(bFlipX)
    local pSelfSprite = clscast(self, "DNDSprite")
    local pArmature = clscast(pSelfSprite:getArmature(), 'CCSprite')
    if nil ~= pArmature then
        local nRotation = bFlipX and 0 or 180
        pArmature:setRotationY(nRotation)
        local moverCenter = pSelfSprite:getMoverCenter()

        if false == bFlipX then
            if false == self:getIsResetPoint() then
                self:setIsResetPoint(true)
                pSelfSprite:setMoverCenter(b2Vec2(-moverCenter.x, moverCenter.y))
            end

        else
            -- 还原坐标
            if true == self:getIsResetPoint() then
                self:setIsResetPoint(false)
                pSelfSprite:setMoverCenter(b2Vec2(-moverCenter.x, moverCenter.y))
            end
        end
    end
end

function LDNDMonster:lOnCallPoisonGasSkill()
    local pBattleGlobal = g_lglobal:getBattleGlobal()
    local pGameLayer = self:getGameFrontLayer()
    -- 获取英雄
    local heroList = pBattleGlobal:getHeroList()
    -- 获取怪
    local guaiList = pBattleGlobal:getGuaiList()
    -- 数量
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

        -- 挂掉了或同阵营不算在里面

        if true == pBattleGlobal:canBeAttack(pChara) and pChara:getCamp() ~= self:getCamp() then
            local pPoisonGasSkillParams = self:getPoisonGasSkillParams()
            
            if nil ~= pPoisonGasSkillParams then
                local pParam = DNDItemSkill:cloneSkillParams(pPoisonGasSkillParams)
                pParam.bulletSpecialType = LDNDBullet.E_TYPE_POISON_GAS
                local pBullet = DNDBullet:buildBullet(clscast(pChara, 'DNDSprite'):getMoverPosition(), b2Vec2(.1, .0), pGameLayer,
                                      self, 0, false, nil, self:getBattleId(), pParam)
                clscast(pGameLayer, 'CCNode'):addChild(pBullet, DEF_ZORDER_BULLET)
                pBullet:showExplodeMarkEffect()
                pBullet:setShootType(0)
                -- 手动调一次更新，使数据生效
                pBullet:updatePerBigRound()
            end
        end
    end
end

function LDNDMonster:lCheckCollision(isNormal)
    
    local pSelfSprite = clscast(self, 'DNDSprite')
    local moverPos = pSelfSprite:getMoverPosition()
    local pGameLayer = g_lglobal:getGameFrontLayer()

    if true == self:getIsClosePhysicalCheck() or true == self:getIsAroundAttack() or nil == pGameLayer then
        return moverPos.x .. ',' .. moverPos.y .. ',' .. tostring(self:getNeedCheckCollsion()) .. ',false'
    end

    local pSelfNode = clscast(self, 'CCNode')
    local iCollsion = 0
    local isInSide = false
    local tempPosition = b2Vec2(0, 0)
    local tempTangent = b2Vec2(0, 0)
    local newPosition = b2Vec2(0, 0)
    local tangent = b2Vec2(0, 0)

    local b2Vec2Mover = pSelfSprite:getMoverAcceleration()
    local b2Vec2CG = self:getCustomGravity()
    local b2Vec2G = pGameLayer:getGravity()
    pSelfSprite:setMoverAcceleration(b2Vec2(b2Vec2Mover.x + b2Vec2CG.x + b2Vec2G.x, b2Vec2Mover.y + b2Vec2CG.y + b2Vec2G.y))
    pSelfSprite:updatePostion()

    if true == pGameLayer:getPixelByte():CheckCollision(pSelfSprite, tempPosition, tempTangent, isInSide, isNormal) then
        newPosition = b2Vec2(newPosition.x + tempPosition.x, newPosition.y + tempPosition.y)
        tangent = b2Vec2(tangent.x + tempTangent.x, tangent.y + tempTangent.y)
        iCollsion = iCollsion + 1

        local uniquedId = pSelfSprite:getUniquedId()
        if nil ~= pGameLayer:getMoveArr()[uniquedId] and pGameLayer:getMoveArr()[uniquedId] > 0 then
            pGameLayer:checkMoveCollision(this, tempPosition, tempTangent, isInSide, isNormal)
        end

    elseif true == pGameLayer:checkMoveCollision(pSelfSprite, tempPosition, tempTangent, isInSide, isNormal) then
        newPosition = b2Vec2(newPosition.x + tempPosition.x, newPosition.y + tempPosition.y)
        tangent = b2Vec2(tangent.x + tempTangent.x, tangent.y + tempTangent.y)
        iCollsion = iCollsion + 1
    end

    if iCollsion > 0 then
        if newPosition.x == pSelfSprite:getMoverPrePosition().x then
            local iRunStatus = self:getRunStatus()
            local iMoveAjuestCount = self:getMoveAjuestCount()

            if iRunStatus == DNDMonster.DEF_ST_MOVE_LEFT then
                if iMoveAjuestCount == 0 then
                    self:setMoveAjuestCount(iMoveAjuestCount + 1)
                    newPosition.x = newPosition.x - 1
                end

            elseif iRunStatus == DNDMonster.DEF_ST_MOVE_RIGHT then
                if iMoveAjuestCount == 0 then
                    self:setMoveAjuestCount(iMoveAjuestCount + 1)
                    newPosition.x = newPosition.x + 1
                end
            else
                self:setMoveAjuestCount(0)
            end
        end

        newPosition.x = newPosition.x / iCollsion
        newPosition.y = newPosition.y / iCollsion
        pSelfSprite:setMoverPosition(newPosition)
        pSelfSprite:setMoverPrePosition(newPosition)
        pSelfSprite:setMoverSpeed(b2Vec2(0, 0))
        -- 连续两次为0,才显示0角度
--        static bool zeroCount = 0

        if tangent.x ~= 0.0 or tangent.y ~= 0.0 then
            self.zeroCount = 0
            tangent.x = tangent.x / iCollsion
            tangent.y = tangent.y / iCollsion
            local angle = _.radiansToDegrees(ccpToAngle(ccp(tangent.x, tangent.y)))
            local rotation = pSelfNode:getRotation()
            if false == (math.abs(angle) > 10 and math.abs(angle - rotation) > 90 and ((rotation > 0 and angle < 0) or (rotation < 0 and angle > 0))) then
                pSelfSprite:setMoverRotate(angle)
                pSelfNode:setRotation(angle)
            end
        else
            pSelfSprite:setMoverRotate(0)

            if self.zeroCount >= 2 then
                self.zeroCount = 0
                pSelfSprite:setRotation(0)
            end

            self.zeroCount = self.zeroCount + 1
        end

        local rotation = pSelfNode:getRotation()
        if rotation > 360 or rotation < -360 then
            pSelfNode:setRotation(0)
        end

        self:setIsCollsionPre(true)
    else
        self:setIsCollsionPre(false)
        pSelfSprite:setMoverSpeed(b2Vec2(0, pSelfSprite:getMoverSpeed().y))
    end

    local moverPos1 = pSelfSprite:getMoverPosition()
    pSelfNode:setPosition(ccp(moverPos1.x, moverPos1.y))
    pSelfSprite:setMoverAcceleration(b2Vec2(0, 0))
    -- 碰撞信息
    local isCollision = iCollsion > 0 and true or false
    return moverPos1.x .. ',' .. moverPos1.y .. ',' .. tostring(self:getNeedCheckCollsion()) .. ',' .. tostring(isCollision)
end

function LDNDMonster:lIsBattleMonster()
    local pInfo = self:lGetMapGuaiInfo()
    local isJoinGameOver = (nil == pInfo or pInfo.is_join_gameover)
    local isMonster = (self:getPlayerId() ~= -1 and isJoinGameOver)
    return isMonster
end

function LDNDMonster:lGetMapGuaiInfo()
    if nil == self.pMapGuaiInfo then
        local iKey = self:getMapGuaiKey()
        -- MAPGUAIINFO*
        self.pMapGuaiInfo = g_lglobal:getMapGuaiById(iKey)    
    end
    return self.pMapGuaiInfo
end

function LDNDMonster:lGetIconName()
    if nil == self.iconName or "" == self.iconName then
        self.iconName = self:getIconName()
    end
    return self.iconName
end

function LDNDMonster:lSendMsgDeath()
    -- 新手关BOSS死亡后将状态设为通关
    if self:getBossId() == self.DEF_BOSSID_FIRE_MONSTER then
        --状态保存
        g_lglobal:setTeachStep(DNDGlobal.DEF_NEWTEACH_GUIDE_PVE_ADVENTURE)
        g_lglobal:setOptionsTeachStep(2);
    end

    return g_lglobal.tConstant.NOT_IMPL
end
--endregion
