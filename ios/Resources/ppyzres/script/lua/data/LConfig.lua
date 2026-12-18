local tConfig =
{
    -- 暴击伤害系数：（攻击+暴伤）参与攻防计算后 * 系数
    critN = 1.4,
    -- 幸运值到暴击的转化公式N值  c = （幸运值/缩小值）*0.99^对方等级+0.2*N，这个c值是0~100的一个数，作为暴击的百分比 N：10级以下1  10级-20级 0.5    30级0 
    critBaseN = 3000,
    -- 战斗辅助线最大数量
    maxDotPoint = 6,
    -- 战斗中手指拖动的最大距离（用于控制力度）
    maxTouchLenth = 200,
    -- 战斗中拖动屏幕的那个圆圈的最大距离
    maxTouchCircleLenth = 180,
    -- 剑手大招划屏移动点数量，每超过这个值计算一次伤害
    maxMovedPoint = 120,
    -- 枪手大招点击屏幕最小响应时间，毫秒
    minResponseTime = 0,
    -- 机器人（好友助战）枪手大招点击屏幕最小响应时间，毫秒
    minResponseTimeAtuo = 30,
    -- 大招N值（killType:0）
    baseN0ForBigskill = 15,
    -- 大招N值（killType:1）
    baseN1ForBigskill = 15,
    -- 大招点击次数参考值
    baseHitForBigskill = 40,
    -- 大招限制最高点击次数
    maxHitForBigskill = 400,
    -- PVE大招范围倍数
    pveRadiusRateForBigskill = 3,
    -- 大招追加伤害最高上限倍数
    maxHurtRateBigSkill = 2,
    -- 移动时消耗体力系数
    buffMovePFCostRate = 0.2,
    -- BOSS的每条血条基数
    eachBossBlood = 2000,
    -- 邪神、死神(除了PVE)造成BOSS伤害不能不超过主角当前攻击的n倍
    maxTakeBloodN = 0.8,
    -- 反弹结界(除了PVE)造成BOSS伤害不能不超过主角当前攻击的n倍
    maxReboundN = 0.8,
    -- 炮弹、飞行重力(速度)调整
    gravityFly = -0.2,
    -- 战斗拖动力度
    baseDragPower = 14,
    ------ 功能等级限制---------
    -- 商店等级
    limitShopLevel = 5,
    -- 宠物
    limitPetLevel = 15,
    ------ pvp失效了-----
    -- 1v1
    limitPvpLevel_oneVSone = 6,
    -- 2v2
    limitPvpLevel_twoVStwo = 12,
    -- 3人混战
    limitPvpLevel_three = 18,
    -- 4人混战
    limitPvpLevel_four = 24,
    ---------------
    -- 试炼（关卡进度）
    limitExeLevel = 20,
    -- 勋章
    limitModalLevel = 6,
    -- 外装（关卡进度）
    limitPretendLevel = 3,
    -- 秘境
    limitGveLevel = 25,
    -- 好友boos
    limitBoosLevel = 12,
    -- 装备炼化
    limitArtificeLevel = 13,
    -- 装备镶嵌
    limitInlayLevel = 14,
    -- 签到
    limitSignLevel = 1,
    -- 转盘抽奖开启等级(关卡进度)
    limitRoulette = 0,
    -- 召唤抽奖开启等级
    limitRouletteHero = 0,
    -- 幸运抽奖开启等级
    limitRouletteLuck = 0,
    -- 天赋开启等级
    limitSkillGift = 0,
    -- 英雄道具开启等级
    limitHeroProp = 10,
    -- 日常任务开启等级
    limitDayTask = 6,
    -- 宠物寻宝开启等级
    limitPetSent = 18,
    -- 好友个数上线
    maxFriendCount = 50,
    -- 背包种类上限
    maxBagSaveType = 50,
    -- 宠物吞噬星星提示，忽略等级
    minPetEatStarLevelTip = 0,
    -- 好友助战技能CD
    friendAssistCD = 2,
    -- 好友助战攻击不超过N倍
    friendAssistAttackN = 3,
    -- PVE好友助战开启等级（关卡进度）
    limitFriendAssistLevel = 9,
    --最大体力
    maxPower = 120,
    --恢复一点体力需要的时间（秒）
    restoreTime = 300,

    -- 好友npc
    defaultFriendName = 'Phóng thích nộ khí ',
    defaultFriendId = 5001,
    defaultFriendRole = 4,
    defaultFriendLevel = 5,
    defaultFriendSkillIndex = 4,

    ----------------战斗力系数相关(百分比值)------------------
    -- 总裸体战斗力系数
    totalFightCoefNude = 100,
    -- 总装备战斗力系数
    totalFightCoefEquip = 100,
    -- 总宠物战斗力系数
    totalFightCoefPet = 100,
    -- 总技能战斗力系数
    totalFightCoefSkill = 100,
    -- 总天赋战斗力系数
    totalFightCoefGift = 100,
    -- 总外装战斗力系数
    totalFightCoefSkin = 100,
    -- 总勋章战斗力系数
    totalFightCoefMedal = 100,
    -- 总翅膀战斗力系数
    totalFightCoefWing = 100,
    -- 总神器战斗力系数
    totalFightCoefArtifact = 100,

    -- 普通技能权重
    fightWeightSkill = 6800,
    -- 天赋技能权重
    fightWeightGift = 4600,
    -- 外装技能权重
    fightWeightSkin = 4200,

    -- 战力攻击系数
    fightCoefAttack = 100,
    -- 战力生命系数
    fightCoefHp = 35,
    -- 战力防御系数
    fightCoefDefend = 100,
    -- 战力幸运系数
    fightCoefLuck = 300,
    -- 战力暴击系数
    fightCoefCrit = 100,


    -- 清空一次CD时间的价格（钻石）
    clearExerciseCDPrice = 5,
    -- 场景类型：1.风力场
    sceneModel = 0,
    -- 新手关卡外装id
    newTeachPretendId = 18102,
    -- 风力倍数
    fWindPower = 0.05,
    -- 新手教学主场景箭头显示等级限制
    showTeachVectorLimitLevel = 4,
    -- 新手关卡钢铁侠翅膀
    newTeachSkinBindWing = 877,
    -- 新手关玩家宠物(无牙)
    newTeachPlayerPetId = 1703,
    -- 新手关其它玩家宠物1(乔八)
    newTeachNpcPetId1 = 1504,
    -- 新手关其它玩家宠物2(小黄队长)
    newTeachNpcPetId2 = 1702,
    -- 新手关宠物等级
    newTeachPetLevel = 40,
    -- 新手关卡使用的外装技能
    newTeachSkinSkillId = 3060,

    -- 聊天缓存的数据的长度
    chatBuffLen = 20,
    -- 邀请延迟多少秒
    inviteDelay = 60,
    -- PVE自己打自己伤害数值减少
    hurtSelfRate = 0.5,
    -- 同阵形，伤害减少
    hurtCampRate = 0.03,

    -- 试用外装的等级
    trialPretendLevel = 10,
    -- 试用外装的星级
    trialPretendStar = 5,
    -- 外装道具最大技能等级
    propSkillMaxLevel = 60,

    -- 开启神器的星星数
    iSQStarNum = 3,

    -- 背包出售开启等级
    limitBagSaleLevel = 15,

    -- 天梯赛事
    limitKingPvpLevel = 6,

    -- 多人天梯开发等级
    limitNewPvpLevel = 23,

    -- 是否显示外装
    isShowPretend = true,
    -- 是否开启次登入
    isOpenDenngRu = true,
    -- 是否开启公会战
    isOpenGuildZhang = true,
    -- GM配置：是否隐藏HudLayer层，截图
    isHideHudLayer = false,
     -- GM配置：一键杀怪（0，功能无效；1，全杀；2，只杀小怪BOSS不杀）
    isOneKeyKillGuais = 0,
     -- GM配置：是否打开碰撞区域
    isOpenHarrisModel = false,

    -- pve 关 卡限制
    limitPvePro = 12,

    -- 选宠物的限制
    tPetLimeLevel = { 1, 1, 18 },
    -- 选英雄的限制
    tPretendLimeLevel = { 1, 1, 18 },

    -- 战魂水晶槽开启限制
    tZhVipLimit = { 4, 10, 16, 18 },
    -- 战魂强化成功率控制
    tZHlv = 20.0,
    -- 战魂失败反回率
    tZHFailllv = 0.5,
    -- 战魂开启星级
    tZHOpenStar = 2,
    tZHOpenStar2 = 3,
    tZHOpenStar3 = 4,
    tZHOpenStar4 = 5,

    --公会名称最大长度
    GUILDNAMEMAXLENGTH = 6,
    --公会名称最小长度
    GUILDNAMEMINLENGTH = 2,
    --公会宣言最大长度
    GUILDDECLARATIONMAXLENGTH = 50,
    --公会人数上限
    GUILDMAXMEMBER     = 100,
    --开启公会等级
	limitGuildLevel = 20,
    --公会女神升级的最高等级
    GUILDGODDESSMAXSTARLEVEL = 30,
    --公会女神祝福的最高等级
    GUILDGODDESSMAXLEVEL = 6,
    --祝福女神爱心值
    BLESSINGGODDESSNUMBER = 100,
    --公会列表搜索框最大输入长度
    GUILIFINDINPUTMAXLENGTH = 7,
    -- 翅膀开始飞起的品质
    WINGSTARFLYLEVEL = 4,
    --公会申请上限
    GUILDAPPLYMAX = 5,
    --英雄外装装备孔A需要的星级
    HERODRESSSTARTA = 2,
    --英雄外装装备孔B需要的星级
    HERODRESSSTARTB = 4,
    --外装道具激活的星星等级
    pretendPropStarLimit = 2,
    --切换英雄时扣除一定体力（能量）
    changeHeroNeedPower = 5,
    --活跃度宝箱tips的ID
    ActivityBoxTips = { 20030, 20031, 20032, 20033, 20034 },
    --好友助战等级差距值（好友等级超过自己 helpBattleFixLv 级后，召唤石数量 * helpBattleFixRate）
    helpBattleFixLv = 5,
    helpBattleFixRate = 2,
    helpBattleFixTimes = 2,
    --新手关卡战魂等级
    newTeachZhanHunLevel = 16,
    --一次合成的最大上限
    mergeMax = 99,
    -- 公会地图驻守上限
    iGarrisonNum = 3,
    -- 我的公会地图驻守上限
    iMyGarrisonNum = 3,
    --战魂强化新手教学成功率(达到该值执行下一步)
    iZhQhSucceedRate = 100,
    --春节活动副本等级限制
    iChristmasBossLevelLimit = 15,
    -- 充值活动显示穿外装的英雄id 
    iActivityShowPretnedId = 18115,
    --活动年月日
    iChristmasActivityTime ={9,07,9,22},

    --网络卡的情况
    bIsSlowMode = false,

    --震屏参数
    fSpringDistance = 3,

    --屏幕允许振幅范围
    dSpringRoundRate = 0.002,

    -- 是否显示春节相关活动
    IS_SHOW_AV = false, 
    
    -- 单独显示 兑换
    IS_SHOW_CT = false,

    -- 单独显示 充值大礼
    IS_SHOW_RH = false,

    -- 单独显示 通缉
    IS_SHOW_TJ = false,

    -- 单独显示 排队节
    IS_SHOW_PD = false,


    --天梯赛事持续多少天
    pvp_continue_day = 14,

    --公会驻守积累上限(单位：小时)
    guild_garrison_max = 12,

    --天梯抽奖胜场次数
    pvp_ladderWinTimes = 10,

    --低端机帧数
    lowDevFrame=15,

}
return tConfig  
