-- region DNDHud.lua
-- Author : Administrator
-- Date   : 2015/6/24
-- 此文件由[BabeLua]插件自动生成

LDNDHud = class("LDNDHud", function()
    return DNDHud:create()
end )

local m = LDNDHud
m.N_BBAR = 2

m.DEF_HUD_ZORDER_PROPS = 9
m.DEF_HUD_ZORDER_ANGER = 10
m.DEF_HUD_PROPS_PANEL_Y = 50


m.selfNode = nil
m.pUILayer = nil
m.pLayout = nil
m.iWidth = 0
m.iHeight = 0
m.pMoveLeftBtn = nil
m.pMoveRightBtn = nil
m.pBtnAngleUp = nil
m.pBtnAngleDown = nil
m.pAngerBar = nil
m.pImgAngerBg = nil
m.pNuqiEffect1 = nil
m.pNuqiEffect2 = nil
m.pNuqiEffect3 = nil
m.pPropsPanel = nil
m.pChangeHeroPanel = nil        -- 切换英雄容器
m.pFriendAssistPanel = nil
m.pFriendAssistEffect = nil     -- 好友助战可以点击时的特效
m.pTmpSkillItem = nil
m.pTmpSkillItemNone = nil
m.pClothSkillCount = nil
m.pLabLitemTimes = nil          -- 限时击杀次数
m.pReplayBtn = nil
m.pEffLimitTime = nil           -- 限时击杀次数：特效数字
m.pNodeLimitTime = nil
m.pRoundNum = nil               -- 回合数
m.pImgBox = nil                 -- 宝箱图标
m.pNlabboxNum = nil
m.pShootBtn = nil
-- 当前战斗操作的角度
m.iCurrAngle = 45
m.isAngleUp = false
m.isAngleDown = false
-- 按住发射按钮的状态
m.isShootHold = false
m.isAddPower = true
m.isShootCancel = false
-- 当前力度条
m.pNowPowerBar = nil
-- 当前力度浮标
m.pNowPowerLabel = nil
-- 上次历史力度条
m.pPrevPowerBar = nil
-- 上次历史力度浮标
m.pPrevPowerLabel = nil
-- 新手关推荐力度
m.pHelpPowerPanel = nil
-- 信号卡顿特效
m.pSignalEffect = nil
m.iCheckSignalTime = 0

-- 托管按钮
m.pAutoBtn = nil
-- 教学箭头
m.pTeachVector = nil
m.pTeachConversation = nil
m.pSlideFinger = nil            -- 教学滑动手指
m.pPanelGuaiTou = nil
m.pGuaiWavesAni = nil           -- 一大波怪动画
m.pBossWavesAni = nil           -- BOSS波动画
-- BOSS血条Layout
m.pBossLayout = nil
m.pBossForBloodBar = nil        -- 显示血条的BOSS
m.panelBossBlood = nil          -- BOSS血条面板
m.pBossBloodNumber = nil        -- BOSS血条数字
m.tBossBloodBar = { }            -- BOSS血条数组
-- 操作教程ani
m.pOperationEffect = nil
-- 新手关操作教程倒计时方法
m.runLogicFunc = nil
-- 操作教程ani提示node
m.pOperationTipsNode = nil
-- 新手教学移动位置箭头
m.pMovePosVector = nil
-- 右移动按钮提示箭头
m.pMoveTipVector = nil
-- 风力面板
m.pFengliPanel = nil
m.pWindNumberLabel = nil
m.pWindEffect = nil


m.isInit = false
m.iUpdateSchedule = 0
m.iMapType = 0
m.isLimitOver = false
-- 是否是新手关卡
m.isNoviceMap = false
-- 当前战斗是否开启了自动托管功能
m.isOpenAuto = false
m.isTeaching = false
m.isEnable = true
m.iBossBarCount = 0             -- 创建多少条BOSS血条
m.bossBloodBarCount = 0         -- BOSS血条数量
m.bossBloodBarSubCount = 0      -- BOSS要扣掉的血条数量
m.bossBloodDiffer = 0           -- BOSS计算要扣掉多少条血条
m.bossBloodAniVer = 0              -- Boss计扣掉血量动画版本
m.iCurBossBar = 0               -- BOSS当前血条
m.bossBloodPerBar = 0           -- BOSS每条血槽的血量
m.isBloodReturning = false      -- BOSS是否回血
m.isAniBossHP = false           -- BOSS更新血条动画标识
m.timeAniBlood = 0              -- BOSS血条动画时间
m.iTimeAniLimit = 10
-- 标识是否显示了切换英雄面板
m.isShowChangeHero = false
m.iUseAngryTimes = 0
m.fHudDuration = 0.3
-- 界面元件显示时的原始坐标
m.autoBtnPos = nil -- 托管按钮
m.limitTimesPos = nil -- 限时击杀面板
-- 当前地图信息(tab_map)
m.pMapInfo = nil
m.pMyHero = nil
m.isWaitNet = false
-- 新手关卡教学的回合数统计，累计到N局后将开启全屏杀怪功能，以防止新手关死循环。
m.iTeachRoundCount = 0
-- 是否延迟显示openbar
m.isDelayOpenBar = false;

-- 使用技能次数
m.iUseHeroSkillCount = 0;
-- 禁用全部道具
m.bIsEnableProp = true;

m.tBackUpHeroHp = nil;

-- 倒计时 lzy
m.pCountDown = nil;
m.pPlayerIconPanel = nil;
m.bIsTimeVisible = false;
m.pIconCountDown = nil;
m.pCurrMapInfo = nil;
m.iMyHeroPlayerId = nil;
m.iBattleMode = nil;
m.iCurTeamAttackType = nil;

m.tBossBloodColor = {
    ccc3(255,0,8),-- 红
    ccc3(229,255,0),-- 黄
    ccc3(251,40,255),
    ccc3(37,85,255),-- 蓝
    ccc3(0,186,99),-- 绿
    ccc3(181,88,0)
}

m.pChat = nil

m.MAX_TEACH_COUNT = 5

-- 倒计时时间
m.DEF_WB_MAP_PASSTIME = 20
m.DEF_WB_MAP_KILLER_PASSTIME = 15  -- 多人天梯时间改为15秒
m.DEF_WB_MAP_PASSTIME_PVE = 86400

m.DEF_GUAI_TYPE_GOD = 5

function LDNDHud:lOnEnter()
    if true == self.isInit then return end
    self.isInit = true
    self.tBackUpHeroHp = {};
    self.iTeachRoundCount = 0

    self.pMyHero = g_lglobal:lGetBattleGlobal():getMyHero()
    self.iMyHeroPlayerId = self.pMyHero:getPlayerId();
    if true == g_lglobal:lIsBtnControlMode() then
        self.DEF_HUD_PROPS_PANEL_Y = 92
    end

    local onMoveLeftBtnClick = function(pSender, iType)
        self:lOnMoveLeftBtnClick(pSender, iType)
    end

    local onMoveRightBtnClick = function(pSender, iType)
        self:lOnMoveRightBtnClick(pSender, iType)
    end

    local onClickAngerBar = function(pSender, iType)
        self:lOnAngerBarClick(pSender, iType)
    end

    self.pMapInfo = g_lglobal:lGetBattleGlobal():lGetRealMapInfo()
    self.iMapType = self.pMapInfo.mapType
    self.isOpenAuto = self:lIsAutoOpen()
    self.isNoviceMap =(nil ~= self.pMapInfo and tonumber(self.pMapInfo.id) == tonumber(DEF_MAPID_NOVICE))
    self.iBattleMode = g_lglobal:lGetBattleGlobal():getBattleMode();
    self.iCurTeamAttackType = g_lglobal:lGetBattleGlobal():getCurTeamAttackType()

    self.selfNode = clscast(self, 'CCNode')
    self.pUILayer = clscast(self:getUILayer(), 'TouchGroup')
    self.pLayout = clscast(self:getLayout(), 'Layout')

    local winSize = DNDUtil:GetWindowSizeInPixels()
    self.iWidth = winSize.width
    self.iHeight = winSize.height

    local panelZuoxia = _.getPanelByName(self.pLayout, "Panel_Zuoxia")
    local panelYouxia = _.getPanelByName(self.pLayout, "Panel_Youxia")
    -- 左右按钮
    local moveLeftBtn01 = _.getButtonByName(self.pLayout, "btnZuoan01")
    local moveRightBtn01 = _.getButtonByName(self.pLayout, "btnYouan01")
    local moveLeftBtn02 = _.getButtonByName(self.pLayout, "btnZuoan02")
    local moveRightBtn02 = _.getButtonByName(self.pLayout, "btnYouan02")
    -- 怒气
    local pAngerBar01 = _.getLoadingBarByName(self.pLayout, "barNvBg")
    local pAngerBar02 = _.getLoadingBarByName(self.pLayout, "barNvBg02")
    -- 加载怒气特效
    local pImgAngerBg01 = _.getImageViewByName(self.pLayout, "imgNvdi")
    local pImgAngerBg02 = _.getImageViewByName(self.pLayout, "imgNvdi02")


    if true == g_lglobal:lIsBtnControlMode() then
        self.pMoveLeftBtn = moveLeftBtn02
        self.pMoveRightBtn = moveRightBtn02
        self.pAngerBar = pAngerBar02
        self.pImgAngerBg = pImgAngerBg02
        _.setVisible(moveLeftBtn01, false)
        _.setVisible(moveRightBtn01, false)
        _.setVisible(pAngerBar01, false)
        _.setVisible(pImgAngerBg01, false)
        _.setVisible(panelZuoxia, true)
        _.setVisible(panelYouxia, true)

        -- 左右移动
        _.bindEvent(self.pMoveLeftBtn, onMoveLeftBtnClick)
        _.bindEvent(self.pMoveRightBtn, onMoveRightBtnClick)

        -- 调整角度按钮
        self.pBtnAngleUp = _.getButtonByName(self.pLayout, "btnAngleUp")
        self.pBtnAngleDown = _.getButtonByName(self.pLayout, "btnAngleDown")
        self.pBtnAngleUp:setTag(0)
        self.pBtnAngleDown:setTag(1)
        _.bindEvent(self.pBtnAngleUp, self:lOnAngleBtnClick())
        _.bindEvent(self.pBtnAngleDown, self:lOnAngleBtnClick())

        -- 发射按钮
        self.pShootBtn = _.getButtonByName(self.pLayout, "btnShoot")
        _.bindEvent(self.pShootBtn, self:lOnBtnShootClick())
    else
        self.pMoveLeftBtn = moveLeftBtn01
        self.pMoveRightBtn = moveRightBtn01
        self.pAngerBar = pAngerBar01
        self.pImgAngerBg = pImgAngerBg01

        _.removeFromParentAndCleanup(panelZuoxia)
        _.removeFromParentAndCleanup(panelYouxia)
    end

    self:setMoveLeftBtn(self.pMoveLeftBtn)
    self:setMoveRightBtn(self.pMoveRightBtn)

    self.pAngerBar:setTouchEnabled(true)
    self.pAngerBar:setPercent(0)
    self.pAngerBar:addTouchEventListener(onClickAngerBar)
    self:setAngerBar(self.pAngerBar)

    self.pImgAngerBg:setZOrder(self.DEF_HUD_ZORDER_ANGER)
    self:setImgAngerBg(self.pImgAngerBg)
    -- 设置C++参数
    self.pNuqiEffect1 = DNDUiHelper:createCCBEffect("Eff_Ui_Nuqi_1.ccbi")
    self.pNuqiEffect1:retain()
    self:setNuqiEffect1(self.pNuqiEffect1)
    -- 设置C++参数
    self.pImgAngerBg:addNode(self.pNuqiEffect1, 2)
    self.pNuqiEffect2 = DNDUiHelper:createCCBEffect("Eff_Ui_Nuqi_2.ccbi")
    self.pNuqiEffect2:retain()
    self.pNuqiEffect2:setVisible(false)
    self:setNuqiEffect2(self.pNuqiEffect2)
    -- 设置C++参数
    self.pImgAngerBg:addNode(self.pNuqiEffect2, 2)
    self.pNuqiEffect3 = DNDUiHelper:createCCBEffect("Eff_Ui_Nuqi_3.ccbi")
    self.pNuqiEffect3:retain()
    self.pNuqiEffect3:setVisible(false)
    self:setNuqiEffect3(self.pNuqiEffect3)
    -- 设置C++参数
    self.pImgAngerBg:addNode(self.pNuqiEffect3, 3)
    -- 重新开始游戏
    self.pReplayBtn = _.getButtonByName(self.pLayout, "btnShuaxin")
    self:setReplayBtn(self.pReplayBtn)
    -- 设置C++参数
    _.setVisible(self.pReplayBtn, false)

    -- 技能item模板
    self.pTmpSkillItemNone = self.pUILayer:getWidgetByName("imgJinengKuangNone")
    self.pTmpSkillItemNone:setEnabled(false)
    self.pTmpSkillItem = self.pUILayer:getWidgetByName("imgJiNengKuangDi")
    self.pTmpSkillItem:setEnabled(false)

    -- 回合次数
    self.pRoundNumin = _.getLabelAtlasByName(self.pLayout, 'nlbRoundNum')
    self.pImgBox = _.getImageViewByName(self.pLayout, "imgBaoxiang")
    self.pNlabboxNum = _.getLabelAtlasByName(self.pLayout, 'nlbBaoXShu')

    -- 初始化战斗操作
    self:lInitControlMode()
    -- 初始化托管UI
    self:lInitAutoUI()
    -- 初始化技能槽
    self:lInitSkillItem()
    -- 初始化随机道具技能栏
    self:lInitPropsItem()
    -- 初始化好友助战UI
    self:lInitFriendAssist()
    -- 初始化选外装头像
    self:lInitChangeHero()
    -- 初始化一大波怪UI
    self:lInitGuaiWavesUI()
    -- 胜利地点显示一个好看的特效
    self:lShowArriveWinPlaceEffect()
    -- 限时击杀面板
    self:lInitTimeLimitPanel()

    self:lShowMoveBtn(false)

    self:lInitUpdate()
end

function LDNDHud:lOnExit()
    self.pGameLayer = nil;
    CC_SAFE_RELEASE(self.pFriendAssistEffect)
    self.pFriendAssistEffect = nil
    CC_SAFE_RELEASE(self.pTeachConversation)
    self.pTeachConversation = nil
    CC_SAFE_RELEASE(self.pSlideFinger)
    self.pSlideFinger = nil
    CC_SAFE_RELEASE(self.pOperationEffect)
    self.pOperationEffect = nil
    CC_SAFE_RELEASE(self.pOperationTipsNode)
    self.pOperationTipsNode = nil
    CC_SAFE_RELEASE(self.pTeachVector)
    self.pTeachVector = nil
    CC_SAFE_RELEASE(self.pMovePosVector)
    self.pMovePosVector = nil
    CC_SAFE_RELEASE(self.pMoveTipVector)
    self.pMoveTipVector = nil
    CC_SAFE_RELEASE(self.pWindEffect)
    self.pWindEffect = nil
    self:lRemoveSignalEffect()

    if nil ~= self.runLogicFunc then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.runLogicFunc)
        self.runLogicFunc = nil
    end

    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule)
        self.iUpdateSchedule = 0
    end
end

function LDNDHud:lSetDelayOpenBar(isDelay)
    self.isDelayOpenBar = isDelay;
end

function LDNDHud:lGetDelayOpenBar()
    return self.isDelayOpenBar;
end

function LDNDHud:lInitUpdate()
    if self.iUpdateSchedule <= 0 then
        local callback = function(dt) self:lUpdate(dt) end
        self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(callback, .01, false)
    end
end

function LDNDHud:lScheduleUpdateReset()
    self:lInitUpdate()

    -- 聊天表情
    if g_lglobal:lGetBattleGlobal().pBattleChat ~= nil then
        g_lglobal:lGetBattleGlobal().pBattleChat:lGetButton():setTouchEnabled(true)
        g_lglobal:lGetBattleGlobal().pBattleChat:lGetButton():setVisible(true)
    end

    if true == self.isAniBossHP and self.pBossForBloodBar then
        self.isAniBossHP = false
        self:lUpdateBossBloodBar(self.pBossForBloodBar)
    end

    if nil ~= self.pFriendAssistEffect then
        self.pFriendAssistEffect:setVisible(true)
    end

    if nil ~= self.pEffLimitTime then
        self.pEffLimitTime:setVisible(true)
    end
end

function LDNDHud:lUpdate(dt)
    self:lUpdateTimer(dt);

    local pGameLayer = self:lGetGameLayer()
    local diffTime = os.time() - self.iCheckSignalTime

    -- 每隔5秒检测信号状态
    if diffTime > 5 then
        -- self.iCheckSignalTime = os.time()
        -- local sendData = LNetCheckNetSpeed.new()
        -- lSend(sendData, self, false)
    end

    if false == g_lglobal:lIsBtnControlMode() then return end

    local isSetAngle = false
    local isFaceLeft = self.pMyHero:getFace() == DEF_FACE_LEFT

    if (true == isFaceLeft and self.iCurrAngle > 0) or(false == isFaceLeft and self.iCurrAngle < 0) then
        isSetAngle = true
        self.iCurrAngle = - self.iCurrAngle
    end


    if true == self.isAngleUp then
        isSetAngle = true

        -- 面向右边
        if false == isFaceLeft then
            self.iCurrAngle = self.iCurrAngle - 1
            if self.iCurrAngle < 0 then self.iCurrAngle = 0 end

            -- 面向左边
        else
            self.iCurrAngle = self.iCurrAngle + 1
            if self.iCurrAngle > 0 then self.iCurrAngle = 0 end
        end

    elseif true == self.isAngleDown then
        isSetAngle = true

        -- 面向右边
        if false == isFaceLeft then
            self.iCurrAngle = self.iCurrAngle + 1
            if self.iCurrAngle > 180 then self.iCurrAngle = 180 end

            -- 面向左边
        else
            self.iCurrAngle = self.iCurrAngle - 1
            if self.iCurrAngle < -180 then self.iCurrAngle = -180 end
        end
    end

    if true == isSetAngle then
        self.pMyHero:lUpdateEffectRotation(self.iCurrAngle)
    end

    if true == self.isShootHold then

        local pTouches = pGameLayer:lGetTouches()
        local pTouch = pTouches:getTouch(0)
        local isTouch = true

        if nil ~= pTouch then
            local touchPoint = pTouch:getLocationInView()
            isTouch = self:lCheckTouchNode(_.ccptostr(touchPoint), self.pShootBtn)
        end

        if true == isTouch then
            local iPercent = self.pNowPowerBar:getPercent()
            if true == self.isAddPower then
                iPercent = iPercent + 1
            else
                iPercent = iPercent - 1
            end

            if iPercent < 0 then
                self.isAddPower = true
            elseif iPercent > 100 then
                self.isAddPower = false
            end
            self:lSetNowPowerBar(iPercent)
            self.pMyHero:lBtnShootHandler(iPercent, self.iCurrAngle)
        else
            self.isShootHold = false
            self.isShootCancel = true
            self:lSetNowPowerBar(0)
            self.pMyHero:lTouchControlStart(DNDHero.DEF_ST_ITEMSKILL)
            self.pMyHero:TouchControlEnd(false)
            self:lOpenBar()
        end

    end
end

function LDNDHud:lInitControlMode()
    if false == g_lglobal:lIsBtnControlMode() then return end

    -- 当前力度条
    self.pNowPowerBar = _.getLoadingBarByName(self.pLayout, "barPower_now")
    -- 当前力度浮标
    self.pNowPowerLabel = _.getImageViewByName(self.pLayout, "imgKedu_now")
    self.pNowPowerTxt = clscast(self.pNowPowerLabel:getChildByName("nlbPowerVal"), 'LabelAtlas')
    -- 上次历史力度条
    self.pPrevPowerBar = _.getLoadingBarByName(self.pLayout, "barPower_last")
    -- 上次历史力度浮标
    self.pPrevPowerLabel = _.getImageViewByName(self.pLayout, "imgKedu_last")
    self.pPrevPowerTxt = clscast(self.pPrevPowerLabel:getChildByName("nlbPowerVal_last"), 'LabelAtlas')
    -- 新手关推荐力度
    self.pHelpPowerPanel = _.getPanelByName(self.pLayout, "Panel_Help")
    _.setVisible(self.pHelpPowerPanel, false)

    self.iPowerBarWidth = self.pNowPowerBar:getSize().width / 100
    self:lSetNowPowerBar(0)
    self:lSetPrevPowerBar(0, false)

    -- 初始化默认角度
    self.iCurrAngle = self.pMyHero:getFace() == DEF_FACE_LEFT and -45 or 45
