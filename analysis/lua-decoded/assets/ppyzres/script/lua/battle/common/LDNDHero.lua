-- region LDNDHero.lua
-- Author : sheng
-- Date   : 2015/9/7
-- 英雄类


LDNDHero = class("LDNDHero", function()
    return DNDHero:create()
end )

LDNDHero = LDNDHero.extend(LDNDCharacter)

local m = LDNDHero
m.iUpdateSchedule = 0
m.bCUpdate = false;
m.isInitOnEnter = false

m.nScaleHero = 0.78
m.aniMode = DEF_HERO_MODE_B         -- 动作模式
m.currHeroIndex = 0                 -- 当前切换英雄动作的下标
m.suitHeadId = 0
m.wingId = 0                        -- 翅膀ID
m.pretendId = 0                     -- 外装ID
m.helmetId = 0                      -- 头盔ID
m.weaponId = 0                      -- 武器ID
m.clothingId = 0                    -- 衣服ID
m.maxDotPoint = 5
m.pointsUsedCount = 0
m.prevPointsUsedCount = 0
m.iTouchCenterLength = 0
m.iTouchLengthMin = 0
m.iPointMoveTime = 0
m.iPointMoveTimeMax = 20
-- 拖动时，屏幕缩放中心点
m.zoomScreenPoint = ccp(0, 0)
m.tPoints = {}
m.tDisPoints = {}
m.tXv = {}
m.tYv = {}

m.pSelfChara = nil                  -- 转为DNDCharacter 只有onEnter初始化后才能用
m.pSelfSprite = nil                 -- 转为DNDSprite 只有onEnter初始化后才能用
m.pSelfNode = nil                   -- 转为CCNode 只有onEnter初始化后才能用
m.pBattleGlobal = nil
m.pEyeArmature = nil
m.pHeadArmature = nil
-- 当前皮肤信息
m.pSkinData = nil
-- 拖动时力度显示表现
m.pPowerEffect = nil
-- 角度文字显示
m.pTxtAngle1 = nil
m.pTxtAngle2 = nil
-- 战斗中的昵称
m.pPlayerName = nil
m.isHidePlayerName = false
m.pWinSize = nil
m.spStartTouch = nil
m.spDragTouch = nil
m.spCircleTouch = nil
m.tSpBetweenDot = nil
m.tMsgUuid = {}
m.checkOutOfScene = false
m.pTuoguanEffect = nil;
-- 播放使用道具动画时间容错
m.iUseItemSkillTime = 0

m.colorActivedDrag = ccc3(17, 255, 79)
m.colorDisabledDrag = ccc3(255, 50, 50)


m.TOUCH_LENGTH_MAX = 200
m.DEF_WB_SHOOT_POWER_MIN = 40
m.DEF_WB_SHOOT_POWER_BASE = 20
m.DEF_HERO_MAX_POINT = 20
m.DEF_BETWEEN_DOT_COUNT = 4
m.tAttackPlan = {
    {300, 480},
    {300, 480},
    {480, 300},
    {300, 300},
    {300, 300},
    {780, 720, 1740, 1800}, --每个职业（剑士、枪手、法师、刺客）的散射技能ID
}

m.DEF_ST_NONE = -1
m.DEF_ST_NORMAL = 0
m.DEF_ST_MOVE_LEFT = 1
m.DEF_ST_MOVE_RIGHT = 2
m.DEF_ST_ITEMSKILL = 3
m.DEF_ST_SHOOT_READY = 4
m.DEF_ST_SHOOT_CANCEL = 5
m.DEF_ST_SHOOT = 6
m.DEF_ST_FLY = 7
m.DEF_ST_DEATH = 8
m.DEF_ST_HURT = 9
m.DEF_ST_FREEZE = 10
m.DEF_ST_BIGSKILL = 11
m.DEF_ST_SUREWIN = 12
m.DEF_ST_CHANGEPOS = 13
m.DEF_ST_GETSHIELD = 14
m.DEF_ST_LOSSSHIELD = 15
m.DEF_ST_WEAR_SUIT = 16

-- B动作
m.DEF_NORMAL = 0
m.DEF_POSE = 1               -- 橱窗展示：招式 A动作
m.DEF_LOSE = 2
m.DEF_ITEMSKILL = 3
m.DEF_MOVE = 4
m.DEF_HURT = 5
m.DEF_HURT_BLACK = 6         -- 受伤被黑
m.DEF_SHOOT_START = 7
m.DEF_SHOOT_REPEAT = 8
m.DEF_SHOOT_END = 9
m.DEF_SHOOT_BIG_START = 10
m.DEF_SHOOT_BIG_REPEAT = 11
m.DEF_SHOOT_BIG_END = 12
m.DEF_SHOOT_CANCEL = 13      -- 攻击取消
m.DEF_SHOOT_HOLD = 14        -- 攻击持续（攻击准备时，拖动抛物线时的动作）
m.DEF_STUNNED = 15           -- 被击晕
m.DEF_FLY = 16
m.DEF_GHOST = 17
m.DEF_NORMAL_2 = 18
m.DEF_SUREWIN = 19
-- A、C动作
m.DEF_STANDING = 20          -- 站立待机
-- A动作
m.DEF_WEAR_SUIT = 21         -- 橱窗展示：换装
-- C动作
m.DEF_HI = 22                -- 橱窗展示：招呼
m.DEF_RUN = 23
-- E动作
m.DEF_FLY_NORMAL = 24
m.DEF_FLY_RUN = 25
m.DEF_FLY_HI = 26
m.DEF_FLOAT_WEAR_SUIT = 27
m.DEF_FLOAT_POSE = 28


function LDNDHero:lOnEnter()
    if false == self.isInitOnEnter then
        self.isInitOnEnter = true
        self.pSelfChara = clscast(self, 'DNDCharacter')
        self.pSelfSprite = clscast(self, 'DNDSprite')
        self.pSelfNode = clscast(self, 'CCNode')
        self.pBattleGlobal = g_lglobal:lGetBattleGlobal()

        self.pTxtAngle1 = LabelBMFont:create()
        self:getSpecialBehindEffect():registerCCBNodeObject("txt01", self.pTxtAngle1)

        self.pTxtAngle2 = LabelBMFont:create()
        self:getSpecialBehindEffect():registerCCBNodeObject("txt02", self.pTxtAngle2)
        self.pWinSize = CCDirector:sharedDirector():getWinSize()

        if false == g_lglobal:lIsBtnControlMode() then
            self.DEF_WB_SHOOT_POWER_BASE = g_lglobal:lGetConfig('baseDragPower')
        end

        -- 设置抛物线点的最大数量 VIPINFO*
        local pVipInfo = g_lglobal:getVipInfo(self:getCurrBuildInfo().vipLevel)
        if nil ~= pVipInfo and pVipInfo.dotPoint > 0 then
            self.maxDotPoint = pVipInfo.dotPoint
        else
            self.maxDotPoint = g_lglobal.tConfig.maxDotPoint
        end
    end

    if self.iUpdateSchedule > 0 then return end

    -- 取消C++的update事件
    self:stop()

    local callback = function(dt)
        local isUpdate = true

        if (self.aniMode == DEF_HERO_MODE_B or self.aniMode == DEF_HERO_MODE_D) then
            isUpdate = nil ~= self:lGetGameLayer()
        end

        if nil ~= self.lUpdate and true == isUpdate then
            self:lUpdate(dt) 
        end
    end

    if g_lglobal:getAccount():getPlayer() == nil or g_lglobal:getNowSceneTag() == g_lglobal.SCENEID_ISLAND then
        self.iUpdateSchedule = g_lglobal:lScheduleScriptFunc(callback);
        self.bCUpdate = false;
    else
        self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(callback, .01, false)
        self.bCUpdate = true;
    end

    self:lMsgUnsubscribe()
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SHOWPOPO, function(params) self:onShowPaoPao(params) end))
    self.iPlayerId = self:getPlayerId();
end

function LDNDHero:lShowTuoGuanEffect()
    if self.pTuoguanEffect ~= nil then
        return;
    end
    self.pTuoguanEffect = DNDUiHelper:createCCBEffect("UI_tgz.ccbi");
    self.pTuoguanEffect:setPositionY(-60);
    _.addChild(self, self.pTuoguanEffect, 10);
end

function LDNDHero:lOnExit()
    if self.iUpdateSchedule > 0 then
        if false == self.bCUpdate then
            g_lglobal:lUnscheduleScriptEntry(self.iUpdateSchedule)
        else
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule)
        end
        self.iUpdateSchedule = 0
    end

    self:lMsgUnsubscribe()

    CC_SAFE_RELEASE(self.spStartTouch)
    self.spStartTouch = nil
    CC_SAFE_RELEASE(self.spDragTouch)
    self.spDragTouch = nil
    CC_SAFE_RELEASE(self.spCircleTouch)
    self.spCircleTouch = nil
end

-- 释放监听
function LDNDHero:lMsgUnsubscribe()
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = { }
end

function LDNDHero:lBuildPet(vPetIds, vPetLevels)
    local petLevel = 0
    local pPet = nil
    local pParam = nil

    for i = 0, vPetIds:size() -1 do
        petLevel = vPetLevels[i]
        pPet = LDNDPet:lCreateWithHero(self, vPetIds[i], petLevel, i)

        if nil ~= pPet then
            pParam = DNDParams:create()
            pParam:setString("isPet")
            pPet:setUserObject(pParam)
            self:getPetAry():addObject(pPet)
        else
            pParam = DNDParams:create()
            pParam:setString("notPet")
            local pNode = CCNode:create()
            pNode:setUserObject(pParam)
            self:getPetAry():addObject(pNode)
        end
    end
end

-- parameter: vector<BUILDNEWHEROINFO>
function LDNDHero:lBuildHeroMult(vInfo)
    local pHero = LDNDHero:lBuildHero(vInfo[0])
    -- 更新外装道具技能ID
    local vPropSkillIds = pHero:getPropSkillIds()
    vPropSkillIds[DEF_CLOTH_PROP_INDEX] = vInfo[0].pretendSkillId
    pHero:setPropSkillIds(vPropSkillIds)
    vPropSkillIds:delete()
    -- 保存多英雄角色信息 vector<BUILDNEWHEROINFO>
    local vMultBuildInfo = pHero:getVMultBuildInfo()
    local len = vInfo:size()
    for i = 1, len - 1 do
        vMultBuildInfo:push_back(pHero:lCreateBuildInfo(vInfo[i]))
    end
    --pHero:setVMultBuildInfo(vMultBuildInfo)
    pHero:lOnChangePetActived()
    return pHero
end

-- parameter: BUILDNEWHEROINFO &info
-- return: LNDNHero
function LDNDHero:lBuildHero(info)
    if g_lglobal.tConfig.isShowPretend == false then
        local vAccessories = info.accessories
        local len = vAccessories:size()

        for i = 0, len - 1 do
            -- ORIGINALGOODS*
            local pGoods = g_lglobal:getOriginalGoodsById(vAccessories[i])

            if nil ~= pGoods and pGoods.type == ITEM_TYPE_PRETEND then
                info.accessories[i] = 0
            end

            info.isWearPretend = false
        end
        -- for

    end
    pHero = LDNDHero.new()   
    -- 设置当前创建英雄信息
    pHero:setCurrBuildInfo(pHero:lCreateBuildInfo(info, true))
    -- 角色展示信息 ROLESHOWINFO*
    local pRoleInfo = pHero:lGetRoleShowInfo(info)
    if nil == pRoleInfo then
        cclog("error: lGetRoleShowInfo() is nil.")
        return nil
    end

    pHero:setMaxDotPoint(self.maxDotPoint)
    -- 设置性别
    pHero:setSex(info.sex)
    -- 设置英雄职业
    pHero:setJobType(info.role)
    -- 设置武器类型
    pHero:setWeaponType(0)
    -- 设置动作模式
    pHero.aniMode = info.mode
    pHero:setAniMode(info.mode)
    -- 使用简化版动作
    pHero:setIsLiteEdition(info.mode == DEF_HERO_MODE_D)
    -- 骨骼
    clscast(pHero, 'DNDSprite'):changeArmature(clscast(pHero:getCurrBuildInfo().pArmature, 'CCArmature'))
    -- 眼睛
    pHero.pEyeArmature = pHero:getCurrBuildInfo().pEyeArmature
    -- 初始化可以拥有的场景道具数量
    local vPropSkillIds = LIntVector.new()
    for i = 0, DEF_PROPS_LEN - 1 do
        vPropSkillIds:push_back(DEF_NULL_SKILL_ID)
    end
    pHero:setPropSkillIds(vPropSkillIds)
    vPropSkillIds:delete()

    local center = b2Vec2(0.0, 45.0)
    clscast(pHero, 'DNDSprite'):setMoverCenter(center)
    clscast(pHero, 'DNDSprite'):setMoverRadius(10.0)
    pHero:setPlayerName(info.name)
    pHero.isInit = true
    pHero:setIsInit(true)
    pHero:setInitAniTimes(1)
    pHero:lInitAniInfo(info)
    pHero:initDotSprite()

    return pHero
end

