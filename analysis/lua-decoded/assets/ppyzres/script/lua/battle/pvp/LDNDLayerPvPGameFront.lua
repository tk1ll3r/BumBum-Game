--region LDNDGameFrontLayer.lua
--Author : sevenstarsok
--Date   : 2014/12/22
--此文件由[BabeLua]插件自动生成

LDNDGameFrontLayer = class("LDNDGameFrontLayer", function()
    return DNDGameFrontLayer:create()
end )

LDNDGameFrontLayer = LDNDGameFrontLayer.extend(LIDNDLayerGameFront)

local m = LDNDGameFrontLayer
m.isLockForHud = false
m.tHpVersions = {}
m.iScreanLockTime = 0
m.iUpdateSchedule = 0

local iStartRoundTime = 0;
local iShootStartTime = 0;
--local test = false;
function LDNDGameFrontLayer:lUpdate()
    return function()
    --[[
        --]]
        --当前状态为4,而且没有大招 
        if self:getScreanStatus() == self.E_SCR_FOLLOW_BULLET then
            iShootStartTime = os.time();
        else
            iShootStartTime = 0;
        end

        if iStartRoundTime > 0 and os.time() - iStartRoundTime > 30 then
            --把所有子弹移除
            local pNodeGameFront = clscast(self, "CCNode");
            local lpChildren = pNodeGameFront:getChildren();
            local childcount = lpChildren:count();
            local bulletcount = 0;
            local removeArr = {};
            for i = 1, childcount do 
                local lpNode = clscast(lpChildren:objectAtIndex(i - 1), "CCNode");
                if lpNode:getTag() == DEF_OBJ_TYPE_BULLET then
                    local pBullet = clscast(lpNode, "DNDBullet");
                    if pBullet:isBullet() then
                        pBullet.isCollisionEarth = true;
                        table.insert(removeArr, lpNode);
                        --pNodeGameFront:removeChild(lpNode, true);
                    end
                end
            end
            for k, v in pairs(removeArr) do
                pNodeGameFront:removeChild(v, true);
            end
            --超时了，直接结束当前回合
            self:endCurrentEvent()
            --设当为等待屏幕状态
            self:setScreanStatus(self.E_SCR_WAIT_FOR_NEXT_ROUND);
            --结束当回合
            self:SendMsgPassRound();
            --开始时间
            iStartRoundTime = os.time();
            cclog("auto pass round");
        end
    end
end

function LDNDGameFrontLayer:lOnExit()
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule)
    end
end

function LDNDGameFrontLayer:lOnEnter()
   iStartRoundTime = os.time();
   self.tChangeHero = {};
   self.iDt = 0.033
   self.iStattime = os.time()
   self.tHpVersions = {}

   self:AddNetEventListener(MAIN_SYSTEM, SYSTEM_CheckNetSpeed)
   self:AddNetEventListener(MAIN_SYSTEM, SYSTEM_UpdateNetSpeed)

   -- 一开始不显示风力，在场景元素处理触发风力
   g_lglobal:lGetBattleGlobal():setIsShowWind(false)
   self:lSetWindLevel()
   self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(self:lUpdate(), 1, false)
end

function LDNDGameFrontLayer:lSendMsgDeath(iPlayerid, iPretendId, bIsOutOfScene)
    --如果当前英雄不死亡英雄，不需设置血量为0,c++写死了，这里做特殊处理
    local pHeroList = self:getHeros()
    local heroLen = pHeroList:count()
    local pHero = nil
    local checkPlayerId = 0;
    for j = 0, heroLen - 1 do
        pHero = clscast(pHeroList:objectAtIndex(j), 'DNDHero')
        checkPlayerId = pHero:getPlayerId();
        if checkPlayerId == iPlayerid and pHero:getCurrBuildInfo().pretendId ~= iPretendId then
            --已经换英雄了,记血量
            local iHP = pHero:getHP();
            if iHP > 0 then--防止连续收到两次死亡协议处理
                self:lGetHudLayer():lSetBackUpHp(checkPlayerId, iPretendId, pHero:getHP());
                --cclog("backup hero hp playerid="..checkPlayerId.." hp="..pHero:getHP());
            end
            break;
        end
    end
    return g_lglobal.tConstant.NOT_IMPL;
end