end

function LDNDHud:lSetNowPowerBar(iPercent, isShow)
    if nil ~= isShow then
        _.setVisible(self.pNowPowerBar, isShow)
        _.setVisible(self.pNowPowerLabel, isShow)
    end

    if iPercent < 0 then
        iPercent = 0
    elseif iPercent > 100 then
        iPercent = 100
    end

    self.pNowPowerBar:setPercent(iPercent)
    self.pNowPowerTxt:setStringValue(tostring(iPercent))
    self.pNowPowerLabel:setPositionX(self.iPowerBarWidth * iPercent)
end

function LDNDHud:lSetPrevPowerBar(iPercent, isShow)
    if nil ~= isShow then
        _.setVisible(self.pPrevPowerBar, isShow)
        _.setVisible(self.pPrevPowerLabel, isShow)
    end

    if iPercent == -9 then return end

    if iPercent < 0 then
        iPercent = 0
    elseif iPercent > 100 then
        iPercent = 100
    end

    self.pPrevPowerBar:setPercent(iPercent)
    self.pPrevPowerTxt:setStringValue(tostring(iPercent))
    self.pPrevPowerLabel:setPositionX(self.iPowerBarWidth * iPercent)
end

-- 初始化限时击杀面板
-- 2016-1.20 mw
function LDNDHud:lInitTimeLimitPanel()
    -- 新手关卡不走下面流程
    if true == self.isNoviceMap then return end

    if self.pMapInfo.mapType == DEF_MAP_TYPE_CALLBOSS
        or self.pMapInfo.mapType == DEF_MAP_TYPE_EXERCISE
        or self.pMapInfo.chapterType == DEF_CHAPTER_TYPE_GUILPWAR
        or self.pMapInfo.chapterType == DEF_CHAPTER_TYPE_GUILDROB then

        if self.pMapInfo.mapType == DEF_MAP_TYPE_EXERCISE then
            local callback = function(pSender, iType)
                self:lOnReplayBtnClick(pSender, iType)
            end
            _.setVisible(self.pReplayBtn, true)
            self.pReplayBtn:addTouchEventListener(callback)
        end

        local runTime1 = self.pMapInfo.runTime1

        self.pEffLimitTime = DNDSprite:create()
        self.pNodeLimitTime = CCNode:create()
        self.pEffLimitTime:registerCCBNodeObject('nlbShu', self.pNodeLimitTime)
        DNDUiHelper:createCCBEffect("UI_xsjs", self.pEffLimitTime)
        local txtCount = self.pNodeLimitTime:getUserObject()
        txtCount = clscast(txtCount, 'CCLabelBMFont')
        if nil ~= txtCount then
            txtCount:setString(runTime1)
        end

        local pLimitTimePanel = _.getPanelByName(self.pLayout, 'panelLimitTime')
        _.setVisible(pLimitTimePanel, true)
        self.pLabLitemTimes = _.getLabelByName(pLimitTimePanel, 'txtSYHHzhi')
        self:setLabLitemTimes(self.pLabLitemTimes)
        -- 限时击杀面板坐标
        self.limitTimesPos = ccp(_.getPosition(clscast(self.pLabLitemTimes, 'CCNode'):getParent()))
        _.setText(self.pLabLitemTimes, runTime1)
        _.setVisible(self.pLabLitemTimes, false)
        pLimitTimePanel:addNode(clscast(self.pEffLimitTime, 'CCNode'))
        self.pEffLimitTime:setPosition(self.pLabLitemTimes:getPosition())
        self.pEffLimitTime:setScale(0.8)
        self.pEffLimitTime:setScaleX(0.7)
        local pImgRound = _.getImageViewByName(self.pLayout, 'imgShalou_zd')
        local pImgShadi = _.getImageViewByName(self.pLayout, "imgShadi")
        _.setVisible( { pImgRound, pImgShadi, self:getRounNum() }, false)
        self.pImgBox:setPositionX(20)
        self.pNlabboxNum:setPositionX(self.pImgBox:getPositionX() + 22)
    end

end

function LDNDHud:lInitChangeHero()
    -- 创建容器
    self.pChangeHeroPanel = _.getPanelByName(self.pLayout, "panelChangeHero")
    self.pChangeHeroPanel:setPosition(ccp(-55.0, 80.0))
    local pKuangTmp = _.getImageViewByName(self.pLayout, "imgKuangdi_xuan")
    pKuangTmp:setEnabled(false)

    local pHero = self.pMyHero
    local vInfo = pHero:getVMultBuildInfo()
    local len = vInfo:size()

    if len <= 1 then
        self.pChangeHeroPanel:setVisible(false)
        return
    end

    -- 标识是否显示了切换英雄面板
    self.isShowChangeHero = true

    local callback = function(pSender, iType)
        self:lOnChangeHeroIconClick(pSender, iType)
    end
    local pos = ccp(0, 0)
    local pIcon = nil

    for i = 0, len - 1 do
        pIcon = DNDPlayerIcon:createIcon(pHero, pKuangTmp)
        pIcon:retain()
        pIcon:setOrgPos(pos)
        pIcon:setQueue(i)
        pIcon:updateIcon(vInfo[i])
        pIcon:setPretendId(vInfo[i].pretendId)
        pIcon:getPlayerIcon():setPosition(pos)
        pIcon:getPlayerIcon():setScale(0.65)
        pIcon:getPlayerIcon():setTag(i)
        pIcon:getPlayerIcon():addTouchEventListener(callback)

        if i < len - 1 then pos.y = pos.y - 72 end

        self:getChangeHeroIcons():addObject(pIcon)
        self.pChangeHeroPanel:addChild(pIcon:getPlayerIcon())
    end

    self:updateChangeHeroIcon(pHero, pHero:getCurrHeroIndex())
end

-- 初始化好友助战UI
function LDNDHud:lInitFriendAssist()
    -- DNDHero*
    local pAssistHero = g_lglobal:lGetBattleGlobal():getFriendAssist()

    if pAssistHero and nil == self.pFriendAssistPanel then
        local onCallback = function(pSend, iType)
            self:lOnFriendAssistClick(pSend, iType)
        end

        -- (cocos2d::ui::UIPanel*)
        self.pFriendAssistPanel = _.getPanelByName(self.pLayout, "panelHaoyou")
        self.pFriendAssistPanel:setVisible(false)
        self.pFriendAssistPanel:setZOrder(10)
        self:setFriendAssistPanel(self.pFriendAssistPanel)
        -- 名字 cocos2d::ui::UILabel*
        local pNameLabel = _.getLabelByName(self.pLayout, "txtHaoyouName")
        local pNameLabel0 = _.getLabelByName(self.pLayout, "txtHaoyouName_0")
        pNameLabel:setText(pAssistHero:getPlayerName())
        pNameLabel0:setText(pAssistHero:getPlayerName())
        -- 头像框 ui::UIImageView*
        local pImgQuanzi = _.getImageViewByName(self.pLayout, "imgFace")
        pImgQuanzi:setTouchEnabled(true)
        pImgQuanzi:addTouchEventListener(onCallback)
        -- 头像路径
        local path = pAssistHero:getAvatarName()
        -- 创建遮罩
        local maskPath = UI_AVATAR_PATH .. "imgtx_white.png"
        -- CCNode*
        local pNode = DNDUiHelper:createClipNode(maskPath, path)

        if nil == pNode then
            pNode = DNDUiHelper:createClipNode(maskPath, UI_AVATAR_DEFAULT)
        end

        if nil ~= pNode then
            pImgQuanzi:addNode(pNode, 1, DEF_TAG_PROPS)
        end

        -- CD
        local pCDNumber = DNDNum:create(UI_PATH_COCOUINEW .. "nlb/nlbjinbi.png", 10, 0, 0)
        pCDNumber:setScale(1.6)
        local iCd = tonumber(g_lglobal:lGetConfig('friendAssistCD')) + 1
        pCDNumber:setNum(iCd)
        pCDNumber:setVisible(false)
        pImgQuanzi:addNode(pCDNumber, 2, DEF_TAG_ASSIST_CD)
    end

end

-- 初始化技能槽
function LDNDHud:lInitSkillItem()
    -- DNDItem*
    local pItem = nil

    for i = 0, DEF_SKILL_LEN - 1 do
        pItem = self.pMyHero:getSkillItem(i)
        local pSkillItem = clscast(self:getSkillItem(i), 'ImageView')
        clscast(pSkillItem, 'CCNode'):setTag(i)

        if pItem:getUsed() == 1 then
            -- DNDItemSkill*
            local pItemSkill = g_lglobal:lGetBattleGlobal():getItemSkillWithId(pItem:getId())

            if nil ~= pItemSkill then
                -- UIImageView*
                local pEmptyItem = self.pTmpSkillItem:clone()
                pEmptyItem:setEnabled(true)
                pEmptyItem:setPosition(ccp(0, 0))

                pItem:setItemImg(pItemSkill:getImg())
                pEmptyItem:addNode(pItem:getNormalImg())
                pEmptyItem:addNode(pItem:getDisableImg())
                pItem:setEnable(true)
                pItem:setShow(true)
                pSkillItem:addChild(pEmptyItem)
                pSkillItem:setTouchEnabled(true)
                pSkillItem:addTouchEventListener(self:lOnSkillItemClick())
            end
        elseif pItem:getUsed() == -1 then
            -- 锁定 cocos2d::ui::UIImageView*
            local pLockItem = self.pTmpSkillItemNone:clone()
            pLockItem:setEnabled(true)
            pLockItem:setPosition(ccp(0, 0))
            pSkillItem:addChild(pLockItem)
            pSkillItem:setTouchEnabled(true)
            pSkillItem:addTouchEventListener(self:lOnSkillItemClick())
        else
            -- 空技能 cocos2d::ui::UIImageView*
            local pEmptyItem = self.pTmpSkillItemNone:clone()
            pEmptyItem:setEnabled(true)
            pEmptyItem:setPosition(ccp(0, 0))
            pSkillItem:addChild(pEmptyItem)
        end
    end
    -- for

    self:checkHideSkillItems()
end

function LDNDHud:lEnableAllItem(bIsEnable)

    local pItem = nil;
    for i = 0, DEF_SKILL_LEN - 1 do
        pItem = self.pMyHero:getSkillItem(i)
        pItem:setEnable(bIsEnable);
        pItem:setUsed(bIsEnable == true and 1 or 0);
    end

    self.bIsEnableProp = bIsEnable;

    -- open所有道具
    -- [[
    local pPropsAry = self:getPropsAry()
    if nil ~= pPropsAry then
        for i = 0, pPropsAry:count() -1 do
            pPropObj = clscast(pPropsAry:objectAtIndex(i), 'ImageView');
            self:lSetTouchEnabledImgProps(bIsEnable, pPropObj)
        end
    end
    -- ]]

    -- 禁用大招
end


-- ************************************
-- Returns:   void
-- Qualifier: 初始化随机道具技能栏
-- ************************************
function LDNDHud:lInitPropsItem()
    local pPropsAry = CCArray:create()
    pPropsAry:retain()
    local s = self.pLayout:getSize()
    local myHero = self.pMyHero
    -- 随机道具栏容器
    self.pPropsPanel = ImageView:create()
    self.pPropsPanel:setTouchEnabled(false)

    local pos = ccp(s.width - 170, -100)
    if true == g_lglobal:lIsBtnControlMode() then
        pos = ccp(s.width - 263, -100)
        self.pPropsPanel:setScale(0.8)
    end
    self.pPropsPanel:setPosition(pos)

    -- self:setPropsPanel(self.pPropsPanel)
    self.pLayout:addChild(self.pPropsPanel, self.DEF_HUD_ZORDER_PROPS)
    local skillCount = 0
    -- VIP道具槽
    local isShowVipProp = self:lCheckShowVipProp(myHero:getVipLevel())
    -- 是否有外装技能
    local hasClothSkill = false
    -- BUILDNEWHEROINFO
    local pBuildInfo = myHero:getCurrBuildInfo()
    -- SKILL_PARAMS*
    local pSkillParams = pBuildInfo.pPretendSkillParams

    if nil ~= pSkillParams then
        skillCount = pSkillParams.skillCount
        local starLimit = g_lglobal:lGetConfig('pretendPropStarLimit')
        hasClothSkill =(pBuildInfo.pretendStar >= starLimit)
    end

    local indexPos = -1

    -- 默认2个槽，第3个是外装技能槽，第4个槽是宠物队长技
    for i = 0, DEF_PROPS_LEN - 1 do
        local isTouch = true
        local pImgProps = ImageView:create()
        pImgProps:setTag(i)

        -- 外装技能槽
        if i == DEF_CLOTH_PROP_INDEX then
            pImgProps:loadTexture(UI_PATH_HUD .. "imgBDJNkuang2.png")
            pImgProps:setVisible(hasClothSkill)
            -- 初始化显示外装技能数量
            self.pClothSkillCount = DNDNum:create(UI_PATH_COCOUINEW .. "nlb/nlblvshuzhi.png", 10, -1, 0)
            self.pClothSkillCount:setScale(1.4)
            self.pClothSkillCount:setPosition(33.0, -34.0)
            self.pClothSkillCount:setNum(skillCount)
            pImgProps:addNode(self.pClothSkillCount, 10)

            if skillCount >= 10 then
                self.pClothSkillCount:setPositionX(28.0)
                self.pClothSkillCount:setScale(1.1)
            end

            self:lSetTouchEnabledImgProps(false, pImgProps)
            indexPos = indexPos + 1

            -- 宠物队长技能槽
        elseif i == DEF_PET_PROP_INDEX then
            pImgProps:loadTexture(UI_PATH_HUD .. "imgBDJNkuang3.png")
            pImgProps:setVisible(false)
            if true == hasClothSkill then
                indexPos = indexPos + 1
            end

        else
            pImgProps:loadTexture(UI_PATH_HUD .. "imgBDJNkuang.png")

            if i == DEF_VIP_PROP_INDEX then
                isTouch = isShowVipProp
                pImgProps:setVisible(isShowVipProp)

                if true == isShowVipProp then
                    indexPos = indexPos + 1
                end
            else
                pImgProps:setVisible(true)
                indexPos = indexPos + 1
            end

        end

        pImgProps:setTouchEnabled(isTouch)
        pImgProps:setPosition(ccp(- pImgProps:getContentSize().width * indexPos, 0))
        self.pPropsPanel:addChild(pImgProps)
        -- 设置空技能ID
        local pParam = DNDParams:create()
        pParam:setInt(tonumber(DEF_NULL_SKILL_ID))
        pImgProps:setUserObject(pParam)
        -- 添加事件
        local callback = function(pSender, iType) self:lOnPropsItemClick(pSender, iType) end
        pImgProps:addTouchEventListener(callback)
        pPropsAry:addObject(pImgProps)
    end
    -- for

    self:setPropsAry(pPropsAry)
    self:lOnChangePetSkill()
end

function LDNDHud:lInitChat()

    self:lInitSpecial();

    -- 聊天泡泡容器
    CC_SAFE_RELEASE(self:getPaoPaoAry())
    local pPaoPaoAry = CCArray:create()
    pPaoPaoAry:retain()
    self:setPaoPaoAry(pPaoPaoAry)

    g_lglobal:lGetBattleGlobal().pBattleChat = nil
    self.pChat = nil
    local mapType = g_lglobal:lGetBattleGlobal():getCurrMapInfo().type

    if mapType == DEF_MAP_TYPE_NORMAL or mapType == DEF_MAP_TYPE_BOSSMAP then
        local pNode = clscast(self, 'CCNode')
        self.pChat = LSceneFace.new()
        self.pChat.iMode = mapType
        pNode:addChild(clscast(self.pChat, 'CCNode'), DEF_TAG_HUD_CHAT)
        g_lglobal:lGetBattleGlobal().pBattleChat = self.pChat
        clscast(self.pChat, 'CCNode'):retain()
    end

    -- 添加泡泡
    local len = g_lglobal:lGetBattleGlobal():getHeroList():count()

    for i = 0, len - 1 do
        local pHero = g_lglobal:lGetBattleGlobal():getHeroList():objectAtIndex(i)
        local paopao = DNDMsgPaoPao:create()
        paopao.pUILayer = nil
        pHero = clscast(pHero, 'DNDCharacter')
        paopao:setCharacter(pHero)
        paopao:setAutoRelease(false)
        paopao:setTimer(0.0)
        pPaoPaoAry:addObject(paopao)
        clscast(g_lglobal:getGameFrontLayer(), 'CCNode'):addChild(clscast(paopao, 'CCNode'), DEF_TAG_HUD_PAOPAO)
        paopao:setVisible(false)

        if nil ~= self.pChat then
            self.pChat:lAddPaoPao(paopao)
        end
    end

    return true
end

function LDNDHud:lInitAutoUI()
    -- 托管按钮
    self.pAutoBtn = _.getButtonByName(self.pLayout, "btnTuoguan")
    local x, y = _.getPosition(self.pAutoBtn)
    self.autoBtnPos = ccp(x, y)
    self:setAutoBtn(self.pAutoBtn)

    if self.iMapType ~= DEF_MAP_TYPE_CALLBOSS and self.iMapType ~= DEF_MAP_TYPE_PVE then
        self.pAutoBtn:setTouchEnabled(false)
        self.pAutoBtn:setVisible(false)
    else
        local onClick = function(pSender, iType)
            self:lOnAutoBtnClick(pSender, iType)
        end
        self.pAutoBtn:addTouchEventListener(onClick)
    end

    self:lEnableAutoBtn(false)
end

function LDNDHud:lInitGuaiWavesUI()
    self.pPanelGuaiTou = _.getPanelByName(self.pLayout, "panelGuaitou")
    if false == self:lCheckShowGuaiWavesUI() then return end

    local winSize = self.pLayout:getContentSize()
    local pos = ccp(winSize.width * 0.5, winSize.height * 0.5)
    -- 一大波怪
    self.pGuaiWavesAni = DNDUiHelper:createCCBEffect("ZUI_lydbg")
    self.pGuaiWavesAni:setVisible(false)
    self.pGuaiWavesAni:setPosition(pos)
    self.pLayout:addNode(self.pGuaiWavesAni)

    self.pBossWavesAni = DNDUiHelper:createCCBEffect("ZUI_lboss")
    self.pBossWavesAni:setVisible(false)
    self.pBossWavesAni:setPosition(pos)
    self.pLayout:addNode(self.pBossWavesAni)
    -- 进度条
    local pGuaiWavesBar = _.getLoadingBarByName(self.pLayout, "ProgressBar_2")
    local waveCount = g_lglobal:lGetBattleGlobal():getWavesInfo().totalCount

    if waveCount <= 1 then
        pGuaiWavesBar:setPercent(100)
    else
        pGuaiWavesBar:setPercent(0)
    end

    -- 当前波的指示标识
    local pImgCurrWaves = _.getImageViewByName(self.pLayout, "imgCurrWaves")
    pImgCurrWaves:setPositionY(40)
    local pAcMove = CCMoveBy:create(.4, ccp(.0, 6.0))
    local arr = CCArray:create()
    arr:addObject(pAcMove)
    arr:addObject(pAcMove:reverse())
    local pRepeatAc = CCRepeatForever:create(CCSequence:create(arr))
    pImgCurrWaves:runAction(pRepeatAc)
    -- 未通关的图标
    local pGuaiIconTmp = _.getImageViewByName(self.pLayout, "imgKuangdi_guai_2")
    pGuaiIconTmp:setVisible(false)
    local pBossIconTmp = _.getImageViewByName(self.pLayout, "imgKuangdi_guai_2_3")
    -- 通关的图标
    local pPassGuaiIconTmp = _.getImageViewByName(self.pLayout, "imgKuangdi_guai")
    -- 图标在进度条的间隔
    local barDis = pGuaiWavesBar:getSize().width /(waveCount - 1)
    -- 坐标
    local posX, posY = pGuaiWavesBar:getPosition()
    posX = posX + pGuaiWavesBar:getSize().width * .5
    local pGuaiIcon = nil
    local pPassGuaiIcon = nil
    -- 是否有BOSS
    local hasBoss = g_lglobal:lGetBattleGlobal():hasBoss()

    -- 顶部UI
    local i = waveCount

    for n = 1, waveCount do
        if true == hasBoss and i == waveCount then
            pGuaiIcon = pBossIconTmp
        else
            pGuaiIcon = clscast(pGuaiIconTmp:clone(), 'ImageView')
            self.pPanelGuaiTou:addChild(pGuaiIcon)
        end

        pGuaiIcon:setPosition(ccp(posX, posY))
        pGuaiIcon:setTag(i)
        pGuaiIcon:setVisible(true)

        pPassGuaiIcon = clscast(pPassGuaiIconTmp:clone(), 'ImageView')
        pPassGuaiIcon:setPosition(ccp(posX, posY))
        pPassGuaiIcon:setVisible(false)
        pPassGuaiIcon:setTag(i + 10)
        self.pPanelGuaiTou:addChild(pPassGuaiIcon)

        if i == 1 then
            pImgCurrWaves:setPositionX(posX)
        end

        posX = posX - barDis
        i = i - 1
    end