-- parameter: BUILDNEWHEROINFO info
function LDNDHero:lCreateBuildInfo(info, isCurrInfo)
    -- 取动作 ROLESHOWINFO*
    local pRoleInfo = self:lGetRoleShowInfo(info)
    if nil == pRoleInfo then return info end

    -- 设置当前皮肤信息
    local pSkinData = nil
    if info.pretendId > 0 then
        pSkinData = g_lglobal:lGetSkinDataById(info.skinId)
    end

    if nil ~= isCurrInfo and true == isCurrInfo then 
        self.pSkinData = pSkinData 
    end

    local strPath = ""
    local pngPath = ""
    -- 骨骼 CCArmature*
    strPath = UI_PATH_HERO .. pRoleInfo.aniBodyName
    if nil ~= pSkinData then
        pngPath = UI_PATH_HERO .. pSkinData.skin_pic
    else
        -- pngPath = UI_PATH_HERO .. pRoleInfo.pngBody
    end
    -- pngPath = UI_PATH_HERO .. "Wai_CK_All_A3"
    local pArmature = clscast(self, 'DNDSprite'):createArmature(strPath, pngPath)
    pArmature:setScale(self.nScaleHero)
    pArmature:retain()
    -- 眼睛
    strPath = UI_PATH_HERO .. pRoleInfo.aniEyeName
    pngPath = UI_PATH_HERO .. pRoleInfo.pngEye
    local armatureName = clscast(self, 'DNDSprite'):getArmatureName(strPath)
    local pEyeArmature = CCArmature:create(pngPath, strPath, armatureName)
    -- local pEyeArmature = CCArmature:create(strPath, pRoleInfo.aniEyeName)
    pEyeArmature:retain()
    -- CCBone*
    local pParentBone = pArmature:getBone("yan")

    if nil ~= pParentBone then
        pArmature:addBone(pParentBone, pEyeArmature)
    end

    info.pArmature = pArmature
    info.pEyeArmature = pEyeArmature
    info.pHeadArmature = nil
    -- SKILL_PARAMS*
    local pSkillParams = nil
    -- 根据外装ID和等级获取相应的外装技能 SKILLINFO*
    local pPretendSkillInfo = g_lglobal:getSkillByPretendIdAndLevel(info.pretendId, info.pretendLevel)
    if nil == pPretendSkillInfo then
        info.pretendSkillId = 0
    else
        info.pretendSkillId = pPretendSkillInfo.id

        pSkillParams = DNDItemSkill:newSkillParams()
        pSkillParams.id = pPretendSkillInfo.id
        pSkillParams.type = pPretendSkillInfo.type
        pSkillParams.subType = pPretendSkillInfo.subtype
        pSkillParams.cd = pPretendSkillInfo.cd
        pSkillParams.currCd = 0
        pSkillParams.skillCount = info.pretendItemNum
        -- pSkillParams.skillCount = 10   --testing
    end

    info.pPretendSkillParams = pSkillParams
    return info
end

-- parameter: BUILDNEWHEROINFO info
function LDNDHero:lInitAniInfo(info)
    local pHeroSprite = clscast(self, 'DNDSprite')
    local pHeroNode = clscast(self, 'CCNode')
    local pArmature = pHeroSprite:getArmature()    
    pArmature:setScale(self.nScaleHero)
    -- 初始化角色展示信息
    self:setRoleInfo(self:lGetRoleShowInfo(info))
    -- 保存外装信息
    self:setWaiClothInfo(g_lglobal:getClothInfo(info.accessories, true))
    self:lWearSuit(info.accessories, false)
    -- 显示战魂
    self:lShowZhanHun()
    -- B动作 - PVE战斗
    pHeroSprite:addAnimationToDict(DNDHero.DEF_SUREWIN, "win")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_LOSE, "lose")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_ITEMSKILL, "daoju")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_STUNNED, "jiyun")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_HURT, "beiji")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_GHOST, "death")
    -- B、D动作
    pHeroSprite:addAnimationToDict(DNDHero.DEF_NORMAL, "daiji")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_MOVE, "walk")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_HURT_BLACK, "beiji1")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_FLY, "feixing")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_SHOOT_START, "gongji_fashe")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_SHOOT_REPEAT, "gongji_fashe")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_SHOOT_END, "gongji_over")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_SHOOT_CANCEL, "gongji_quxiao")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_SHOOT_HOLD, "gongji_chixu")
    -- A动作 - 自己展示动作
    pHeroSprite:addAnimationToDict(DNDHero.DEF_WEAR_SUIT, "huanzhuang")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_POSE, "zhanshi")
    -- C动作 - 主场景动作
    pHeroSprite:addAnimationToDict(DNDHero.DEF_HI, "zhaohu")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_RUN, "run")
    -- A、C动作
    pHeroSprite:addAnimationToDict(DNDHero.DEF_STANDING, "zhanli_daiji")
    -- E动作 - 飘浮动作（带了翅膀）
    pHeroSprite:addAnimationToDict(DNDHero.DEF_FLY_NORMAL, "daiji_piao")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_FLY_RUN, "run_piao")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_FLY_HI, "zhaohu_piao")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_FLOAT_WEAR_SUIT, "huanzhuang_piao")
    pHeroSprite:addAnimationToDict(DNDHero.DEF_FLOAT_POSE, "zhanshi_piao")
    -- 大招炮弹信息
    local bulletInfo = self:getBulletInfo()
    bulletInfo.angryAniName = self:getRoleInfo().effKillBullet
    self:setBulletInfo(bulletInfo)
    self:setRadiusForHurtCheck(pArmature:getContentSize().width * 0.45)
    self:setRadiusForBulletCollisionCheck(pArmature:getContentSize().width * 0.45)
    local vRandEffect = info.randEffect
    self:setRandEffect(vRandEffect)

    if ((info.mode == DEF_HERO_MODE_C or info.mode == DEF_HERO_MODE_E) and info.name ~= "") then
        local level = info.level
        local name = info.name
        local ralation = 0
        if info.ralation > 0 then
            ralation = info.ralation
        end
        local medalLevel = 0
        if info.medalLevel > 0 then
            medalLevel = info.medalLevel
        end
        self:setModelevel(medalLevel)
        self:setPlayerLevel(level)
        -- DNDPlayerTitle*
        local pTitle = DNDPlayerTitle:create(level, ralation, medalLevel, name)
        pTitle = clscast(pTitle, 'CCNode')
        pTitle:setTag(9998)
        pTitle:setVisible(false)
        pHeroNode:addChild(pTitle, 2)

        if info.mode == DEF_HERO_MODE_E then
            self:setAnimation(DNDHero.DEF_FLY_NORMAL)
        else
            self:setAnimation(DNDHero.DEF_STANDING)
        end
        pHeroSprite:playByTimes(3)
        pHeroNode:unscheduleUpdate()
        self:start()

    elseif info.mode == DEF_HERO_MODE_A or info.mode == DEF_HERO_MODE_E then
        if info.mode == DEF_HERO_MODE_E then
            self:setAnimation(DNDHero.DEF_FLY_NORMAL)
        else
            self:setAnimation(DNDHero.DEF_STANDING)
        end
        pHeroSprite:playRepeat()
        pHeroNode:unscheduleUpdate()
        self:start()

    else
        self:setAnimation(LDNDHero.DEF_NORMAL)
        pHeroSprite:playRepeat()
    end

    -- 修改角色的偏移量
    local pX, pY = pArmature:getPosition()
    -- 获取它的偏移量
    local ptThis = pHeroNode:convertToNodeSpace(self:lGetEffectPointAtWorldSpaceNative())
    pX = pX - ptThis.x
    pArmature:setPosition(ccp(pX, pY))
end

function LDNDHero:lUpdate(dt)
    if false == self.isInit then return end

    local fPlaySoundTime = self:getPlaySoundTime()
    if fPlaySoundTime > 0 then
        self:setPlaySoundTime(fPlaySoundTime - dt)
    end

    local flyCollisionTime = self:getFlyCollisionTime()
    if flyCollisionTime < self.DEF_FLY_COLLISION_TIME then
        self:setFlyCollisionTime(flyCollisionTime + dt)
    end
    --[[
    if true == self.pBattleGlobal.isTimeScale then
        if false == self.isSetTimeScale then
            local b2Speed = self.pSelfSprite:getMoverSpeed()
            local b2x, b2y = b2Speed.x, b2Speed.y
            self.isSetTimeScale = true
            b2x = b2x * .08
            b2y = b2y * .08
            self.pSelfSprite:setMoverSpeed(b2Vec2(b2x, b2y))
        end
    else
        if true == self.isSetTimeScale then
            local b2Speed = self.pSelfSprite:getMoverSpeed()
            local b2x, b2y = b2Speed.x, b2Speed.y
            self.isSetTimeScale = false
            b2x = b2x / .08
            b2y = b2y / .08
            self.pSelfSprite:setMoverSpeed(b2Vec2(b2x, b2y))
        end
    end
    --]]

    local pGameLayer = self:lGetGameLayer()
    if nil ~= self.pTuoguanEffect then
        _.setScale(self.pTuoguanEffect, 1.0 / clscast(pGameLayer, 'CCNode'):getScale())
    end

    if self.aniMode == DEF_HERO_MODE_B or self.aniMode == DEF_HERO_MODE_D then
        self.dt = dt
        self:setDetaTime(dt)
        local center = b2Vec2(self:getFace() == DEF_FACE_LEFT and -5.0 or 5.0, 35.0)
        self.pSelfSprite:setMoverCenter(center)
        self:checkStepBack()
        self:ProcessMessage()
        self:lProcessStatus()
        -- 更新特效坐标
        self:lUpdateSpecialBehindEffectPos()

        local zoomScreenTimer = self:getZoomScreenTimer()
        if zoomScreenTimer > 0 then
            self:setZoomScreenTimer(zoomScreenTimer + dt)
            local gameSize = _.getContentSize(pGameLayer)
            local x, y = _.getPosition(self)
            local selfPos = ccp(x, y)
            self:setZoomScreenPosition(selfPos)
            local pt = _.convertToWorldSpace(self, ccp(0, 0))

            if self:getFace() == DEF_FACE_LEFT then
                if pt.x < self.pWinSize.width - 60 and false == _.equalsPos(self.zoomScreenPoint, selfPos) and false == self:getIsLockZoomScreen() then
                    self.zoomScreenPoint = ccp(0, gameSize.height * .5)
                else
                    if true == self:atMovePlatform() then
                        self:setIsLockZoomScreen(true)
                    else
                        self.zoomScreenPoint = selfPos
                    end
                end

            else
                if pt.x > 60 and false == _.equalsPos(self.zoomScreenPoint, selfPos) and false == self:getIsLockZoomScreen() then
                    self.zoomScreenPoint = ccp(gameSize.width * .68, gameSize.height * .5)
                else
                    if true == self:atMovePlatform() then
                        self:setIsLockZoomScreen(true)
                    else
                        self.zoomScreenPoint = selfPos
                    end
                end
            end

            if false == self:getIsLockZoomScreen() then
                local fScale = _.getScale(pGameLayer)
                _.setScale(pGameLayer, fScale + (pGameLayer:getZoomOutLimit() - fScale) * 0.05)
                pGameLayer:getZoomController():centerOnPoint(self.zoomScreenPoint, .01)
            end
        end

    else
        -- 调整名字位置
        local nodeName = self.pSelfNode:getChildByTag(9998)

        if nil ~= nodeName and false == nodeName:isVisible() then
            local pArmature = self.pSelfSprite:getArmature()
            -- CCRect
            local boundingBox = pArmature:boundingBox()
            local a = _.getScale(pArmature)
            local c = _.getScale(self)
            local b = _.getScale(nodeName)
            a = a < c and a or c
            -- 勋章位置会自动进行缩放,不需要外界另外设置
            nodeName:setPositionY(boundingBox.size.height * 0.82)
            nodeName:setVisible(true)
        end

        -- 随机切换特效
        if true == self.pSelfSprite:isCurrentAnimationDone() then
            local vRandEffect = self:getRandEffect()
            if vRandEffect:size() > 0 then
                local randomIndex = math.random(0, vRandEffect:size() - 1)
                self.pSelfSprite:setAnimation(vRandEffect[ randomIndex ])

                if vRandEffect[ randomIndex ] == DNDHero.DEF_STANDING then
                    local count = math.random(3, 5)
                    self.pSelfSprite:playByTimes(count)
                end
            end
            vRandEffect:delete()
        end 
    end

    if (self.aniMode == DEF_HERO_MODE_A or self.aniMode == DEF_HERO_MODE_E) and true == self.pSelfSprite:isCurrentAnimationDone() then
        -- 穿完装备后让其站立待机
        local aniId = self.pSelfSprite:getCurrentAniId()
        if aniId == DNDHero.DEF_WEAR_SUIT or aniId == DNDHero.DEF_FLOAT_WEAR_SUIT then
            self.pSelfSprite:setAnimation(self.aniMode == DEF_HERO_MODE_E and DNDHero.DEF_FLY_NORMAL or DNDHero.DEF_STANDING)
            self.pSelfSprite:playRepeat()
        end

        -- 摆完POSE后继续播之前的动画
        local iOrgId = self:getOriginalAnimationId()
        if iOrgId ~= -1 and aniId ~= iOrgId then
            self.pSelfSprite:setAnimation(iOrgId)
            self.pSelfSprite:playRepeat()
        end
    end

    local iRunStatus = self:getRunStatus()

    if (iRunStatus == LDNDHero.DEF_ST_NORMAL or iRunStatus == LDNDHero.DEF_ST_SHOOT_READY or iRunStatus == LDNDHero.DEF_ST_ITEMSKILL)
            and self.pointsUsedCount > 0
            and true == self:getIsShowPoint() then

        local angle = 0
        local rate = 0.5
        local anchorX, anchorY = _.ccptoxy(self.pSelfNode:getAnchorPoint())
        local fScaleFactor = CCDirector:sharedDirector():getContentScaleFactor()

        self.iPointMoveTime = self.iPointMoveTime + 1

        if self.iPointMoveTime < self.iPointMoveTimeMax then
            local opacity = 0
            local isSetAngle = true            
            local disPointX, disPointY = nil, nil
            local nextDisPointX, nextDisPointY = nil, nil
            local dotSprite = nil

            for i = 0, self.pointsUsedCount - 2 do
                disPointX, disPointY = _.ccptoxy(self.tDisPoints[i])
                nextDisPointX, nextDisPointY = _.ccptoxy(self.tDisPoints[i + 1])
                disPoint = ccp(disPointX + self.tXv[i], disPointY + self.tYv[i])
                self.tDisPoints[i] = disPoint

                dotSprite = self:getDotSprite(i)

                dotSprite:setPosition(ccp(disPointX * fScaleFactor + anchorX, disPointY * fScaleFactor + anchorY))
                dotSprite:setScale(rate)
                local lenY = nextDisPointY - disPointY
                local lenX = nextDisPointX - disPointX
                local tanYX = math.abs(lenY) / math.abs(lenX)
                angle = math.atan(tanYX) * 180 / math.pi
                isSetAngle = true

                -- 第一象限
                if lenY > 0 and lenX > 0 then
                    angle = 90 - angle
                -- 第二象限
                elseif lenY > 0 and lenX < 0 then
                    angle = angle - 90
                -- 第三象限
                elseif lenY < 0 and lenX < 0 then
                    angle = 270 - angle--  180 + (90 - angle)
                -- 第四象限
                elseif lenY < 0 and lenX > 0 then
                    angle = angle + 90
                else
                    isSetAngle = false
                end

                if true == isSetAngle then
                    dotSprite:setRotation(angle)
                end

                if i > self.pointsUsedCount - 4 then
                    opacity = (self.pointsUsedCount - i) * 0.2 * 255
                else
                    opacity = 255
                end

                dotSprite:setOpacity(opacity)
            end -- for

        elseif self.iPointMoveTime > self.iPointMoveTimeMax then
            self.iPointMoveTime = 0

            for i = 0, self.pointsUsedCount - 2 do
                self.tDisPoints[i] = self.tPoints[i]
            end
        end

        -- 缩放英雄背面特效的那把剑（枪）
        local weaponObj = clscast(self:getWeaponNode():getUserObject(), 'CCNode')

        if nil ~= weaponObj then
            local gameSize = _.getContentSize(pGameLayer)
            local dis = ccpLength(ccpSub(self.tPoints[self.pointsUsedCount - 1], self.tPoints[0]))
            dis = dis < 285.0 and 285.0 or dis
            local scale = 1.0 + dis / gameSize.height
            scale = scale > 1.8 and 1.8 or scale
            weaponObj:setScaleX(1.6 / scale)
            weaponObj:setScaleY(scale)
        end

    end -- true == self:getIsShowPoint()