-- c++网络事件
function LDNDGameFrontLayer:lOnNetWork(pProtocolReader)
    local iSubType = pProtocolReader:getCmdSubType()
    if pProtocolReader:getCmdMainType() == MAIN_BATTLE then
        if iSubType == BATTLE_UpdateHP
            or iSubType == BATTLE_OtherChangePosition then
            -- c++不处理该方法，由lua协议处理
            return true
         elseif iSubType == BATTLE_StartCurRound then
            --开始计时，30秒后不结束回合，强制结束。并且修改屏幕状态机
            --cclog("battle start cur round");
            iStartRoundTime = os.time();
        end
    end
    return g_lglobal.tConstant.NOT_IMPL
end

function LDNDGameFrontLayer:lOnNetRecv(buf)
    if buf.iMainType == MAIN_BATTLE then
        if buf.iSubType == BATTLE_UpdateHP then
            self:lRecvUpdateHP(buf)
        elseif buf.iSubType == BATTLE_OtherChangePosition then
            self:lRecvChangePosition(buf)
        end
    elseif buf.iMainType == MAIN_SYSTEM then
        if buf.iSubType == SYSTEM_CheckNetSpeed then
            self:lRecvCheckNetSpeed(buf)
        elseif buf.iSubType == SYSTEM_UpdateNetSpeed then
            self:lRecvUpdateNetSpeed(buf)
        end
    end
end

function LDNDGameFrontLayer:lRecvUpdateHP(buf)
   -- 追加伤害
    g_lglobal:lGetBattleGlobal():setAdditionalHurt(buf.iAdditionalHurt)
    local pHeroList = self:getHeros()
    local heroLen = pHeroList:count()
    local pHero = nil
    local tPlayerIds = buf.tPlayerIds
    local tVersions = buf.tVersions

    for j = 0, heroLen - 1 do
        pHero = clscast(pHeroList:objectAtIndex(j), 'DNDHero')
        local checkHeroPlayerId = pHero:getPlayerId();
        for i = 1, #tPlayerIds do
            local playerId = tPlayerIds[i]
            local currVer = tVersions[i]

            if playerId == checkHeroPlayerId then
                local iHP = buf.tHP[i]
                local iPretendId = buf.tPretendIds[i]
                local needUpdate = true

                -- 比较上一次更新血量的版本号，最新的版本才更新血量
                local preVer = self.tHpVersions[playerId]
                if nil ~= preVer and currVer <= preVer then
                    needUpdate = false
                end

                if true == needUpdate then
                    -- 保存当前更新血量的版本号
                    self.tHpVersions[playerId] = currVer

                    if iHP > pHero:getMaxHP() then
                        iHP = pHero:getMaxHP()
                    elseif iHP < 0 then
                        iHP = 0
                    end

                    if iHP <= 0 then cclog("update hp is 0...") end

                    -- 当前外装ID一致
                    if iPretendId == pHero:getCurrBuildInfo().pretendId then
                        pHero:setHP(iHP)
                    end

                    local info = pHero:getBuildInfoByPretendId(iPretendId)
                    info.hp = iHP
                    pHero:updateBuildInfo(info)
                end
            end
        end
    end

    self:lGetHudLayer():updateHud()
end

function LDNDGameFrontLayer:lRecvChangePosition(buf)
    local tPosX = buf.tPosX
    local tPosY = buf.tPosY
    local tHps = buf.tHP
    local tVersions = buf.tVersions
    local tRotation = buf.tRotation
    local tPretendIds = buf.tPretendIds
    local tPlayerIds = buf.tPlayerIds
    local pHeroList = self:getHeros()
    local heroLen = pHeroList:count()
    local pHero = nil
    local pHeroSprite = nil

    for i = 1, #tPlayerIds do
        local playerId = tPlayerIds[i]
        local currVer = tVersions[i]

        for j = 0, heroLen - 1 do
            pHero = clscast(pHeroList:objectAtIndex(j), 'DNDHero')

            if pHero:getPlayerId() == playerId and pHero:getCharaType() == DEF_WB_PLAYER then
                local x = tPosX[i] / BATTLE_DECIMAL
                local y = tPosY[i] / BATTLE_DECIMAL
                local r = tRotation[i] / BATTLE_DECIMAL_2

                -- 异常情况
                if (x <= 0 and y <= 0) or y < -100 then
                    cclog("change position error ..............")
                else
                    local b2v = b2Vec2(x, y)
                    pHeroSprite = clscast(pHero, 'DNDSprite')
                    pHeroSprite:setMoverPosition(b2v)
                    pHeroSprite:setMoverPrePosition(b2v)
                    pHeroSprite:setMoverSpeed(b2Vec2(0, 0))
                    _.setPosition(pHero, ccp(x, y))
                    _.setRotation(pHero, r)

                    local needUpdate = true
                    -- 比较上一次更新血量的版本号，最新的版本才更新血量
                    local preVer = self.tHpVersions[playerId]
                    if nil ~= preVer and currVer <= preVer then
                        needUpdate = false
                    end

                    if true == needUpdate then
                        -- 保存当前更新血量的版本号
                        self.tHpVersions[playerId] = currVer

                        local hp = tHps[i]
                        local pretendId = tPretendIds[i]
                        
                        if pHero:getCurrBuildInfo().pretendId == pretendId then
                            pHero:setHP(hp)
                        end

                        local info = pHero:getBuildInfoByPretendId(pretendId)
                        info.hp = hp
                        pHero:updateBuildInfo(info)
                    end

                    break
                end
            end
        end
    end