end

-- DNDMonster*
function LDNDHud:lInitBossBloodBar(pBoss)
    self.bossBloodBarSubCount = 0
    if nil == pBoss then return end
    local pBossChara = clscast(pBoss, 'DNDCharacter')
    local pLayout = self.pBossLayout
    -- 显示BOSS血条
    pBoss:setIsShowBossBar(true)
    self.pBossForBloodBar = pBoss
    self.bossBloodDiffer = 0
    self.iCurBossBar = 0
    self.isAniBossHP = false
    self.iTimeAniLimit = true == self:lIsTeachLevel() and 2 or 10

    if nil == self.panelBossBlood then
        self.pBossLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_bossline.json")
        pLayout = self.pBossLayout
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        pLayout:setSizeType(SIZE_ABSOLUTE)
        self.pUILayer:addWidget(pLayout)
        self.panelBossBlood = _.getPanelByName(pLayout, "panelboss")
        self.pBossBloodNumber = _.getLabelAtlasByName(pLayout, "nlbShu")
    end

    self.tBossBloodBar = { }
    -- 名称
    local pName = _.getLabelByName(pLayout, "txtBossZi")
    pName:setText(pBossChara:getPlayerName())
    local pNameDi = _.getLabelByName(pLayout, "txtBossZi0")
    pNameDi:setText(pBossChara:getPlayerName())
    -- 等级
    local pLevel = _.getLabelAtlasByName(pLayout, "nlbBossLevel")
    pLevel:setStringValue(tostring(pBossChara:getLevel()))
    -- 血条
    local pBossBloodBar = _.getLoadingBarByName(pLayout, "barBossxie1")
    pBossBloodBar:setVisible(false)
    local pImgFace = _.getImageViewByName(pLayout, "barBosskuang")
    -- 创建遮罩
    local maskPath = UI_AVATAR_PATH .. "imgtx_white.png"
    local avatarPath = UI_AVATAR_PATH .. pBoss:lGetIconName() .. ".jpg"
    local node = DNDUiHelper:createClipNode(maskPath, avatarPath)
    if nil == node then
        node = DNDUiHelper:createClipNode(maskPath, UI_AVATAR_DEFAULT)
    end

    node:setPosition(pImgFace:getPosition())
    -- 加入头像
    _.addNode(self.panelBossBlood, node, pImgFace:getZOrder() -1)
    -- 血槽条数（向上取整）
    local iEachBlood = g_lglobal:lGetConfig("eachBossBlood")
    iEachBlood = iEachBlood > 0 and iEachBlood or 2000
    self.bossBloodBarCount = math.ceil(pBoss:getMaxHP() / iEachBlood)
    self.iCurBossBar = self.bossBloodBarCount
    -- 每条血槽的血量
    self.bossBloodPerBar = pBoss:getMaxHP() / self.bossBloodBarCount
    local bossId = pBoss:getBossId() > 0 and pBoss:getBossId() or pBoss:getPlayerId()
    -- 需要创建的UI血条数量，最多N_BBAR条
    self.iBossBarCount = self.bossBloodBarCount > self.N_BBAR and self.N_BBAR or self.bossBloodBarCount
    -- 创建血条
    for i = 0, self.iBossBarCount - 1 do
        local pBar = DNDLoadingBar:create()
        local pBarNode = clscast(pBar, 'CCNode')
        local pBarWidget = clscast(pBar, 'Widget')

        -- 取颜色下标，最后一条和最后第二条的血量固定为红和黄
        local iColor = 1
        local pBarLoading = clscast(pBar, 'LoadingBar')
        if self.bossBloodBarCount < 3 then
            iColor = i + 1
        else
            iColor = #self.tBossBloodColor - i
        end
        local c = self.tBossBloodColor[iColor]

        local x, y = pBossBloodBar:getPosition()
        local capInsets = clscast(pBossBloodBar, 'LoadingBar'):getCapInsets()
        local pBarParent = clscast(pBossBloodBar, 'CCNode'):getParent()
        pBar:setBossId(bossId)
        pBarNode:setZOrder(i + 1)
        pBarLoading:setScale9Enabled(true)
        pBarWidget:setSize(pBossBloodBar:getSize())
        pBarNode:setScale(pBossBloodBar:getScale())
        pBarLoading:setCapInsets(pBossBloodBar:getCapInsets())
        pBarLoading:loadTexture(UI_PATH_COCOUINEW .. "bar/barZXuetiao_zd.png")
        pBarWidget:setColor(c)
        pBarNode:setPosition(ccp(x, y))
        pBar:setIndex(self.bossBloodBarCount - i - 1)
        pBarLoading:setPercent(100)
        clscast(pBarParent, 'CCNode'):addChild(pBarNode)
        table.insert(self.tBossBloodBar, pBar)
    end

    -- 设置血条
    self:lSetBossBloodBar(pBoss)

    -- 隐藏顶部多波怪UI
    if nil ~= self.pPanelGuaiTou then self.pPanelGuaiTou:setVisible(false) end

    local pGameSize = _.getContentSize(self:lGetGameLayer())
    self:lGetGameLayer():setSpring(ccp(pGameSize.width * .5, pGameSize.height * .5))
end

-- 始起化BOSS血条，一开始血量小于最大血量
function LDNDHud:lSetBossBloodBar(pBoss)

    local iDiffer = pBoss:getMaxHP() - pBoss:getHP()
    -- 计算要扣掉多少条血条
    local decCount = math.floor(iDiffer / self.bossBloodPerBar)
    -- 当前血条
    local iCurBar = self.bossBloodBarCount - decCount
    -- 显示血条数量
    self:lShowBossBloodNumber(iCurBar)

    -- 当前扣除的血量
    local iCurr = iDiffer -(self.bossBloodBarCount - iCurBar) * self.bossBloodPerBar
    local tableIndex = iCurBar > self.N_BBAR and self.iBossBarCount or iCurBar
    local pBar = self.tBossBloodBar[tableIndex]
    -- 百分比
    local p = 100 - iCurr / self.bossBloodPerBar * 100
    clscast(pBar, 'LoadingBar'):setPercent(p)

    self.iCurBossBar = iCurBar
    self.bossBloodDiffer = iDiffer
end

-- DNDMonster* 
function LDNDHud:lUpdateBossBloodBar(pBoss)
    if #self.tBossBloodBar <= 0 or nil == self.pBossForBloodBar or nil == pBoss or
        self.pBossForBloodBar:getPlayerId() ~= pBoss:getPlayerId() or true == self.isAniBossHP then
        return
    end

    local iDiffer = pBoss:getMaxHP() - pBoss:getHP()
    if iDiffer <= 0 or self.bossBloodDiffer == iDiffer then return end

    self.isAniBossHP = true
    self.timeAniBlood = 0
    -- 回血状态
    self.isBloodReturning = iDiffer < self.bossBloodDiffer
    -- 与最大血量的相差值
    self.bossBloodDiffer = iDiffer
    -- 计算要扣掉多少条血条
    self.bossBloodBarSubCount = math.floor(self.bossBloodDiffer / self.bossBloodPerBar)
    -- 当前要扣掉的血条数 = 总的扣掉血条数量 - （总血条数量 - 当前的血条）
    self.bossBloodBarSubCount = self.bossBloodBarSubCount -(self.bossBloodBarCount - self.iCurBossBar)
    self.bossBloodAniVer = self.bossBloodAniVer + 1;
    -- 开始更新血条动画
    self:lOnBossBloodBarHandler(self.bossBloodBarSubCount, self.bossBloodAniVer);
end

function LDNDHud:lOnBossBloodBarHandler(iSubCount, iVer)
    if iVer ~= self.bossBloodAniVer then
        return;
    end

    local ignoreAni = false;
    if iSubCount > 10 then
        ignoreAni = true;
    end

    -- if self.timeAniBlood > self.iTimeAniLimit then
    --[[
        self:lShowBossBloodNumber(0)
        for k, v in pairs(self.tBossBloodBar) do
            clscast(v, 'LoadingBar'):setPercent(0)
        end
        --]]
    -- 把动画停了，重新开始
    -- 扣血条数
    -- return
    -- end

    self.timeAniBlood = self.timeAniBlood + 0.1

    -- 当前boss血条
    local iCurBar = self.iCurBossBar
    if iCurBar <= 0 then
        self.isAniBossHP = false
        return
    end

    -- 回调时处理血条UI
    if iCurBar > self.N_BBAR - 1 and iSubCount < self.bossBloodBarSubCount then

        local iNextBar = iCurBar - 1
        local pTmpBar = table.remove(self.tBossBloodBar, self.N_BBAR)
        table.insert(self.tBossBloodBar, 1, pTmpBar)
        -- 插入一个空的回调函数
        local pFuncEmpty = function() end
        pTmpBar:registerEndHandler( function() end)

        -- 重置血条属性
        local iColor = iNextBar
        if iNextBar > self.N_BBAR then
            iColor = iNextBar %(#self.tBossBloodColor - 1) + 1
            -- 防止显示红色与黄色
            if iColor <= 2 then
                iColor = #self.tBossBloodColor + 1 - iColor
            end
        end
        local c = self.tBossBloodColor[iColor]
        pTmpBar:setPerInc(0.1)
        clscast(pTmpBar, 'Widget'):setColor(c)
        clscast(pTmpBar, 'CCNode'):setZOrder(1)
        clscast(pTmpBar, 'LoadingBar'):setPercent(100)
    end

    local tableIndex = iCurBar > self.N_BBAR and self.iBossBarCount or iCurBar
    local pBar = self.tBossBloodBar[tableIndex]
    -- 设置血条扣血速度
    if false == ignoreAni then
        if iSubCount > 0 then
            pBar:setPerInc(0.2 +(iSubCount - 1) * 0.03)
        end
        -- 放置于所有血条UI的最高层
        clscast(pBar, 'CCNode'):setZOrder(self.iBossBarCount)
    end

    -- 扣血条数
    local iSub = iSubCount > 0 and 1 or 0
    -- 更新当前boss血条数量
    iCurBar = iCurBar - iSub
    self.iCurBossBar = iCurBar

    -- 当前扣除的血量
    local iCurr = self.bossBloodPerBar
    if iSub == 0 then
        iCurr = self.bossBloodDiffer -(self.bossBloodBarCount - iCurBar) * self.bossBloodPerBar
    end
    -- 百分比
    if false == ignoreAni then
        local p = 100 - iCurr / self.bossBloodPerBar * 100
        if p > 0 and p < 8 then p = 8 end
        pBar:setPercentAni(p)
    end
    -- 更新显示boss血条数量
    self:lShowBossBloodNumber(iCurBar)

    if iSubCount > 0 then
        local callback = function()
            self:lOnBossBloodBarHandler(iSubCount - 1, iVer)
        end
        -- 注册回调函数
        if false == ignoreAni then
            pBar:registerEndHandler(callback)
        else
            self:lOnBossBloodBarHandler(iSubCount - 1, iVer)
        end
    else
        self.isAniBossHP = false
    end
end

-- 更新显示BOSS血条数量
function LDNDHud:lShowBossBloodNumber(num)
    if nil == self.pBossBloodNumber then return end

    local pImgX = _.getImageViewByName(self.pLayout, "barBosskuang_1_2")
    local iDigit = DNDUtil:getDigit(num)
    local fScale = 1.0

    if iDigit > 3 then
        fScale = .5
    elseif iDigit > 2 then
        fScale = .7
    end

    if nil ~= pImgX then
        pImgX:setScale(fScale)
    end

    self.pBossBloodNumber:setScale(fScale)
    self.pBossBloodNumber:setStringValue(tostring(num))
end

function LDNDHud:lUpdateGuaiWavesUI(isGameOver)
    -- WAVES_INFO*
    local pWavesInfo = g_lglobal:lGetBattleGlobal():getWavesInfo()
    if nil == pWavesInfo or nil == self.pPanelGuaiTou or false == self.pPanelGuaiTou:isVisible() then return end

    local waveCount = pWavesInfo.totalCount
    local currWave = pWavesInfo.nextWaveCount
    local pGuaiWavesBar = clscast(self.pPanelGuaiTou:getChildByName("ProgressBar_2"), 'LoadingBar')
    local pImgCurrWaves = clscast(self.pPanelGuaiTou:getChildByName("imgCurrWaves"), 'ImageView')
    local pGuaiIcon = nil
    local pPassGuaiIcon = nil

    -- 更新顶部怪物波数图标与标识
    for i = 1, waveCount do
        pGuaiIcon = clscast(self.pPanelGuaiTou:getChildByTag(i), 'ImageView')
        pPassGuaiIcon = clscast(self.pPanelGuaiTou:getChildByTag(i + 10), 'ImageView')

        if nil ~= pGuaiIcon and nil ~= pPassGuaiIcon then
            if i < currWave then
                pGuaiIcon:setVisible(false)
                pPassGuaiIcon:setVisible(true)

            elseif i == currWave then
                if true == isGameOver then
                    pGuaiIcon:setVisible(false)
                    pPassGuaiIcon:setVisible(true)
                else
                    -- 动一下
                    local pScaleBy = CCScaleBy:create(.8, 1.2)
                    local arr = CCArray:create()
                    arr:addObject(pScaleBy)
                    arr:addObject(pScaleBy:reverse())
                    pGuaiIcon:runAction(CCSequence:create(arr))
                    -- 标识
                    pImgCurrWaves:setPositionX(pGuaiIcon:getPositionX())
                end

                break
            end
            -- elseif
        end
    end

    -- 进度条更新
    local percent = waveCount <= 1 and 100 or 100 /(waveCount - 1)
    if waveCount > 1 then percent = percent *(currWave - 1) end
    if nil ~= pGuaiWavesBar then pGuaiWavesBar:setPercent(percent) end
end

function LDNDHud:lGuaiWavesComingAni()
    self:lCheckShowGuaiWavesUI()
    -- WAVES_INFO*
    local pWavesInfo = g_lglobal:lGetBattleGlobal():getWavesInfo()
    local pGod = clscast(g_lglobal:lGetBattleGlobal():getGodMonster(), 'DNDMonsterGod')

    if pWavesInfo.totalCount <= 1 or nil == pGod or true == pGod:getIsBuildIng() then
        return
    end

    local callback = function()
        self:lOnWavesAniComplete()
    end

    -- 最后一波
    if pWavesInfo.currWave >= pWavesInfo.totalCount and true == g_lglobal:lGetBattleGlobal():hasBoss() then
        -- BOSS来袭
        if nil ~= self.pBossWavesAni then
            DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_BATTLE_BOSSCOMING)
            self:setIsWavesAniPlaying(true)
            pGod:setIsBuildIng(true)
            self.pBossWavesAni:setVisible(true)
            self.pBossWavesAni:runAnimationsForSequenceNamed(DEF_CCBI_DEFAULT_SEQ)
            _.scheduleOnce(self, callback, 1.5)
        end
    else
        if nil ~= self.pGuaiWavesAni then
            DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_BATTLE_GUAICOMING)
            self:setIsWavesAniPlaying(true)
            pGod:setIsBuildIng(true)
            self.pGuaiWavesAni:setVisible(true)
            self.pGuaiWavesAni:runAnimationsForSequenceNamed(DEF_CCBI_DEFAULT_SEQ)
            _.scheduleOnce(self, callback, 1.2)
        end
    end

    self:lUpdateGuaiWavesUI(false)
end

function LDNDHud:lOnWavesAniComplete()
    if nil ~= self.pBossWavesAni then
        self.pBossWavesAni:setVisible(false)
    end

    if nil ~= self.pGuaiWavesAni then
        self.pGuaiWavesAni:setVisible(false)
    end

    local callback = function() self:lOnWavesAniPlaying() end
    _.scheduleOnce(self, callback, 1.5)
end

function LDNDHud:lOnWavesAniPlaying()
    self:setIsWavesAniPlaying(false)
end

function LDNDHud:lUpdateHud()
    return false
end

function LDNDHud:lSetBackUpHp(iPlayerId, iPretendId, iHP)
    self.tBackUpHeroHp[iPlayerId] = { iHP = iHP, iPretendId = iPretendId };
end

function LDNDHud:lNativeUpdateHud()
    -- 先还原英雄血量
    if table.maxn(self.tBackUpHeroHp) > 0 then
        local pHeroList = g_lglobal:lGetBattleGlobal():lGetGameLayer():getHeros();
        local heroLen = pHeroList:count()
        local pHero = nil
        local checkPlayerId = 0;
        for j = 0, heroLen - 1 do
            pHero = clscast(pHeroList:objectAtIndex(j), 'DNDHero')
            checkPlayerId = pHero:getPlayerId();
            for k, v in pairs(self.tBackUpHeroHp) do
                if checkPlayerId == k then
                    if 0 == pHero:getHP() and pHero:getCurrBuildInfo().pretendId ~= v.iPretendId then
                        pHero:setHP(v.iHP);
                        -- cclog("reset player hp"..v.iHP);
                    end
                    break;
                end
            end
        end
    end
    self.tBackUpHeroHp = { };
    return false
end

-- 更新玩家显示数据
--[[
function LDNDHud:lUpdatePlayerHud()
    if nil == self.pMyHero then return false end
    local iHp = self.pMyHero:getHP()
    -- 网络卡断时，玩家需要等待收到切换英雄协议后才能操作
    if false == self.isWaitNet and iHp <= 0 then
        self.isWaitNet = true
        self:lGetGameLayer():enableTouch(false)
        self:lCloseBar()
        self:lEnableAutoBtn(false)
    elseif true == self.isWaitNet and iHp > 0 then
        local pCurrChara = self:lGetGameLayer():getCurrentChara()
        if nil ~= pCurrChara and pCurrChara:getCharaType() == DEF_WB_PLAYER and g_lglobal:lIsMe(pCurrChara:getPlayerId()) then
            self.isWaitNet = false
            self:lGetGameLayer():enableTouch(true)
            self:lOpenBar()
            self:lEnableAutoBtn(self:lIsAutoOpen())
        end
    end
    return false
end
--]]

function LDNDHud:lUpdatePlayerIcon()
    return false
end

function LDNDHud:lUpdateBoxCount()
    return false
end