end

function LDNDHero:lProcessMessage()
    --如果是自己，轮到自己移动
    if g_lglobal:lIsMe(self.iPlayerId) then
        local pCurrEvent = clscast(DNDQueueManager:shareQuene():getNextQueue(self:getPszQueueKey()), 'DNDBattleEvent');
        if nil ~= pCurrEvent then
            local iEventType = pCurrEvent:getType()
            if iEventType == LDNDHero.DEF_ST_MOVE_LEFT or iEventType == LDNDHero.DEF_ST_MOVE_RIGHT then
                local pCurrChara = self:lGetGameLayer():GetCurrentHero();
                if pCurrChara.iPlayerId == self.iPlayerId then
                    --直接把坐标设置成当前位置
                    local pMoveData = clscast(pCurrEvent:getData(), "MOVE_STRUCT"); 
                    pMoveData.startPos =self.pSelfSprite:getMoverPosition(); 
                end
            end
        end
    end
    return g_lglobal.tConstant.NOT_IMPL;
end

function LDNDHero:lProcessStatus()
    local iRunStatus = self:getRunStatus()
    local pSelfSprite = clscast(self, 'DNDSprite')
    
    if iRunStatus == LDNDHero.DEF_ST_NORMAL then
        self:st_normal()

    elseif iRunStatus == LDNDHero.DEF_ST_MOVE_LEFT or iRunStatus == LDNDHero.DEF_ST_MOVE_RIGHT then
        self:st_move()

    elseif iRunStatus == LDNDHero.DEF_ST_ITEMSKILL then
        self:st_useitemskill()

    elseif iRunStatus == LDNDHero.DEF_ST_SHOOT_READY then
        if true == pSelfSprite:isCurrentAnimationDone() then
            self:endCurrentEvent()
        end

        self:checkCollision(true)

    elseif iRunStatus == LDNDHero.DEF_ST_SHOOT_CANCEL then
        if true == pSelfSprite:isCurrentAnimationDone() then
            self:endCurrentEvent()
            self:SendMsgNormal()
        end

        self:checkCollision(true)

    elseif iRunStatus == LDNDHero.DEF_ST_SHOOT then
        self:st_shoot()

    elseif iRunStatus == LDNDHero.DEF_ST_FLY then
        self:st_fly()

    elseif iRunStatus == LDNDHero.DEF_ST_FREEZE then
        self:st_freeze()

    elseif iRunStatus == LDNDHero.DEF_ST_DEATH then
        -- 新手关卡死亡处理
        if true == self:getIsXsDeath() then
            if false == self:getIsXsDeathRunning() then
                self:setIsXsDeathRunning(true)

                if true == self:getIsLiteEdition() then
                    pSelfSprite:setAnimation(LDNDHero.DEF_NORMAL, true)
                else 
                    pSelfSprite:setAnimation(LDNDHero.DEF_GHOST)
                end

                pSelfSprite:playRepeat()
                -- 眩晕特效
                local pEffect = DNDUiHelper:createCCBEffect("T_G_001")
                -- 获取特效世界坐标
                local ptWorld = self:lGetEffectPointAtWorldSpaceNative()
                -- 设置坐标点
                ptWorld = _.convertToNodeSpace(self:lGetGameLayer(), ptWorld)
                _.setPosition(pEffect, ccp(ptWorld.x + 10.0, ptWorld.y + 20.0))
                _.addChild(self:lGetGameLayer(), pEffect, DEF_ZORDER_LABEL)
            end
        else
            if false == self:getIsBloodAni() then
                self:setIsBloodAni(true)
                pSelfSprite:setOpacity(128)

                if true == self:getIsLiteEdition() then
                    pSelfSprite:setAnimation(LDNDHero.DEF_NORMAL, true)
                else 
                    pSelfSprite:setAnimation(LDNDHero.DEF_GHOST)
                end
            end

            local pMubeiSprite = self:getMubeiSprite()
            if nil ~= pMubeiSprite and nil ~= pMubeiSprite:getParent() then
                -- 获取特效世界坐标
                local ptWorld = self:lGetEffectPointAtWorldSpaceNative()
                -- 设置坐标点
                _.setPosition(pMubeiSprite, _.convertToNodeSpace(self:lGetGameLayer(), ptWorld))
            end

            local iDelay = self:getDelayClearDeath()

            if true == pSelfSprite:isCurrentAnimationDone() then
                if iDelay > 10.0 then
                    iDelay = 0

                    if nil ~= pMubeiSprite and nil ~= pMubeiSprite:getParent() then
                        _.removeFromParentAndCleanup(pMubeiSprite)
                        CC_SAFE_RELEASE(pMubeiSprite)
                        self:setMubeiSprite(nil)
                    end

                    if true == g_lglobal:lIsMe(self:getPlayerId()) then
                        self:lGetHudLayer():showYouDieTips()
                    end

                    self:endCurrentEvent()
                    self:setRunStatus(LDNDHero.DEF_ST_NONE)
                end

                self:lGetGameLayer():getGameScene():getNotScaleLayer():deleteName(self)
                _.setVisible(self, false)
            end

            self:checkCollision(true)
            iDelay = iDelay + self:getDetaTime()
            self:setDelayClearDeath(iDelay)
        end

    elseif iRunStatus == LDNDHero.DEF_ST_HURT then
        self:st_hurt()

    elseif iRunStatus == LDNDHero.DEF_ST_BIGSKILL then
        self:checkCollision(true)

    elseif iRunStatus == LDNDHero.DEF_ST_SUREWIN then
        if true == pSelfSprite:isCurrentAnimationDone() then
            self:endCurrentEvent()
            self:SendMsgNormal()
        end

        self:checkCollision(true)
    end

    local pFrontEffect = self:getSpecialFrontEffect()
    if nil ~= pFrontEffect then
        if true == pFrontEffect:isVisible() and pFrontEffect:isCurrentAnimationDone() then
            _.setVisible(pFrontEffect, false)
        end
    end

    local pBehindEffect = self:getSpecialBehindEffect()
    if nil ~= pBehindEffect then
        if true == pBehindEffect:isVisible() and pBehindEffect:isCurrentAnimationDone() then
            _.setVisible(pBehindEffect, false)
        end
    end

    local iCtrlType = self:getCtrlType()
    if iRunStatus ~= LDNDHero.DEF_ST_DEATH 
            and false == self:getIsDead() and self:getHP() > 0 and iCtrlType ~= DEF_WB_CTRL_ASSIST then

        local sceneSize = _.getContentSize(self:lGetGameLayer())
        local moverPosX, moverPosY = _.getPosition(self)

        if (((moverPosX < -100 or moverPosX > (sceneSize.width + 100)) and iRunStatus ~= LDNDHero.DEF_ST_FLY) or moverPosY < -100) then

            if false == self.checkOutOfScene then
                self.checkOutOfScene = true 
                self:lGetGameLayer():endCurrentEvent()

                local pretendId = self:getCurrBuildInfo().pretendId
                local iBattleId = self:getBattleId()
                local iPlayerId = self:getPlayerId()
                local iCharaType = self:getCharaType()

                if iCtrlType ~= DEF_WB_CTRL_OTHER then
                    cclog("send out of scene Protocal...")
                    if g_lglobal:lGetBattleGlobal():getCurrMapInfo().type == DEF_MAP_TYPE_NORMAL then
                        local pOut = LNetPVPOutOfScene.new()
                        pOut.iBattleId = iBattleId
                        pOut.iPlayerId = iPlayerId
                        pOut.iCurrentId = iPlayerId
                        pOut.iPretendId = pretendId
                        lSend(pOut, nil, false)
                    else
                        local pOut = LNetPVEOutOfScene.new()
                        pOut.iBattleId = iBattleId
                        pOut.iPlayerOrGuai1 = iCharaType
                        pOut.iPlayerId = iPlayerId
                        pOut.iPlayerOrGuai2 = iCharaType
                        pOut.iCurrentId = iPlayerId
                        pOut.iPretendId = pretendId
                        lSend(pOut, nil, false)
                    end
                end
            end

            if g_lglobal:lGetBattleGlobal():getBattleMode() ~= DEF_BATTLE_NORMAL_MODE_REBORN then
                if moverPosX < 0 then
                    moverPosX = 60
                elseif moverPosX >= sceneSize.width then
                    moverPosX = sceneSize.width - 60
                end
                    
                if moverPosY < -500 then moverPosY = -500 end

                pSelfSprite:setMoverPosition(b2Vec2(moverPosX, moverPosY))
                pSelfSprite:setMoverSpeed(b2Vec2(0, 0))
            end

            self:endCurrentEvent()
        else
            self.checkOutOfScene = false
        end
    end
end

-- 初始化角色展示信息
-- parameter: BUILDNEWHEROINFO
-- return: ROLESHOWINFO*
function LDNDHero:lGetRoleShowInfo(info)
    -- ORIGINALGOODS*
    local pSuitInfo = g_lglobal:getClothInfo(info.accessories, info.isWearPretend)
    if nil == pSuitInfo then return nil end

    -- ROLESHOWINFO*
    local pRoleInfo = g_lglobal:getRoleShowInfoById(pSuitInfo.showId)
    if nil == pRoleInfo then return nil end

    local strBone = pRoleInfo.aniBody
    local strName = pRoleInfo.aniEye
    -- 原始动作的图片文件名称
    pRoleInfo.pngBody = strBone .. "_A"
    pRoleInfo.pngEye = strName .. "_A"

    if info.mode == DEF_HERO_MODE_A then
        strBone = strBone .. "_A"
        strName = strName .. "_A"
    elseif info.mode == DEF_HERO_MODE_B then
        strBone = strBone .. "_B"
        strName = strName .. "_B"
    elseif info.mode == DEF_HERO_MODE_D then
        strBone = strBone .. "_D"
        strName = strName .. "_D"
    elseif info.mode == DEF_HERO_MODE_E then
        strBone = strBone .. "_E"
        strName = strName .. "_E"
    else
        strBone = strBone .. "_C"
        strName = strName .. "_C"
    end

    pRoleInfo.aniBodyName = strBone
    pRoleInfo.aniEyeName = strName
    return pRoleInfo
end


--[[************************************
--  Method:    lWearSuit
--  Returns:   void
--  Qualifier:
--  Parameter: const vector<int> & suitIdList
--  Parameter: bool isWear
--  Parameter: bool reset
--  Desc: 添加外装穿和脱
-- ************************************]]
function LDNDHero:lWearSuit(suitIdList, reset)
    -- 查找有没有外装
    local isWear = true
    local hasPretend = false
    local hasPretendWeapon = false
    local suitSize = suitIdList:size()

    for m = 0, suitSize - 1 do
        -- ORIGINALGOODS*
        local pSuitInfo = g_lglobal:getOriginalGoodsById(suitIdList[m])

        if nil ~= pSuitInfo and pSuitInfo.type == g_lglobal.tConstant['ITEM_TYPE_PRETEND'] then
            hasPretend = true
            local tEquipIds = string.split(pSuitInfo.pretendItemIds, ',')
            local idsLen = #tEquipIds
            local equipId = 0

            for i = 1, idsLen do
                equipId = tonumber(tEquipIds[i])

                if equipId > 0 then
                    -- ORIGINALGOODS*
                    local pWeaponInfo = g_lglobal:getOriginalGoodsById(equipId)
                    if pWeaponInfo.type == g_lglobal.tConstant['ITEM_TYPE_WEAPON'] then
                        hasPretendWeapon = true
                        break
                    end
                end
            end
            -- for

            break
        end
        -- if
    end
    -- for

    -- 把帽子脱掉
    if self.suitHeadId > 0 then
        self:lWearOrTakeOff(self.suitHeadId, false, false)
    end

    for m = 0, suitSize - 1 do
        -- ORIGINALGOODS*
        local pSuitInfo = g_lglobal:getOriginalGoodsById(suitIdList[m])

        if nil ~= pSuitInfo then
            -- 如果有外装、武器、衣服
            if (true == hasPretend
                and((pSuitInfo.type == g_lglobal.tConstant['ITEM_TYPE_HEAD']
                or pSuitInfo.type == g_lglobal.tConstant['ITEM_TYPE_BODY']
                or(true == hasPretendWeapon and pSuitInfo.type == g_lglobal.tConstant['ITEM_TYPE_WEAPON']))
                and true == isWear)
                or(pSuitInfo.type == g_lglobal.tConstant['ITEM_TYPE_PRETEND'] and false == isWear)) then
                -- continue
            else
                self:lWearOrTakeOff(suitIdList[m], true, false)
            end


        end
        -- if
    end
    -- for

    if true == reset then
        if self.aniMode == DEF_HERO_MODE_E then
            self:setAnimation(DNDHero.DEF_FLOAT_WEAR_SUIT, true)
        else
            self:setAnimation(DNDHero.DEF_WEAR_SUIT, true)
        end
    end
end