end

function LDNDGameFrontLayer:lProcessScrean()
    local iStatus = self:getScreanStatus()

    if iStatus == LIDNDLayerGameFront.E_SCR_FOLLOW_CURRENT_CHARA then
        local lockTime = self.iScreanLockTime + self.iDt
        self.iScreanLockTime = lockTime
        local pChara = self:getCurrentChara()

        if nil ~= pChara then
            local controller = self:getZoomController()
            controller:centerOnPoint(_.getPosition2(pChara), self.iDt * 2.0)

            if (true == pChara:getIsDead() and lockTime > 4.0)
                    or (true == pChara:getIsOutOfScene() and lockTime > 2.0) 
                    or lockTime > 10.0 then
                self.iScreanLockTime = 0
                self:setScreanStatus(LIDNDLayerGameFront.E_SCR_NONE)
                self:endCurrentEvent()
                self:SendMsgPassRound()
            end
        end

        return true
    end

    return g_lglobal.tConstant.NOT_IMPL
end

function LDNDGameFrontLayer:lProcessTouch()
    local iStatus = self:getTouchStatus()

    if iStatus == LIDNDLayerGameFront.E_TS_PLAYER_SHOOT then
        if true == g_lglobal:lIsBtnControlMode() then return true end

        local pCurrHero = self:GetCurrentHero()
        local isMyControl = (nil ~= pCurrHero and pCurrHero:getCtrlType() == DEF_WB_CTRL_SELF)
        local isShootReady = false
        local pTouches = self:lGetTouches()
        local pointStatus0 = pTouches:getPointStatus(0)
        local pointStatus1 = pTouches:getPointStatus(1)

        if nil ~= pCurrHero and pCurrHero:getCtrlType() == DEF_WB_CTRL_SELF then
            isShootReady = pCurrHero:getIsShootReady()
        end

        if false == isShootReady
                and pointStatus0 == DNDTouches.TOUCH_HOLD
                and pointStatus1 == DNDTouches.TOUCH_HOLD then
            
            self:setTouchStatus(self.E_TS_NONE)

            if true == isMyControl then
                pCurrHero:TouchControlEnd(true)
                self:getGameScene():getHudLayer():lOpenBar()
            end

        elseif pointStatus0 == DNDTouches.TOUCH_HOLD then
            if true == isMyControl then
                local pTouch = pTouches:getTouch(0)
                local touchPoint = pTouch:getLocationInView()
                pCurrHero:lTouchHoldGameFrontLayer(_.ccptostr(touchPoint))
            end

        elseif pointStatus0 == DNDTouches.TOUCH_END or (true == isShootReady and pointStatus0 == DNDTouches.TOUCH_NONE) then
            self:setTouchStatus(self.E_TS_NONE)
            if false == isMyControl then return true end

            local pHudLayer = self:lGetHudLayer()
            local isShoot = pCurrHero:isShoot()
            pCurrHero:TouchControlEnd(isShoot)

            if true == isShoot then
                local iRunStatus = pCurrHero:getRunStatus()

                if iRunStatus == LDNDHero.DEF_ST_NORMAL
                        or iRunStatus == LDNDHero.DEF_ST_SHOOT_READY
                        or iRunStatus == LDNDHero.DEF_ST_ITEMSKILL then

                    pHudLayer:disableHud()
                    pHudLayer:enableChangeHeroIcon(false)
                    local startPos = pCurrHero:getStShootStartPos()
                    local speedPoint = pCurrHero:getStShootSpeed()
                    local speed = b2Vec2(speedPoint.x, speedPoint.y)
                    local face = pCurrHero:getFace()

                    if true == pCurrHero:getFly() then
                        self:lSendProtocolFly(pCurrHero, startPos, speed, face, true)
                    else
                        self:lSendPlayerBattleAttribute()
                        local pretendId = pCurrHero:getCurrBuildInfo().pretendId
                        self:lSendProtocolShoot(pCurrHero, startPos, speed, face, pretendId, true)
                    end

                else
                    pHudLayer:lOpenBar()
                end --iRunStatus

            else
                pHudLayer:lOpenBar()
            end --isShoot
        end

        return true
    end

    return g_lglobal.tConstant.NOT_IMPL