-- 更新风力
function LDNDHud:lUpdateWind(level)
    if nil == self.pFengliPanel then
        if nil == self.pLayout then
            self.pLayout = clscast(self:getLayout(), 'Layout')
        end

        -- 风力面板
        self.pFengliPanel = _.getPanelByName(self.pLayout, "panelFengli")
        self.pFengliPanel:setVisible(false)
        self.pWindNumberLabel = _.getLabelAtlasByName(self.pFengliPanel, "nlbWindLevel")
    end

    if false == g_lglobal:lGetBattleGlobal():getIsShowWind() then
        self.pFengliPanel:setVisible(false)
        self:lRemoveWindEffect()
    else
        local absLevel = math.abs(level)
        self.pFengliPanel:setVisible(true)

        if nil ~= self.pWindNumberLabel then
            self.pWindNumberLabel:setStringValue(tostring(absLevel))
        end

        local pLeftWind = nil
        local pRightWind = nil
        local strName = ""

        for i = 1, 3 do
            strName = "imgFxiang1" .. i
            pLeftWind = clscast(self.pFengliPanel:getChildByName(strName), 'ImageView')
            pLeftWind:setVisible(false)
            strName = "imgFxiang0" .. i
            pRightWind = clscast(self.pFengliPanel:getChildByName(strName), 'ImageView')
            pRightWind:setVisible(false)

            if i <= absLevel then
                if level < 0 then
                    pLeftWind:setVisible(true)
                elseif level > 0 then
                    pRightWind:setVisible(true)
                end
            end
        end

        -- 风的特效
        if absLevel > 0 then
            local windName = "UI_Fengli_z0" .. absLevel
            local iTag = absLevel

            if nil == self.pWindEffect or clscast(self.pWindEffect, 'CCNode'):getTag() ~= iTag then
                if nil ~= self.pWindEffect then
                    _.removeFromParentAndCleanup(self.pWindEffect)
                end

                CC_SAFE_RELEASE(self.pWindEffect)
                self.pWindEffect = DNDUiHelper:createCCBEffect(windName)
                clscast(self.pWindEffect, 'CCNode'):setTag(iTag)
                self.pWindEffect:retain()
                self.pLayout:addNode(self.pWindEffect)
                local winSize = self.pLayout:getContentSize()
                _.setPosition(self.pWindEffect, ccp(winSize.width * 0.5, winSize.height * 0.5))
            end

            local rot = level < 0 and 0 or 180
            self.pWindEffect:setVisible(true)
            self.pWindEffect:setRotationY(rot)
        else
            self:lRemoveWindEffect()
        end
    end

    return true
end

function LDNDHud:lRemoveWindEffect()
    if nil ~= self.pWindEffect then
        _.removeFromParentAndCleanup(self.pWindEffect)
    end

    CC_SAFE_RELEASE(self.pWindEffect)
    self.pWindEffect = nil
end

function LDNDHud:lUpdateAngerEffect()
    return false
end

-- 更新外装技能数量
function LDNDHud:lUpdateClothSkillCount()
    -- 更新背包数据
    local pHero = self.pMyHero

    if nil == pHero:getWaiClothInfo() then return false end

    if false == g_lglobal:lGetBattleGlobal():getIsTrialPretend() then
        g_lglobal:getAccount():refreshBagItemByItemId(pHero:getWaiClothInfo().ref_item_id, -1)
    end

    -- SKILL_PARAMS*
    local pSkillParams = pHero:getCurrClothSkill()

    if nil ~= pSkillParams then
        if pSkillParams.skillCount <= 0 then
            -- ROLESHOWINFO*
            local pInfo = pHero:getRoleInfo()
            if nil ~= pInfo then DNDAudioManager:shareAudio():PlaySound(pInfo.vSoundNoItem) end
            return false
        end

        -- 标志为使用状态
        pSkillParams.isNew = false
        -- 数量减1
        pSkillParams.skillCount = pSkillParams.skillCount - 1

        if nil ~= self.pClothSkillCount then
            if pSkillParams.skillCount < 10 then
                self.pClothSkillCount:setPositionX(33.0)
                self.pClothSkillCount:setScale(1.4)
            end

            self.pClothSkillCount:setNum(pSkillParams.skillCount)
        end
    end

    return true
end