--[[************************************
-- Method:    lWearOrTakeOff
-- Access:    public
-- Returns:   void
-- Qualifier:
-- Parameter: int suitId
-- Parameter: int isWear: true，穿上；false,脱下；
-- Parameter: bool reset
-- Desc: 换装备, 外装不能脱，如果要脱调上面的方法
--************************************]]
function LDNDHero:lWearOrTakeOff(suitId, isWear, reset)
    local pSelfSprite = clscast(self, 'DNDSprite')
    local pSelfArmature = pSelfSprite:getArmature()
    -- ORIGINALGOODS*
    local pSuitInfo = g_lglobal:getOriginalGoodsById(suitId)
    if nil == pSuitInfo then return end

    local strName = pSuitInfo.suitName
    local strPath = UI_PATH_HERO .. strName
    -- CCArmature*
    local pArmature = nil
    -- CCBone*
    local pParentBone = nil

    if nil ~= string.find(strName, "Wai_") and pSuitInfo.type == g_lglobal.tConstant['ITEM_TYPE_PRETEND'] then
        if true == isWear then
            self.pretendId = pSuitInfo.id
        else
            self.pretendId = 0
        end
        self:setPretendId(self.pretendId)

        local tEquipIds = string.split(pSuitInfo.pretendItemIds, ',')
        local equipId = 0

        for k, v in pairs(tEquipIds) do
            equipId = tonumber(v)

            if equipId > 0 then
                self:lWearOrTakeOff(equipId, true, false)
            end
        end

        -- 获取皮肤标志
        local skinIndex = ""
        if nil ~= self.pSkinData then
            skinIndex = self:getRoleInfo().aniBody .. '_A'
            skinIndex = "_" .. string.gsub(self.pSkinData.skin_pic, skinIndex, "")
        end

        -- 外装额外添加身体部位，用ccbi文件代替
        for i = 1, 4 do
            strName = string.format("%s%s%d", self:getRoleInfo().aniBody, "_Add", i)
            self:showBoneEffect(strName .. skinIndex, strName, nil)
        end

        return

        -- 翅膀
    elseif pSuitInfo.type == g_lglobal.tConstant['ITEM_TYPE_WING'] then
        if self.wingId > 0 then
            -- ORIGINALGOODS*
            local pGoods = g_lglobal:getOriginalGoodsById(self.wingId)

            if nil ~= pGoods then
                strName = pGoods.suitName
            end
        end

        strName = strName .. ".ccbi"

        if true == isWear then
            self.wingId = pSuitInfo.id
        else
            self.wingId = 0
        end
        self:setWingId(self.wingId)

        local boneName = "chibang"
        -- CCBone*
        local pParentBone = pSelfArmature:getBone(boneName)

        if nil ~= pParentBone then
            pSelfArmature:removeAllChildBone(pParentBone)
            self:removeBoneEffect(strName, boneName)

            -- 穿上
            if true == isWear then
                if self.wingId > 0 then
                    -- ORIGINALGOODS*
                    local pGoods = g_lglobal:getOriginalGoodsById(self.wingId)

                    if nil ~= pGoods then
                        strName = pGoods.suitName
                    end
                end

                strName = strName .. ".ccbi"
                self:showBoneEffect(strName, boneName, nil)
            end
        end

    elseif pSuitInfo.type == g_lglobal.tConstant['ITEM_TYPE_HEAD'] then
        if true == isWear then
            self.helmetId = pSuitInfo.id
        else
            self.helmetId = 0
        end
        self:setHelmetId(self.helmetId)
        self.suitHeadId = suitId

        local touName = ""
        -- vector<string>
        local touNames = self:getRoleInfo().headParts
        local nameLen = touNames:size()

        for i = 0, nameLen - 1 do
            touName = touNames[i]
            pParentBone = pSelfArmature:getBone(touName)

            if nil ~= pParentBone then
                pSelfArmature:removeAllChildBone(pParentBone)
                -- 穿上
                if true == isWear then
                    self.pHeadArmature = CCArmature:create(strPath, strName)
                    self.pHeadArmature:getAnimation():play(touName, -1, -1, 1)
                    pSelfArmature:addBone(pParentBone, self.pHeadArmature, false)
                end
            end
            -- if
        end
        -- for

        -- 武器
    elseif pSuitInfo.type == g_lglobal.tConstant['ITEM_TYPE_WEAPON'] then
        if true == isWear then
            self.weaponId = pSuitInfo.id
        else
            self.weaponId = 0
        end
        self:setWeaponId(self.weaponId)

        self:lInitWeaponInfo(pSuitInfo)
        pParentBone = pSelfArmature:getBone("wuqi_1")

        if nil ~= pParentBone then
            pSelfArmature:removeAllChildBone(pParentBone)

            -- 穿上
            if true == isWear then
                pArmature = CCArmature:create(strPath, strName)
                pArmature:getAnimation():playWithIndex(0, -1, -1, 1)
                pSelfArmature:addBone(pParentBone, pArmature, false)
            end
        end

        pParentBone = pSelfArmature:getBone("wuqi_2")

        if nil ~= pParentBone then
            pSelfArmature:removeAllChildBone(pParentBone)

            -- 穿上
            if true == isWear then
                pArmature = CCArmature:create(strPath, strName)
                pArmature:getAnimation():playWithIndex(0, -1, -1, 1)
                pSelfArmature:addBone(pParentBone, pArmature, false)
            end
        end

        -- 衣服
    elseif pSuitInfo.type == g_lglobal.tConstant['ITEM_TYPE_BODY'] then
        if true == isWear then
            self.clothingId = pSuitInfo.id
        else
            self.clothingId = 0
        end
        self:setClothingId(self.clothingId)

        -- 衣服部位名称
        local clothName = ""
        local tmpClothName = ""
        -- vector<string>
        local clothNames = self:getRoleInfo().bodyParts
        local nameLen = clothNames:size()

        for i = 0, nameLen - 1 do
            clothName = clothNames[i]
            pParentBone = pSelfArmature:getBone(clothName)

            if nil ~= pParentBone then
                pSelfArmature:removeAllChildBone(pParentBone)
                -- 穿上
                if true == isWear then
                    pArmature = CCArmature:create(strPath, strName)
                    pArmature:getAnimation():play(clothName, -1, -1, 1)
                    pSelfArmature:addBone(pParentBone, pArmature, false)
                end
            else
                tmpClothName = clothNames[i]
                tmpClothName = tmpClothName .. "_1"
                pParentBone = pSelfArmature:getBone(tmpClothName)

                if nil ~= pParentBone then
                    pSelfArmature:removeAllChildBone(pParentBone)

                    -- 穿上
                    if true == isWear then
                        pArmature = CCArmature:create(strPath, strName)
                        pArmature:getAnimation():play(clothName, -1, -1, 1)
                        pSelfArmature:addBone(pParentBone, pArmature, false)
                    end
                end

                tmpClothName = clothNames[i]
                tmpClothName = tmpClothName .. "_2"
                pParentBone = pSelfArmature:getBone(tmpClothName)

                if nil ~= pParentBone then
                    pSelfArmature:removeAllChildBone(pParentBone)
                    -- 穿上
                    if true == isWear then
                        pArmature = CCArmature:create(strPath, strName)
                        pArmature:getAnimation():play(clothName, -1, -1, 1)
                        pSelfArmature:addBone(pParentBone, pArmature, false)
                    end
                end
            end
            -- else
        end
        -- for

    end
    -- if

    if true == reset then
        if self.aniMode == DEF_HERO_MODE_E then
            self:setAnimation(DNDHero.DEF_FLOAT_WEAR_SUIT, true)
        else
            self:setAnimation(DNDHero.DEF_WEAR_SUIT, true)
        end
    end
end

-- Parameter : ORIGINALGOODS*
function LDNDHero:lInitWeaponInfo(suitInfo)
    local pWeaponShow = g_lglobal.lGetWeaponShowByShopId(suitInfo.id)
    if nil == pWeaponShow then return end

    -- 设置武器炮弹信息
    if self.aniMode == DEF_HERO_MODE_B or self.aniMode == DEF_HERO_MODE_D then
        local bulletInfo = self:getBulletInfo()
        local jobType = self:getJobType()

        -- 炮弹信息 - 飞行特效
        if pWeaponShow.effect_fly == "" then
            if jobType == DEF_JOB_2 then
                bulletInfo.aniName = "Eff_Zidan_Pao1_Fei"
            else
                bulletInfo.aniName = "Eff_J_A_Feixing_Q"
            end
        else
            bulletInfo.aniName = pWeaponShow.effect_fly
        end

        -- 炮弹信息 - 爆炸特效
        if pWeaponShow.effect_bomb == "" then
            if jobType == DEF_JOB_2 then
                bulletInfo.explodeName = "Eff_Zidan_Pao_Bao"
            else
                bulletInfo.explodeName = "Eff_J_A_Baozha_Q"
            end
        else
            bulletInfo.explodeName = pWeaponShow.effect_bomb
        end

        -- 炮弹信息 - 发射特效
        bulletInfo.stAniName = pWeaponShow.effect_shoot
        bulletInfo.audioShoot = pWeaponShow.sound_shoot
        bulletInfo.audioExplode = pWeaponShow.sound_bomb
        bulletInfo.audioFly = pWeaponShow.sound_fly
        bulletInfo.audioFlyMusicId = 0
        -- 武器爆炸贴图
        bulletInfo.brokenMark = pWeaponShow.broken_mark
        --[[
        if suitInfo.brokenMark ~= "" then
            bulletInfo.brokenMark = suitInfo.brokenMark
        end
        --]]


        local mapInfo = g_lglobal:lGetBattleGlobal():getCurrMapInfo();
        if nil ~= mapInfo then
            local mapType = mapInfo.type

            -- 创建武器爆炸贴图
            if mapType == DEF_MAP_TYPE_NORMAL or mapType == DEF_CHAPTER_TYPE_GUILPWAR then

                self:createBrokenMark(bulletInfo.brokenMark)
            end
        end


        -- 设置炮弹信息
        self:setBulletInfo(bulletInfo)

        -- 设置原始炮弹信息
        self:setOrgBulletInfo(bulletInfo)

    end
    -- if
end

-- 切换英雄
function LDNDHero:lOnChangeHero(index)
    --cclog("lONChangeHero"..index);
    if self.currHeroIndex == index then
        return;
    end
    -- 切换英雄时，重置相关参数
    self.pBoneAnchor = nil

    -- 如果不是隐身状态，或者是我的队友时，显示特效
    if false == self:getIsHide() or true == g_lglobal:isMeCamp(self:getCamp()) then
        self:lShowJumpEffect()
    end

    local callback = function()
        self:onChangeHeroComplete(0)
    end
    _.scheduleOnce(self, callback, 0.2)

    local vMultBuildInfo = self:getVMultBuildInfo()
    local infoLen = vMultBuildInfo:size()

    if index >= infoLen then
        index = 0; 
    end
    self.currHeroIndex = index
    self:setCurrHeroIndex(index)
    -- BUILDNEWHEROINFO
    local multInfo = vMultBuildInfo[index]
    multInfo = clscast(multInfo, "BUILDNEWHEROINFO")
    -- 更新外装道具技能ID
    local vPropSkillIds = self:getPropSkillIds()
    vPropSkillIds[DEF_CLOTH_PROP_INDEX] = multInfo.pretendSkillId
    self:setPropSkillIds(vPropSkillIds)
    vPropSkillIds:delete()
    -- 动作更新 CCArmature*
    local aniId = self.pSelfSprite:getCurrentAniId()
    local keyArr = self.pSelfSprite:getAniArmatureDTNY():allKeys()
    xpcall(function() 
        for i = 0, keyArr:count() - 1 do
            local key = clscast(keyArr:objectAtIndex(i), 'CCInteger'):getValue()
            local pThisAnimation = self.pSelfSprite:getAniArmatureDTNY():objectForKey(key)
            if nil ~= pThisAnimation then
                _.removeFromParentAndCleanup(pThisAnimation)
            end
        end
    end, function() 
        cclog("LDNDHero:lOnChangeHero(index) is error.")
    end)

    self.pSelfSprite:changeArmature(clscast(multInfo.pArmature, 'CCArmature'))
    self:lInitAniInfo(multInfo)
    self:lOnChangeHeroAttributes(multInfo)

    -- 如果是公会掠夺战，需要更新玩家昵称和等级
    if true == self.pBattleGlobal:lIsGuildRobBattle() then
        local pName = self:lGetGameLayer():getGameScene():getNotScaleLayer():lGetNameByPlayerId(self:getPlayerId())

        if nil ~= pName then
            local pTitle = clscast(pName:getChildren():objectAtIndex(0), 'DNDPlayerTitle')
            if nil ~= pTitle then 
                pTitle:setName(multInfo.name)
                pTitle:setLevel(multInfo.level) 
            end
        end
    end

    -- 保证与前一个动作方向一致
    self:setFlipX(self:getFace() == DEF_FACE_LEFT)
    self:lOnChangePetActived()
    local pHudLayer = self:lGetHudLayer()

    -- 更新外装技能
    if true == g_lglobal:lIsMe(self:getPlayerId()) then
        self:lOnChangePretendSkill()
        pHudLayer:lChangeClothSkill()
        pHudLayer:lOnChangePetSkill()

        if self:getCtrlType() == DEF_WB_CTRL_SELF then pHudLayer:lOpenBar() end
    end

    -- 更新头像
    pHudLayer:updateChangeHeroIcon(self, index)
    pHudLayer:updateHud()
    self:lGetGameLayer():setAIStatus(DEF_AI_WAIT)
end

-- 重新设定英雄属性
function LDNDHero:lOnChangeHeroAttributes(info)
    self:setMaxHP(info.maxHp)
    self:setHP(info.hp)
    self:setAttack(info.attack)
    self:setOrgAttack(info.orgAttack)
    self:setDefence(info.defence)
    self:setOrgDefence(info.orgDefence)
    self:setLuckyValue(info.luckyValue)
    self:setCrit(info.crit)
    self:setPlayerName(info.name)
    self:setLevel(info.level)
end