end

--备注：添加协议的时候需要考虑事件是否可以重复执行的的，如果没有over，会跑很多次相同的事件
function LDNDGameFrontLayer:lProcessEvent()
    local currentEvent = self:getCurrentEvent();
    if currentEvent == nil or currentEvent:isOver() then
        local event = DNDQueueManager:shareQuene():getNextQueue(self:getPszNormalQueueKey())
        if nil ~= event then
            local battleEvent = clscast(event, "DNDBattleEvent")
            local eventType = battleEvent:getType();
            if eventType == self.EVENT_WAITNEXTROUND then   
                --cclog("lua event waitnext round");
                self:lOnWaitNextRound()
                event:setOver()
                return true
            elseif eventType == self.EVENT_ROUND_PASS then
                if self:getPlayerRound() ~= self:getCanPassRound() then
                    event:setOver();
                    cclog("playerRound n eq canPassRound, setOver");
                    return true;
                end
            end
        end
    end

    return g_lglobal.tConstant.NOT_IMPL
end


function LDNDGameFrontLayer:lOnGameStart()
    if self.iTriggerCount <= 0 then
        self:lLoadBattleElements()
        self.iTriggerCount = self:lTriggerBattleElements(function() self:lOnGameStart() end)
        if self.iTriggerCount > 0 then return end
    end

    -- 保证场景元素只回调一次
    self.iTriggerCount = self.iTriggerCount - 1
    if self.iTriggerCount > 0 then return end

    -- 混战模式，随机伪盟友
    local battleMode = g_lglobal:lGetBattleGlobal():getBattleMode()

    -- BattleMode_Mix
    if battleMode == 3 then
        local useIndex = 0
        local pHero = nil
        local pFakeFriend = nil
        local pHeroList = self:getHeros()
        local len = pHeroList:count()

        for i = 0, len - 1 do
            pHero = clscast(pHeroList:objectAtIndex(i), 'DNDHero')
            local n = len

            repeat
                local r = math.random(0, len - 1)
                pFakeFriend = clscast(pHeroList:objectAtIndex(r), 'DNDHero')

                if pFakeFriend:getPlayerId() ~= pHero:getPlayerId() then
                    pHero:setFakeFriend(pFakeFriend)
                    --pointOutFakeFriend(pHero, pFakeFriend, useIndex) //testing 指出伪盟友关系
                    useIndex = useIndex + 1
                    n = 0
                end

                n = n - 1
            until(n <= 0)
        end
    end

    local pHero = self:GetCurrentHero()
    if nil ~= pHero then pHero:updateClothSkill() end

    self:SendEventToQueue(DNDBattleEvent:create(IDNDLayerGameFront.EVENT_SCR_ZOOM_TO_HERO, 0))
end

function LDNDGameFrontLayer:lSendElementInfo()
    local pBattleGlobal = g_lglobal:lGetBattleGlobal()
    local sendData = LNetPVPSynElements.new();
    local elementInfo = "";
    for k, v in pairs(pBattleGlobal.tElementsInfo) do
        local iType = v.type
        local lastRound = v.lastRound

        if elementInfo ~= "" then
            elementInfo = elementInfo .. ";";
        end

        if nil == pBattleGlobal.tBattleElements[iType] then
            elementInfo = elementInfo .. iType .."," .. lastRound..",1";
        else
            elementInfo = elementInfo .. iType .."," .. lastRound..",0";
        end
    end
    sendData.elementInfo = elementInfo;
    lSend(sendData, nil, false)