-- 技能item回调
function LDNDHud:lOnSkillItemClick()
    return function(pSender, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end

        local pMyHero = self.pMyHero

        if true == self:getIsSkillPanelClose() or true == self:getIsPlayGetNewSkill()
            or true == pMyHero:getIsFreeze() or 0 ~= pMyHero:getWSLastVertigo() then
            return
        end

        -- cocos2d::ui::UIButton*
        local curBtn = clscast(pSender, 'Button')
        local index = clscast(curBtn, 'CCNode'):getTag()
        local pSkillItem = clscast(self:getSkillItem(index), 'ImageView')
        -- 有锁，技能就应该失效了 ui::UIImageView*
        local pEmptyNode = pSkillItem:getChildByTag(DEF_TAG_NOME_ITEM)
        if nil ~= pEmptyNode then return end

        -- DNDItem*
        local pItem = pMyHero:getSkillItem(index)
        -- DNDItemSkill*
        local pItemSkill = g_lglobal:lGetBattleGlobal():getItemSkillWithId(pItem:getId())

        -- 锁定技能点击
        if self:getCurLockSkillId() ~= -1 then
            if pItem:getId() == self:getCurLockSkillId() then
                self:setCurLockSkillId(-1)
                -- 开启战斗点击事件
                self:lGetGameLayer():enableTouch(true)
            else
                return
            end
        end

        -- 精力不足
        if nil == pItemSkill or pMyHero:getPF() < pItemSkill:getConsumePower() then return end

        if pItem:getUsed() == 1 and pItem:getShowed() and pItem:getEnable() then
            pItemSkill:setCurrTimes(pItemSkill:getCurrTimes() + 1)
            pMyHero:setPF(pMyHero:getPF() - pItemSkill:getConsumePower())
            self:lCloseTeachConversation()
            self:getGameScene():getGameLayer():SendMsgUseSkill(pMyHero:getCharaType(), pMyHero:getPlayerId(), pItem:getId())
            pItem:setShow(true)
            local itemids = LShortVector.new()
            local isPretendSkills = LByteVector.new()
            itemids:push_back(pItem:getId())
            isPretendSkills:push_back(0)
            self:lGetGameLayer():sendProtocalSkillEquip(itemids, isPretendSkills, true, pMyHero, 0)
            itemids:delete()
            isPretendSkills:delete()

            -- 道具类型，当前局只能用一次
            if pItemSkill:getAttackType() == DNDItemSkill.E_ATTACKTYPE_ONLY or false == pItemSkill:lCheckCanUse() then
                if pItemSkill:getSubtype() == DNDItemSkill.E_SUBTYPE_FLY then
                    self:lEnableAutoBtn(false)
                    self:disableAllItems(true)
                    self:setIsUseFlySkill(true)
                else
                    pItem:setRoundDisabled(true)
                    pItem:setEnable(false)
                    pItem:setUsed(0)
                end
            end

            -- 新技能教学
            local indexTeach = self:getTeachLevelIndex()

            -- 使用其它道具后，飞行技能不能用
            if false == pItemSkill:getCanUseFlySkill() then self:disabledFlyItem(true) end

            -- 禁用切换英雄
            self:enableChangeHeroIcon(false)

            -- 移除箭头
            if true == self:lRemoveTeachVector() then
                -- 显示手指
                if indexTeach ~= DNDGlobal.DEF_SKILLTEACH_GUIDE_USESKILL then
                    self.isTeaching = false
                    self:setIsTeaching(self.isTeaching)
                    self:lShowTeachShootBulletFinger()
                end
            end

            -- 技能教学(新手关卡)
            if g_lglobal:getNewTeachStep() == DNDGlobal.DEF_NEWTEACH_GUIDE_SKILL then
                -- g_lglobal:setNewTeachStep(DNDGlobal.DEF_NEWTEACH_GUIDE_ANGER)
                -- g_lglobal:setOptionsTeachStep(1)
                self:continueGameAfterTeachOver()
            end

            if indexTeach == DNDGlobal.DEF_SKILLTEACH_GUIDE_MOVE and self:getNewSkillStep() == 1 then
                self:lShowOperationTeach()

            elseif indexTeach == DNDGlobal.DEF_SKILLTEACH_GUIDE_NEWSKILL and g_lglobal:getOptionsTeachStep() == 1 then
                -- 开启技能槽点击
                for i = 0, DEF_SKILL_LEN - 1 do
                    if i < 2 then
                        clscast(self:getSkillItem(i), 'ImageView'):setTouchEnabled(true)
                    end
                end

                g_lglobal:setOptionsTeachStep(2)
                self:continueGameAfterTeachOver()
                -- 开启移动
                self.pMoveLeftBtn:setTouchEnabled(true)
                self.pMoveRightBtn:setTouchEnabled(true)

            elseif indexTeach == DNDGlobal.DEF_SKILLTEACH_GUIDE_USESKILL then
                if g_lglobal:getOptionsTeachStep() == 1 then
                    g_lglobal:setOptionsTeachStep(2)
                    self:lTeachConversation()
                else
                    g_lglobal:setOptionsTeachStep(3)

                    -- 开启技能槽
                    for i = 0, DEF_SKILL_LEN - 1 do
                        clscast(self:getSkillItem(i), 'ImageView'):setTouchEnabled(true)
                    end

                    self:lGetGameLayer():enableTouch(true)
                    -- 显示手指
                    self:lShowTeachShootBulletFinger()
                end

                -- 飞行教学
            elseif indexTeach == DNDGlobal.DEF_SKILLTEACH_GUIDE_FLY and g_lglobal:getOptionsTeachStep() == 1 then
                g_lglobal:setTeachStep(DNDGlobal.DEF_NEWTEACH_GUIDE_PVE_STRENGTHEN)
                g_lglobal:setOptionsTeachStep(2)
                self:continueGameAfterTeachOver()
                self.pMoveLeftBtn:setTouchEnabled(true)
                self.pMoveRightBtn:setTouchEnabled(true)
            end

        elseif pItem:getUsed() == -1 then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_ROOM_FORVIP"), DNDNotifyManager.E_NOTIFY_SHOW_TYPE_ONLY)
        end
        -- if
    end
    -- function
end

function LDNDHud:lOnPropsItemClick(pSender, iType, isAutoUsing)
    if iType ~= TOUCH_EVENT_ENDED then return end
    local pMyHero = self.pMyHero
    local iTeachIndex = self:getTeachLevelIndex()
    local iSubStep = g_lglobal:getOptionsTeachStep()

    if nil == isAutoUsing or false == isAutoUsing then
        if (true == self:getIsSkillPanelClose() and false == self:getIsAuto())
            or true == pMyHero:getIsFreeze() or 0 ~= pMyHero:getWSLastVertigo()
            or(iTeachIndex == DEF_SKILLTEACH_GUIDE_CHANGEHERO and iSubStep == 1 and self:getChangeHeroIcons():count() > 1) then
            return
        end
    end

    -- 道具技能槽 cocos2d::ui::UIImageView*
    local pImgProps = clscast(pSender, 'ImageView')
    if nil == pImgProps then return end

    -- 下标
    local indexProps = pImgProps:getTag()
    -- 技能ID
    local skillId = clscast(pImgProps:getUserObject(), 'DNDParams'):getInt()
    --        skillId = 13441 -- Testing...
    if skillId == DEF_NULL_SKILL_ID then return end

    -- 如果在新手教学
    if g_lglobal:getNewTeachStep() < DNDGlobal.DEF_NEWTEACH_GUIDE_PVE_ADVENTURE then
        if g_lglobal:getNewTeachStep() == DNDGlobal.DEF_NEWTEACH_GUIDE_SKILL and g_lglobal:getOptionsTeachStep() == 1 then
            pImgProps:removeNodeByTag(9999)

            if nil ~= self.pTeachConversation then
                self:lCloseTeachConversation()

                local callback = function()
                    -- 延时播放下一个教学
                    if g_lglobal:getOptionsTeachStep() == 1 then
                        g_lglobal:setOptionsTeachStep(2)
                        self:lTeachConversation()
                    end
                end
                _.scheduleOnce(self, callback, 2.0)
            end
        else
            return
        end

    elseif iTeachIndex == DEF_SKILLTEACH_GUIDE_USEPROP then
        self:lCloseTeachConversation()
        self:showTeachPropSkill(false, indexProps)
        -- 开启技能槽
        self:lEnableSkillItems(true)
    end

    -- 锁定技能点击
    if self:getCurLockSkillId() ~= -1 then
        if skillId == self:getCurLockSkillId() then
            self:setCurLockSkillId(-1)
            -- 开启战斗点击事件
            self:lGetGameLayer():enableTouch(true)
        else
            return
        end
    end

    -- 技能信息 SKILLINFO*
    local pSkillInfo = g_lglobal:getSkillById(skillId)

    if nil == pSkillInfo or self:checkEnergyIsFull(pSkillInfo) then return end

    -- 如果是在限回合场景使用定时闹钟则不记回合次数( 15.3.23 WM )
    if pSkillInfo.subtype == LDNDItemSkill.E_SUBTYPE_CLOCK
        and(self.iMapType == DEF_MAP_TYPE_CALLBOSS or self.iMapType == DEF_MAP_TYPE_EXERCISE
        or self.pMapInfo.chapterType == DEF_CHAPTER_TYPE_GUILPWAR or self.pMapInfo.chapterType == DEF_CHAPTER_TYPE_GUILDROB) then
        self:setTimesPause(true)
    end

    -- 外装技能、队长技能直接禁用
    if indexProps == DEF_CLOTH_PROP_INDEX then
        if false == self:lUpdateClothSkillCount() then return end

        self.iUseHeroSkillCount = self.iUseHeroSkillCount + 1;
        self:showTeachPropSkill(false, DEF_CLOTH_PROP_INDEX)
        self:lSetTouchEnabledImgProps(false, pImgProps)

    elseif indexProps == DEF_PET_PROP_INDEX then
        -- 检测触发条件
        if false == pMyHero:checkPetSkillTrigger() then return end

        local pPet = clscast(pMyHero:getPet(), 'DNDPet')
        if nil ~= pPet then
            pPet:setIsCanUsingSkill(false)
        end

        self:lSetTouchEnabledImgProps(false, pImgProps)

    end

    -- 点击特效 DNDSprite*
    local spEffect = DNDUiHelper:createCCBEffect("T_R_000.ccbi")
    spEffect:autoRemoveAnimation(true)
    pImgProps:addNode(spEffect)
    self:lGetGameLayer():SendMsgUseSkill(pMyHero:getCharaType(), pMyHero:getPlayerId(), pSkillInfo.id)
    local itemids = LShortVector.new()
    local isPretendSkills = LByteVector.new()
    itemids:push_back(pSkillInfo.id)
    if indexProps == DEF_CLOTH_PROP_INDEX then
        isPretendSkills:push_back(1)
    else
        isPretendSkills:push_back(0)
    end
    self:lGetGameLayer():sendProtocalSkillEquip(itemids, isPretendSkills, true, pMyHero, 0)
    itemids:delete()
    isPretendSkills:delete()

    -- 用了飞行技能，其它技能不能用
    if pSkillInfo.subtype == LDNDItemSkill.E_SUBTYPE_FLY then
        -- closeBar()
        self:disableAllItems(true)
    end

    -- 使用其它道具后，飞行技能不能用
    if false == pSkillInfo.canUseFlySkill then
        self:disabledFlyItem(true)
    end

    -- 禁用切换英雄
    if self.iUseHeroSkillCount > 1 then
        self:enableChangeHeroIcon(false)
    end

    -- 使用后去掉特效 DNDSprite*
    local pEffTrigger = pImgProps:getNodeByTag(DEF_TAG_TR_EFFECT)

    if nil ~= pEffTrigger then
        _.removeFromParentAndCleanup(pEffTrigger)
    end

    local propsLen = self:getPropsAry():count()
    for i = 0, propsLen - 1 do
        -- cocos2d::ui::UIImageView*
        local pImgProps = clscast(self:getPropsAry():objectAtIndex(i), 'ImageView')
        skillId = clscast(pImgProps:getUserObject(), 'DNDParams'):getInt()
        pSkillInfo = g_lglobal:getSkillById(skillId)

        -- 用掉了，清除
        if nil == pSkillInfo or(indexProps == i and(DEF_CLOTH_PROP_INDEX ~= i) and DEF_PET_PROP_INDEX ~= i) then
            local pParam = DNDParams:create()
            pParam:setInt(DEF_NULL_SKILL_ID)
            pImgProps:setUserObject(pParam)
            pImgProps:removeNodeByTag(DEF_TAG_PROPS)
        elseif pSkillInfo.subtype == LDNDItemSkill.E_SUBTYPE_FLY then
            pImgProps:setEnabled(false)
        end

    end
end

-- 左移动按钮回调
function LDNDHud:lOnMoveLeftBtnClick(pSender, iType)
    -- 播放获取技能时不能点击
    if iType == TOUCH_EVENT_MOVED or true == self:getIsPlayGetNewSkill() or true == self:getIsAuto() then
        return
    end

    -- 兼容旧战斗操作代码
    if false == g_lglobal:lIsBtnControlMode() then return g_lglobal.tConstant.NOT_IMPL end

    local isMoveLeft = 0
    if iType == TOUCH_EVENT_BEGAN then
        isMoveLeft = 1
    end

    self:lSetParams("onMoveLeftBtnClick", isMoveLeft)
end

-- 右移动按钮回调
function LDNDHud:lOnMoveRightBtnClick(pSender, iType)
    if iType == TOUCH_EVENT_MOVED or true == self:getIsPlayGetNewSkill() or true == self:getIsAuto() then
        return
    end

    -- 兼容旧战斗操作代码
    if false == g_lglobal:lIsBtnControlMode() then return g_lglobal.tConstant.NOT_IMPL end

    local isMoveRight = 0

    if iType == TOUCH_EVENT_BEGAN then
        isMoveRight = 1

        if nil ~= self.pMoveTipVector then
            self.pMoveTipVector:setVisible(false)
        end
    else
        if nil ~= self.pMoveTipVector then
            self.pMoveTipVector:setVisible(true)
        end
    end

    self:lSetParams("onMoveRightBtnClick", isMoveRight)
end

-- 调角度
function LDNDHud:lOnAngleBtnClick(pSender, iType)
    return function(pSender, iType)
        if iType == TOUCH_EVENT_MOVED then return end

        local btn = clscast(pSender, 'Button')
        local iTag = btn:getTag()

        self.isAngleUp = false
        self.isAngleDown = false

        if iType == TOUCH_EVENT_BEGAN then
            -- up
            if iTag == 0 then
                self.isAngleUp = true

                -- down
            else
                self.isAngleDown = true
            end
        end
    end
end

function LDNDHud:lOnBtnShootClick(pSender, iType)
    return function(pSender, iType)
        if iType == TOUCH_EVENT_MOVED or true == self:getIsPlayGetNewSkill() then return end

        local pGameLayer = self:lGetGameLayer()
        local pCurrHero = clscast(pGameLayer:getCurrentChara(), 'DNDHero')
        if nil == pCurrHero then return end

        self.isShootHold = false
        self.isAddPower = false
        pCurrHero:setZoomScreenTimer(0.01)

        if iType == TOUCH_EVENT_BEGAN then
            self.isShootHold = true
            self.isAddPower = true
            self.isShootCancel = false

            self:lCloseBar()
            pCurrHero:lStShooReady()

        elseif iType == TOUCH_EVENT_CANCELED then
            self:lSetNowPowerBar(0)
            pCurrHero:lTouchControlStart(DNDHero.DEF_ST_ITEMSKILL)
            pCurrHero:TouchControlEnd(false)
            self:lOpenBar()

        elseif iType == TOUCH_EVENT_ENDED and false == self.isShootCancel then

            --[[ -- 这个是没有辅助线的代码
            -- 拖动超出上限
            local maxLen = g_lglobal:lGetConfig('maxTouchLenth')
            -- 拖动的距离
            local iPercent = self.pNowPowerBar:getPercent()
            local touchCenterLength = iPercent * (maxLen * 0.02)
            pCurrHero:lSetTouchCenterLength(touchCenterLength)
            local rate = (touchCenterLength - LDNDHero.DEF_WB_SHOOT_POWER_MIN) / (maxLen - LDNDHero.DEF_WB_SHOOT_POWER_MIN)
            local shootPower = rate * LDNDHero.DEF_WB_SHOOT_POWER_BASE

            local beginPoint = _.getPosition2(pCurrHero)
             beginPoint.y = beginPoint.y + 35

            local iAngle = self.iCurrAngle
            local r = math.rad(iAngle)
            local touchX = beginPoint.x - touchCenterLength * math.sin(r)
            local touchY = beginPoint.y - touchCenterLength * math.cos(r)

            local speedDirector = ccpSub(beginPoint, ccp(touchX, touchY))
            local gameLayerScale = isNewTeach and 0.4 or _.getScale(pGameLayer)
            local iCalc = touchCenterLength * gameLayerScale
            speedDirector.x = speedDirector.x / iCalc
            speedDirector.y = speedDirector.y / iCalc
            pCurrHero:setStShootSpeed(ccp(speedDirector.x * shootPower, speedDirector.y * shootPower))
            -- 发射起点
            pCurrHero:setStShootStartPos(beginPoint)
            --]]

            pGameLayer:lOnBtnShoot(self.iMapType == DEF_MAP_TYPE_NORMAL)
            -- 历史记录
            self:lSetPrevPowerBar(self.pNowPowerBar:getPercent(), false)
            -- 禁用按钮
            self:lEnableShootBtn(false)
        end
    end
end

-- 怒气点击
function LDNDHud:lOnAngerBarClick(pSender, iType)
    if iType ~= TOUCH_EVENT_ENDED then return end
    if false == self.isEnable or false == self.bIsEnableProp then return end

    local pCurrChara = self:lGetGameLayer():getCurrentChara()
    local pMyHero = self.pMyHero

    -- 如果技能面板隐藏
    if true == self:getIsSkillPanelClose() or true == self:getIsUseFlySkill() then return end

    if nil ~= pCurrChara and pCurrChara:getCharaType() == pMyHero:getCharaType() and pCurrChara:getPlayerId() == pMyHero:getPlayerId() then
        --         if false == pMyHero:getIsReadyBigskill() then    -- Testing...
        if pMyHero:getSP() >= pMyHero:getMaxSP() and false == pMyHero:getIsReadyBigskill() then
            local soundPath = DEF_SOUND_PATH_BATTLE .. "nu_fire"
            DNDAudioManager:shareAudio():PlaySound(soundPath)
            -- 禁用飞行技能
            self:disabledFlyItem(true)
            -- 禁用切换英雄
            self:enableChangeHeroIcon(false)
            -- 清零，重新计算
            self.iUseAngryTimes = 0
            -- 移除怒气引导
            local pEffectNode = self.pImgAngerBg:getNodeByTag(DEF_TAG_SKILL_TEACH)

            if nil ~= pEffectNode then
                self:removeTeachVector()
            end

            -- 怒气教学
            if g_lglobal:getNewTeachStep() == DNDGlobal.DEF_NEWTEACH_GUIDE_ANGER then
                -- 显示手指
                self:lShowTeachShootBulletFinger()
                self:continueGameAfterTeachOver()
                self:lCloseTeachConversation()
            end

            pMyHero:showCcbiEffect(pMyHero:getRoleInfo().effKillShifang)
            self:lGetGameLayer():SendMsgUseBigSkill()

            if self.iMapType == DEF_MAP_TYPE_NORMAL then
                local sendData = LNetPVPBigSkill.new()
                sendData.iBattleId = g_lglobal:lGetBattleGlobal():getBattleId()
                sendData.iPlayerId = pMyHero:getPlayerId()
                lSend(sendData, self, false)
            else
                local sendData = LNetPVEBigSkill.new()
                sendData.iBattleId = g_lglobal:lGetBattleGlobal():getBattleId()
                sendData.iPlayerOrGuai = pMyHero:getCharaType()
                sendData.iCurrentId = pMyHero:getPlayerId()
                lSend(sendData, self, false)
            end

            if nil ~= pNuqiEffect2 then
                if true == pNuqiEffect2:isVisible() then
                    pNuqiEffect2:stopPlay()
                    pNuqiEffect2:setVisible(false)
                    pNuqiEffect1:playRepeat()
                    pNuqiEffect1:setVisible(true)
                    -- 点击特效
                    pNuqiEffect3:setVisible(true)
                    pNuqiEffect3:playOnce()
                    -- 怒气动画 ActionObject*
                    local angerAction = ActionManager:shareManager():getActionByName("UI_zhandou_01.json", "nuqi")
                    angerAction:updateToFrameByTime(0)
                    angerAction:stop()
                end
            end

        else
            if true == pMyHero:getIsReadyBigskill() then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_G_NOTIFY_BATTLE_SP_USING"))
            else
                -- ROLESHOWINFO*
                local pInfo = pMyHero:getRoleInfo()
                if nil ~= pInfo then DNDAudioManager:shareAudio():PlaySound(pInfo.vSoundNoSP) end

                DNDUiHelper:showMessage(g_lglobal:getClientText("E_G_NOTIFY_BATTLE_SP_NOT_ENOUGH"))
                self:updateHud()
            end
        end

    end
end

-- 好友助战技能点击
function LDNDHud:lOnFriendAssistClick(pSender, iType)
    if iType ~= TOUCH_EVENT_ENDED then return end

    -- 播放获取技能时不能点击
    if (true == self:getIsSkillPanelClose() and false == self:getIsAuto()) or true == self:getIsPlayGetNewSkill()
        or self:getCurLockSkillId() ~= -1 or self.pMyHero:getIsDead() then
        return
    end

    local pImgProps = clscast(pSender, 'ImageView')
    self:lSetTouchEnabledImgProps(false, pImgProps)
    clscast(self:lGetGameLayer(), 'DNDLayerPveGameFront'):AICtrlForFriendAssist()
    -- 使用后去掉特效
    self:showFriendAssistActivedEffect(false)
    -- ROLESHOWINFO*
    local pInfo = g_lglobal:lGetBattleGlobal():getFriendAssist():getRoleInfo()
    if nil ~= pInfo then DNDAudioManager:shareAudio():PlaySound(pInfo.vSoundCall) end

    if nil ~= self.pSlideFinger then
        self.pSlideFinger:removeFromParentAndCleanup(true)
    end

    CC_SAFE_RELEASE(self.pSlideFinger)
    self.pSlideFinger = nil
end

-- 托管按钮
function LDNDHud:lOnAutoBtnClick(pSender, iType)
    DNDUiHelper:toggleBtnBgShowHide(pSender, iType)

    if iType ~= TOUCH_EVENT_ENDED then return end

    if true == self.isOpenAuto then
        local pBtn = clscast(pSender, 'Button')
        -- 不可用状态
        if pBtn:getTag() == 0 then return end
        self:lOnAutoBtnHandler(pBtn, false == self:getIsAuto())
    else
        -- GET_NEW_SKILLINFO*
        local pNewSkillInfo = g_lglobal:getNewSkillInfoByGuideId(DNDGlobal.DEF_SKILLTEACH_GUIDE_TUOGUAN)
        if nil == pNewSkillInfo then return end

        local pMapInfo = g_lglobal:getMapInfoById(pNewSkillInfo.map_id)
        if nil ~= pMapInfo then
            DNDUiHelper:showMessage(string.format(g_lglobal:getClientText("E_AUTO_BATTLE_OPEN"), pMapInfo.name))
        end
    end
end

-- 重新开始
function LDNDHud:lOnReplayBtnClick(pSender, iType)
    if iType ~= TOUCH_EVENT_ENDED then return end

    local dialog = DNDExerciseDialog:create()
    dialog:setIsGameOver(false)
    _.addChild(self, clscast(dialog, 'CCNode'), 100)
end

-- ui背景层点击回调
function LDNDHud:lOnUiLayoutBgClick(pSender, iType)
    if iType ~= TOUCH_EVENT_ENDED then return end

    if self:getNewSkillStep() == 1 then
        self.pLayout:setTouchEnabled(false)

        local pGetNewSkillEffect = self:getNewSkillEffect()
        if nil ~= pGetNewSkillEffect then
            self:setNewSkillStep(2)
            -- pGetNewSkillEffect:registerEndHandler(nil)
            pGetNewSkillEffect:runAnimationsForSequenceNamed("c")

            local callback = function(pSender, iType)
                self:lOnGetNewSkillAinDone(pSender, iType)
            end
        end
    end

    if nil ~= self.pOperationEffect then
        clscast(self.pOperationTipsNode:getUserObject(), 'CCNode'):setVisible(false)
        self.pOperationEffect:runAnimationsForSequenceNamed("c")
        self.pOperationEffect:autoRemoveAnimation(true)
        self:setIsPlayGetNewSkill(false)
        self.pLayout:setTouchEnabled(false)
        self:lGetGameLayer():enableTouch(true)
        self:lShowTeachShootBulletFinger()
    end
end

function LDNDHud:lOnChangeHeroIconClick(pSender, iType)
    if iType ~= TOUCH_EVENT_ENDED then return end
    -- 不够体力不能切换
    if false == self:checkCanChangeHero() then return end

    local pHero = self.pMyHero
    -- 切换时需要的体力
    local needPower = g_lglobal:lGetConfig('changeHeroNeedPower')
    local pIcon = clscast(pSender, 'ImageView')
    local index = pIcon:getTag()
    local pPlayerIcon = clscast(self:getChangeHeroIcons():objectAtIndex(index), 'DNDPlayerIcon')
    local pretendId = pPlayerIcon:getPretendId()

    if pHero:getCurrHeroIndex() == index or true == pPlayerIcon:getIsDie() then return end

    -- 扣除体力
    local val = pHero:getPF() - needPower
    val = val < 0 and 0 or val
    pHero:setPF(val)
    -- 发送切换英雄协议
    self:lGetGameLayer():sendProtocalChangePretend(pHero:getPlayerId(), pretendId)
    pHero:lOnChangeHero(index)
    -- 禁止再次使用
    self:enableChangeHeroIcon(false)
    -- 新手引导
    self:lCheckChangeHeroTeach(2)
end

function LDNDHud:lChangeClothSkill()
    local myHero = self.pMyHero
    -- 是否有外装技能
    local hasClothSkill = false
    -- BUILDNEWHEROINFO
    local pBuildInfo = myHero:getCurrBuildInfo()
    -- SKILL_PARAMS*
    local pSkillParams = pBuildInfo.pPretendSkillParams

    if nil ~= self.pClothSkillCount and nil ~= pSkillParams then
        self.pClothSkillCount:setNum(pSkillParams.skillCount)
        local starLimit = g_lglobal:lGetConfig('pretendPropStarLimit')
        hasClothSkill =(pBuildInfo.pretendStar >= starLimit)
    end

    -- VIP显示
    local isShowVipProp = self:lCheckShowVipProp(myHero:getVipLevel())
    local indexPos = -1
    local pImgProps = nil
    -- 重新调整坐标
    for i = 0, self:getPropsAry():count() -1 do
        pImgProps = clscast(self:getPropsAry():objectAtIndex(i), 'ImageView')

        if i == DEF_CLOTH_PROP_INDEX then
            indexPos = indexPos + 1
        elseif i == DEF_PET_PROP_INDEX then
            indexPos = indexPos +(true == hasClothSkill and 1 or 0)
        elseif i == DEF_VIP_PROP_INDEX then
            if true == isShowVipProp then indexPos = indexPos + 1 end
        else
            indexPos = indexPos + 1
        end

        pImgProps:setPosition(ccp(- pImgProps:getContentSize().width * indexPos, 0))
    end
end

-- 初始化宠物队长技能
function LDNDHud:lOnChangePetSkill()
    -- cocos2d::ui::UIImageView*
    local pImgProps = clscast(self:lGetPetImgProps(), 'ImageView')
    if nil == pImgProps then return end

    pImgProps:setVisible(false)
    local pParam = DNDParams:create()
    pParam:setInt(DEF_NULL_SKILL_ID)
    pImgProps:setUserObject(pParam)

    if nil ~= pImgProps:getNodeByTag(DEF_TAG_PROPS) then
        pImgProps:removeNodeByTag(DEF_TAG_PROPS)
    end

    local pPet = clscast(self.pMyHero:getPet(), 'DNDPet')

    if nil ~= pPet then
        -- 技能信息 SKILLINFO*
        local pSkillInfo = g_lglobal:getSkillById(pPet:getSkillId())

        if nil ~= pSkillInfo then
            pImgProps:setVisible(true)
            -- 设置技能ID
            local pParam = DNDParams:create()
            pParam:setInt(pSkillInfo.id)
            pImgProps:setUserObject(pParam)
            -- 创建图标
            local path = UI_GOODS_PATH .. pPet:getIconName() .. ".jpg"
            -- 创建遮罩
            local maskPath = UI_AVATAR_PATH .. "imgtx_white.png"
            local node = DNDUiHelper:createClipNode(maskPath, path)
            node:setScale(0.78)
            -- 定义tag，用于寻找该节点
            node:setTag(DEF_TAG_PROPS)
            -- 设置当前技能道具槽对应的技能ID
            pImgProps:addNode(node)
            self:lSetTouchEnabledImgProps(pPet:getIsCanUsingSkill(), pImgProps)
            -- 去掉特效 DNDSprite*
            local pEffTrigger = clscast(pImgProps:getNodeByTag(DEF_TAG_TR_EFFECT), 'DNDSprite')
            local isAutoUsingSkill = pPet:isAutoUsingSkill(pSkillInfo.subtype)

            -- 可以使用，加个特效
            if nil == pEffTrigger and true == pImgProps:isTouchEnabled() and false == isAutoUsingSkill
                and true == pPet:getIsCanUsingSkill() and true == self.pMyHero:checkPetSkillTrigger(false) then
                local pEffect = DNDUiHelper:createCCBEffect("T_CW_Dian")
                pEffect:setTag(DEF_TAG_TR_EFFECT)
                pImgProps:addNode(pEffect)
            elseif nil ~= pEffTrigger then
                pImgProps:removeNodeByTag(DEF_TAG_TR_EFFECT)
            end

            if true == isAutoUsingSkill then
                self:lOnPropsItemClick(pImgProps, TOUCH_EVENT_ENDED, true)
                pPet:setIsCanUsingSkill(false)
                self:lSetTouchEnabledImgProps(false, pImgProps)
            end
        end
    end
end

-- 教学对话
function LDNDHud:lTeachConversation()
    local teachIndex = self:getTeachLevelIndex()

    if teachIndex == DEF_SKILLTEACH_GUIDE_CHANGEHERO and false == self.isShowChangeHero then
        return
    end

    -- 创建对话
    if nil ~= self.pTeachConversation then
        self.pTeachConversation:removeFromParentAndCleanup(true)
        CC_SAFE_RELEASE(self.pTeachConversation)
        self.pTeachConversation = nil
    end

    local onTeachCallBack = function()
        self:lTeachOverCallback()
    end
    local pCallFunc = CCCallFunc:create(onTeachCallBack)
    local iNewTeachStep = g_lglobal:getNewTeachStep()

    self.pTeachConversation = DNDConversationLayer:create()
    local isShow = self.pTeachConversation:showTeachConversation(iNewTeachStep, g_lglobal:getOptionsTeachStep(), pCallFunc, true)
    self.pTeachConversation:retain()

    if true == isShow then
        self.isTeaching = true
        self:setIsTeaching(self.isTeaching)
        clscast(self, 'CCNode'):addChild(self.pTeachConversation)
        self:lGetGameLayer():enableTouch(false)


        if iNewTeachStep == DNDGlobal.DEF_NEWTEACH_GUIDE_SHOOT then
            -- 禁用技能槽
            self:lEnableSkillItems(false)

            -- 禁止宠物技能点击
            local pImgProps = self:lGetPetImgProps()
            if nil ~= pImgProps then
                self:lSetTouchEnabledImgProps(false, pImgProps)
            end

            -- 基本射击
            self:lGetGameLayer():enableTouch(true)
            -- 显示手指
            self:lShowTeachShootBulletFinger()

        elseif iNewTeachStep == DNDGlobal.DEF_NEWTEACH_GUIDE_SKILL then
            if g_lglobal:getOptionsTeachStep() == 1 then
                -- 禁用技能槽
                self:lEnableSkillItems(false)
                -- 增加一个先引导宠物技能
                local pImgProps = self:lGetPetImgProps()

                -- 开启宠物技能点击
                if nil ~= pImgProps then
                    local teachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
                    teachVector:playRepeat()
                    teachVector:setTag(9999)
                    pImgProps:addNode(teachVector, 10)
                    self.pTeachConversation:setTriggerClose()
                    self:lSetTouchEnabledImgProps(true, pImgProps)
                end

            else
                -- 开启技能槽
                self:lEnableSkillItems(true)

                -- 技能使用
                self:lShowTeachUseSkill(0)
                self.pTeachConversation:setTriggerClose()
            end

        elseif iNewTeachStep == DNDGlobal.DEF_NEWTEACH_GUIDE_ANGER then
            if g_lglobal:getOptionsTeachStep() == 1 then
                -- 禁用技能槽
                self:lEnableSkillItems(false)

                -- 加满怒气
                self.pMyHero:setSP(self.pMyHero:getMaxSP())
                self.pAngerBar:setPercent(100)
                self:updateHud()
                -- 显示怒气箭头
                self:lCreateTeachVector()
                self.pTeachVector:setPositionY(-30)
                self.pImgAngerBg:addNode(self.pTeachVector, 10)
                self.pTeachConversation:setTriggerClose()
            end

        else
            -- 历练1-1
            if teachIndex == DNDGlobal.DEF_SKILLTEACH_GUIDE_MOVE and g_lglobal:getOptionsTeachStep() == 2 then
                self.pTeachConversation:setTriggerClose()

            elseif teachIndex == DNDGlobal.DEF_SKILLTEACH_GUIDE_NEWSKILL and g_lglobal:getOptionsTeachStep() == 1 then
                -- 新技能历练(1-2)
                for i = 0, DEF_SKILL_LEN - 1 do
                    if i ~= 1 and i < 2 then
                        clscast(self:getSkillItem(i), 'ImageView'):setTouchEnabled(false)
                    end
                end

                -- 禁止移动
                self.pMoveLeftBtn:setTouchEnabled(false)
                self.pMoveRightBtn:setTouchEnabled(false)
                self.pTeachConversation:setTriggerClose()

            elseif teachIndex == DNDGlobal.DEF_SKILLTEACH_GUIDE_FLY and g_lglobal:getOptionsTeachStep() == 1 then
                self.pMoveLeftBtn:setTouchEnabled(false)
                self.pMoveRightBtn:setTouchEnabled(false)
                self.pTeachConversation:setTriggerClose()

            elseif teachIndex == DNDGlobal.DEF_SKILLTEACH_GUIDE_USESKILL then
                -- 禁止移动
                self.pMoveLeftBtn:setTouchEnabled(false)
                self.pMoveRightBtn:setTouchEnabled(false)
                local subStep = g_lglobal:getOptionsTeachStep()

                for i = 0, DEF_SKILL_LEN - 1 do
                    local pSkillItem = clscast(self:getSkillItem(i), 'ImageView')
                    if i == subStep then
                        -- 只能点击当前技能
                        pSkillItem:setTouchEnabled(true)
                    else
                        -- 禁止点击其它技能槽
                        pSkillItem:setTouchEnabled(false)
                    end
                end

                self:lShowTeachUseSkill(subStep)
                self.pTeachConversation:setTriggerClose()

            elseif teachIndex == DEF_SKILLTEACH_GUIDE_USEPROP then
                -- 禁止移动
                self.pMoveLeftBtn:setTouchEnabled(false)
                self.pMoveRightBtn:setTouchEnabled(false)
                self.pTeachConversation:setTriggerClose()

                -- 技能不能用
                self:lEnableSkillItems(false)

            elseif teachIndex == DEF_SKILLTEACH_GUIDE_CHANGEHERO then
                -- 禁止移动
                self.pMoveLeftBtn:setTouchEnabled(false)
                self.pMoveRightBtn:setTouchEnabled(false)
                self.pTeachConversation:setTriggerClose()

                -- 技能不能用
                self:lEnableSkillItems(false)

                -- 切换英雄外装新手引导
                g_lglobal:setOptionsTeachStep(1)
                self:lCheckChangeHeroTeach(1)
            end
        end
        -- else
    else
        self.isTeaching = false
        self:setIsTeaching(self.isTeaching)
        CC_SAFE_RELEASE(self.pTeachConversation)
        self.pTeachConversation = nil

        local isTeach = tonumber(self:lGetGameLayer():getRoundNum()) == 1
        if true == self.isOpenAuto then self:lCheckShowTuoguan(isTeach) end
    end
    -- if isShow
end

function LDNDHud:lEnableSkillItems(isEnable)
    -- 技能不能用
    for i = 0, DEF_SKILL_LEN - 1 do
        clscast(self:getSkillItem(i), 'ImageView'):setTouchEnabled(isEnable)
    end
end

-- 教学结果回调
function LDNDHud:lTeachOverCallback()
    CC_SAFE_RELEASE(self.pTeachConversation)
    self.pTeachConversation = nil

    local iNewTeachStep = g_lglobal:getNewTeachStep()
    -- 基本射击
    if iNewTeachStep == DNDGlobal.DEF_NEWTEACH_GUIDE_SHOOT then
        g_lglobal:setTeachStep(1)
        g_lglobal:setNewTeachStep(DNDGlobal.DEF_NEWTEACH_GUIDE_SKILL)
        g_lglobal:setOptionsTeachStep(1)
        self:continueGameAfterTeachOver()
        -- 技能使用
    elseif iNewTeachStep == DNDGlobal.DEF_NEWTEACH_GUIDE_SKILL then
        g_lglobal:setTeachStep(2)
        -- 怒气使用
    elseif iNewTeachStep == DNDGlobal.DEF_NEWTEACH_GUIDE_ANGER then
        if g_lglobal:getOptionsTeachStep() ~= 1 then
            -- 发送胜利协议
            g_lglobal:setNewTeachStep(DNDGlobal.DEF_NEWTEACH_GUIDE_PVE_ADVENTURE)
            g_lglobal:setOptionsTeachStep(1)
            self:showWinLose()
        end
    else
        -- 历练关卡教学(进关卡必出)
        local skillGuideId = self:getTeachLevelIndex()

        if skillGuideId == DNDGlobal.DEF_SKILLTEACH_GUIDE_MOVE then
            -- 移动历练（1-1）
            if g_lglobal:getOptionsTeachStep() == 1 then
                -- 移动动的位置提示
                local moveToPos = g_lglobal:lGetBattleGlobal():getTeachMovePoint()
                CC_SAFE_RELEASE(self.pMovePosVector)
                self.pMovePosVector = DNDUiHelper:createCCBEffect("XUI_diquan.ccbi")
                self.pMovePosVector:retain()
                self.pMovePosVector:playRepeat()
                self.pMovePosVector:setTag(9999)
                self.pMovePosVector:setPosition(moveToPos)
                _.addChild(self:lGetGameLayer(), self.pMovePosVector)
                self:setMovePosVector(self.pMovePosVector)
                -- 禁用左移动按钮
                self.pMoveLeftBtn:setBright(false)
                self.pMoveLeftBtn:setTouchEnabled(false)
                -- 右移动按钮提示箭头
                CC_SAFE_RELEASE(self.pMoveTipVector)
                self.pMoveTipVector = DNDUiHelper:createCCBEffect("XUI_jiantou3.ccbi")
                self.pMoveTipVector:retain()
                self.pMoveTipVector:playRepeat()
                self.pMoveTipVector:setTag(9999)
                self.pMoveRightBtn:addNode(self.pMoveTipVector)
                self:setMoveTipVector(self.pMoveTipVector)
            else
                g_lglobal:setOptionsTeachStep(3)
                self:continueGameAfterTeachOver()
                self:lOpenSkillPanel(true)
                self:lOpenPropsPanel(true)
            end

            -- 新技能历练(1-2)
        elseif skillGuideId == DNDGlobal.DEF_SKILLTEACH_GUIDE_NEWSKILL then

            -- 飞跃历练(1-4)
        elseif skillGuideId == DNDGlobal.DEF_SKILLTEACH_GUIDE_FLY then
            -- 飞行落点
            local moveToPos = g_lglobal:lGetBattleGlobal():getTeachMovePoint()

            if nil == self.pMovePosVector then
                self.pMovePosVector = DNDUiHelper:createCCBEffect("XUI_diquan.ccbi")
                self.pMovePosVector:retain()
                self.pMovePosVector:playRepeat()
                self.pMovePosVector:setTag(9999)
                self.pMovePosVector:setPosition(moveToPos)
                _.addChild(self:lGetGameLayer(), self.pMovePosVector)
            end

            -- 托管按钮开启
        elseif skillGuideId == DNDGlobal.DEF_SKILLTEACH_GUIDE_TUOGUAN then
            self:lGetGameLayer():enableTouch(true)
            self:lCheckShowTuoguan(true)

            -- 托管按钮开启
        elseif skillGuideId == DEF_SKILLTEACH_GUIDE_CHANGEHERO then
            g_lglobal:setOptionsTeachStep(2)
            self:lGetGameLayer():enableTouch(true)
            -- 开启技能槽
            self:lEnableSkillItems(true)

            local pImgProps = self:lGetClothImgProps()
            if nil ~= pImgProps and true == pImgProps:isVisible() then
                local x, y = pImgProps:getPosition()
                local targetPos = _.convertToNodeSpace(self, pImgProps:getParent():convertToWorldSpace(ccp(x, y)))
                -- 道具栏的y坐标（关闭、打开道具栏定位不准确问题）
                targetPos.y = 50 - DNDUtil:getYEdgeCut()
                self:lCreateTeachVector()
                self.pTeachVector:setPosition(targetPos)
                self.pTeachVector:setRotation(0)
                self.selfNode:addChild(self.pTeachVector)

            else
                self.isTeaching = false
                self:setIsTeaching(self.isTeaching)
            end

        else
            self:continueGameAfterTeachOver()
        end

    end
    -- if iNewTeachStep
end

function LDNDHud:lCloseTeachConversation()
    if nil ~= self.pTeachConversation then
        self.pTeachConversation:closeConversation()
    end
end

-- 移除技能使用引导箭头
function LDNDHud:lRemoveTeachVector()
    local isRemove = false

    if nil ~= self.pTeachVector then
        isRemove = true

        if nil ~= self.pTeachVector:getParent() then
            _.removeFromParentAndCleanup(self.pTeachVector)
        end

        CC_SAFE_RELEASE(self.pTeachVector)
        self.pTeachVector = nil
        self:setTeachVector(nil)
    end

    local pEffSkillBox = self:getEffSkillBox()
    if nil ~= pEffSkillBox then
        isRemove = true

        if nil ~= pEffSkillBox:getParent() then
            _.removeFromParentAndCleanup(pEffSkillBox)
        end

        CC_SAFE_RELEASE(pEffSkillBox)
        pEffSkillBox = nil
        self:setEffSkillBox(nil)
    end

    return isRemove
end

-- 移除目标光圈
function LDNDHud:lRemoveMovePosVector()
    if nil ~= self.pMovePosVector then
        _.removeFromParentAndCleanup(self.pMovePosVector)
        CC_SAFE_RELEASE(self.pMovePosVector)
        self.pMovePosVector = nil
        self:setMovePosVector(nil)
    end
end

-- 播放获得新技能动画结束
function LDNDHud:lOnGetNewSkillAinDone()
    local pCurNewSkillInfo = self:getCurNewSkillInfo()
    if nil == pCurNewSkillInfo then return end

    local iNewSkillStep = self:getNewSkillStep()
    local pNewSkillEffect = self:getNewSkillEffect()

    if iNewSkillStep == 0 then
        local callback = function(pSender, iType)
            self:lOnUiLayoutBgClick(pSender, iType)
        end

        -- pNewSkillEffect:registerEndHandler(0)
        pNewSkillEffect:runAnimationsForSequenceNamed("b")
        iNewSkillStep = 1
        self.pLayout:setTouchEnabled(true)
        self.pLayout:addTouchEventListener(callback)

    elseif iNewSkillStep == 2 then
        local endCallback = function(pSender, iType)
            self:lOnGetNewSkillAinDone(pSender, iType)
        end

        pNewSkillEffect:runAnimationsForSequenceNamed("d")
        pNewSkillEffect:registerEndHandler(endCallback)
        iNewSkillStep = 3
        -- SKILLINFO*
        local weaponSkillinfo = g_lglobal:getSkillById(pCurNewSkillInfo.skill_id)

        if weaponSkillinfo.skill_type == 1 then
            -- 飞到技能槽
            local index = pCurNewSkillInfo.skill_pos - 1
            local newSkillPos = clscast(self:getSkillItem(index), 'CCNode'):getWorldPosition()
            DNDUiHelper:convertWorldPosToUiPos(newSkillPos)

            local callback = function() self:lOnGetNewSkillCallback() end
            local move = CCMoveTo:create(0.2, newSkillPos)
            local easeSineOut = CCEaseSineOut:create(move)

            local arr = CCArray:create()
            arr:addObject(easeSineOut)
            arr:addObject(CCCallFunc:create(callback))
            pNewSkillEffect:runAction(CCSequence:create(arr))

        elseif weaponSkillinfo.skill_type == 2 then
            -- 飞到道具槽
            local soltIndex = pCurNewSkillInfo.skill_pos - 1
            local soltItemBg = clscast(self:getPropsAry():objectAtIndex(soltIndex), 'ImageView')
            local newSkillPos = soltItemBg:getWorldPosition()
            DNDUiHelper:convertWorldPosToUiPos(newSkillPos)

            local move = CCMoveTo:create(0.2, newSkillPos)
            local easeSineOut = CCEaseSineOut:create(move)
            local callback = function() self:lOnGetNewSkillCallback() end
            local getNewSkillCallback = CCCallFunc:create(callback)
            local arr = CCArray:create()
            arr:addObject(easeSineOut)
            arr:addObject(getNewSkillCallback)
            pNewSkillEffect:runAction(CCSequence:create(arr))
        end

    elseif iNewSkillStep == 3 then
        -- pNewSkillEffect:registerEndHandler(nil)
        pNewSkillEffect:setVisible(false)
        iNewSkillStep = 1
        -- 关闭技能面板
        -- openSkillPanel(false)
    end

    self:setNewSkillStep(iNewSkillStep)
end

-- 获取新技能移动结束
function LDNDHud:lOnGetNewSkillCallback()
    local pGetNewSkillEffect = self:getNewSkillEffect()
    pGetNewSkillEffect:registerEndHandler( function() self:lOnGetNewSkillAinDone() end)
    pGetNewSkillEffect:runAnimationsForSequenceNamed("e")

    local pCurNewSkillInfo = self:getCurNewSkillInfo()
    if nil ~= pCurNewSkillInfo then
        local skillPos = pCurNewSkillInfo.skill_pos - 1
        -- SKILLINFO*
        local weaponSkillinfo = g_lglobal:getSkillById(pCurNewSkillInfo.skill_id)

        if weaponSkillinfo.skill_type == 1 then
            -- 显示获取的技能
            local pSkillItem = self:getSkillItem(skillPos)

            if pSkillItem:getChildrenCount() > 0 then
                -- cocos2d::ui::UIImageView*
                _.setVisible(pSkillItem:getChildren():objectAtIndex(0), true)
                -- 移除空模板
                pSkillItem:removeChildByTag(DEF_TAG_NOME_ITEM, true)
                -- 设置技能id
                local pItem = self.pMyHero:getSkillItem(skillPos)
                pItem:setId(pCurNewSkillInfo.skill_id)
            end

            -- 延时开启点击事件
            local delayCallback = function()
                pSkillItem:setTouchEnabled(true)
                -- 是否显示箭头
                if pCurNewSkillInfo.show_arrow ~= 0 then
                    -- 技能使用
                    self:lShowTeachUseSkill(skillPos)
                end
            end
            _.scheduleOnce(self, delayCallback, .8)

        elseif weaponSkillinfo.skill_type == 2 then
            -- 显示获取的道具
            local soltItemBg = clscast(self:getPropsAry():objectAtIndex(skillPos), 'ImageView')
            local pParam = DNDParams:create(pCurNewSkillInfo.skill_id)
            soltItemBg:setUserObject(pParam)
            -- DNDItemSkill *
            local pItemSkill = g_lglobal:lGetBattleGlobal():getItemSkillWithId(pCurNewSkillInfo.skill_id)

            if nil ~= pItemSkill then
                if nil ~= soltItemBg:getNodeByTag(DEF_TAG_PROPS) then
                    soltItemBg:removeNodeByTag(DEF_TAG_PROPS)
                end

                -- 创建图标
                local path = UI_PATH_HEAD .. pItemSkill:getImg()
                local imgSkill = CCSprite:create(path)
                -- 定义tag，用于寻找该节点
                imgSkill:setTag(DEF_TAG_PROPS)
                -- 设置当前技能道具槽对应的技能ID
                soltItemBg:addNode(imgSkill)
                -- 闪烁一下
                local pBlink = CCBlink:create(0.3, 3)
                imgSkill:runAction(pBlink)

                if self:getTeachLevelIndex() == DEF_SKILLTEACH_GUIDE_USEPROP then
                    self:showTeachPropSkill(true, skillPos)
                end
            end
        end
        -- elseif
    end

    self:setIsPlayGetNewSkill(false)
    -- 不显示箭头
    if pCurNewSkillInfo.show_arrow == 0 then
        -- 开启战斗点击事件
        self:lGetGameLayer():enableTouch(true)
    end

    -- 显示教学对话
    self:lTeachConversation()
end

-- 显示操作教程
function LDNDHud:lShowOperationTeach()
    self:setNewSkillStep(2)
    -- 关闭战斗点击事件
    self:lGetGameLayer():enableTouch(false)
    self:setIsPlayGetNewSkill(true)

    if nil == self.pOperationEffect then
        self.pOperationEffect = DNDSprite:create()
        self.pOperationEffect:retain()
    end

    -- 绑定文本tips
    CC_SAFE_RELEASE(self.pOperationTipsNode)
    self.pOperationTipsNode = CCNode:create()
    self.pOperationTipsNode:retain()
    self.pOperationEffect:registerCCBNodeObject("txtShuoming", self.pOperationTipsNode)
    -- 绑定文本tips x秒后关闭...
    pOperationTipsNode2 = CCNode:create()
    self.pOperationEffect:registerCCBNodeObject("txtShuoming2", pOperationTipsNode2)
    -- 绑定倒计时文字
    local pCountdownNode = CCNode:create()
    self.pOperationEffect:registerCCBNodeObject("txtshu", pCountdownNode)
    -- 倒计时开始
    local iSec = 6
    local pTxtCount = nil
    local scheduler = CCDirector:sharedDirector():getScheduler()
    -- 数字更新
    local showCountDownNum = function()
        pTxtCount:setString(iSec)
    end
    -- 每秒执行
    local countdownFunc = function()
        iSec = iSec - 1

        showCountDownNum()

        if iSec <= 0 then
            pTxtCount:setVisible(false)
            clscast(pOperationTipsNode2:getUserObject(), 'CCNode'):setVisible(false)
            scheduler:unscheduleScriptEntry(self.runLogicFunc)
            self.runLogicFunc = nil
        end
    end

    -- 创建特效ani
    DNDUiHelper:createCCBEffect("xui_caozuo1", self.pOperationEffect)
    -- 取数字
    pTxtCount = clscast(pCountdownNode:getUserObject(), 'CCLabelBMFont')

    if nil ~= pTxtCount then
        -- 初始化数字显示
        pTxtCount:setVisible(true)
        showCountDownNum()
        -- 执行倒计时
        self.runLogicFunc = scheduler:scheduleScriptFunc(countdownFunc, 1, false)
    end

    self.pOperationEffect:setPosition(ccp(self.pLayout:getSize().width * 0.5, self.pLayout:getSize().height * 0.5 + 180))
    self.pLayout:addNode(self.pOperationEffect, 999)
    clscast(self.pOperationTipsNode:getUserObject(), 'CCNode'):setVisible(false)
    clscast(pOperationTipsNode2:getUserObject(), 'CCNode'):setVisible(true)

    local callback = function()
        self:lOnOperationTeachAniDone()
    end
    self.pOperationEffect:registerEndPeRoundHandler(callback)
end

function LDNDHud:lOnOperationTeachAniDone()
    local nextName = self.pOperationEffect:getAniManager():getNextRunSeqName()

    if nextName == "b" then
        -- 显示关闭提示
        clscast(self.pOperationTipsNode:getUserObject(), 'CCNode'):setVisible(true)
        -- 点击屏幕关闭
        local callback = function(pSender, iType)
            self:lOnUiLayoutBgClick(pSender, iType)
        end
        self.pLayout:setTouchEnabled(true)
        self.pLayout:addTouchEventListener(callback)
    end
end

function LDNDHud:lOpenSkillPanel(isOpen)
    -- 新手教学移动历练不打开技能面板（新手关卡除外）
    if self:getTeachLevelIndex() == DNDGlobal.DEF_SKILLTEACH_GUIDE_MOVE and
        g_lglobal:getOptionsTeachStep() == 1 and
        false == self.isNoviceMap then
        return
    end

    -- 第2步禁止重新打开
    if self:getTeachLevelIndex() == DNDGlobal.DEF_SKILLTEACH_GUIDE_MOVE and g_lglobal:getOptionsTeachStep() == 3 and true == isOpen then
        g_lglobal:setOptionsTeachStep(4)
        return
    end

    local pAngerParent = clscast(self.pAngerBar:getParent(), 'Widget')

    if true == isOpen then
        -- 技能栏
        self:onMoveOut(self:getSkillPanel(), self.fHudDuration, ccp(20.0, self:getSkillPanel():getPositionY()))
        -- 怒气
        self:onMoveOut(pAngerParent, self.fHudDuration, ccp(pAngerParent:getPositionX(), 75.0))

        -- 切换英雄面板
        if nil ~= self.pChangeHeroPanel then
            self:onMoveOut(self.pChangeHeroPanel, self.fHudDuration, ccp(48.0, self.pChangeHeroPanel:getPositionY()))
        end

        self:lShowBloodUI(true)
    else
        -- 技能栏
        self:onMoveIn(self:getSkillPanel(), self.fHudDuration, ccp(100.0, self:getSkillPanel():getPositionY()))
        -- 怒气
        self:onMoveIn(pAngerParent, self.fHudDuration, ccp(pAngerParent:getPositionX(), -140.0))

        -- 切换英雄面板
        if nil ~= self.pChangeHeroPanel then
            self:onMoveIn(self.pChangeHeroPanel, self.fHudDuration, ccp(-55.0, self.pChangeHeroPanel:getPositionY()))
        end

        self:lHideSkillTeach(true)
    end
end

-- 关闭打开随机道具技能面板
function LDNDHud:lOpenPropsPanel(isOpen)
    -- 新手教学移动历练不打开技能面板（新手关卡除外）
    if self:getTeachLevelIndex() == DNDGlobal.DEF_SKILLTEACH_GUIDE_MOVE and
        g_lglobal:getOptionsTeachStep() == 1 and
        false == self.isNoviceMap then
        return
    end

    if nil ~= self.pPropsPanel then
        if true == isOpen then
            self:onMoveOut(self.pPropsPanel, self.fHudDuration, ccp(self.pPropsPanel:getPositionX(), self.DEF_HUD_PROPS_PANEL_Y))
        else
            self:onMoveIn(self.pPropsPanel, self.fHudDuration, ccp(self.pPropsPanel:getPositionX(), -100))
        end
    end

    if nil ~= self.pFriendAssistPanel then
        local x, y = self.pFriendAssistPanel:getPosition()
        if true == isOpen then
            self.pFriendAssistPanel:setVisible(true)
            self:onMoveOut(self.pFriendAssistPanel, self.fHudDuration, ccp(-12.0, y))
        else
            self:onMoveIn(self.pFriendAssistPanel, self.fHudDuration, ccp(- self.pFriendAssistPanel:getContentSize().width, y))
        end
    end
end

function LDNDHud:lSetTouchEnabledImgProps(isEnable, pImgProps)
    if nil == pImgProps then return end

    if self.bIsEnableProp == false then
        isEnable = false;
    end

    -- cclog("lSetTouchEnabledImgProps "..tostring(isEnable));

    pImgProps:setTouchEnabled(isEnable)

    if nil ~= pImgProps:getNodeByTag(DEF_TAG_PROPS_MASK) then
        DNDUiHelper:removeColorGray(pImgProps:getNodeByTag(DEF_TAG_PROPS))
        pImgProps:removeNodeByTag(DEF_TAG_PROPS_MASK)
    end

    if false == isEnable then
        local pNode = pImgProps:getNodeByTag(DEF_TAG_PROPS)

        if nil ~= pNode then
            DNDUiHelper:addColorGray(pNode)
            local pMask = CCSprite:create(UI_PATH_HUD .. "imgByuan.png")
            pMask:setTag(DEF_TAG_PROPS_MASK)
            pMask:setScale(2.4)
            pMask:setOpacity(153)
            pMask:setPosition(pNode:getPosition())
            pImgProps:addNode(pMask)
        end
    end
end

-- 获取外装技能槽
function LDNDHud:lGetClothImgProps()
    local pImgProps = nil

    if self:getPropsAry() and self:getPropsAry():count() > DEF_CLOTH_PROP_INDEX then
        pImgProps = clscast(self:getPropsAry():objectAtIndex(DEF_CLOTH_PROP_INDEX), 'ImageView')
    end

    return _.checkNull(pImgProps)
end

-- 获取宠物队长技能槽
function LDNDHud:lGetPetImgProps()
    local pImgProps = nil

    if self:getPropsAry() and self:getPropsAry():count() > DEF_PET_PROP_INDEX then
        pImgProps = clscast(self:getPropsAry():objectAtIndex(DEF_PET_PROP_INDEX), 'ImageView')
    end

    return _.checkNull(pImgProps)
end

function LDNDHud:lGetFriendAssistImgProps()
    local pImgProps = nil

    if nil ~= self.pFriendAssistPanel then
        pImgProps = clscast(self.pFriendAssistPanel:getChildByName("imgFace"), 'ImageView')
    end

    return _.checkNull(pImgProps)
end

function LDNDHud:lShowFriendAssistActivedEffect(isShow)
    -- cocos2d::ui::UIImageView*
    local pImgProps = self:lGetFriendAssistImgProps()
    local iTag = DEF_TAG_SKILL_TEACH
    local key = PREFIX_BATTLE_FRIEND_TIMES .. tostring(self.pMyHero:getPlayerId())
    local times = DNDUiHelper:getIntegerForKey(key)

    if true == isShow then
        if nil ~= pImgProps and pImgProps:isTouchEnabled() then
            if nil == self.pFriendAssistEffect then
                self.pFriendAssistEffect = DNDUiHelper:createCCBEffect("T_CW_Dian")
                self.pFriendAssistEffect:retain()
                self.pFriendAssistEffect:setPosition(pImgProps:getPosition())
                self.pFriendAssistPanel:addNode(self.pFriendAssistEffect, 2, DEF_TAG_TR_EFFECT)
            end

            local callback = function()
                self:lCheckShowFriendTeachVector()
            end
            _.scheduleOnce(self, callback, 1.0)
        end

    else
        if nil ~= self.pFriendAssistPanel and self.pFriendAssistPanel:getNodeByTag(iTag) then
            times = times + 1

            if times < 4 then
                DNDUiHelper:setIntegerForKey(key, times)
            end

            self:lRemoveTeachVector()
            -- 检测怒气引导
            self:showAngryTeach()
        end

        if nil ~= self.pFriendAssistEffect then
            _.removeFromParentAndCleanup(self.pFriendAssistEffect)
        end
        CC_SAFE_RELEASE(self.pFriendAssistEffect)
        self.pFriendAssistEffect = nil
    end

end

function LDNDHud:lCheckShowFriendTeachVector()
    local key = PREFIX_BATTLE_FRIEND_TIMES .. tostring(self.pMyHero:getPlayerId())
    local times = DNDUiHelper:getIntegerForKey(key)
    local iStep = g_lglobal:getNewTeachStep()
    local iSubStep = g_lglobal:getOptionsTeachStep()

    if false == self:getIsTeaching() and
        (times < 3 or(iStep == DNDGlobal.DEF_NEWTEACH_GUIDE_FRIEND_FIGHTING and iSubStep == 1)) then

        -- 引导箭头
        if nil ~= self.pFriendAssistPanel and nil == self.pTeachVector then
            -- cocos2d::ui::UIImageView*
            local pImgProps = self:lGetFriendAssistImgProps()

            if nil ~= pImgProps then
                self:lCreateTeachVector()
                self.pTeachVector:setPosition(pImgProps:getPosition())
                self.pTeachVector:setRotation(0)
                self.pFriendAssistPanel:addNode(self.pTeachVector, 10)
            end
        end
    end

end

-- 第一次切换英雄外装
function LDNDHud:lCheckChangeHeroTeach(iStep)
    if self:getTeachLevelIndex() ~= DEF_SKILLTEACH_GUIDE_CHANGEHERO
        or self:getChangeHeroIcons():count() <= 1 then
        return
    end

    -- 引导切换英雄
    if iStep == 1 then
        -- 取第二个英雄作为引导
        local pPlayerIcon = clscast(self:getChangeHeroIcons():objectAtIndex(1), 'DNDPlayerIcon')
        if nil ~= pPlayerIcon and nil == self.pTeachVector then
            local pos = pPlayerIcon:getOrgPos()
            self:lCreateTeachVector()
            self.pTeachVector:setRotation(90)
            self.pTeachVector:setScale(0.8)
            self.pTeachVector:setPosition(pos)
            self.pChangeHeroPanel:addNode(self.pTeachVector, 10)
        end

        -- 引导使用外装技能
    elseif iStep == 2 then
        self:lCloseTeachConversation()
        self:lRemoveTeachVector()
    end
end

-- 技能使用引导
function LDNDHud:lShowTeachUseSkill(skillIndex)
    local pSkillItem = self:getSkillItem(skillIndex)

    if nil ~= pSkillItem and true == pSkillItem:isTouchEnabled() then
        self:lCreateTeachVector()
        local wordPoint = pSkillItem:getWorldPosition()
        local layerPoint = _.convertToNodeSpace(self:getSkillPanel(), wordPoint)
        _.setPosition(self.pTeachVector, layerPoint)
        _.addNode(self:getSkillPanel(), self.pTeachVector, 10)
    end
end

-- 显示手指滑动发弹教学
function LDNDHud:lShowTeachShootBulletFinger()
    local windowSize = DNDUtil:GetWindowSizeInPixels()
    self:lRemoveTeachShootBulletFinger()

    -- 如果右边有怪
    if true == self.pMyHero:hasRightGuai() then
        self.pSlideFinger = DNDUiHelper:createCCBEffect("XUI_Taishe.ccbi")
    else
        self.pSlideFinger = DNDUiHelper:createCCBEffect("XUI_Taishe_B.ccbi")
    end

    self.pSlideFinger:retain()
    self.pSlideFinger:setPosition(ccp(self.pLayout:getSize().width * .5, self.pLayout:getSize().height * .5))
    self.pSlideFinger:playRepeat()
    -- 保存C++变量
    self:setSlideFinger(self.pSlideFinger)

    -- 如果在拖动中不显示
    if true == self:getIsSkillPanelClose() then
        self.pSlideFinger:setVisible(false)
    end

    self.pLayout:addNode(self.pSlideFinger)

end

-- 移除手指滑动发弹教学
function LDNDHud:lRemoveTeachShootBulletFinger()
    if nil ~= self.pSlideFinger then
        self.pSlideFinger:removeFromParentAndCleanup(true)
        CC_SAFE_RELEASE(self.pSlideFinger)
        self.pSlideFinger = nil
    end
end

-- 点击屏幕操作时，隐藏技能引导
function LDNDHud:lHideSkillTeach(isHide)
    local isVisible = false == isHide

    if nil ~= self.pTeachVector then clscast(self.pTeachVector, 'CCNode'):setVisible(isVisible) end
    if nil ~= self.pSlideFinger then clscast(self.pSlideFinger, 'DNDSprite'):setVisible(isVisible) end
    if nil ~= self:getEffSkillBox() then clscast(self:getEffSkillBox(), 'CCNode'):setVisible(isVisible) end
end

-- 是否在新手关卡
function LDNDHud:lIsTeachLevel()
    local inTeach = false

    -- 用新手教学步骤判断是否在新手关卡
    if g_lglobal:getNewTeachStep() <= DNDGlobal.DEF_NEWTEACH_GUIDE_ANGER then
        inTeach = true
    end

    return inTeach
end

function LDNDHud:lShowBloodUI(isShow)
    local windowSize = DNDUtil:GetWindowSizeInPixels()
    local iTop = windowSize.height + DNDUtil:getYEdgeCut() * 2
    local pParentNode = nil

    if true == isShow then
        -- 左上角血条
        pParentNode = clscast(clscast(self:getBloodBar(), 'CCNode'):getParent(), 'CCNode')
        self:onMoveOut(pParentNode, self.fHudDuration, ccp(16.0, pParentNode:getPositionY()))

        -- 左上角能量
        pParentNode = clscast(clscast(self:getPowerBar(), 'CCNode'):getParent(), 'CCNode')
        self:onMoveOut(pParentNode, self.fHudDuration, ccp(10.0, pParentNode:getPositionY()))

        -- 回合数、金币等
        pParentNode = clscast(clscast(self:getRounNum(), 'CCNode'):getParent(), 'CCNode')
        self:onMoveOut(pParentNode, self.fHudDuration, ccp(16.0, pParentNode:getPositionY()))

        -- 托管按钮
        if nil ~= self.pAutoBtn then
            self:onMoveOut(self.pAutoBtn, self.fHudDuration, ccp(self.autoBtnPos.x, self.autoBtnPos.y))
        end

        -- 顶部多波怪UI
        if nil ~= self.pPanelGuaiTou then
            self:onMoveOut(self.pPanelGuaiTou, self.fHudDuration, ccp(clscast(self.pPanelGuaiTou, 'CCNode'):getPositionX(), -64.0))
        end

        -- 限时击杀面板
        if nil ~= self:getLabLitemTimes() then
            pParentNode = clscast(clscast(self:getLabLitemTimes(), 'CCNode'):getParent(), 'CCNode')
            self:onMoveOut(pParentNode, self.fHudDuration, ccp(self.limitTimesPos.x, self.limitTimesPos.y))
        end

    else
        -- 左上角血条
        pParentNode = clscast(clscast(self:getBloodBar(), 'CCNode'):getParent(), 'CCNode')
        self:onMoveIn(pParentNode, self.fHudDuration, ccp(-320.0, pParentNode:getPositionY()))

        -- 左上角能量
        pParentNode = clscast(clscast(self:getPowerBar(), 'CCNode'):getParent(), 'CCNode')
        self:onMoveIn(pParentNode, self.fHudDuration, ccp(-280.0, pParentNode:getPositionY()))

        -- 回合数、金币等
        pParentNode = clscast(clscast(self:getRounNum(), 'CCNode'):getParent(), 'CCNode')
        self:onMoveIn(pParentNode, self.fHudDuration, ccp(-340.0, pParentNode:getPositionY()))

        -- 托管按钮
        if nil ~= self.pAutoBtn then
            self:onMoveIn(self.pAutoBtn, self.fHudDuration, ccp(self.autoBtnPos.x, self.autoBtnPos.y + 120))
        end

        -- 顶部多波怪UI
        if nil ~= self.pPanelGuaiTou then
            self:onMoveIn(self.pPanelGuaiTou, self.fHudDuration, ccp(clscast(self.pPanelGuaiTou, 'CCNode'):getPositionX(), 10.0))
        end

        -- 限时击杀面板
        if nil ~= self:getLabLitemTimes() then
            pParentNode = clscast(clscast(self:getLabLitemTimes(), 'CCNode'):getParent(), 'CCNode')
            self:onMoveIn(pParentNode, self.fHudDuration, ccp(self.limitTimesPos.x, self.limitTimesPos.y + 60))
        end
    end
end

function LDNDHud:lShowCoins(addGold, isGameOver)
    return false
end

function LDNDHud:lShowPlayerIcon()
    local pLayout = clscast(self:getLayout(), 'Layout');
    local imageA = _.getImageViewByName(pLayout, 'imgKuangdi_zdsu0');
    local vipA = _.getImageViewByName(imageA, 'imgVip');
    local imageB = _.getImageViewByName(pLayout, 'imgKuangdi_zdsu1');
    local vipB = _.getImageViewByName(imageB, 'imgVip');

    vipA:setTag(-1);
    vipB:setTag(-1);
    vipA:setVisible(false);
    vipB:setVisible(false);

    local len = g_lglobal:lGetBattleGlobal():getHeroList():count()
    local myId = g_lglobal:getAccount():getPlayer():getPlayerId();
    for i = 0, len - 1 do
        local pHero = g_lglobal:lGetBattleGlobal():getHeroList():objectAtIndex(i)
        pHero = clscast(pHero, 'DNDCharacter')
        local playerId = pHero:getPlayerId();
        local vip = pHero:getVipLevel();
        local item = nil;
        local str = string.format("imgVip%02d", vip) .. '.png'

        if vip > 0 then
            if playerId == myId then
                vipA:setTag(1);
                vipA:setVisible(true);
                vipA:loadTexture(str, UI_TEX_TYPE_PLIST)
            else
                vipB:setTag(1);
                vipB:setVisible(true);
                vipB:loadTexture(str, UI_TEX_TYPE_PLIST)
            end
        end
    end


    return false
end

function LDNDHud:lShowWinLose()
    local mapInfo = g_lglobal:lGetBattleGlobal():lGetRealMapInfo()
    if nil ~= mapInfo and
        mapInfo.mapType == DEF_MAP_TYPE_EXERCISE and
        g_lglobal:getNewTeachStep() <= DNDGlobal.DEF_NEWTEACH_GUIDE_PVE_ADVENTURE then

        g_lglobal.tConfig.isOneKeyKillGuais = 0
        g_lglobal:setOptionsTeachStep(2)
        cclog("播放新手动画")
        g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_ANIMA, nil)
        return true
    end
    return false