function LDNDHero:lOnChangePretendSkill()
    if self:getCharaType() ~= DEF_WB_PLAYER then return end

    local pHudLayer = self:lGetHudLayer()
    -- 关闭引导
    pHudLayer:showTeachPropSkill(false, DEF_CLOTH_PROP_INDEX)
    -- 外装技能槽 cocos2d::ui::UIImageView*
    local pImgProps = clscast(pHudLayer:lGetClothImgProps(), 'CCNode')
    pImgProps:setVisible(false)
    pImgProps:removeNodeByTag(DEF_TAG_PROPS)
    -- 是否有外装技能
    local pBuildInfo = self:getCurrBuildInfo()
    -- SKILL_PARAMS*
    local pSkillParams = pBuildInfo.pPretendSkillParams
    if nil == pSkillParams then return end

    local starLimit = g_lglobal:lGetConfig('pretendPropStarLimit')
    local hasClothSkill = pBuildInfo.pretendStar >= starLimit
    -- SKILLINFO*
    local pSkillInfo = g_lglobal:getSkillById(pSkillParams.id)
    if false == hasClothSkill or nil == pSkillInfo then return end

    -- 创建图标 CCSprite*
    local pImgSkill = CCSprite:create(UI_PATH_HEAD .. pSkillInfo.icon)
    if nil == pImgSkill then pImgSkill = CCSprite:create(UI_GOODS_PATH .. "nomal.png") end

    pImgSkill:setOpacity(0)
    local pFadeIn = CCFadeIn:create(1.0)
    pImgSkill:runAction(pFadeIn)
    -- 定义tag，用于寻找该节点
    pImgSkill:setTag(DEF_TAG_PROPS)
    pImgProps:setVisible(true)
    pImgProps:addNode(pImgSkill)
    -- 设置技能ID
    local pParam = DNDParams:create(pSkillInfo.id)
    pImgProps:setUserObject(pParam)

    if self:lGetGameLayer():getRoundNum() > 1 then
        -- 显示还需要等待多少回合才能再用
        self:lInitClothSkillNumber(clscast(pImgProps, 'ImageView'))
        local cd = pSkillParams.currCd + 1

        if cd <= 0 or pSkillParams.isNew then
            _.removeFromParentAndCleanup(self.pClothSkillNumber)
            CC_SAFE_RELEASE(self.pClothSkillNumber)
            self.pClothSkillNumber = nil
            pHudLayer:lSetTouchEnabledImgProps(true, pImgProps)
        else
            pHudLayer:lSetTouchEnabledImgProps(false, pImgProps)
            self.pClothSkillNumber:setNum(cd)
        end

    else
        self:initPretendSkillCd()
        pHudLayer:lSetTouchEnabledImgProps(pSkillParams.skillCount > 0, pImgProps)
    end

    -- 技能可用数量在DNDHud::lChangeClothSkill()中处理
    if pSkillParams.skillCount <= 0 then
        pHudLayer:lSetTouchEnabledImgProps(false, pImgProps)
    end

end

-- 切换英雄时，激活宠物
function LDNDHero:lOnChangePetActived()
    local pPet = nil
    local petAry = self:getPetAry()
    local petLen = petAry:count()

    for i = 0, petLen - 1 do
        pPet = clscast(petAry:objectAtIndex(i), 'CCNode')
        local pParam = clscast(pPet:getUserObject(), 'DNDParams')

        if nil ~= pPet and 'isPet' == pParam:getString() then
            pPet = clscast(pPet, 'DNDPet')
            if i == self.currHeroIndex then
                pPet:setIsActived(true)
                local iOpacity = clscast(self, 'CCNode'):getOpacity()
                clscast(pPet, 'DNDSprite'):setOpacity(iOpacity)
                pPet:setIsHide(self:getIsHide())
                clscast(pPet, 'CCSprite'):setVisible(clscast(self, 'CCNode'):isVisible())
            else
                pPet:setIsActived(false)
                clscast(pPet, 'DNDSprite'):setOpacity(0)
                clscast(pPet, 'CCSprite'):setVisible(false)
            end
        end
    end
    -- for
end

-- 显示战魂
function LDNDHero:lShowZhanHun()
    -- ZHSHOW*
    local pZhInfo = g_lglobal:getZhInfoByPretnedIdAndLevel(self:getCurrBuildInfo().pretendId, self:getCurrBuildInfo().zhLevel)
    local strName = ""
    local zhEffectName =(nil ~= pZhInfo and pZhInfo.sEffect or "")
    local boneNameQ = "chibang_q"
    local boneNameH = "chibang_h"
    local pArmature = clscast(self, 'DNDSprite'):getArmature()
    local pParentBoneQ = pArmature:getBone(boneNameQ)
    local pParentBoneH = pArmature:getBone(boneNameH)

    if nil ~= pParentBoneQ then pArmature:removeAllChildBone(pParentBoneQ) end
    if nil ~= pParentBoneH then pArmature:removeAllChildBone(pParentBoneH) end

    if zhEffectName ~= "" then
        -- 前特效
        strName = zhEffectName .. "_q.ccbi"
        self:removeBoneEffect(strName, boneNameQ)
        self:showBoneEffect(strName, boneNameQ, nil)
        -- 后特效
        strName = zhEffectName .. "_h.ccbi"
        self:removeBoneEffect(strName, boneNameH)
        self:showBoneEffect(strName, boneNameH, nil)
    end
end

-- 大招跳起特效
function LDNDHero:lShowJumpEffect()
    -- 隐藏英雄
    self.pSelfNode:setVisible(false)
    local effectName = self:getRoleInfo().effKillUp
    local spEffect = DNDUiHelper:createCCBEffect(effectName)
    spEffect:autoRemoveAnimation(true)
    spEffect:setPosition(ccp(self.pSelfNode:getPositionX(), self.pSelfNode:getPositionY() -40.0))
    clscast(self:lGetGameLayer(), 'CCNode'):addChild(spEffect)
    -- 播放音效
    local soundPath = DEF_SOUND_PATH_BATTLE .. "qie_juese"
    DNDAudioManager:shareAudio():PlaySound(soundPath)
end

--[[************************************
-- Method:    showLandingEffect
-- Returns:   void
-- Qualifier: 大招结束，降落特效
--************************************]]
function LDNDHero:lShowLandingEffect()
    local pEffect = DNDUiHelper:createCCBEffect(self:getRoleInfo().effKillUp)
    local pEffectNode = clscast(pEffect, 'CCNode')
    pEffect:runAnimationsForSequenceNamed("b")
    pEffectNode:setPositionX(self.pSelfNode:getPositionX())
    pEffectNode:setPositionY(self.pSelfNode:getPositionY() -40.0)
    pEffectNode:setAnchorPoint(ccp(.5, .5))

    -- 如果是隐身状态，并且不是我的队友时，隐藏特效
    if true == self:getIsHide() and false == g_lglobal:isMeCamp(self:getCamp()) then
        pEffect:setVisible(false)
    end

    clscast(self:lGetGameLayer(), 'CCNode'):addChild(pEffect)
    local callback = function()
        self:lOnLandingComplete()
    end
    _.scheduleOnce(self, callback, 0.3)
end

function LDNDHero:lOnLandingComplete()
    -- 英雄出现
    if false == self:getIsHide() or g_lglobal:isMeCamp(self:getCamp()) then
        self.pSelfNode:setVisible(true)
    end

    self:ClearTAttackEffectIfDead()
    self:lOnChangePetActived()
    -- MAP_INFO*
    local pMapInfo = self.pBattleGlobal:getCurrMapInfo()

    if nil ~= pMapInfo and pMapInfo.type == DEF_MAP_TYPE_PVE then
        clscast(self:lGetGameLayer(), 'DNDLayerPveGameFront'):checkHideFriendAssist()
    end

    self:lGetGameLayer():setAIStatus(DEF_AI_NONE)
end

function LDNDHero:lOnEndBigSkill()
    if false == self:getIsHide() or g_lglobal:isMeCamp(self:getCamp()) then
        self.pSelfNode:setVisible(true)
    end

    self:setIsBigSkill(false)
    self:lGetGameLayer():setIsUsingBigSkill(false)
    local pMapInfo = self.pBattleGlobal:getCurrMapInfo()

    if nil ~= pMapInfo then
        if pMapInfo.type == DEF_MAP_TYPE_PVE then
            clscast(self:lGetGameLayer(), 'DNDLayerPveGameFront'):checkHideFriendAssist()
        end

        -- 大招后结束游戏
        if pMapInfo.type ~= DEF_MAP_TYPE_NORMAL and true == self:lGetGameLayer():getIsGameOver() then
            clscast(self:lGetGameLayer(), 'DNDLayerPveGameFront'):onPveGameOver()
        end
    end

    local pCurrChara = self:lGetGameLayer():GetCurrentHero()
    local pCurrPlayerId = nil ~= pCurrChara and pCurrChara:getPlayerId() or 0

    -- 机器人AI随机表情
    if nil ~= pCurrChara 
            and pCurrChara:getCtrlType() == DEF_WB_CTRL_AI 
            and pCurrPlayerId == self:getPlayerId() then
        
        local iType = nil ~= pCurrChara.tAttackInfo and LSceneFace.AI_CHAT_HIT or LSceneFace.AI_CHAT_NOTHIT
        local isSend = self:lGetGameLayer():lAISendChatMsg(pCurrChara, iType)
        pCurrChara.isAIShowFace = isSend
    end
end

function LDNDHero:lTouchBeginGameFrontLayer(strTouch, status)
    if true == g_lglobal:lIsBtnControlMode() then return end

    local hudLayer = self:lGetHudLayer()

    if nil == self.spStartTouch then
        -- 开始的点
        self.spStartTouch = CCSprite:create(UI_PATH_HUD .. "yg_xin.png")
        self.spStartTouch:retain()
        self.spStartTouch:setVisible(false)
        hudLayer:addChild(self.spStartTouch, DEF_ZORDER_LABEL)
        -- 拖出的点
        self.spDragTouch = CCSprite:create(UI_PATH_HUD .. "yg_xin.png")
        self.spDragTouch:retain()
        self.spDragTouch:setColor(self.colorActivedDrag)
        self.spDragTouch:setVisible(false)
        hudLayer:addChild(self.spDragTouch, DEF_ZORDER_LABEL)
        -- 状态圆圈
        self.spCircleTouch = CCSprite:create(UI_PATH_HUD .. "yg_quan.png")
        self.spCircleTouch:retain()
        self.spCircleTouch:setVisible(false)
        hudLayer:addChild(self.spCircleTouch, DEF_ZORDER_LABEL)
        -- 设置激活拖动最小距离
        self.iTouchLengthMin = self.spCircleTouch:getContentSize().width * .5

        -- 之间的小点
        local sp = nil
        self.tSpBetweenDot = {}

        for i = 1, self.DEF_BETWEEN_DOT_COUNT do
            sp = CCSprite:create(UI_PATH_HUD .. "shoot_point_O.png")
            sp:retain()
            sp:setColor(self.colorActivedDrag)
            sp:setScale(.5)
            sp:setOpacity(150)
            sp:setVisible(false)
            hudLayer:addChild(sp, DEF_ZORDER_LABEL)
            table.insert(self.tSpBetweenDot, sp)
        end
    end

    local touchPoint = _.strtoccp(strTouch)
    touchPoint = hudLayer:convertToNodeSpaceAR(CCDirector:sharedDirector():convertToGL(touchPoint))
    -- 小圈圈
    self.spStartTouch:setVisible(true)
    self.spStartTouch:setColor(self.colorDisabledDrag)
    self.spStartTouch:setPosition(touchPoint)
    -- 大圈圈
    self.spCircleTouch:setVisible(true)
    self.spCircleTouch:setColor(self.colorDisabledDrag)
    self.spCircleTouch:setPosition(touchPoint)
    self.spCircleTouch:setScale(.2)
    local scaleTo = CCScaleTo:create(.1, 1.0)
    local elastic = CCEaseElasticOut:create(scaleTo)
    self.spCircleTouch:runAction(elastic)
    self:lTouchControlStart(status)
end