end

function LDNDGameFrontLayer:lOnWaitNextRound()

    if #self.tChangeHero > 0 then
        for k, v in pairs(self.tChangeHero) do
            v.pHero:lChangeHero(v.iPretendIndex, v.iDeadPretendId);
        end
        self.tChangeHero = {};
    end

    --if self.iTriggerCount <= 0 then
    self.iTriggerCount = self:lTriggerBattleElements(function()
        self.iTriggerCount = self.iTriggerCount - 1;
        if self.iTriggerCount <= 0 then
           self:lGetHudLayer():lSetDelayOpenBar(false); 
           --cclog("close next round dealy open bar-------------------------");
        end
    end)

    if self.iTriggerCount > 0 then
        --下回合延迟打开hud
       --cclog("next round dealy open bar-------------------------");
       self:lGetHudLayer():lSetDelayOpenBar(true);

       --增加保险，5秒后一定可以操作
       _.scheduleOnce(self, function()
            --cclog("close next round dealy open bar-------------------------");
            self:lGetHudLayer():lSetDelayOpenBar(false);
       end, 3)
    else
       --cclog("close next round dealy open bar-------------------------");
       self:lGetHudLayer():lSetDelayOpenBar(false);
    end

     --   if self.iTriggerCount > 0 then return end
    --end
    -- 保证场景元素只回调一次,每个元素开场特播完会回调一次
    --[[
    self.iTriggerCount = self.iTriggerCount - 1
    if self.iTriggerCount > 0 then return end
    --]]
    --发送元素信息给服务器
    --self:lSendElementInfo();

    -- 同步英雄坐标
    --如果发生地震，不需要同步位置了
    local pBattleGlobal = g_lglobal:lGetBattleGlobal()
    if nil == pBattleGlobal.tBattleElements[LBattleElements.TYPE_EARTH_QUAKE] then
        --cclog("send change position native----------------------");
        self:lSendChangePositionNative()
    end
    cclog(">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> lOnWaitNextRound()")
    local pHero = self:GetCurrentHero()

    if nil ~= pHero then
        iStartRoundTime = 0;
        -- 更新头像位置
        -- [[
        self:lGetNotScaleLayer():lClearAllItemIcon(pHero)
        --]]

        self:lGetHudLayer():setTimerIsVisible(false)

        -- 检测是否使用闹钟，是就回合数减一
        if true == self:checkCurrRoundSkill(LDNDItemSkill.E_SUBTYPE_CLOCK) then
            local num = self:getClockRoundNum()
            num = num + 1
            self:setClockRoundNum(num)
        end

        local ret = LNetPVPEndCurRound.new()
        ret.iBattleId = pBattleGlobal:getBattleId()
        ret.iPlayerId = pBattleGlobal:getMyHero():getPlayerId()
        ret.iCurrentPlayerId = pHero:getPlayerId()
        lSend(ret, self, false)

        self:setScreanStatus(self.E_SCR_WAIT_FOR_NEXT_ROUND)
        self:endCurrentEvent()
        -- 发送被击中的道具信息
        self:sendProtocalGetSurprisedTools()
        -- 每局结束检测是否清除道具
        pBattleGlobal:checkClearRoleProps()
        
        -- 每轮结束更新炮弹
        local pChildren = clscast(self, 'CCNode'):getChildren()
        local childcount = pChildren:count()
        local pNode = nil

        for i = 0, childcount - 1 do
            pNode = clscast(pChildren:objectAtIndex(i), 'CCNode')

            if pNode:getTag() == DEF_OBJ_TYPE_BULLET then
                local pBullet = clscast(pNode, 'DNDBullet')
                if false == pBullet:isBullet() then
                    pBullet:updatePerRoundEnd()
                end
            end
        end
    end
end