end

function LDNDHud:lShowYouDieTips()
    return false
end

function LDNDHud:lShowOtherMovingTips(isShow, isTeammate)
    return false
end

-- 隐藏移动按钮
function LDNDHud:lShowMoveBtn(isShow)
    if true == isShow then
        -- c新手关卡教学不显示移动按钮
        if g_lglobal:getNewTeachStep() <= DNDGlobal.DEF_NEWTEACH_GUIDE_ANGER then return end

        if true == g_lglobal:lIsBtnControlMode() then
            _.setTouchEnabled(self.pMoveLeftBtn, true)
            _.setTouchEnabled(self.pMoveRightBtn, true)
            _.setTouchEnabled(self.pBtnAngleUp, true)
            _.setTouchEnabled(self.pBtnAngleDown, true)
        else
            self.pMoveLeftBtn:setEnabled(true)
            self.pMoveRightBtn:setEnabled(true)
        end

    else

        if true == g_lglobal:lIsBtnControlMode() then
            _.setTouchEnabled(self.pMoveLeftBtn, false)
            _.setTouchEnabled(self.pMoveRightBtn, false)
            _.setTouchEnabled(self.pBtnAngleUp, false)
            _.setTouchEnabled(self.pBtnAngleDown, false)
        else
            if self.pMoveLeftBtn ~= nil then
                self.pMoveLeftBtn:setEnabled(false)
                self.pMoveRightBtn:setEnabled(false)
            end
        end
    end