function LDNDHero:lTouchHoldGameFrontLayer(strTouch)
    if false == self:getIsTouchControlStarted() or true == g_lglobal:lIsBtnControlMode() then return end

    local touchPoint = _.strtoccp(strTouch)
    local oldTouchPoint = self:getStNormalOldTouchPoint()

    if oldTouchPoint.x == touchPoint.x and oldTouchPoint.y == touchPoint.y then return end

    self:setIsShowPoint(true)
    self:setStNormalOldTouchPoint(touchPoint)
    local pGameLayer = self:lGetGameLayer()
    local hudLayer = self:lGetHudLayer()
    touchPoint = hudLayer:convertToNodeSpaceAR(CCDirector:sharedDirector():convertToGL(touchPoint))
    local spCircleTouch = self.spCircleTouch
    local spStartTouch = self.spStartTouch
    local beginPoint = _.getPosition2(spStartTouch)
    -- 被拖动的小圈圈
    local spDragTouch = self.spDragTouch
    spDragTouch:setVisible(true)
    -- 新手关引导
    local isNewTeach = false

    -- 教学时锁定方向
    local newTeachStep = g_lglobal:getNewTeachStep()
    --[[if newTeachStep == DNDGlobal.DEF_NEWTEACH_GUIDE_SHOOT or
            newTeachStep == DNDGlobal.DEF_NEWTEACH_GUIDE_SKILL or
            newTeachStep == DNDGlobal.DEF_NEWTEACH_GUIDE_ANGER then

    if newTeachStep == DNDGlobal.DEF_NEWTEACH_GUIDE_ANGER then
        isNewTeach = true

        if ccpDistance(touchPoint, beginPoint) >= self.iTouchLengthMin then
            if beginPoint.x - touchPoint.x > 0 then
                local base = (60 + (20 - self.DEF_WB_SHOOT_POWER_BASE) * 3)
                touchPoint.x = beginPoint.x - base
                touchPoint.y = beginPoint.y - base
            else
                touchPoint.x = beginPoint.x
                touchPoint.y = beginPoint.y
            end
        end
    end
    --]]

    -- 拖动的距离
    local touchCenterLength = ccpDistance(touchPoint, beginPoint)
    self:lSetTouchCenterLength(touchCenterLength)
    local ptSpDragTouch = touchPoint

    -- 拖动超出范围时，固定圈的距离
    local maxTouchCircleLenth = g_lglobal:lGetConfig("maxTouchCircleLenth")
    if touchCenterLength > maxTouchCircleLenth then
        local p = ccpNormalize(ccpSub(touchPoint, beginPoint))
        ptSpDragTouch = ccpAdd(beginPoint, ccpMult(p, maxTouchCircleLenth))
    end
    
    _.setPosition(spDragTouch, ptSpDragTouch)

    if touchCenterLength < self.iTouchLengthMin then
        local color = self.colorDisabledDrag
        spStartTouch:setColor(color)
        spCircleTouch:setColor(color)
        spDragTouch:setVisible(false)

        if nil ~= self:getSectorArea() then self:getSectorArea():setVisible(false) end

        -- 隐藏点
        local spDot = nil
        local spPrevDot = nil
        local spBetweenDot = nil

        for i = 0, self.DEF_HERO_MAX_POINT - 1 do
            spDot = self:getDotSprite(i)
            if nil ~= spDot then spDot:setVisible(false) end

            spPrevDot = self:getPrevDotSprite(i)
            if nil ~= spPrevDot then spPrevDot:setVisible(false) end

            spBetweenDot = self.tSpBetweenDot[i + 1]
            if nil ~= spBetweenDot then spBetweenDot:setVisible(false) end
        end

        if true == self:getIsShootReady() then
            self:SendMsgShootCancel()
        end

        self:lCancelShakingGuais()
        self:lSetPowerEffectPercent(0)
        -- 隐藏力度显示
        self:lShowPowerEffect(false)

    else -- 0
        if newTeachStep == DEF_NEWTEACH_GUIDE_SHOOT then
            hudLayer:lCloseTeachConversation()
        end

        local ptDis = ccpNormalize(ccpSub(ptSpDragTouch, beginPoint))
        ptDis = ccpMult(ptDis, ccpDistance(ptSpDragTouch, beginPoint) / 5)
        local spBetweenDot = nil

        for i = 1, #self.tSpBetweenDot do
            local pt = ccpAdd(beginPoint, ccpMult(ptDis, i + 1))
            spBetweenDot = self.tSpBetweenDot[i]
            _.setPosition(spBetweenDot, pt)
            spBetweenDot:setVisible(true)
        end

        local color = self.colorActivedDrag
        spStartTouch:setColor(color)
        spCircleTouch:setColor(color)
        self:lStShooReady()
        -- 拖动点
        local ptTouch = touchPoint
        -- 拖动超出上限
        if touchCenterLength > self.TOUCH_LENGTH_MAX then
            touchCenterLength = self.TOUCH_LENGTH_MAX
            self:lSetTouchCenterLength(touchCenterLength)
            local p = ccpNormalize(ccpSub(touchPoint, beginPoint))
            ptTouch = ccpAdd(beginPoint, ccpMult(p, self.TOUCH_LENGTH_MAX))
        end

        -- 新手关卡刚进来时，这个scale不正常，写死它
        local gameLayerScale = isNewTeach and 0.4 or _.getScale(pGameLayer)
        local speedDirector = ccpSub(beginPoint, ptTouch)
        local iCalc = touchCenterLength * gameLayerScale
        speedDirector.x = speedDirector.x / iCalc
        speedDirector.y = speedDirector.y / iCalc

        if touchCenterLength < self.DEF_WB_SHOOT_POWER_MIN then
            touchCenterLength = self.DEF_WB_SHOOT_POWER_MIN
            self:lSetTouchCenterLength(touchCenterLength)
        end

                

        local rate = (touchCenterLength - self.DEF_WB_SHOOT_POWER_MIN) / (self.TOUCH_LENGTH_MAX - self.DEF_WB_SHOOT_POWER_MIN)
        local st_shoot_power = rate * self.DEF_WB_SHOOT_POWER_BASE
        self:setStShootSpeed(ccp(speedDirector.x * st_shoot_power, speedDirector.y * st_shoot_power))
        -- 设置方向
        self:SetLeftRight(speedDirector.x < 0 and DEF_FACE_LEFT or DEF_FACE_RIGHT)
        local speedDirectorInNode = speedDirector
        local toNodeTranf = self.pSelfNode:parentToNodeTransform()
        toNodeTranf.tx = 0
        toNodeTranf.ty = 0
        speedDirectorInNode = CCPointApplyAffineTransform(speedDirectorInNode, toNodeTranf)
        local gravityFly = pGameLayer:lGetGravityFly()
        local g = ccp(gravityFly.x, gravityFly.y)
        g = CCPointApplyAffineTransform(g, toNodeTranf)
        -- 更新特效坐标
        self:lUpdateSpecialBehindEffectPos()
        -- 转为世界坐标
        local ptWorld = self:lGetWorldShootPoint()
        -- 抛物线起点，hero坐标系
        local p = _.convertToNodeSpace(self, ptWorld)
        local sectorPos = ccpMult(p, .8)
        local speed = speedDirectorInNode
        speed.x = speed.x * st_shoot_power
        speed.y = speed.y * st_shoot_power
        
        local pointCount = 0
        self.pointsUsedCount = 0
        -- 真正的发射点（解决发射点偏离英雄太远，导致炮弹可以穿过障碍物）
        local realStartPos = p

        -- 计算真正的发射点
        for i = 0, 2 do
            speed = ccpAdd(speed, g)
            realStartPos = ccpSub(realStartPos, speed)
        end

        local scaleFactor = CCDirector:sharedDirector():getContentScaleFactor()

        for i = 0, 69 do
            local tmp = ccp(p.x / scaleFactor, p.y / scaleFactor)

            if false == (pointCount > 0 and ccpLength(ccpSub(tmp, self.tPoints[pointCount - 1])) * gameLayerScale < 32.0) then                
                self.tPoints[pointCount] = tmp
                self.tDisPoints[pointCount] = tmp
                pointCount = pointCount + 1
                self.pointsUsedCount = self.pointsUsedCount + 1

                if self.pointsUsedCount > self.maxDotPoint then self.pointsUsedCount = self.maxDotPoint end
            end

            speed = ccpAdd(speed, g)
            p.x = p.x + speed.x
            p.y = p.y + speed.y

            if i < self.maxDotPoint then
                self:getDotSprite(i):setVisible(false)
                self:getPrevDotSprite(i):setVisible(false)
            end
        end

        -- 把世界坐标转为gameFrontLayer的坐标系
        local ptGameFront = _.convertToNodeSpace(pGameLayer, _.convertToWorldSpace(self, realStartPos))
        -- 发射起点
        self:setStShootStartPos(ptGameFront)
        local vx, vy = 0, 0
        local ptX, ptY = 0, 0
        local disPtX, disPtY = 0, 0
        local ptMoveTimeMax = self.iPointMoveTimeMax
        local ptMoveTime = self.iPointMoveTime

        for i = 0, self.pointsUsedCount - 2 do
            ptX, ptY = _.ccptoxy(self.tPoints[i + 1])
            disPtX, disPtY = _.ccptoxy(self.tDisPoints[i])
            vx = ptX - disPtX
            vy = ptY - disPtY
            vx = vx / ptMoveTimeMax
            vy = vy / ptMoveTimeMax
            self.tDisPoints[i] = ccp(disPtX + vx * ptMoveTime, disPtY + vy * ptMoveTime)
            self.tXv[i] = vx
            self.tYv[i] = vy

            if i < self.pointsUsedCount - 1 then
                self:getDotSprite(i):setVisible(true)
            end
        end

        for i = 0, self.prevPointsUsedCount - 2 do
            self:getPrevDotSprite(i):setVisible(true)
        end

        self:setZoomScreenTimer(self:getDetaTime())
        local angle = self:lshowShootAngle(ptTouch, beginPoint)
        
        -- 拖动力度显示
        self:lSetPowerEffectPercent(st_shoot_power)
        self:lCheckShakingGuais(pointCount)
        -- 显示发射扇形区域
        local subType = 0

        local vItemSkillParams = self:getItemSkillParams()
        for i = 0, vItemSkillParams:size() - 1 do
            subType = vItemSkillParams[i].subType

            if subType == DNDItemSkill.E_SUBTYPE_PHL or subType == DNDItemSkill.E_SUBTYPE_THOUSAND_SHOT then
                local pSectorArea = self:getSectorArea()
                if nil == pSectorArea then
                    pSectorArea = CCProgressTimer:create(CCSprite:create(UI_PATH_HUD .. "yg_quan.png"))
                    pSectorArea:retain()
                    pSectorArea:setType(kCCProgressTimerTypeRadial)
                    pSectorArea:setScale(5.0)
                    pSectorArea:setColor(ccc3(255, 255, 0))
                    _.addChild(self, pSectorArea, -1)
                    self:setSectorArea(pSectorArea)
                end

                _.setPosition(pSectorArea, sectorPos)
                pSectorArea:setRotation(angle - vItemSkillParams[i].attackDivideNum * 4)
                local iPercent = ((vItemSkillParams[i].attackDivideNum * 8) / 360) * 100
                pSectorArea:setPercentage(iPercent)
                pSectorArea:setVisible(true)
                break
            end
        end
       
    end --else 0
end

function LDNDHero:lTouchControlStart(status)
    self:sendMsgToPet(DNDPet.DEF_ST_TOUCH_START)

    if false == g_lglobal:lIsBtnControlMode() then
        -- 显示按住主角特效
        if true == self:getIsBigSkill() then
            self:showCcbiEffect(self.getRoleInfo().effAngerClick)
        else
            self:showCcbiEffect(self:getRoleInfo().effClick)
        end
    end

    self:lSetTouchCenterLength(0)
    self:setIsShootReady(false)
    self:setIsTouchControlStarted(true)
    self:setStNormalOldTouchPoint(ccp(-1, -1))
    self:setIsShowPoint(true)
    self.iPointMoveTime = 0

    if true == self:checkRunStatus(status) then
        self:setRunStatus(DNDHero.DEF_ST_NORMAL)
        self:setIsEndEvent(true)
   end

    self:lGetHudLayer():hideSkillTeach(true)
end

function LDNDHero:lOnTouchControlEnd(shoot)
-- [[
    if nil == self:lGetGameLayer() or true == self:lGetGameLayer():getIsGameOver() then
        return
    end

    self:setIsLockZoomScreen(false)
    if nil ~= self:getSectorArea() then self:getSectorArea():setVisible(false) end

    self:lCancelShakingGuais()
    -- 宠物事件
    self:sendMsgTouchEndToPet(shoot)

    if nil ~= self:getReadyEffect() then
        self:getReadyEffect():setVisible(false)
    end
    --]]

    if nil ~= self.spStartTouch then
        self.spStartTouch:setVisible(false)
        self.spDragTouch:setVisible(false)
        self.spCircleTouch:setVisible(false)
    end

    -- 隐藏力度显示
    self:lShowPowerEffect(false)

    -- [[
    if true == self:getIsEndEvent() then
        self:endCurrentEvent()
        self:setIsEndEvent(false)
    end

    -- 取消开炮的准备状态，恢复普通状态
    self:SendMsgNormal()
    self:setIsTouchControlStarted(false)
    self:setIsShowPoint(false)
    self:setShowBulletOutXy(false)
    self:setIsShootReady(false)
    self:setZoomScreenTimer(.0)
    

    local dot, prevDot = nil, nil

    for i = 0, self.DEF_HERO_MAX_POINT - 1 do
        dot = self:getDotSprite(i)
        prevDot = self:getPrevDotSprite(i)
        
        -- 记录上一局的抛物线轨迹,真的发射才记录
        if nil ~= prevDot and nil ~= dot then
            if true == shoot then
                prevDot:setPosition(dot:getPosition())
            end

            prevDot:setScale(dot:getScale())
            prevDot:setVisible(false)
            dot:setVisible(false)
        end
    end
    --]]
    if nil ~= self.tSpBetweenDot then
        for k, v in pairs(self.tSpBetweenDot) do
            v:setVisible(false)
        end
    end

    self.prevPointsUsedCount = self.pointsUsedCount
    --return g_lglobal.tConstant.NOT_IMPL
end

function LDNDHero:lSetTouchCenterLength(iLen)
    self.iTouchCenterLength = iLen
    self:setTouchCenterLength(iLen)
end

function LDNDHero:lIsShoot()
    if self:getCtrlType() == DEF_WB_CTRL_AI or 
        self:getPlayerId() ~= g_lglobal:getAccount():getPlayer():getPlayerId() or
        self.iTouchCenterLength > self.iTouchLengthMin then
            return true
    end
    
    return false
end