function LDNDGameFrontLayer:lCheckTouch()
    local iStatus = self:getTouchStatus()
    if iStatus ~= self.E_TS_NONE or iStatus == self.E_TS_DONT_TOUCH then return end

    local pCurHero = self:GetCurrentHero()
    if nil == pCurHero then return end

    local pBattleGlobal = g_lglobal:lGetBattleGlobal()
    local pTouches = self:lGetTouches()
    local pointStatus0 = pTouches:getPointStatus(0)
    local pointStatus1 = pTouches:getPointStatus(1)
    local point0 = pTouches:getPoint(0)
    local point1 = pTouches:getPoint(1)
    local pTouch0 = pTouches:getTouch(0)

    if iStatus == self.E_TS_NONE
            and pCurHero:getPlayerId() == pBattleGlobal:getMyHero():getPlayerId()
            and pointStatus0 == DNDTouches.TOUCH_BEGIN
            and pointStatus1 == DNDTouches.TOUCH_NONE
            and pCurHero:getCtrlType() == DEF_WB_CTRL_SELF then

        local pTouch = pTouches:getTouch(0)
        local touchPoint = pTouch:getLocationInView()

        if self:lGetHudLayer():lProcessTouch(_.ccptostr(touchPoint)) then
            self.isLockForHud = true
        end
    end
   
    local isShootReady = false

    if pCurHero:getCtrlType() == DEF_WB_CTRL_SELF then
        isShootReady = pCurHero:getIsShootReady()
    end

    if false == isShootReady
            and pointStatus0 == DNDTouches.TOUCH_BEGIN
            and pointStatus1 == DNDTouches.TOUCH_BEGIN then
        self:setTouchPointBegin0(point0)
        self:setTouchPointBegin1(point1)
    end

    if false == isShootReady
            and pointStatus0 == DNDTouches.TOUCH_HOLD
            and pointStatus1 == DNDTouches.TOUCH_HOLD then
        --[[
        local controller = self:getZoomController()

        if false == self:isMoveScreen(self:getTouchPointBegin0(), point0, self:getTouchPointBegin1(), point1) then
            controller:StopScrollUpdate()
            controller:beginZoom(point0, point1)
            self:setTouchStatus(self.E_TS_ZOOM)
        else
            self:setTouchStatus(self.E_TS_MOVE_SCREAN)
            controller:recordScrollPoint(pTouch0)
            local pos = clscast(self, 'CCNode'):convertTouchToNodeSpace(pTouch0)
            local f = CCDirector:sharedDirector():getContentScaleFactor()
            controller:beginScroll(ccp(pos.x * f, pos.y * f))
            screanmove_LastPoint = point0
        end
        --]]
        return g_lglobal.tConstant.NOT_IMPL

    elseif pointStatus0 == DNDTouches.TOUCH_BEGIN then
        if false == self.isLockForHud then
            if pCurHero:getCtrlType() == DEF_WB_CTRL_SELF then
                pCurHero:touchBeginGameFrontLayer(pTouch0, pCurHero:getRunStatus())
                self:setTouchStatus(self.E_TS_PLAYER_SHOOT)
                self:lGetHudLayer():disableHud()
            end
        end
    else
        self.isLockForHud = false
    end

    iStatus = self:getTouchStatus()
    if iStatus ~= self.E_TS_NONE and iStatus ~= self.E_TS_MOVE_SCREAN then
        self:getZoomController():StopScrollUpdate()
    end
end