end

function LDNDHud:lShowDeathScreenEffect()
    return false
end

-- 胜利的地方特效
function LDNDHud:lShowArriveWinPlaceEffect()
    local hasPoint = g_lglobal:lGetBattleGlobal():getHasArriveWinPlacePoint()

    if true == hasPoint and nil ~= self.pMapInfo and self.pMapInfo.chapterType == DEF_CHAPTER_TYPE_CHRISTMAS then
        local pos = g_lglobal:lGetBattleGlobal():getArriveWinPlacePoint()
        local pEffect = DNDUiHelper:createCCBEffect('xui_diquan_dijing.ccbi')
        pEffect:playRepeat()
        pEffect:setPosition(ccp(pos.x, pos.y - 65))
        _.addChild(self:lGetGameLayer(), pEffect)
    end
end

function LDNDHud:lSetIsEnable(isEnable)
    self.isEnable = isEnable
end

function LDNDHud:lSetHudEnable()
    if false == self.isEnable then return end
    if false == self.isDelayOpenBar then
        self:lOpenBar()
    end
    self.iUseHeroSkillCount = 0;

    if true == g_lglobal:lIsBtnControlMode() then
        -- 力度条初始化
        self:lSetNowPowerBar(0)
        self:lSetPrevPowerBar(-9, true)
        self:lEnableShootBtn(true)
    end
end

function LDNDHud:lCloseBar()
    if true == self:getIsSkillPanelClose() then return end

    self:lOpenSkillPanel(false)
    self:lOpenPropsPanel(false)
    self:lShowMoveBtn(false)
    self:setIsSkillPanelClose(true)

    if self:lGetGameLayer() ~= nil then
        local pChara = self:lGetGameLayer():getCurrentChara();
        if nil ~= pChara and false == g_lglobal:lIsMe(pChara:getPlayerId()) then
            self:lEnableShootBtn(false)
        end
    end

end

function LDNDHud:lOpenBar()
    if false == self:getIsSkillPanelClose() or false == self.isEnable or true == self.isWaitNet then return end

    self:lOpenSkillPanel(true)
    self:lOpenPropsPanel(true)
    self:lShowMoveBtn(true)
    self:setIsSkillPanelClose(false)
end

function LDNDHud:lEnableShootBtn(isEnable)
    if nil ~= self.pShootBtn then
        self.pShootBtn:setTouchEnabled(isEnable)

        if true == isEnable then
            DNDUiHelper:removeColorGray(self.pShootBtn, true)
            DNDUiHelper:removeColorGray(self.pShootBtn:getVirtualRenderer(), true)
        else
            DNDUiHelper:addColorGray(self.pShootBtn, true)
            DNDUiHelper:addColorGray(self.pShootBtn:getVirtualRenderer(), true)
        end
    end
end

function LDNDHud:lOnGuideMoveComplete()
    return false
end

function LDNDHud:lCheckHasNewSkillTip()
    return false
end

function LDNDHud:lCheckShowGuaiWavesUI()
    local isShow = self.iMapType ~= DEF_MAP_TYPE_NORMAL

    if nil ~= self.pPanelGuaiTou then
        self.pPanelGuaiTou:setVisible(isShow)
    end

    return isShow
end




function LDNDHud:lInitSpecial()
    local la = clscast(self:getLayout(), 'Layout');
    self.pCountDown = _.getImageViewByName(la, "imgDaoshi");
    self.pPlayerIconPanel = _.getPanelByName(la, "panelDi")
end

function LDNDHud:lIsShowClock()
    if (self.iMapType == DEF_MAP_TYPE_BOSSMAP and false == self.isNoviceMap) or self.iMapType == DEF_MAP_TYPE_NORMAL then
        return true;
    end
    return false;
end

function LDNDHud:lUpdateTimer(dt)
    -- do return false end;
    local bIsFreeze = false;
    local pBattleGlobal = g_lglobal:lGetBattleGlobal();
    -- local pMapInfo = pBattleGlobal:getCurrMapInfo();
    local fHudTotalTimer = pBattleGlobal:getHudTotalTimer();
    local bIsShowClock = self:lIsShowClock();
    fHudTotalTimer = fHudTotalTimer - dt;
    local isPass = false;

    local pCurrChara = self:lGetGameLayer():getCurrentChara();
    local pCurrMonster = nil;
    if pCurrChara ~= nil then
        pCurrMonster = clscast(pCurrChara, "DNDMonster");
    end
    if (pCurrChara ~= nil and pCurrChara:getCharaType() == DEF_WB_GUAI and
        (self.iMapType == DEF_MAP_TYPE_BOSSMAP or self.iMapType == DEF_MAP_TYPE_PVE or(pCurrMonster ~= nil and pCurrMonster:getGuaiType() == self.DEF_GUAI_TYPE_GOD))) then
        isPass = true;
    end
    if ((pCurrChara ~= nil and pCurrChara:getIsFreeze()) or(pCurrChara ~= nil and pCurrChara:getWSLastVertigo() ~= 0)
        or((isPass == false and self.iBattleMode ~= DEF_BATTLE_NORMAL_MODE_REBORN) and(pCurrChara == nil or pCurrChara:getIsDead()))) then
        if self.iCurTeamAttackType == DEF_WB_TEAMATTACK_TYPE_NONE then
            local iDelay = self.DEF_WB_MAP_PASSTIME_PVE;
            if bIsShowClock then
                iDelay = self.DEF_WB_MAP_PASSTIME;
            else
                iDelay = self.DEF_WB_MAP_PASSTIME_PVE;
            end
            if fHudTotalTimer < iDelay then
                fHudTotalTimer = -1;
                bIsFreeze = true;
            end
        end
    end

    if self:getIsPassRun() == false and self.bIsTimeVisible and fHudTotalTimer < 0 and(bIsShowClock or bIsFreeze) then
        self:setIsPassRun(true);
        if pCurrChara ~= nil and pCurrChara:getPlayerId() == self.iMyHeroPlayerId then
            g_lglobal:getSysMsg():publish(g_lglobal.tConstant.MSG_PLAYERATTACK);
        end
        self:PassRun();
    end

end