-- 按钮操作模式处理
function LDNDHero:lBtnShootHandler(iPercent, iAngle)

    self:setIsShowPoint(true)
    local pGameLayer = self:lGetGameLayer()
    local beginPoint = self:lGetWorldShootPoint()

    -- 拖动长度
    local touchCenterLength = iPercent * (self.TOUCH_LENGTH_MAX * 0.01)
    self:lSetTouchCenterLength(touchCenterLength) 

    local r = math.rad(iAngle)
    local touchX = beginPoint.x - touchCenterLength * math.sin(r)
    local touchY = beginPoint.y - touchCenterLength * math.cos(r)   
        
    local rate = touchCenterLength / self.TOUCH_LENGTH_MAX
    local shootPower = rate * LDNDHero.DEF_WB_SHOOT_POWER_BASE * 0.6

    local speedDirector = ccpSub(beginPoint, ccp(touchX, touchY))
    -- 新手关卡刚进来时，这个scale不正常，写死它
    local gameLayerScale = isNewTeach and 0.4 or _.getScale(pGameLayer)
    local iCalc = touchCenterLength * gameLayerScale
    speedDirector.x = speedDirector.x / iCalc
    speedDirector.y = speedDirector.y / iCalc

    self:setStShootSpeed(ccp(speedDirector.x * shootPower, speedDirector.y * shootPower))
    local speedDirectorInNode = speedDirector
    local toNodeTranf = self.pSelfNode:parentToNodeTransform()
    toNodeTranf.tx = 0
    toNodeTranf.ty = 0
    speedDirectorInNode = CCPointApplyAffineTransform(speedDirectorInNode, toNodeTranf)
    local gravityFly = pGameLayer:lGetGravityFly()
    local g = ccp(gravityFly.x, gravityFly.y)
    g = CCPointApplyAffineTransform(g, toNodeTranf)
    -- 转为世界坐标
    local ptWorld = self:lGetWorldShootPoint()
    -- 抛物线起点，hero坐标系
    local p = _.convertToNodeSpace(self, ptWorld)
    local sectorPos = ccpMult(p, .8)
    local speed = speedDirectorInNode
    speed.x = speed.x * shootPower
    speed.y = speed.y * shootPower
        
    local pointCount = 0
    self.pointsUsedCount = 0
    -- 真正的发射点（解决发射点偏离英雄太远，导致炮弹可以穿过障碍物）
    local realStartPos = p

    -- 计算真正的发射点
    for i = 0, 2 do
        speed = ccpAdd(speed, g)
        realStartPos = ccpSub(realStartPos, speed)
    end

    local scaleFactor = CCDirector:sharedDirector():getContentScaleFactor()

    for i = 0, 69 do
        local tmp = ccp(p.x / scaleFactor, p.y / scaleFactor)

        if false == (pointCount > 0 and ccpLength(ccpSub(tmp, self.tPoints[pointCount - 1])) * gameLayerScale < 32.0) then            
            self.tPoints[pointCount] = tmp
            self.tDisPoints[pointCount] = tmp
            pointCount = pointCount + 1
            self.pointsUsedCount = self.pointsUsedCount + 1

            if self.pointsUsedCount > self.maxDotPoint then self.pointsUsedCount = self.maxDotPoint end
        end

        speed = ccpAdd(speed, g)
        p.x = p.x + speed.x
        p.y = p.y + speed.y

        if i < self.maxDotPoint then
            self:getDotSprite(i):setVisible(false)
            self:getPrevDotSprite(i):setVisible(false)
        end
    end

    -- 把世界坐标转为gameFrontLayer的坐标系
        local ptGameFront = _.convertToNodeSpace(pGameLayer, _.convertToWorldSpace(self, realStartPos))
        -- 发射起点
        self:setStShootStartPos(ptGameFront)
        local vx, vy = 0, 0
        local ptX, ptY = 0, 0
        local disPtX, disPtY = 0, 0
        local ptMoveTimeMax = self.iPointMoveTimeMax
        local ptMoveTime = self.iPointMoveTime

        for i = 0, self.pointsUsedCount - 2 do
            ptX, ptY = _.ccptoxy(self.tPoints[i + 1])
            disPtX, disPtY = _.ccptoxy(self.tDisPoints[i])
            vx = ptX - disPtX
            vy = ptY - disPtY
            vx = vx / ptMoveTimeMax
            vy = vy / ptMoveTimeMax
            self.tDisPoints[i] = ccp(disPtX + vx * ptMoveTime, disPtY + vy * ptMoveTime)
            self.tXv[i] = vx
            self.tYv[i] = vy

            if i < self.pointsUsedCount - 1 then
                self:getDotSprite(i):setVisible(true)
            end
        end

        for i = 0, self.prevPointsUsedCount - 2 do
            self:getPrevDotSprite(i):setVisible(true)
        end

        self:setZoomScreenTimer(self:getDetaTime())
        
        -- 拖动力度显示
        self:lSetPowerEffectPercent(st_shoot_power)
        self:lCheckShakingGuais(pointCount)
        -- 显示发射扇形区域
        local subType = 0

        local vItemSkillParams = self:getItemSkillParams()
        for i = 0, vItemSkillParams:size() - 1 do
            subType = vItemSkillParams[i].subType

            if subType == DNDItemSkill.E_SUBTYPE_PHL or subType == DNDItemSkill.E_SUBTYPE_THOUSAND_SHOT then
                local pSectorArea = self:getSectorArea()
                if nil == pSectorArea then
                    pSectorArea = CCProgressTimer:create(CCSprite:create(UI_PATH_HUD .. "yg_quan.png"))
                    pSectorArea:retain()
                    pSectorArea:setType(kCCProgressTimerTypeRadial)
                    pSectorArea:setScale(5.0)
                    pSectorArea:setColor(ccc3(255, 255, 0))
                    _.addChild(self, pSectorArea, -1)
                    self:setSectorArea(pSectorArea)
                end

                _.setPosition(pSectorArea, sectorPos)
                pSectorArea:setRotation(iAngle - vItemSkillParams[i].attackDivideNum * 4)
                local iPercent = ((vItemSkillParams[i].attackDivideNum * 8) / 360) * 100
                pSectorArea:setPercentage(iPercent)
                pSectorArea:setVisible(true)
                break
            end
        end
end

function LDNDHero:lGetWorldShootPoint()
    -- 转为世界坐标
    local ptWorld = ccp(0, 0)
    local shootPointObj = clscast(self:getShootpointNode():getUserObject(), 'CCNode')

    if nil ~= shootPointObj then
        ptWorld = _.convertToWorldSpace(shootPointObj, ccp(0, 0))
    else
        -- 取发发射点骨骼
        local bone = self.pSelfSprite:getArmature():getBone("shootpoint")
        if nil == bone then return end

        ptWorld = _.convertToWorldSpaceAR(bone, ccp(0, 0))
    end

    return ptWorld
end

-- 设置显示射击角度
function LDNDHero:lshowShootAngle(touchPoint, beginPoint)
    local lenY = touchPoint.y - beginPoint.y
    local lenX = touchPoint.x - beginPoint.x
    local tanYX = math.abs(lenY) / math.abs(lenX)
    local angle = math.atan(tanYX) * 180 / math.pi
    local quadData = {}
    quadData.iAngle = angle

    -- 第一象限
    if lenY > 0 and lenX > 0 then
        quadData.iArea = 1
        angle = 270 - angle --  180 + (90 - angle)
    -- 第二象限
    elseif lenY > 0 and lenX < 0 then
        quadData.iArea = 2
        angle = angle + 90
    -- 第三象限
    elseif lenY < 0 and lenX < 0 then
        quadData.iArea = 3
        angle = 90 - angle
    -- 第四象限
    elseif lenY < 0 and lenX > 0 then
        quadData.iArea = 4
        angle = angle - 90
    elseif lenY > 0 and lenX == 0 then
        quadData.iArea = 1
        angle = -180
        quadData.iAngle = 90
    else
        return angle
    end
        
    self:lShowAngle(quadData)
    -- 处理英雄站在斜坡，角度变化的问题
    angle = self:lUpdateEffectRotation(angle)

    return angle
end

function LDNDHero:lUpdateEffectRotation(iAngle)
    -- 处理英雄站在斜坡，角度变化的问题
    iAngle = iAngle - self.pSelfNode:getRotation()
    self:getSpecialBehindEffect():setRotation(iAngle)
    return iAngle
end

-- 检测抛物线范围内的怪物
function LDNDHero:lCheckShakingGuais(pointCount)
    local pGuaiList = self.pBattleGlobal:getGuaiList()
    local pGuai = nil
    local pt = nil
    local len = pGuaiList:count()

    for n = 0, len - 1 do
        pGuai = clscast(pGuaiList:objectAtIndex(n), 'DNDMonster')

        if pGuai:getCamp() ~= self:getCamp() and true == self.pBattleGlobal:lCanBeAttack(pGuai)
                and true == pGuai:lIsBattleMonster() then

            for i = pointCount - 1, 0, -1 do
                pt = _.convertToWorldSpace(self, self.tDisPoints[i])
                pt = _.convertToNodeSpace(self:lGetGameLayer(), pt)
                local ptDist = ccpSub(pt, _.getPosition2(pGuai))
                local dis = _.getLength(ptDist)

                if dis <= 150 then
                    pGuai:onShaking(true)
                    break
                end
            end
        end
    end

    self:lCancelShakingGuais()
end

-- 取消怪物颤抖
function LDNDHero:lCancelShakingGuais()
    local pGuaiList = self.pBattleGlobal:getGuaiList()
    local pGuai = nil
    local len = pGuaiList:count()

    for n = 0, len - 1 do
        pGuai = clscast(pGuaiList:objectAtIndex(n), 'DNDMonster')

        if true == self.pBattleGlobal:lCanBeAttack(pGuai) and true == pGuai:getIsShaking() then
            pGuai:onShakingComplete()
        end
    end
end

function LDNDHero:lSetScaleFix(scale)
    if ((self.aniMode == DEF_HERO_MODE_C or self.aniMode == DEF_HERO_MODE_E) and self:getPlayerName() ~= "") then
        clscast(self, 'CCNode'):setScale(scale)
        local pNode = clscast(self, 'CCNode'):getChildByTag(9998)
        if nil ~= pNode then
            local fixScale = 1 + 1 - scale
            pNode:setScale(fixScale)
        end
    end
end

function LDNDHero:lSetSpeedScale(speedScale)
    if nil ~= self.pEyeArmature then
        self.pEyeArmature:getAnimation():setSpeedScale(speedScale)
    end

    if nil ~= self.pHeadArmature then
        self.pHeadArmature:getAnimation():setSpeedScale(speedScale)
    end

    if nil ~= clscast(self, 'DNDSprite'):getArmature() then
        self.pSelfSprite:getArmature():getAnimation():setSpeedScale(speedScale)
    end
end

-- 拖动时设置力度百分比
function LDNDHero:lSetPowerEffectPercent(iPower)
    if nil ~= self.pPowerArea then        
        local iPercent = iPower * (30 / self.DEF_WB_SHOOT_POWER_BASE)
        iPercent = iPercent + 34.5
        self.pPowerArea:setPercentage(iPercent)
    end
end

function LDNDHero:lShowNormalEffect()
    if true == g_lglobal:lIsBtnControlMode() then
        local pHudLayer = self:lGetHudLayer()

        self:showCcbiEffect(self:getRoleInfo().effDrag)
        self:lUpdateSpecialBehindEffectPos()
        self:lShowAngle(nil, true)
        self:lUpdateEffectRotation(pHudLayer.iCurrAngle)
    else
        self:showCcbiEffect(self:getRoleInfo().effNormal)
    end
end

-- 拖动时显示角度
function LDNDHero:lShowAngle(quadData, isHide)
    local pA1 = clscast(self.pTxtAngle1:getUserObject(), 'CCLabelBMFont')
    local pA2 = clscast(self.pTxtAngle2:getUserObject(), 'CCLabelBMFont')
    if nil == pA1 or nil == pA2 then return end

    if nil ~= isHide then
        local iScale = isHide == true and 0 or 1
        _.setScale(pA1, iScale)
        _.setScale(pA2, iScale)
        return
    end

    local iAngle = quadData.iAngle
    local iArea = quadData.iArea

    if 1 == iArea or 4 == iArea then
        if 1 == iArea then iAngle = -iAngle end
        if iAngle > -1 and iAngle < 0 then iAngle = 0 end
    
        pA1:setRotation(270 - iAngle)
        pA1:setString(tostring(math.ceil(iAngle)) .. "°") 

        _.setScale(pA1, 1)
        _.setScale(pA2, 0)

    elseif 2 == iArea or 3 == iArea then
        if 2 == iArea then iAngle = -iAngle end
        if iAngle > -1 and iAngle < 0 then iAngle = 0 end

        pA2:setRotation(iAngle + 90)
        pA2:setString(tostring(math.ceil(iAngle)) .. "°")

        _.setScale(pA1, 0)
        _.setScale(pA2, 1)
    end

end

-- 显示、隐藏力度显示表现
function LDNDHero:lShowPowerEffect(isShow)
    if nil ~= self.pPowerEffect then
        _.setVisible(self.pPowerEffect, isShow)
    end

    -- 隐藏昵称
    if nil ~= self.pPlayerName then
        local iOpacity = clscast(self.pPlayerName, 'CCNode'):getOpacity()

        if false == isShow then
            if true == self:getIsHide() then
                DNDUiHelper:setOpacity(self.pPlayerName, 0.5 * 255)
            else
                if true == self.isHidePlayerName then 
                    self.isHidePlayerName = false
                    DNDUiHelper:fadeIn(self.pPlayerName, 0.3)
                end
            end
        else
            if false == self.isHidePlayerName then 
                self.isHidePlayerName = true
                DNDUiHelper:fadeOut(self.pPlayerName, 0.3) 
            end
        end
    end
end

function LDNDHero:lGetEffectPointAtWorldSpaceNative()
    local pt = ccp(0, 0)
    -- 转为世界坐标
    if nil == self.pBoneAnchor then 
        self.pBoneAnchor = clscast(self, 'DNDSprite'):getArmature():getBone("anchorpoint")
        if nil == self.pBoneAnchor then return pt end
    end

    pt = self.pBoneAnchor:convertToWorldSpace(ccp(0, 0))
    return pt
end

function LDNDHero:lGetEffectPointAtWorldSpace()
    return _.ccptostr(self:lGetEffectPointAtWorldSpaceNative())
end

function LDNDHero:lOnResetOutOfScene()
    local orgPos = self:getOrgPosition()
    self:setIsOutOfScene(false)
    clscast(self, 'CCSprite'):setPosition(ccp(orgPos.x, orgPos.y))
    self.pSelfSprite:setMoverPosition(b2Vec2(orgPos.x, orgPos.y))
end

function LDNDHero:lStShooReady()
    if false == self:getIsShootReady() then
        -- 点击大招后，不需要播放此音效
        if false == self:getIsReadyBigskill() and nil ~= self:getRoleInfo() then
            DNDAudioManager:shareAudio():PlaySound(self:getRoleInfo().vSoundRandom)
        end
        
        -- 重置飞行撞击上限
        self.iCurFlyHit = 0
        self:setIsShootReady(true)
        self:SendMsgShootReady()

        if true == g_lglobal:lIsBtnControlMode() then
            self:lShowNormalEffect()
        else
            if true == self:getIsBigSkill() then
            self:showCcbiEffect(self:getRoleInfo().effAngerDrag)
            else
                self:showCcbiEffect(self:getRoleInfo().effDrag)
            end
            -- 力度显示
            if nil == self.pPowerEffect then
                local pPowerEffectNode = CCNode:create()
                self.pPowerEffect = DNDSprite:create()
                self.pPowerEffect:registerCCBNodeObject("imgLidutiao", pPowerEffectNode)

                DNDUiHelper:createCCBEffect("eff_w_lidu.ccbi", self.pPowerEffect)
                _.addChild(self, self.pPowerEffect)

                local pNode = clscast(pPowerEffectNode:getUserObject(), 'CCNode')
                self.pPowerArea = CCProgressTimer:create(CCSprite:create(UI_PATH_EFFECT .. "texture/imgPowerBar2.png"))
                self.pPowerArea:setType(kCCProgressTimerTypeRadial)
                self.pPowerArea:setReverseProgress(true)
                _.setPosition(self.pPowerArea, ccp(0, 71))
                _.addChild(pNode, self.pPowerArea)
            end        
        
            self:lShowPowerEffect(true)       
        end

        -- 外装的准备特效
        if nil ~= self:getWaiClothInfo() then
            local effectReady = ""
            local pWeaponShow = g_lglobal.lGetWeaponShowByShopId(self:getWaiClothInfo().pretendItemIds)

            if nil ~= pWeaponShow then
                effectReady = pWeaponShow.effect_ready
            else
                effectReady = ""
            end

            local pReadyEffect = self:getReadyEffect()
            if nil == pReadyEffect then
                if effectReady ~= "" then
                    pReadyEffect = DNDSprite:create()
                    pReadyEffect:retain()
                    self:setReadyEffect(pReadyEffect)
                    self:showBoneEffect(effectReady, effectReady, pReadyEffect)
                end
            else
                pReadyEffect:setVisible(true)
                pReadyEffect:runAnimationsForSequenceNamed("a")
            end
        end
    end
end