function LDNDGameFrontLayer:lAICtrl()    

    --如果当前在播放元素开始，那么不能做ai动作
    if self:lGetHudLayer():lGetDelayOpenBar() == true then
        return;
    end

    local pCurrHero = self:GetCurrentHero()
    local pBattleGlobal = g_lglobal:getBattleGlobal()

    --[[
    if self.iAIStatus ~= DEF_AI_MOVE_LEFT and self.iAIStatus ~= DEF_AI_MOVE_RIGHT then
        self:lRandomMove()
        self.iAIStatus = DEF_AI_MOVE_LEFT
    end
    --]]
    if self.iAIStatus == DEF_AI_WAIT then
        -- AI中断，等待状态改变
    elseif self.iAIStatus ==  DEF_AI_NONE then
        if self.iStattime < os.time() then
            self:lAICtrlNone(true)
            self:lProcessTime()
        end --if self.iStattime > 0 then
    elseif self.iAIStatus == DEF_AI_MOVE_LEFT or self.iAIStatus == DEF_AI_MOVE_RIGHT then
        self:lAICtrlMove(true)
        self.iStattime = os.time() + math.random(1, 2)
    elseif self.iAIStatus == DEF_AI_SKILL then
        local isShowNoSkill = false;
        if pCurrHero.lIsShowEffectBySkillType ~= nil then
            isShowNoSkill = pCurrHero:lIsShowEffectBySkillType(LDNDWeaponSkill.E_WEAPONSKILL_TYPE_THUNDER_AND_NO_SKILL);
        end
        if pCurrHero:getWSLastSeal() > 0 or true == isShowNoSkill then
            self.iAIStatus = DEF_AI_SHOOT
            self:lProcessTime()
            return
        end

        if self.iUseItemStep == 0 then
            local planLen = #pCurrHero.tAttackPlan
            self.iRandUseItemPlan = math.random(0, 100) % planLen
            self.iUseItemTime = 1.0
            self.itemIndex = 1
            self.iUseItemStep = 1
            if self.iRandUseItemPlan == 0 then self.iRandUseItemPlan = 1 end
            
            -- 目标隐身，优先使用散射
            if nil ~= self.pAiTarget and true == self.pAiTarget:getIsHide() then
                self.iDivideSkillId = pCurrHero.tAttackPlan[planLen][pCurrHero:getJobType()]
            end

        elseif self.iUseItemStep == 1 then
            self.iUseItemTime = self.iUseItemTime - self.iDt

            if self.iUseItemTime < 0 then
                if self.itemIndex > 2 then
                    self.iAIStatus = DEF_AI_BIGSKILL
                    self.iUseItemStep = 0
                    self:lProcessTime()
                    return
                end

                local skillId = 0
                if self.iDivideSkillId > 0 then
                    skillId = self.iDivideSkillId
                    self.iDivideSkillId = 0
                else
                    skillId = pCurrHero.tAttackPlan[self.iRandUseItemPlan][self.itemIndex]
                end

                -- 根据自己的等级获取对应的技能
                local skillInfo = g_lglobal:getSkillByIdAndLevel(skillId, pCurrHero:getLevel())
                if nil == skillInfo then skillInfo = g_lglobal:getSkillById(skillId) end

                self.itemIndex = self.itemIndex + 1
                if nil == skillInfo or pCurrHero:getPF() < skillInfo.use_power then return end

                local pHudLayer = self:lGetHudLayer()
                local isHide = false

                -- 如果当前战斗场景禁用了相关技能，机器人就不能使用此技能
                local vHideSkillSubtypes = pHudLayer:getHideSkillSubtypes()
                for i = 0, vHideSkillSubtypes:size() - 1 do
                    if vHideSkillSubtypes[i] == skillInfo.subtype then
                        isHide = true
                        break
                    end
                end

                vHideSkillSubtypes:delete()
                if true == isHide then return end

                -- 当前局只能用一次
                if skillInfo.attackType == LDNDItemSkill.E_ATTACKTYPE_ONLY then
                    local isUsing = false
                    local vUsingSkillIds = pCurHero:getUsingSkillIds()

                    for n = 0, vUsingSkillIds:size() - 1 do
                        if skillId == vUsingSkillIds[n] then
                            isUsing = true
                            break
                        end
                    end

                    if true == isUsing then return end
                end

                local pItemSkill = pBattleGlobal:getItemSkillWithId(skillId)

                -- 需要检测能量是否足够
                if nil == pItemSkill or pCurrHero:getPF() < pItemSkill:getConsumePower() then
                    self.iAIStatus = DEF_AI_SHOOT
                    self:lProcessTime()
                    return
                end

                self:lSendMsgUseSkill(pCurrHero:getCharaType(), pCurrHero:getPlayerId(), skillId)
                local itemids = LShortVector.new()
                local isPretendSkills = LByteVector.new()
                itemids:push_back(skillId)
                isPretendSkills:push_back(0)
                self:sendProtocalSkillEquip(itemids, isPretendSkills, true, pCurrHero, 0)
                self.iUseItemTime = 1.0
                itemids:delete()
                isPretendSkills:delete()
            end
        end --self.iUseItemStep == 0

    elseif self.iAIStatus == DEF_AI_BIGSKILL then
        if self.iStattime < os.time() then
            self:lAICtrlBigSkill(true)
            if self.iUseItemStep == 1 and self.iUseItemTime < 0 then
                if self.iAIStatus == DEF_AI_SHOOT or self.iAIStatus == DEF_AI_FLY then
                    self:lProcessTime()
                end
            end
        end
    elseif self.iAIStatus == DEF_AI_FLY then
        if self.iStattime < os.time() then
            self:lAICtrlFly(true)
            if self.iAIStatus == DEF_AI_SHOOT then
                self:lProcessTime()
            end
        end
    elseif self.iAIStatus == DEF_AI_SHOOT then
        if self.iStattime < os.time() then
            self:lOnAiShoot(pCurrHero, true)
            self.iAIStatus = DEF_AI_NONE
            self:lProcessTime()
        end
    end