function LDNDHud:lSetTimerIsVisible(visible)
    -- 旧代码
    -- cclog("--------------------- LDNDHud:lSetTimerIsVisible -----------------------------------------");
    if false == visible then
        self:lEnableShootBtn(false)
    end
    -- return false;
    -- do return false end;
    -- 新代码

    if self.pIconCountDown == nil then
        local count = self.pPlayerIconPanel:getChildrenCount();
        local pChildrens = self.pPlayerIconPanel:getChildren();
        for i = 0, count - 1 do
            local children = clscast(pChildrens:objectAtIndex(i), 'CCNode');
            local zorder = children:getZOrder();
            if (zorder ~= nil and zorder == 10) then
                self.pIconCountDown = clscast(children, 'ImageView')
            end
        end
    end


    local pBattleGlobal = g_lglobal:lGetBattleGlobal();
    self.bIsTimeVisible = visible;
    -- local pMapInfo = pBattleGlobal:getCurrMapInfo();
    local isShowClock = self:lIsShowClock();

    if (self.pMapInfo ~= nil and self.iMapType == DEF_MAP_TYPE_PVE) then
        self.bIsTimeVisible = true;
    end
    local iBattleModeType = g_lglobal:lGetBattleGlobal():lGetBattleModeType();
    if (self.bIsTimeVisible) then
        local isShow = false;
        if (isShowClock == true and self:getIsTeaching() == false and self:lIsTeachLevel() == false) then
            isShow = true;
        end
        _.setVisible(self.pCountDown, isShow);
        local lpChara = self:lGetGameLayer():getCurrentChara();
        if (lpChara ~= nil and lpChara:getCharaType() == DEF_WB_PLAYER) then
            if (isShowClock) then
                 if iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER or iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_INDIS then
                    pBattleGlobal:setHudTotalTimer(self.DEF_WB_MAP_KILLER_PASSTIME);
                    self:setTime(self.DEF_WB_MAP_KILLER_PASSTIME);
                else
                    pBattleGlobal:setHudTotalTimer(self.DEF_WB_MAP_PASSTIME);
                    self:setTime(self.DEF_WB_MAP_PASSTIME);
                end
            else
                pBattleGlobal:setHudTotalTimer(self.DEF_WB_MAP_PASSTIME_PVE);
                self:setTime(self.DEF_WB_MAP_PASSTIME_PVE);
            end
        else
            local time = 2;
            if (lpChara ~= nil) then
                -- 特殊处理等待时间，复仇帝王BOSS变身的动画时间过长
                local iBossId = lpChara:getBossId();
                if (iBossId == DEF_BOSSID_REVENGE_KING) then
                    time = 5;
                elseif (iBossId > 0) then
                    time = 3;
                end
            end
            pBattleGlobal:setHudTotalTimer(time);
            self:setTime(time);
        end
        if (self.pIconCountDown ~= nil and lpChara ~= nil and g_lglobal:lIsMe(lpChara:getPlayerId())) then
            _.setVisible(self.pIconCountDown, isShow);
        end
    else
        if iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER or iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_INDIS then
            pBattleGlobal:setHudTotalTimer(self.DEF_WB_MAP_KILLER_PASSTIME);
            self:setTime(self.DEF_WB_MAP_KILLER_PASSTIME);
        else
            pBattleGlobal:setHudTotalTimer(self.DEF_WB_MAP_PASSTIME);
            self:setTime(self.DEF_WB_MAP_PASSTIME);
        end
        -- 隐藏倒计时
        _.setVisible(self.pCountDown, false);
        if (self.pIconCountDown ~= nil) then _.setVisible(self.pIconCountDown, false); end
    end
    -- 移除教学手指
    self:lRemoveTeachShootBulletFinger();
    return true
    -- ]]
end



function LDNDHud:lSetRoundNum(iNum)
    self:setIsPassRun(false)
    self:lEnableAutoBtn(self:lIsAutoOpen())
    self:setIsUseFlySkill(false)
    self:updatePlayerHud()

    local pRoundNum = self:getRounNum()
    if nil ~= pRoundNum then
        pRoundNum:setStringValue(tostring(iNum))
    end

    -- 重置技能可使用次数
    g_lglobal:lGetBattleGlobal():resetItemSkillUseTimes()
    self:showAngryTeach()

    if iNum ~= 1 or false == self:lIsTeachLevel() then
        self:lRemoveTeachShootBulletFinger()
    end
    return true
end

function LDNDHud:lSetplayerDie(playerOrGuai, playerId, pretendId)
    return false
end

function LDNDHud:lSetPLayerIconDead(winCamp)
    return false
end

function LDNDHud:lEnableChangeHeroIcon(isEnable, index)
    if self.iUseHeroSkillCount > 1 then
        return false;
    else
        if true == isEnable then
            return false;
        else
            return true;
        end
    end
end

function LDNDHud:lGameStartAni()
    return false
end

function LDNDHud:lYourTurnAni()
    return false
end

-- MSGPARAMS*
function LDNDHud:lOnShowPaoPao(params)
    return false
end

-- 托管
function LDNDHud:lCheckShowTuoguan(isTeach)
    if self.iMapType == DEF_MAP_TYPE_CALLBOSS or self.iMapType == DEF_MAP_TYPE_PVE then
        -- 托管按钮
        local fScale = _.getScale(self.pAutoBtn)
        self:lEnableAutoBtn(true)
        self.pAutoBtn:setVisible(true)
        self:lOnAutoBtnHandler(self.pAutoBtn, false)

        if true == isTeach then
            _.setScale(self.pAutoBtn, 0.1)
            local pScaleTo = CCScaleTo:create(0.8, fScale)
            local pEase = CCEaseElasticOut:create(pScaleTo)
            self.pAutoBtn:runAction(pEase)
            local spEffect = DNDUiHelper:createCCBEffect("T_R_000.ccbi")
            spEffect:autoRemoveAnimation(true)
            _.addNode(self.pAutoBtn, spEffect)
        end
    end
end

function LDNDHud:lOnAutoBtnHandler(pBtn, isAuto)
    local pHero = self.pMyHero
    -- 托管
    local pAuto = clscast(pBtn:getChildByName("fntZDTG"), 'LabelAtlas')
    -- 取消托管
    local pCancel = clscast(pBtn:getChildByName("fntTGZ"), 'LabelAtlas')

    if true == isAuto then
        pAuto:setVisible(false)
        pCancel:setVisible(true)
        -- 开始托管
        self:setIsAuto(true)
        pHero:setCtrlType(DEF_WB_CTRL_AI)
        pHero:setAiCtrlId(0)
        pHero:buildAiCombination()
        self:disableHud()
        self:enableChangeHeroIcon(false)
    else
        pAuto:setVisible(true)
        pCancel:setVisible(false)
        -- 取消托管
        self:setIsAuto(false)
        --[[
        重置属性在：DNDLayerPveGameFront::startNewRound()
        pHero:setCtrlType(pHero:getOrgCtrlType())
        pHero:setAiCtrlId(pHero:getOrgAiCtrlId())
        --]]
    end

    self:lShowMoveBtn(false == isAuto)
end

-- 判断托管功能是否打开
function LDNDHud:lIsAutoOpen()
    local isOpen = false
    local pMapInfo = g_lglobal:lGetBattleGlobal():getCurrMapInfo()
    local pNewSkillInfo = g_lglobal:getNewSkillInfoByGuideId(DNDGlobal.DEF_SKILLTEACH_GUIDE_TUOGUAN)

    if (pMapInfo.type == DEF_MAP_TYPE_PVE and pMapInfo.StarLevel > 0)
        or(nil ~= pNewSkillInfo and g_lglobal:lGetBattleGlobal():hasOpenMap(pNewSkillInfo.map_id, g_lglobal.tConstant.DIFFICULTYNORMAL)) then
        isOpen = true
    end

    return isOpen
end

function LDNDHud:lEnableAutoBtn(isEnable)
    if nil == self.pAutoBtn or(true == isEnable and true == self.isWaitNet) then return end

    -- 标志可用状态
    self.pAutoBtn:setTag(isEnable and 1 or 0)

    if true == isEnable then
        DNDUiHelper:removeColorGray(self.pAutoBtn, true)
        DNDUiHelper:removeColorGray(self.pAutoBtn:getVirtualRenderer(), true)
    else
        DNDUiHelper:addColorGray(self.pAutoBtn, true)
        DNDUiHelper:addColorGray(self.pAutoBtn:getVirtualRenderer(), true)
    end
end

function LDNDHud:lOnPassRun()
    local pBattleGlobal = g_lglobal:lGetBattleGlobal();
    pBattleGlobal:setHudTotalTimer(0);
    self:lSetTimerIsVisible(false);
    self:lCloseBar();
    local pGameLayer = self:lGetGameLayer();
    local lpChara = pGameLayer:getCurrentChara();
    if nil ~= lpChara and lpChara:getIsDead() == false then
        local pGameScene = self:getGameScene();
        pGameScene:getNotScaleLayer():clearAllItemIcon(lpChara)
    end

    self:removeTeachShootBulletFinger();
    self:removeTeachVector();
    return true;
end

function LDNDHud:lIsVisibleWavesAni()
    if true == self.isDelayOpenBar then
        -- cclog("is delay open bar -----------------------------------------");
        return true;
    end
    return g_lglobal.tConstant.NOT_IMPL;
end

function LDNDHud:lOnSendTimeLimitOver()
    if nil ~= self.pLabLitemTimes and false == self.isLimitOver then
        local num = self.pLabLitemTimes:getStringValue()

        if tonumber(num) > 0 then return end

        local isAllGuaiDeath = clscast(self:lGetGameLayer(), 'DNDLayerPveGameFront'):lAllGuaiIsDeath()

        if false == isAllGuaiDeath or
            (true == isAllGuaiDeath and true == g_lglobal:lGetBattleGlobal():lIsGuildRobBattle()) then

            local pHero = self.pMyHero
            local pPet = pHero:getPet()

            if nil ~= pPet and true == clscast(pPet, 'DNDPet'):getIsFlying() then
                local callback = function() self:lOnSendTimeLimitOver() end
                _.scheduleOnce(self, callback, 0.5)
                return
            end

            self.isLimitOver = true
            local pOut = LNetPVEOutOfScene.new()
            pOut.iBattleId = pHero:getBattleId()
            pOut.iPlayerOrGuai1 = pHero:getCharaType()
            pOut.iPlayerId = pHero:getPlayerId()
            pOut.iPlayerOrGuai2 = pHero:getCharaType()
            pOut.iCurrentId = pHero:getPlayerId()
            pOut.iPretendId = -1
            lSend(pOut, nil, false)
        end
    end

    return true
end

function LDNDHud:lOnEndBattle()

    -- c++ 代码不能改动 替换id
    if g_lglobal:lGetBattleGlobal():lGetBattleModeType() == g_lglobal.tConstant.PVP_MODE_TYPE_INDIS then
        local pOver = g_lglobal:getBattleGlobal():getSettlement()
        local vGoodId = pOver:getGoodsId()
        local count = vGoodId:size() -1
        for i = 0, count do
            -- 换掉奖牌
            if vGoodId[i] == g_lglobal.tConstant.ITEM_ID_WCXUANZHANG then
                vGoodId[i] = g_lglobal.tConstant.ITEM_ID_KINGPVP_JP
            end
        end
    end

    -- 进入结算界面
    local pSettlementLayer = LDNDSettlementLayer.new()
    CCDirector:sharedDirector():getRunningScene():addChild(pSettlementLayer)
    clscast(pSettlementLayer, 'CCNode'):setZOrder(999)

    -- lua实现胜点显示
    if g_lglobal:getBattleGlobal():isKingPvp() == true then
        pSettlementLayer:lInitKingPvpSettlement()
    elseif g_lglobal:lGetBattleGlobal():lGetBattleModeType() == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER then
        pSettlementLayer:lInitKillerSettlement()
    else
        pSettlementLayer:lNormalPvp()
    end
end

function LDNDHud:lOnBossEndBattle()
    if true == g_lglobal:lGetBattleGlobal():lIsGuildRobBattle() then
        local pLayer = LSceneRobSettlement.new()
        pLayer:lInit()
    else
        local pSettlementLayer = DNDBossSettlementLayer:create()

        if nil ~= pSettlementLayer then
            CCDirector:sharedDirector():getRunningScene():addChild(pSettlementLayer)
            pSettlementLayer:setZOrder(999)
        end

    end

    local callback = function() self:lOnDelayShowCoins() end
    _.scheduleOnce(self, callback, 1.0)
end

function LDNDHud:lOnEndPVEBattle()
    -- 公会掠夺战
    if true == g_lglobal:lGetBattleGlobal():lIsGuildRobBattle() then
        local pLayer = LSceneRobSettlement.new()
        pLayer:lInit()
    else
        local pSettlementLayer = DNDPVESettlementLayer:create()

        if nil ~= pSettlementLayer then
            CCDirector:sharedDirector():getRunningScene():addChild(pSettlementLayer)
            pSettlementLayer:setZOrder(999)
        end
    end

    local callback = function() self:lOnDelayShowCoins() end
    _.scheduleOnce(self, callback, 1.0)
end

function LDNDHud:lOnDelayShowCoins()
    self:showCoins(g_lglobal:lGetBattleGlobal():getGoldForPrize(), true)
end

-- 是否显示VIP道具槽
function LDNDHud:lCheckShowVipProp(vipLevel)
    -- VIPINFO*
    local pVipInfo = g_lglobal:getVipInfo(vipLevel)
    return pVipInfo.isOpenPropBar
end

--[[
-- 检测能量是否已满
function LDNDHud:lCheckEnergyIsFull(pSkillInfo)
    return self:checkEnergyIsFull(pSkillInfo)
end
]]
function LDNDHud:lDisabledFlyItem(isDisable)
    return false
end

function LDNDHud:lGetIsOpen()
    local isOpen = false == self:getIsSkillPanelClose()
    return isOpen
end

function LDNDHud:lGameOverConversation(isWin)
    return false
end

function LDNDHud:lCreateTeachVector()
    if nil == self.pTeachVector then
        self.pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
        self.pTeachVector:retain()
        self.pTeachVector:playRepeat()
        self.pTeachVector:setTag(DEF_TAG_SKILL_TEACH)
        self:setTeachVector(self.pTeachVector)
    end

    if nil ~= self.pTeachVector:getParent() then
        _.removeFromParentAndCleanup(self.pTeachVector)
    end

    self.pTeachVector:setVisible(true)
    self.pTeachVector:setRotation(-90)
    self.pTeachVector:setScale(1)
    self.pTeachVector:setPosition(ccp(0, 0))
end

--[[
*主角攻击更新剩余回合数（仅试练与好友BOSS）
*2016.1.21 mw 重载
]]
function LDNDHud:lOnPlayerAttack(params)
    params = clscast(params, 'MSGPARAMS')
    if (self.pLabLitemTimes ~= nil) then
        local num = self.pLabLitemTimes:getStringValue()
        num = tonumber(num)
        local timesPause = self:getTimesPause()
        if (num > 0 and timesPause == false) then
            _.setText(self.pLabLitemTimes, num - 1)
            local txtCount = self.pNodeLimitTime:getUserObject()
            txtCount = clscast(txtCount, 'CCLabelBMFont')
            if (nil ~= txtCount) then
                txtCount:setString(num - 1)
            end
            self.pEffLimitTime:runAnimationsForSequenceNamed(DEF_CCBI_DEFAULT_SEQ)
        end
        self:setTimesPause(false)
    end
    self:removeTeachVector()
end

function LDNDHud:lShowNetSpeed(isShow)
    if true == isShow then
        if nil == self.pSignalEffect then
            self.pSignalEffect = DNDUiHelper:createCCBEffect("ui_wifi")
            self.pSignalEffect:retain()
        end

        self.pSignalEffect:runAnimationsForSequenceNamed(DEF_CCBI_DEFAULT_SEQ)

        if nil == self.pSignalEffect:getParent() then
            local size = _.getContentSize(self.pSignalEffect:getCCBNodeObject())
            local centerPos = ccp(self.iWidth * 0.5, self.iHeight * 0.5)
            _.setPosition(self.pSignalEffect, centerPos)
            _.addChild(self, self.pSignalEffect)
        end
    else
        if nil ~= self.pSignalEffect then
            self.pSignalEffect:runAnimationsForSequenceNamed(B_CCBI_B_SEQ)
        end
        local callback = function() self:lRemoveSignalEffect() end
        _.scheduleOnce(self, callback, 0.5)
    end
end

function LDNDHud:lRemoveSignalEffect()
    if nil ~= self.pSignalEffect then
        _.removeFromParentAndCleanup(self.pSignalEffect)
        CC_SAFE_RELEASE(self.pSignalEffect)
        self.pSignalEffect = nil
    end
end

function LDNDHud:lProcessTouch(strTouch)
    local isTouch = false

    if true == g_lglobal:lIsBtnControlMode() then
        isTouch = self:lCheckTouchNode(strTouch, self.pShootBtn)
        if true == isTouch then return false end
        return true
    end

    -- 检测怒气槽
    isTouch = self:lCheckTouchNode(strTouch, self.pAngerBar)
    if true == isTouch then return isTouch end

    -- 检测左移动按钮
    isTouch = self:lCheckTouchNode(strTouch, self.pMoveLeftBtn)
    if true == isTouch then return isTouch end

    -- 检测右移动按钮
    isTouch = self:lCheckTouchNode(strTouch, self.pMoveRightBtn)
    if true == isTouch then return isTouch end

    -- 5个技能槽
    for i = 0, 4 do
        isTouch = self:lCheckTouchNode(strTouch, self:getSkillItem(i))
        if true == isTouch then return isTouch end
    end

    -- 随机道具槽
    local pPropsAry = self:getPropsAry()
    if nil ~= pPropsAry then
        for i = 0, pPropsAry:count() -1 do
            isTouch = self:lCheckTouchNode(strTouch, clscast(pPropsAry:objectAtIndex(i), 'CCNode'))
            if true == isTouch then return isTouch end
        end
    end

    -- 切换英雄头像
    local pChangeHeroIcons = self:getChangeHeroIcons()
    for i = 0, pChangeHeroIcons:count() -1 do
        isTouch = self:lCheckTouchNode(strTouch,(clscast(pChangeHeroIcons:objectAtIndex(i), 'DNDPlayerIcon')):getPlayerIcon())
        if true == isTouch then return isTouch end
    end

    -- 好友助战框
    isTouch = self:lCheckTouchNode(strTouch, self:lGetFriendAssistImgProps())
    if true == isTouch then return isTouch end

    -- 重新开始按钮
    isTouch = self:lCheckTouchNode(strTouch, self.pReplayBtn)
    if true == isTouch then return isTouch end

    -- 托管按钮
    isTouch = self:lCheckTouchNode(strTouch, self.pAutoBtn)
    if true == isTouch then return isTouch end

    -- 聊天
    if self.pChat ~= nil then
        isTouch = self:lCheckTouchNode(strTouch, self.pChat:lGetButton())
        if true == isTouch then return isTouch end
    end

    -- 退出按钮
    isTouch = self:lCheckTouchNode(strTouch, self:getBackBtn())
    return isTouch
end

function LDNDHud:lCheckTouchNode(strTouch, pObject)
    local isTouch = false
    local pNode = clscast(pObject, 'CCNode')

    if nil ~= pNode and pNode:isVisible() then
        local touchPoint = CCDirector:sharedDirector():convertToGL(_.strtoccp(strTouch))
        touchPoint = pNode:convertToNodeSpaceAR(touchPoint)
        -- 尝试获取widget
        local pWidget = clscast(pObject, 'Widget')
        -- 取宽高度
        local s = pWidget:getSize()
        if s.width <= 0 then
            s = pNode:getContentSize()
        end

        if math.abs(touchPoint.x) < s.width * 0.5
            and math.abs(touchPoint.y) < s.height * 0.5
            and ccpLengthSQ(touchPoint) <= s.width * s.height then
            isTouch = true
        end
    end

    return isTouch
end

function LDNDHud:lGetGameLayer()
    if nil == self.pGameLayer then
        self.pGameLayer = g_lglobal:lGetBattleGlobal():lGetGameLayer();
    end
    return self.pGameLayer
end


function LDNDHud:lSetParams(paramsType, iParamA)
    local params = clscast(g_lglobal:getSysMsg(), 'DNDSysMessage'):getParamsTpl()
    params.sParamG = paramsType
    params.iParamA = iParamA
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_HUD, params)
end


-- endregion