function LDNDHero:lSt_useitemskill()
    self.iUseItemSkillTime = self.iUseItemSkillTime + self.dt

    if (false == self:getIsTouchControlStarted() 
            and true == self.pSelfSprite:isCurrentAnimationDone())
            or self.iUseItemSkillTime > 1.5  then 
        self.iUseItemSkillTime = 0
        self:endCurrentEvent()
        self:SendMsgNormal()
    end

    self:checkCollision(true)
end

-- [[
function LDNDHero:lSt_move()
    return g_lglobal.tConstant.NOT_IMPL
end
--]]

function LDNDHero:lCheckCollisionInFly()
    local pGameLayer = self:lGetGameLayer()
    local sceneSize = _.getContentSize(pGameLayer)
    local iCollsion = 0
    local isInSide = false
    local offsetX = 80.0
    local atRightPos = sceneSize.width - offsetX
    local tempPosition = b2Vec2(0, 0)
    local tempTangent = b2Vec2(0, 0)
    local newPosition = b2Vec2(0, 0)

    local b2Vec2Mover = self.pSelfSprite:getMoverAcceleration()
    local b2Vec2Wind = pGameLayer:getWind()
    local b2Vec2Fly = pGameLayer:lGetGravityFly()
    self.pSelfSprite:setMoverAcceleration(b2Vec2(b2Vec2Mover.x + b2Vec2Wind.x + b2Vec2Fly.x, b2Vec2Mover.y + b2Vec2Wind.y + b2Vec2Fly.y))
    self.pSelfSprite:updatePostion()
    self.pSelfSprite:setMoverCollisionType(DNDSprite.E_COLLISION_CIRCLE)

    if true == pGameLayer:getPixelByte():CheckCollision(self.pSelfSprite, tempPosition, tempTangent, isInSide, false) then
        newPosition = b2Vec2(newPosition.x + tempPosition.x, newPosition.y + tempPosition.y)
        iCollsion = iCollsion + 1
    elseif true == pGameLayer:checkMoveCollision(self.pSelfSprite, tempPosition, tempTangent, isInSide, false) then
        newPosition = b2Vec2(newPosition.x + tempPosition.x, newPosition.y + tempPosition.y)
        iCollsion = iCollsion + 1
    end

    self.pSelfSprite:setMoverCollisionType(DNDSprite.E_COLLISION_POINT)
    local moverPos = self.pSelfSprite:getMoverPosition()

    if iCollsion > 0 then
        newPosition.x = newPosition.x / iCollsion
        newPosition.y = newPosition.y / iCollsion
        self.pSelfSprite:setMoverPosition(newPosition)
        self.pSelfSprite:setMoverPrePosition(newPosition)
        self.pSelfSprite:setMoverSpeed(b2Vec2(0, 0))
        self.pSelfSprite:setMoverRotate(0)
        self:endCurrentEvent()
        self:SendMsgNormal()
        pGameLayer:SendMsgNextRound()
        pGameLayer:endCurrentEvent()
        self:setIsInSide(true)
        -- 移除飞行落点
        self:lGetHudLayer():removeMovePosVector()

    elseif (self:getFace() == DEF_FACE_LEFT and moverPos.x < offsetX)
            or (self:getFace() == DEF_FACE_RIGHT and moverPos.x > atRightPos) then

        self:lSetTouchCenterLength(0)
        self.pSelfSprite:setMoverSpeed(b2Vec2(0, 0))
        self:endCurrentEvent()
        self:SendMsgNormal()
        self:sendMsgToPet(DNDMonster.DEF_ST_NORMAL, false)
        pGameLayer:SendMsgNextRound()
        pGameLayer:endCurrentEvent()
        -- 移除飞行落点
        self:lGetHudLayer():removeMovePosVector()
    end

    -- 检测道具碰撞
    self:checkCollisionProps()

    if self.iCurFlyHit < self.MAX_FLY_HIT then
        -- 检测角色碰撞
        local hasCollision = self:checkCollisionChara()
        if true == hasCollision then
            self.iCurFlyHit = self.iCurFlyHit + 1
            -- 播放击中的音效
            local soundPath = DEF_SOUND_PATH_BATTLE .. "fight_pet"
            DNDAudioManager:shareAudio():PlaySound(soundPath)
        end
    end

    moverPos = self.pSelfSprite:getMoverPosition()
    -- 检测边界
    if moverPos.x < offsetX then
        self.pSelfSprite:setMoverPosition(b2Vec2(offsetX, moverPos.y))
    elseif moverPos.x > atRightPos then
        self.pSelfSprite:setMoverPosition(b2Vec2(atRightPos, moverPos.y))
    end

    self.pSelfNode:setPosition(ccp(moverPos.x, moverPos.y))
    self.pSelfSprite:setMoverAcceleration(b2Vec2(0, 0))
end

function LDNDHero:lUpdateSpecialBehindEffectPos()
    local ptThis = self:lGetEffectPointAtWorldSpaceNative()
    local x, y = math.ceil(ptThis.x), math.ceil(ptThis.y)

    -- 把世界坐标转为的节点坐标系
    local ptThis = _.convertToNodeSpace(self, ptThis)
    x, y = ptThis.x, ptThis.y
    
    -- 特殊处理拖动特效
    if true == self:getIsShootReady() then        
        x = (self:getFace() == DEF_FACE_LEFT) and x + 35.0 or x - 35.0
        y = y + 65.0
    elseif true == g_lglobal:lIsBtnControlMode() then
        y = y + 35
    else
        y = y - 20
    end

    -- 设置坐标点
    ptThis = ccp(x, y)
    _.setPosition(self:getSpecialBehindEffect(), ptThis)

    if nil ~= self.pPowerEffect then
        _.setPosition(self.pPowerEffect, ptThis)
    end
end

--[[
function LDNDHero:lPropertyRoundClear()
    self:setIsReadyBigskill(false)
    self:setIsCriticalHit(false)
    self:setAttackMultiple(1.0)
    self:setAttackTimes(1)
    self:setAttackDivideNum(1)
    self:setIsBigSkill(false)
    self:setIsItemFly(false)
    self:setFly(false)
    self:getUsingSkillIds():clear()
    self:setCurrItemSkill(nil) 
    self:hideSpecialEffect()    
end

function LDNDHero:lSendMsgFly(stX, stY, speed, face)
    -- SHOOT_OR_FLY_STRUCT*
    local pShoot = {}
    pShoot.startPos = ccp(stX, stY)
    pShoot.speed = speed
    pShoot.face = face
    local pEvent = DNDBattleEvent:create(DEF_ST_FLY, 0)
    pEvent:setData(clscast(pShoot, 'SHOOT_OR_FLY_STRUCT'))
    SendEventToQueue(pEvent)
    self:sendMsgToPet(DNDPet.DEF_ST_FLY, false)

    -- 限时击杀回合数更新
    if true == g_lglobal:isMe(self:getPlayerId()) then
        g_lglobal:getSysMsg():publish(g_lglobal.tConstant.MSG_PLAYERATTACK)
    end
end
--]]

function LDNDHero:lSendMsgHurt(playerid, hurtValue, criticalType, pretendId, iHurtAni, strHurtVector)
    -- 自己打自己
    if playerid == self:getPlayerId() then
        local hp = self:getHP() - hurtValue
        if hp < 0 then self:setHP(hurtValue + 1) end
    end

    return g_lglobal.tConstant.NOT_IMPL
end

function LDNDHero:lChangeHero(changePretendIndex, deadPretendId, isClientChange)
    --cclog("dndhero.lChangeHero");
    if nil ~= isClientChange then
        local pHudLayer = self:lGetHudLayer();
        self:lOnChangeHero(changePretendIndex);
        self:lGetGameLayer():sendProtocalChangePretend(self.iPlayerId, -1);
        pHudLayer:updateChangeHeroIcon(self, changePretendIndex);
        pHudLayer:updateHud();
        pHudLayer:setplayerDie(self:getCharaType(), self.iPlayerId, deadPretendId);
        pHudLayer:setHeroIconDead(self, deadPretendId);
    end
end

-- DEAD_STRUCT* pDeadInfo
function LDNDHero:lSendMsgDeath(pDeadInfo)
    local isOver = true
    local pHudLayer = self:lGetHudLayer()

    -- 限时击杀结算，这里不作处理
    if true == pHudLayer:getIsLimitOver() then return end

    if nil ~= pDeadInfo then
        --cclog("sendMsgDeath playerId"..self.iPlayerId .. " " .. pDeadInfo.pretendId);
        if self:lGetGameLayer():lCheckChangeHero(self.iPlayerId, pDeadInfo.pretendId) == false then
            --cclog("pretendId is dead"..pDeadInfo.pretendId);
            return;
        end

        pHudLayer:lNativeUpdateHud();

        local hasChange = false
        -- 未死亡的英雄下标
        local pretendIndex = 0
        -- 死亡英雄个数
        local deadCount = 0
        -- 要切换的外装ID
        local changePretendId = 0
        -- 外装数量
        local vMultBuildInfo = self:getVMultBuildInfo()
        local pretendCount = vMultBuildInfo:size()
        local iPretendId = 0;
        --cclog("lSendMsgDeath"..pretendCount.."<====================================");
        for i = 0, pretendCount - 1 do
            local buildInfo = vMultBuildInfo[i]
            iPretendId = buildInfo.pretendId;
            if iPretendId == pDeadInfo.pretendId then
                buildInfo.hp = 0
                self:updateBuildInfo(buildInfo)
            end

            if buildInfo.hp <= 0 then
                --cclog("dead pretendid"..iPretendId.."<===================================");
                deadCount = deadCount + 1
            elseif iPretendId ~= pDeadInfo.pretendId and buildInfo.hp > 0 and false == hasChange then
                pretendIndex = i
                changePretendId = iPretendId
                hasChange = true
            end
        end

        -- 死亡个数未超过结束定义
        if deadCount < pretendCount and deadCount < 3 then
            self:endCurrentEvent()
            self:SendMsgNormal()
            --if self:getCtrlType() ~= DEF_WB_CTRL_OTHER then
            --让服务器通知切换英雄
            -- 更新头像
            
            --[[
            local pMapInfo = g_lglobal:lGetBattleGlobal():lGetRealMapInfo()
            if self:getPlayerId() < 10000 and pMapInfo ~= nil and pMapInfo.mapType == DEF_MAP_TYPE_BOSSMAP and pMapInfo.chapterType >= DEF_CHAPTER_TYPE_GUILPWAR then
                self:lOnChangeHero(pretendIndex)
                --self:lGetGameLayer():sendProtocalChangePretend(self:getPlayerId(), pretendIndex);
            else
            --]]
            --回合结束才
            --self:lGetGameLayer():sendProtocalChangePretend(self:getPlayerId(), -1)
            pHudLayer:updateChangeHeroIcon(self, pretendIndex)
            pHudLayer:updateHud()
            pHudLayer:setplayerDie(self:getCharaType(), self:getPlayerId(), pDeadInfo.pretendId)
            pHudLayer:setHeroIconDead(self, pDeadInfo.pretendId);
            self:lGetGameLayer():lAddChangeHero(self, pretendIndex, pDeadInfo.pretendId);
            --end

            --pHudLayer:setplayerDie(self:getCharaType(), self:getPlayerId(), pDeadInfo.pretendId)
            cclog(">>>>>>>>> on change hero <<<<<<<<")
            --end

            isOver = false

            if true == pDeadInfo.isOutOfScene then
                --如果当前位置已经没有了，随机一个位置
                local pGameLayer = self:lGetGameLayer()
                local orgPos = self:getOrgPosition()
                local bCanStand = pGameLayer:lCheckCanStand(orgPos);

                if bCanStand == false then
                    --排除所有玩家的点
                    --[[
                    local heros = pGameLayer:getHeros();
                    local iHeroCount = heros:count();
                    local expectArr = {};
                    local pos1, pos2, pos3, pos4, pos5;
                    for i = 1, iHeroCount do
                        if pos1 == nil then
                            pos1 = clscast(heros:objectAtIndex(i - 1), "CCNode"):getPosition();
                        elseif pos2 == nil then
                            pos2 = clscast(heros:objectAtIndex(i - 1), "CCNode"):getPosition();
                        elseif pos3 == nil then
                            pos3 = clscast(heros:objectAtIndex(i - 1), "CCNode"):getPosition();
                        elseif pos4 == nil then
                            pos4 = clscast(heros:objectAtIndex(i - 1), "CCNode"):getPosition();
                        elseif pos5 == nil then
                            pos5 = clscast(heros:objectAtIndex(i - 1), "CCNode"):getPosition();
                        end
                    end
                    --]]
                    local b2v = pGameLayer:lGetLandingPosition({x=orgPos.x, y=orgPos.y});
                    if nil ~= b2v then
                        orgPos = ccp(b2v.x, b2v.y);
                        self:setOrgPosition(orgPos);
                    end
                end

                local callback = function()
                    self:lOnResetOutOfScene()
                end
                self:setIsOutOfScene(true)
                clscast(self, 'CCSprite'):setPosition(orgPos);
                self.pSelfSprite:setMoverPosition(b2Vec2(orgPos.x, orgPos.y))
                _.scheduleOnce(self, callback, 1.5)
            end
        end
    end

    if true == isOver then
        if self:getCtrlType() == DEF_WB_CTRL_SELF then
            pHudLayer:closeBar()
        end

        self:setIsDead(true)

        if true == g_lglobal:lIsMe(self:getPlayerId()) then
            pHudLayer:showYouDieTips()
        end

        self:SendEventToQueue(DNDBattleEvent:create(self.DEF_ST_DEATH, 0), false)
    end
end

function LDNDHero:lPopItemSkillParams()
    return false
end

function LDNDHero:lGetSkinId()
    return self:getCurrBuildInfo().skinId
end

-- 新手关拖动时，固定辅助点
function LDNDHero:lGetFixedPos()
    return _.ccptostr(ccp(100, 50))
end

-- 新手关拖动时，固定辅助点
function LDNDHero:lGetFixedScale()
    return 0.4
end

-- 处理机器人AI回应对应的表情
function LDNDHero:onShowPaoPao(params)
    local playerId = params.iParamA
    
    if true == self.isAIShowFace 
        or playerId == self:getPlayerId() 
        or self:getCtrlType() ~= DEF_WB_CTRL_AI 
        or true == self:lGetGameLayer():getIsUsingBigSkill() then return end

    self:lGetGameLayer():lAISendChatMsg(self, LSceneFace.AI_CHAT_HUDONG, 7000)
    self.isAIShowFace = true
end

-- endregion