end

function LDNDGameFrontLayer:lProcessTime()
    if self.iAIStatus == DEF_AI_SHOOT then--瞄准用的时间
        self.iStattime = os.time() + math.random(0.9, 1.85)
    elseif self.iAIStatus == DEF_AI_FLY then
        self.iStattime = os.time() + math.random(0.7, 2.2) 
    else
        self.iStattime = os.time()
    end
end

-- CCPoint startPos, b2Vec2 speed, int face, int pretendId
function LDNDGameFrontLayer:lSendMsgShoot(startPos, speed, face, pretendId)
    local pCurrHero = self:GetCurrentHero()
    if nil == pCurrHero then return end

    local pShoot = pCurrHero:getShootOrFlyStruct()
    pShoot.startPos = startPos
    pShoot.speed = speed
    pShoot.face = face
    pShoot.pretendId = pretendId
    local pEvent = DNDBattleEvent:create(IDNDLayerGameFront.EVENT_SHOOT, 0)
    pEvent:setData(pShoot)
    self:SendEventToQueue(pEvent)
end

function LDNDGameFrontLayer:lSendMsgUseSkill(charaType, playerid, itemid)
    local pSysMsg = g_lglobal:getSysMsg()
    local params = clscast(pSysMsg, 'DNDSysMessage'):getParamsTpl()
    params.sParamG = 'sendMsgUseSkill'
    params.iParamA = charaType
    params.iParamB = playerid
    params.iParamC = itemid
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_PVP_GAMEFRONTLAYER, params)
end

function LDNDGameFrontLayer:lSendMsgUseBigSkill(playerId)
    self:SendEventToQueue(DNDBattleEvent:create(IDNDLayerGameFront.EVENT_BIGSKILL, 0))
end

-- CCPoint, b2Vec2, int
function LDNDGameFrontLayer:lSendMsgFly(startPos, speed, face)
    local pCurrHero = self:GetCurrentHero()
    if nil == pCurrHero then return end

    self:endCurrentEvent()
    local pShoot = pCurrHero:getShootOrFlyStruct()
    pShoot.startPos = startPos
    pShoot.speed = speed
    pShoot.face = face
    local pEvent = DNDBattleEvent:create(IDNDLayerGameFront.EVENT_FLY, 0)
    pEvent:setData(pShoot)
    self:SendEventToQueue(pEvent)
end

--[[
function LDNDGameFrontLayer:lSendMsgNextRound()
    self:endCurrentEvent()
    self:SendEventToQueue(DNDBattleEvent:create(IDNDLayerGameFront.EVENT_WAITNEXTROUND, 0))
end
--]]

--[[
function LDNDGameFrontLayer:lSendMsgGameOver()
    local callback = function()
        self:endCurrentEvent()
        self:SendEventToQueue(DNDBattleEvent:create(IDNDLayerGameFront.EVENT_GAMEOVER, 0))
    end
    _.scheduleOnce(self, callback, 2)
end
--]]

function LDNDGameFrontLayer:lSendPlayerBattleAttribute()
    local myHero = g_lglobal:lGetBattleGlobal():getMyHero()
    if nil ~= myHero then
        local bigskillHurtVal = myHero:getBigskillHurtVal() <= 0 and myHero:getAttack() or myHero:getBigskillHurtVal()
        local sendData = LNetPVPPlayerAttribute.new()
        sendData.iBattleId = g_lglobal:lGetBattleGlobal():getBattleId()
        sendData.iPlayerId = myHero:getPlayerId()
        sendData.iHP = myHero:getHP()
        sendData.iPF = myHero:getPF()
        sendData.iAngry = myHero:getSP()
        sendData.iHPMax = myHero:getMaxHP()
        sendData.iPFMax = myHero:getMaxPF()
        sendData.iAngryMax = myHero:getMaxSP()
        sendData.iAttack = myHero:getAttack()
        sendData.iDefend = myHero:getDefence()
        sendData.iBigSkillAttack = bigskillHurtVal
        lSend(sendData, nil, false)
    end
end
--endregion
