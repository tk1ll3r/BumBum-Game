-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/12/22
-- 此文件由[BabeLua]插件自动生成
LDNDLayerPveGameFront = class("LDNDLayerPveGameFront", function()
    return DNDLayerPveGameFront:create()
end )

LDNDLayerPveGameFront = LDNDLayerPveGameFront.extend(LIDNDLayerGameFront)

local m = LDNDLayerPveGameFront

m.iSmallRoundNum = 0    -- 小回合数
m.bShowRoundNum = false

m.arrQueueList = { }
m.tQueueMap = { }
m.iActionIndex = 2
m.iUpdateSchedule = 0
m.iRoundTimes = 1
m.bIsNewRound = false
m.tMonsterActionMap = { }
m.iServerPlayerRound = 0
m.iPlayerRound = 0
m.iCanPassRound = 0
m.isLockForHud = false
m.tHpVersions = nil
m.bCanSendChangePosition = true;
m.iLockFollowBullet = 0
m.iMapType = 0;

--[[
m.iBattleId = 0
m.iWind = 0
m.iIsMonster = 0
m.iCurrentPlayerId = 0
m.iIsCriticalHit = 0
m.tAttackRate = { }
m.bIsNewRound = false
m.tBattleRandNum = { }
m.iRoundTimes = 0
m.tPlayerIdsForSkill = { }
m.tSkillType = { }
m.tPlayerQueueList = { }
m.tMonsterIdsForTool = { }
m.tToolIds = { }
m.iPlayerPf = 0
--]]

local iStartRoundTime = 0;
local bIsTimeout = false;

function LDNDLayerPveGameFront:lInit()
    local that = self
    local super = clscast(that, "IDNDLayerGameFront")
    bIsTimeout = false;

    super:AddNetEventListener(MAIN_BOSSMAPBATTLE, BOSSMAPBATTLE_UpdateHP)
    super:AddNetEventListener(MAIN_SYSTEM, SYSTEM_CheckNetSpeed)
    super:AddNetEventListener(MAIN_SYSTEM, SYSTEM_UpdateNetSpeed)
    -- c++已经添加网络协议，不需要重复加
    -- super:AddNetEventListener(MAIN_BOSSMAPBATTLE, BOSSMAPBATTLE_Dead)

    --- 临时代码 解决移动平台的问题---
    local tTempMapId = { 92, 93, 96, 97, 100, 101, 102, 103, 110, 132, 133, 136, 138, 141, 1020 }
    local mapInfo = g_lglobal:getBattleMapInfo()
    for k, v in pairs(tTempMapId) do
        if (v == mapInfo.id) then
            CCDirector:sharedDirector():setIsLowDev(false)
            break
        end
    end
    --------

    local lUpdate = function(dt)
        -- 检测英雄和怪物的队列
        local pHeros = super:getHeros()
        local pMonsters = super:getMonsters()
        that.arrQueueList = { }
        that.tQueueMap = { }
        that.tMonsterActionMap = { }

        local iLen = pHeros:count() -1
        local iFristHeroPlayerId = 0
        if that.iRoundTimes == 1 then
            local currentHero = that:getCurrentHero()
            if currentHero ~= nil then
                iFristHeroPlayerId = currentHero:getPlayerId()
                if (iFristHeroPlayerId > 0) then
                    table.insert(that.arrQueueList, iFristHeroPlayerId)
                end
            end
        end
        -- 把英雄加队列
        for i = 0, iLen do
            local hero = pHeros:objectAtIndex(i)

            if hero ~= nil then
                hero = clscast(hero, "DNDCharacter")
                local playerId = hero:getPlayerId()
                if playerId ~= -1 and that.tQueueMap[playerId] == nil
                    -- and hero:getHP() > 0
                    and false == hero:getIsDead()
                    and iFristHeroPlayerId ~= playerId
                    and hero:getCtrlType() ~= 4 then
                    that.tQueueMap[playerId] = playerId
                    table.insert(that.arrQueueList, playerId)
                end
            end
        end
        table.sort(that.arrQueueList, function(playerId1, playerId2)
            if (playerId1 == iFristHeroPlayerId) then
                return true
            end
            if (playerId2 == iFristHeroPlayerId) then
                return false
            end
            if (playerId1 < playerId2) then
                return true
            end
            return false
        end )
        -- 把怪物加队列
        iLen = pMonsters:count() -1
        for i = 0, iLen do
            local monster = pMonsters:objectAtIndex(i)
            monster = clscast(monster, "DNDMonster")
            if monster ~= nil and monster:getPlayerId() ~= -1 then
                local attackType = monster:getGuaiAttackType()
                local guaiType = monster:getGuaiType()
                local guaiId = monster:getGuaiIdInDB()
                local newGuaiId = 0
                local bAdd = true
                monster = clscast(monster, "DNDCharacter")
                local playerId = monster:getPlayerId()

                if attackType == 2 then
                    newGuaiId = -1
                    playerId = newGuaiId
                elseif attackType == 4 then
                    newGuaiId = -3
                    playerId = newGuaiId
                else
                    newGuaiId = guaiId
                end
                -- 2 is boss
                if guaiType == 5 or attackType == 3 or(guaiType ~= 2 and that.tMonsterActionMap[newGuaiId] ~= nil) then
                    -- 进攻
                    bAdd = false
                end

                if bAdd == true and(playerId ~= -1 or newGuaiId == -1)
                    and that.tQueueMap[playerId] == nil
                    and monster:getHP() > 0
                    and false == monster:getIsDead() then
                    that.tQueueMap[playerId] = playerId
                    that.tMonsterActionMap[newGuaiId] = newGuaiId
                    table.insert(that.arrQueueList, playerId)
                end
            end
        end
    end

    local lEndRoundCallback = function()
        -- 模拟下一轮协议,bossmap不模拟
        cclog("endRound iPlayerRound" .. that.iPlayerRound .. " iCanPassRound" .. that.iCanPassRound)
        if (self.iMapType ~= DEF_MAP_TYPE_BOSSMAP and that.iPlayerRound == that.iCanPassRound) then
            that.iPlayerRound = that.iPlayerRound + 1
            cclog("on pve end round")
            lUpdate()
            local pHeros = super:getHeros()
            local iLen = #that.arrQueueList
            if iLen <= 0 then
                lUpdate()
                iLen = #that.arrQueueList

                if iLen <= 0 then
                    cclog("on pve end round1")
                    return
                end
            end

            -- 闹钟技能，增加一回合
            local vUsedSkillIds = super:getCurrRoundSkillIds()
            local size = vUsedSkillIds:size() -1
            local isUsedClockSkill = 0
            for i = 0, size do
                local skillId = vUsedSkillIds[i]
                if skillId ~= nil then
                    local skillInfo = g_lglobal:getSkillById(skillId)
                    -- 判断是否有使用过闹钟
                    if skillInfo ~= nil and skillInfo.subtype == 22 then
                        isUsedClockSkill = 1
                    end
                end
            end

            -- 使用了闹钟
            if isUsedClockSkill == 1 then
                that.iActionIndex = that.iActionIndex - 1
                if that.iActionIndex < 1 then
                    -- 下一轮为上一轮
                    that.iRoundTimes = that.iRoundTimes + 1
                    that.iActionIndex = iLen
                end
                that.bIsNewRound = true
            end

            if that.iActionIndex > iLen then
                that.iActionIndex = 1
            end

            local buf = LNetPveStartRound.new()
            local iCurPlayerId = that.arrQueueList[that.iActionIndex]
            local pDNDAccount = g_lglobal:getAccount()
            local pSelfInfo = pDNDAccount:getPlayer()
            -- 玩家自己
            local pSelfPlayer = nil
            local iHeroLen = pHeros:count() -1

            for i = 0, iHeroLen do
                local hero = pHeros:objectAtIndex(i)
                hero = clscast(hero, "DNDCharacter")
                if nil ~= hero and hero:getPlayerId() == pSelfInfo:getPlayerId() then
                    pSelfPlayer = hero
                    break
                end
            end

            -- 随机数种子
            math.randomseed(tostring(os.time()):reverse():sub(1, 6))

            -- 幸运值
            local iCritRate = 0
            if iCurPlayerId > 0 then
                iCritRate = pSelfInfo:getCritRate()
            end

            -- 是否出现暴击：0,否；1,是；
            local bIsCriticalHit = false
            if math.random(0, 10000) < iCritRate then
                bIsCriticalHit = true
            end

            -- attackRate
            local tAttackRate = { }
            for i = 0, 10 do
                local iRandom = math.random(0, 10000)
                tAttackRate[i] = iRandom
            end

            -- 生成服务器随机数
            local tBattleRandNum = { }
            for i = 0, 10 do
                local iRandom = math.random(0, 10000)
                tBattleRandNum[i] = iRandom
            end

            -- 能量（体力）
            local iPF = 100
            if pSelfPlayer ~= nil then
                iPF = pSelfPlayer:getPF()
                -- 新的一轮，体力增加
                if that.bIsNewRound == true then
                    local iLevel = pSelfPlayer:getLevel()
                    local iJobType = pSelfPlayer:getJobType()
                    local pLevelInfo = g_lglobal:getPlayerLevelInfo(iLevel, iJobType)
                    if pLevelInfo ~= nil then
                        iPF = iPF + pLevelInfo.recovery_pf
                        if iPF > pSelfPlayer:getMaxPF() then
                            iPF = pSelfPlayer:getMaxPF()
                        end
                    end
                end
            end


            local tQueueList = { iCurPlayerId }
            local tPF = { iPF }
            that.iServerPlayerRound = that.iServerPlayerRound + 1

            buf.iBattleId = g_lglobal:getBattleId()
            buf.iWind = 0
            buf.iIsMOnster = iCurPlayerId > 0 and 0 or 1
            buf.iCurrentPlayerId = iCurPlayerId
            buf.bIsCriticalHit = bIsCriticalHit
            buf.tAttackRate = tAttackRate
            buf.bIsNewRound = that.bIsNewRound
            buf.tBattleRandNum = tBattleRandNum
            buf.iRoundTimes = m.iRoundTimes
            buf.tPlayerQueueList = tQueueList
            buf.tPlayerPf = tPF
            buf.iPlayerRound = that.iServerPlayerRound

            that.iActionIndex = that.iActionIndex + 1
            if that.iActionIndex > iLen then
                -- 下一轮为新的一轮
                that.iRoundTimes = that.iRoundTimes + 1
                that.iActionIndex = 1
                that.bIsNewRound = true
            else
                that.bIsNewRound = false
            end

            --pve 直接切换英雄
            --[[
            if #self.tChangeHero > 0 then
                for k, v in pairs(self.tChangeHero) do
                    v.pHero:lChangeHero(v.iPretendIndex, v.iDeadPretendId, true);
                end
                self.tChangeHero = {};
            end
            --]]

            -- 生成队列
            local reader = lGetReaderBuf(buf)
            DNDLayerPveGameFront:OnNetWork(reader, that)
        end
    end
    self:registerEndHandler(lEndRoundCallback)
end

function LDNDLayerPveGameFront:lOnEnter()
    self.tChangeHero = {};
    g_lglobal.iPlayerId = g_lglobal:getAccount():getPlayer():getPlayerId();
    iStartRoundTime = os.time();
    self.tHpVersions = {}
    local pMapInfo = g_lglobal:getBattleMapInfo()
    self.iMapType = pMapInfo.type;
    --副本才做超时限制
    if self.iMapType == DEF_MAP_TYPE_BOSSMAP then
        self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(self:lUpdate(), 1, false)
    end 
end

function LDNDLayerPveGameFront:lOnExit()
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule)
    end
end

function LDNDLayerPveGameFront:lProcessScrean()
    local iStatus = self:getScreanStatus()

    if iStatus == LIDNDLayerGameFront.E_SCR_FOLLOW_BULLET then
        -- 修正出大招时，BOSS会飞起来卡住
        self.iLockFollowBullet = self.iLockFollowBullet + self.iDt
        if self.iLockFollowBullet < 0.6 then
            return true
        end

    elseif iStatus == LIDNDLayerGameFront.E_SCR_NONE then
        local pCurrChara = self:getCurrentChara()
        if pCurrChara ~= nil then
            local runStatus = pCurrChara:getRunStatus()
            if pCurrChara ~= nil and(runStatus == LDNDHero.DEF_ST_NORMAL or runStatus == LDNDHero.DEF_ST_SHOOT) then
                self:autoNextRound(10)
            end
            return true
        end

    elseif iStatus == 12 then
        -- E_SCR_ZOOM_TO_BOSS
        self:setScreanLockTime(self:getScreanLockTime() + self:getDt())
        local controller = self:getZoomController()
        local size = _.getContentSize(self)
        if true == controller:zoomToScaleAndPoint(self:getZoomOutLimit(), ccp(size.width * .5, size.height * .5), .1) then
            self:endCurrentEvent();
            self:SendEventToQueue(DNDBattleEvent:create(LIDNDLayerGameFront.EVENT_SCR_NORMAL, 0))
        end
        return true
    end
    return g_lglobal.tConstant.NOT_IMPL
end

function LDNDLayerPveGameFront:lProcessEvent()
    local event = DNDQueueManager:shareQuene():getNextQueue(self:getPszNormalQueueKey())
    if nil ~= event then
        -- EVENT_MOVE_PLAYER
        local battleEvent = clscast(event, "DNDBattleEvent")
        if battleEvent:getType() == self.EVENT_MOVE_PLAYER then
            -- 如果当前回合结束，不能移动，等玩家同步位置
            if self:getCanPassRound() < self:getPlayerRound() then
                -- g_lglobal:lLuaLog("over move")
                event:setOver()
                return true
            end
            local pPlayerMove = clscast(battleEvent:getData(), 'PLAYERMOVE')
            local pChara = self:getCurrentChara()

            local iPlayerId = pPlayerMove.playerId;
            if pChara ~= nil and iPlayerId > 0 and iPlayerId ~= pChara:getPlayerId() then
                -- g_lglobal:lLuaLog("over move")
                event:setOver()
                -- 获取移动的对象不是当前回合英雄
                return true
            end
        end
    end
    return g_lglobal.tConstant.NOT_IMPL
end

function LDNDLayerPveGameFront:lProcessTouch()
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

            local pHudLayer = self:getGameScene():getHudLayer()
            local isShoot = pCurrHero:isShoot()
            pCurrHero:TouchControlEnd(isShoot)

            if true == isShoot then
                local iRunStatus = pCurrHero:getRunStatus()

                if iRunStatus == LDNDHero.DEF_ST_NORMAL
                        or iRunStatus == LDNDHero.DEF_ST_SHOOT_READY
                        or iRunStatus == LDNDHero.DEF_ST_ITEMSKILL then

                    self:endCurrentEvent()
                    pHudLayer:disableHud()
                    pHudLayer:enableChangeHeroIcon(false)
                    local startPos = pCurrHero:getStShootStartPos()
                    local speedPoint = pCurrHero:getStShootSpeed()
                    local speed = b2Vec2(speedPoint.x, speedPoint.y)
                    local face = pCurrHero:getFace()

                    if true == pCurrHero:getFly() then
                        self:lSendProtocolFly(pCurrHero, startPos, speed, face, face)
                    else
                        local newTeachStep = g_lglobal:getNewTeachStep()                  

                        -- 技能教学(新手关卡)，达到一定回合数后将开启全屏杀怪
                        if newTeachStep <= DNDGlobal.DEF_NEWTEACH_GUIDE_ANGER then
                            -- 新手关卡，第三回合引导大招的方向与力度固定
                            if newTeachStep == DNDGlobal.DEF_NEWTEACH_GUIDE_ANGER then
                                startPos = ccp(853, 1057)
                                speed = b2Vec2(10.9, 10.9)
                                face = DEF_FACE_RIGHT
                            elseif newTeachStep == DNDGlobal.DEF_NEWTEACH_GUIDE_SKILL and g_lglobal:getOptionsTeachStep() > 1 then
                                g_lglobal:setNewTeachStep(DNDGlobal.DEF_NEWTEACH_GUIDE_ANGER)
                                g_lglobal:setOptionsTeachStep(1)
                            end

                            local pHudLayer = self:getGameScene():getHudLayer()
                            pHudLayer.iTeachRoundCount = pHudLayer.iTeachRoundCount + 1

                            if pHudLayer.iTeachRoundCount >= pHudLayer.MAX_TEACH_COUNT then                                
                                g_lglobal.tConfig.isOneKeyKillGuais = 1
                            end
                        end

                        self:SendPlayerBattleAttribute()
                        local pretendId = pCurrHero:getCurrBuildInfo().pretendId
                        self:lSendProtocolShoot(pCurrHero, startPos, speed, face, pretendId, face)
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

function LDNDLayerPveGameFront:lCheckTouch()
    local iStatus = self:getTouchStatus()
    local pBattleGlobal = g_lglobal:lGetBattleGlobal()

    if iStatus ~= self.E_TS_NONE
            or iStatus == self.E_TS_DONT_TOUCH
            or pBattleGlobal:getCurTeamAttackType() == DEF_WB_TEAMATTACK_TYPE_MELEE then return end

    local pCurHero = self:GetCurrentHero()
    local pTouches = self:lGetTouches()
    local pointStatus0 = pTouches:getPointStatus(0)
    local pointStatus1 = pTouches:getPointStatus(1)
    local point0 = pTouches:getPoint(0)
    local point1 = pTouches:getPoint(1)
    local pTouch0 = pTouches:getTouch(0)

    local isShootReady = false

    if nil ~= pCurHero and pCurHero:getCtrlType() == DEF_WB_CTRL_SELF then
        isShootReady = pCurHero:getIsShootReady()
    end

    if iStatus == self.E_TS_NONE
            and nil ~= pCurHero
            and pCurHero:getPlayerId() == pBattleGlobal:getMyHero():getPlayerId()
            and pointStatus0 == DNDTouches.TOUCH_BEGIN
            and pointStatus1 == DNDTouches.TOUCH_NONE
            and pCurHero:getCtrlType() == DEF_WB_CTRL_SELF then

        local pTouch = pTouches:getTouch(0)
        local touchPoint = pTouch:getLocationInView()

        if self:getGameScene():getHudLayer():lProcessTouch(_.ccptostr(touchPoint)) then
            self.isLockForHud = true
        end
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
            self:setScreanmove_LastPoint(point0)
        end

    elseif pointStatus0 == DNDTouches.TOUCH_BEGIN then
        if false == self.isLockForHud then
            if nil ~= pCurHero and pCurHero:getCtrlType() == DEF_WB_CTRL_SELF then
                pCurHero:touchBeginGameFrontLayer(pTouch0, pCurHero:getRunStatus())
                self:setTouchStatus(self.E_TS_PLAYER_SHOOT)

                local pHudLayer = self:getGameScene():getHudLayer()
                local isOpen = pHudLayer:getIsOpen()

                if true == isOpen then
                    pHudLayer:disableHud()
                end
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

function LDNDLayerPveGameFront:lNextRoundHandler(pCanStartRound)
    self.iLockFollowBullet = 0

    local pEvent = self:getCurrentEvent()
    pEvent:setData(nil)

    if pCanStartRound:getPlayerOrGuai() == DEF_WB_PLAYER then
        self.bCanSendChangePosition = true;

        --self:lTriggerBattleElements()
    else
        --下一轮为英雄的，才同步怪物的位置
        --[[
        local vPos = pCanStartRound:getPlayerIconPos();
        local len = vPos:size();
        if len > 1 then
            if vPos[1] < 0 then
                self.bCanSendChangePosition = false;
            else
                self.bCanSendChangePosition = true;
            end
        else
        --]]
        self.bCanSendChangePosition = false;
        --end
        if self:getGameScene():getHudLayer():getIsWavesAniPlaying() == true then
            -- 正在召唤怪，直接下一轮
            self.iCanPassRound = self.iServerPlayerRound
            self.iPlayerRound = self.iCanPassRound
        end
    end
    return g_lglobal.tConstant.NOT_IMPL
end

function LDNDLayerPveGameFront:lStartNewRound(pGameFront, pCanStartCurRound)
    if pCanStartCurRound ~= nil then
        self.iCanPassRound = self.iServerPlayerRound
        self.iPlayerRound = self.iCanPassRound
        cclog("lua iPlayerRound" .. self.iPlayerRound .. " canPassRound" .. self.iCanPassRound)
--    else
--        self:lLoadBattleElements()
--        self:lTriggerBattleElements()
    end
    return g_lglobal.tConstant.NOT_IMPL
end

-- 处理怪物延时结束回合问题，当延时结束的时候，新一轮已经轮到英雄了
-- [[
function LDNDLayerPveGameFront:lOnDelayNextRound(iActionId)
    --if self.iMapType == DEF_MAP_TYPE_BOSSMAP then
        if #self.tChangeHero > 0 then
            for k, v in pairs(self.tChangeHero) do
                v.pHero:lChangeHero(v.iPretendIndex, v.iDeadPretendId);
            end
            self.tChangeHero = {};
        end
    --end

    if self.bCanSendChangePosition == true then
        self:lSendChangePositionNative();
    end
    return  g_lglobal.tConstant.NOT_IMPL
end
--]]

function LDNDLayerPveGameFront:lOnNetRecv(buf)
    if buf.iMainType == MAIN_BOSSMAPBATTLE then
        if buf.iSubType == BOSSMAPBATTLE_UpdateHP then
            self:lRecvUpdateHP(buf)
        elseif buf.iSubType == BOSSMAPBATTLE_Dead then
            self:lRecvDead(buf)
        elseif buf.iSubType == BOSSMAPBATTLE_OtherChangePosition then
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

function LDNDLayerPveGameFront:lRecvDead(buf)
    local pHeros = self:getHeros()
    local len = pHeros:count()
    local pBattleGlobal = g_lglobal:getBattleGlobal()
    local pWaveInfo = pBattleGlobal:getWavesInfo()
    for i = 1, #buf.tPlayerIds do
        for j = 1, len do
            local lpHero = clscast(pHeros:objectAtIndex(j - 1), "DNDHero")
            if buf.tPlayerIds[i] == lpHero:getPlayerId() then
                self:SendMsgDeath(lpHero:getCharaType(), lpHero:getPlayerId(), buf.tPretendIds[i], buf.bIsOutOfScene)
                --如果当前已经切换英，不需要设hp为0
                if pHero:getCurrBuildInfo().pretendId == buf.tPretendIds[i] then
                    lpHero:setHP(0)
                end
                self:say()
                break
            end
        end
    end

    local pMonsters = self:getMonsters()
    len = pMonsters:count()
    for i = 1, #buf.tGuaiBattleIds do
        for j = 1, len do
            local pGuai = clscast(pMonsters:objectAtIndex(j - 1), "DNDMonster")
            if buf.tGuaiBattleIds[i] == pGuai:getPlayerId() then
                self:SendMsgDeath(pGuai:getCharaType(), pGuai:getPlayerId(), 0, buf.bIsOutOfScene)
                pGuai:setHP(0)
                pGuai:setDeadTime(os.time())
                self:goodsExplosion(pGuai)

                if pGuai:getCtrlType() == DEF_WB_CTRL_AI and pGuai:getIsSucceedSummonGuai() == false then
                    if pGuai:hasTool(pGuai.TOOL_GEN_SUMMON_GUAI) then
                        -- 如果最后一波怪，所有怪死忙，就不再召唤怪，boss除外
                        local isLastRound = pWaveInfo.nextWaveCount > pWaveInfo.totalCount
                        if isLastRound == false or pGuai:getGuaiType() == pGuai.GUAI_TYPE_BOSS then
                            pGuai:createGuais()
                        end
                    elseif pGuai:getBossId() == pGuai.DEF_BOSSID_REVENGE_KING then
                        pGuai:createGuais(DEF_GUA_ATTACKTYPE_B_BOSS)
                    end
                end
                break
            end
        end
    end

    self:getGameScene():getHudLayer():updateHud()
end

function LDNDLayerPveGameFront:lRecvChangePosition(buf)
    local tPlayerIds = buf.tPlayerIds
    local tVersions = buf.tVersions
    local tRotation = buf.tRotation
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
                local x = buf.tPosX[i] / BATTLE_DECIMAL
                local y = buf.tPosY[i] / BATTLE_DECIMAL
                local r = tRotation[i] / BATTLE_DECIMAL_2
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

                    local hp = buf.tHP[i]
                    local pretendId = buf.tPretendIds[i]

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

    local tGuaiBattleIds = buf.tGuaiBattleIds
    local pGuaiList = self:getMonsters()
    local guaiLen = pGuaiList:count()
    local pGuai = nil
    local pGuaiSprite = nil
    local pNotScaleLayer = self:getGameScene():getNotScaleLayer()

    for i = 1, #tGuaiBattleIds do
        for j = 0, guaiLen - 1 do
            pGuai = clscast(pGuaiList:objectAtIndex(j), 'DNDMonster')

            if pGuai:getPlayerId() == tGuaiBattleIds[i]
                    --and pGuai:getCtrlType() == DEF_WB_CTRL_OTHER
                    and pGuai:getCharaType() == DEF_WB_GUAI then

                local x = buf.tGuaiPosX[i] / BATTLE_DECIMAL
                local y = buf.tGuaiPoxY[i] / BATTLE_DECIMAL
                local b2v = b2Vec2(x, y)
                pGuaiSprite = clscast(pGuai, 'DNDSprite')

                pGuaiSprite:setMoverPosition(b2v)
                pGuaiSprite:setMoverPrePosition(b2v)
                pGuaiSprite:setMoverSpeed(b2Vec2(0, 0))
                _.setPosition(pGuai, ccp(x, y))

                local iHP = buf.tGuaiHP[i]
                pGuai:setHP(iHP)

                if iHP > 0 then
                    _.setVisible(pGuai, true)
                    pGuai:setIsDead(false)
                    pNotScaleLayer:pushName(pGuai)
                end
            end
        end
    end

end

-- c++网络事件
function LDNDLayerPveGameFront:lOnNetWork(pProtocolReader)
    local iSubType = pProtocolReader:getCmdSubType()
    local iMainType = pProtocolReader:getCmdMainType();
    if iMainType == MAIN_BOSSMAPBATTLE then
        if(iSubType == BOSSMAPBATTLE_Dead or iSubType == BOSSMAPBATTLE_OtherChangePosition) then
            -- c++不处理该方法，由lua协议处理
            return true
        elseif iSubType == CMD_PVE_StartRound then
            --开始计时，30秒后不结束回合，强制结束。并且修改屏幕状态机
            iStartRoundTime = os.time();
            bIsTimeout = false;
        end
    end
    return g_lglobal.tConstant.NOT_IMPL
end

function LDNDLayerPveGameFront:lRecvUpdateHP(buf)
    -- 追加伤害
    g_lglobal:getBattleGlobal():setAdditionalHurt(buf.iAdditionalHurt)
    local tVersions = buf.tVersions
    local tPlayerIds = buf.tPlayerIds

    for i = 1, #tPlayerIds do
        local playerId = tPlayerIds[i]
        local currVer = tVersions[i]

        for j = 0, self:getHeros():count() -1 do
            local pHero = clscast(self:getHeros():objectAtIndex(j), 'DNDHero')

            if playerId == pHero:getPlayerId() then
                local iHP = buf.tHP[i]
                local iPretendId = buf.tPretendIds[i]
                local needUpdate = true

                -- 比较上一次更新血量的版本号，最新的版本才更新血量
                local preVer = self.tHpVersions[playerId]
                if nil ~= preVer and currVer <= preVer then
                    needUpdate = false
                end

                -- 如果是减血，服务器的血少于客户端的血才同步，或者如果是回血，服务器的血大于客户端的血才同步
                if true == needUpdate 
                        and (iHP <= 1 or(false == buf.bIsPlusHP and iHP < pHero:getHP()) or(true == buf.bIsPlusHP and iHP > pHero:getHP())) then
                    -- 保存当前更新血量的版本号
                    self.tHpVersions[playerId] = currVer

                    if iHP > pHero:getMaxHP() then
                        iHP = pHero:getMaxHP()
                    elseif iHP < 0 then
                        iHP = 0
                    end

                    -- 当前外装ID一致
                    if iPretendId == pHero:getCurrBuildInfo().pretendId then
                        pHero:setHP(iHP)
                    end

                    -- BUILDNEWHEROINFO
                    local info = pHero:getBuildInfoByPretendId(iPretendId)
                    info.hp = iHP
                    pHero:updateBuildInfo(info)
                end
            end
        end
    end

    local pGuaiList = self:getMonsters()
    local guaiLen = pGuaiList:count()

    for i = 1, #buf.tGuaiBattleIds do
        for j = 0, guaiLen - 1 do
            local pGuai = clscast(pGuaiList:objectAtIndex(j), 'DNDMonster')

            if buf.tGuaiBattleIds[i] == pGuai:getPlayerId() and pGuai:getHP() > 0 then
                local iHP = buf.tGuaiHP[i]

                -- 如果是减血，服务器的血少于客户端的血才同步，或者如果是回血，服务器的血大于客户端的血才同步
                if (false == buf.bIsPlusHP and iHP < pGuai:getHP()) or(true == buf.bIsPlusHP and iHP > pGuai:getHP()) then
                    if iHP > pGuai:getMaxHP() then
                        iHP = pGuai:getMaxHP()
                    elseif iHP < 0 then
                        iHP = 0
                    end

                    pGuai:setHP(iHP)
                end
            end
        end
    end

    self:getGameScene():getHudLayer():updateHud()
end

function LDNDLayerPveGameFront:lUpdate()
    return function()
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

            bIsTimeout = true;
            cclog("auto pass round");
        end
    end
end

--[[
function LDNDLayerPveGameFront:lStartNewRound(pSender, pObj)
    if true == self:getIsGameOver() then return end
    local pMyHero = g_lglobal:getBattleGlobal():getMyHero()

    if nil ~= pObj then
        local pRet = clscast(pObj, 'BOSSMAPBATTLE_CanStartCurRound')
        -- 设置玩家头像顺序
        g_lglobal:getBattleGlobal():setPlayerIconPos(pRet:getPlayerIconPos())
        -- 清除当前攻击的怪
        g_lglobal:getBattleGlobal():getBeShootedGuai():clear()
        g_lglobal:getBattleGlobal():setWindLevel(pRet:getWind())
        g_lglobal:getBattleGlobal():setIsCriticalHit(pRet:getIsCriticalHit())
        g_lglobal:getBattleGlobal():setOldTeamAttackType(g_lglobal:getBattleGlobal():getCurTeamAttackType())
        g_lglobal:getBattleGlobal():setOldCharaType(g_lglobal:getBattleGlobal():getCurCharaType())
        g_lglobal:getBattleGlobal():setOldPlayerId(g_lglobal:getBattleGlobal():getCurPlayerId())
        g_lglobal:getBattleGlobal():setCurCharaType(pRet:getPlayerOrGuai())
        g_lglobal:getBattleGlobal():setCurPlayerId(pRet:getCurrentId())

        if pRet:getCurrentId() == DEF_WB_TEAMATTACK_TYPE_MELEE then
            g_lglobal:getBattleGlobal():setCurTeamAttackType(DEF_WB_TEAMATTACK_TYPE_MELEE)
        elseif pRet:getCurrentId() == DEF_WB_TEAMATTACK_TYPE_HOOK then
            g_lglobal:getBattleGlobal():setCurTeamAttackType(DEF_WB_TEAMATTACK_TYPE_HOOK)
        else
            g_lglobal:getBattleGlobal():setCurTeamAttackType(DEF_WB_TEAMATTACK_TYPE_NONE)
        end

        g_lglobal:getBattleGlobal():setIsNewRound(pRet:getIsNewRound())
        g_lglobal:getBattleGlobal():setAttackRate(pRet:getattackRate())
        g_lglobal:getBattleGlobal():setBattleRandNum(pRet:getBattleRandNum())
        g_lglobal:getBattleGlobal():setRoundTimes(pRet:getRoundTimes())
        pMyHero:setPF(pRet:getPlayerPf())
        CC_SAFE_DELETE(pRet)
    end

    local pHudLayer = self:getGameScene():getHudLayer()

    if false == pHudLayer:getIsAuto() then
        pMyHero:setCtrlType(pMyHero:getOrgCtrlType())
        pMyHero:setAiCtrlId(pMyHero:getOrgAiCtrlId())
    end

    local pCurrChara = self:getCurrentChara()
    self.iSmallRoundNum = iSmallRoundNum + 1
    local isNewRound = false
    local isTeammate = (pCurrChara and pCurrChara:getCamp() == pMyHero:getCamp())
    local isMe = pCurrChara and g_lglobal:isMe(pCurrChara:getPlayerId())

    if g_lglobal:getBattleGlobal():getIsNewRound() then
        -- 每轮清空
        self:getCurrRoundSkillIds().clear()
        self:setRoundNum(self:getRoundNum() + 1)

        local callback = function() self:lOnDelaySetRoundNum() end
        _.scheduleOnce(self, callback, 1.2)

        self.bShowRoundNum = true
        g_lglobal:getBattleGlobal():setIsNewRound(0)
        isNewRound = true
        -- 每大回合结束检测是否清除道具
        g_lglobal:getBattleGlobal():checkClearRoleProps()
        self:updatePerRound()
        -- 波数间隔更新
        g_lglobal:getBattleGlobal():m_pWavesInfo:currIntervalRount++
    end

    if(!isMe and isTeammate and !g_lglobal:getBattleGlobal():myHero:getIsDead())
    {
        pHudLayer:showOtherMovingTips(true, isTeammate)
    }

    -- 更新头像位置
    setWindLevel()
    DNDCharacter *pHero = NULL
    m_greateExplodeZoomToHero = 0

    if(g_lglobal:getBattleGlobal():getOldTeamAttackType() == DEF_WB_TEAMATTACK_TYPE_NONE)
    {
        pHero = GetOldChara()

        if(pHero and !pHero:getIsFreeze() and !pHero:getIsDead() and !pHero:getLoseNet() and (pHero:getWSLastVertigo() == 0)) pHero:SendMsgNormal()
    }

    if(m_RoundNum == 1)
    {
        for(int i = 0, len = m_guais:count() i < len i++)
        {
            DNDMonster *pGuai = (DNDMonster *)m_guais:objectAtIndex(i)

            if((pGuai:getGuaiAttackType() == DEF_GUAI_ATTACKTYPE_MELEE or pGuai:getGuaiAttackType() == DEF_GUAI_ATTACKTYPE_RANGED or pGuai:getGuaiAttackType() == DEF_GUAI_ATTACKTYPE_MELEE_RANGED)
                    and !pGuai:getIsDead() and !pGuai:getLoseNet()
                    and !pGuai:getIsFreeze()
                    and (pGuai:getWSLastVertigo() == 0)
                    and pGuai:getPlayerId() != -1)
            {
                pGuai:SendMsgNormal()
            }
        }
    }

    for(int i = 0 i < m_heros:count() i++)
    {
        DNDHero *pHero = (DNDHero *)m_heros:objectAtIndex(i)
        pHero:PropertyRoundClear()

        if(isNewRound)
        {
            pHero:recoverBulletInfo()
            -- 一开始如果有翅膀（光环）技能，显示相关特效
            -- if(g_lglobal:getBattleGlobal():getRoundTimes() == 0)
            {
                showWingSpecialEffect(pHero)
            }
        }
    }

    for(int i = 0, len = m_guais:count() i < len i++)
    {
        DNDMonster *pGuai = (DNDMonster *)m_guais:objectAtIndex(i)

        if(pGuai:getPlayerId() != -1 and !pGuai:getIsDead() and !pGuai:getLoseNet())
        {
            if(isNewRound)
            {
                pGuai:setBornRound(pGuai:getBornRound() + 1)
                pGuai:PropertyRoundClear()
                pGuai:updateWeaponSkillPerRound()
                pGuai:setIsCurrBuilding(false)
            }
        }
    }

    g_lglobal:getBattleGlobal():m_beShootedGuai.clear()
    g_lglobal:getBattleGlobal():m_beShootedCharaCamp.clear()

    if(pCurrChara and g_lglobal:getBattleGlobal():getCurTeamAttackType() == DEF_WB_TEAMATTACK_TYPE_NONE)
    {
        if(pCurrChara:getCharaType() == DEF_WB_GUAI)
        {
            DNDMonster *pGuai = (DNDMonster *)pCurrChara
            pGuai:setIsFollowAction(false)
            pGuai:Startmelee()
            -- 获取同类型的怪，一起行动
            CCArray* pGuais = getGuais()
            CCObject* pObject = NULL
            CCARRAY_FOREACH(pGuais, pObject)
            {
                DNDMonster* pMonster = (DNDMonster*)pObject

                if(pMonster:getPlayerId() != pGuai:getPlayerId() and
                        pMonster:getGuaiIdInDB() == pGuai:getGuaiIdInDB() and
                        !pMonster:getIsDead() and
                        !pMonster:getLoseNet())
                {
                    pMonster:setIsFollowAction(true)
                    pMonster:Startmelee()

                    if(pMonster:getIsFreeze())
                    {
                        pMonster:setFreezeLastRound(pMonster:getFreezeLastRound() - 1)

                        if(pMonster:getFreezeLastRound() < 0)
                        {
                            pMonster:setFreezeLastRound(0)
                            pMonster:SendMsgNormal()
                            pMonster:setIsFreeze(false)

                            if(pMonster:getSpecialFrontEffect())pMonster:getSpecialFrontEffect():setVisible(false)
                        }
                    }
                }
            }
        }

        pCurrChara:setIsCriticalHit(false)
        g_lglobal:getBattleGlobal():setIsCriticalHit(false)

        if(pCurrChara:getCtrlType() != DEF_WB_CTRL_SELF or pCurrChara:getCharaType() == DEF_WB_GUAI)
        {
            pHudLayer:closeBar()
            -- 显示血条
            pHudLayer:showBloodUI(true)
        }

        if(pCurrChara:getIsFreeze())
        {
            pCurrChara:setFreezeLastRound(pCurrChara:getFreezeLastRound() - 1)

            if(pCurrChara:getFreezeLastRound() < 0)
            {
                pCurrChara:setFreezeLastRound(0)
                pCurrChara:SendMsgNormal()
                pCurrChara:setIsFreeze(false)

                if(pCurrChara:getSpecialFrontEffect())pCurrChara:getSpecialFrontEffect():setVisible(false)
            }
        }

        -- 一个大回合更新数据
        if(isNewRound)
        {
            for(int i = 0 i < m_heros:count() i++)
            {
                DNDHero *pHero = (DNDHero *)m_heros:objectAtIndex(i)

                if(g_lglobal:getBattleGlobal():canBeAttack(pHero)) pHero:updateWeaponSkillPerRound()
            }

            -- 每轮更新炮弹
            updateBulletPerBigRound()
        }

        m_showisyourturn = true
        m_isShootingNow = false

        if(m_currentEvent) endCurrentEvent()

        if(pCurrChara:getIsHide())
        {
            if(pCurrChara:getCamp() == g_lglobal:getBattleGlobal():myHero:getCamp())
            {
                DNDBattleEvent *lpEvent = new DNDBattleEvent(EVENT_SCR_ZOOM_TO_HERO, 0)
                SendEventToQueue(lpEvent)
            }
            else
            {
                DNDBattleEvent *lpEvent = new DNDBattleEvent(EVENT_SCR_NORMAL, 0)
                SendEventToQueue(lpEvent)
            }
        }
        else
        {
            if(pCurrChara:getBossId() > 0)
            {
                SendEventToQueue(new DNDBattleEvent(EVENT_SCR_ZOOM_TO_BOSS, 0))
            }
            else if(pCurrChara:getCharaType() == DEF_WB_GUAI)
            {
                SendEventToQueue(new DNDBattleEvent(EVENT_SCR_NORMAL, 0))
                -- m_screan_status = E_SCR_NONE
            }
            else if(pCurrChara:getBossId() == -1)
            {
                SendEventToQueue(new DNDBattleEvent(EVENT_SCR_ZOOM_TO_HERO, 0))
            }
        }

        if(m_showisyourturn)
        {
            if(isMe) pHudLayer:showOtherMovingTips(false, false)

            if(pCurrChara:getCtrlType() == DEF_WB_CTRL_SELF and pCurrChara:getIsDead() == false
                    and pCurrChara:getCharaType() == DEF_WB_PLAYER)
            {
                pHudLayer:setShowIsYourTurn(true)

                if(m_RoundNum > 1)
                {
                    -- 播放轮到你动画
                    CCDelayTime* pDelayTime = CCDelayTime::create(0.5f)
                    CCCallFunc* pCallFunc = CCCallFunc::create(pHudLayer, callfunc_selector(DNDHud::yourTurnAni))
                    CCSequence* pSeq = CCSequence::create(pDelayTime, pCallFunc, NULL)
                    runAction(pSeq)
                    -- lpGLayer:yourTurnAni()
                }

                pCurrChara:setFlyLockLastRound(pCurrChara:getFlyLockLastRound() - 1)
                -- 第二回开始才是玩家攻击
                -- if(m_RoundNum > 1)
                -- {
                -- 显示教学
                -- showTeachShootBulletFinger()
                -- lpGLayer:teachConversation()
                -- }

                if(pCurrChara:getFlyLockLastRound() < 0)
                {
                    pCurrChara:setFlyLockLastRound(0)
                }

                pCurrChara:showCcbiEffect(((DNDHero*)pCurrChara):getRoleInfo():effNormal)

                -- 检测宠物技能
                if(g_lglobal:m_pGameFrontLayer:getRoundNum() == 1)
                {
                    pCurrChara:checkPetSkillTouchOff()
                }
            }
        }
    }
    else if(g_lglobal:getBattleGlobal():getCurTeamAttackType() == DEF_WB_TEAMATTACK_TYPE_HOOK)
    {
        if(m_currentEvent) endCurrentEvent()

        /* DNDBattleEvent *lpEvent = new DNDBattleEvent(EVENT_SCR_ZOOM_TO_HOOK, 0)
        SendEventToQueue(lpEvent)*/
        SendEventToQueue(new DNDBattleEvent(EVENT_SCR_NORMAL, 0))
    }
    else
    {
        endCurrentEvent()
        SendEventToQueue(new DNDBattleEvent(EVENT_SCR_ZOOM_TO_MELEE, 0))

        for(int i = 0, len = m_guais:count() i < len i++)
        {
            DNDMonster *lpChara = (DNDMonster *)m_guais:objectAtIndex(i)

            if(lpChara:getPlayerId() != -1 and lpChara:getGuaiAttackType() == DEF_GUAI_ATTACKTYPE_MELEE
                    and lpChara:getCtrlType() == DEF_WB_CTRL_AI)
            {
                lpChara:Startmelee()
            }
        }
    }

    if true == self.bShowRoundNum then
        pHudLayer:setShowNewRound(true)
        DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_ROUND)
        self.bShowRoundNum = false
    end

    int index = self.iSmallRoundNum % g_lglobal:getBattleGlobal():getBattleRandNum().size()

    if(index >= g_lglobal:getBattleGlobal():getBattleRandNum().size()) index = 0

    g_lglobal:getBattleGlobal():setBattleRandNumIndex(index)

    if(30 > rand() % 100) say()
end
--]]
--[[
function LDNDLayerPveGameFront:lOnPveGameOver()
    if true == self:getIsUsingBigSkill() or true == self:getIsShowJiesuanPanel() then return end
    
    --SendEventToQueue(new DNDBattleEvent(EVENT_SCR_ZOOM_OUT, 0)); //注掉是为了：镜头跟随怪播放慢动作
    --SoundManager::sharedEngine()->stopAllEffects();

    if g_lglobal:lGetBattleGlobal():getBossSettlement():getWinCamp() == g_lglobal:lGetBattleGlobal():getMyHero():getCamp() then
        self:lGetHudLayer():gameOverConversation(true)
    else
        self:lGetHudLayer():gameOverConversation(false)
        self:say()
    end

    self:lGetNotScaleLayer():setGameOver(true)
    self:setIsShowJiesuanPanel(true)
    self:setIsGameOver(true)
end
--]]
function LDNDLayerPveGameFront:lOnDelaySetRoundNum()
    local isAllGuaiDeath = self:lAllGuaiIsDeath()
    if false == self:getIsGameOver() and
        true == isAllGuaiDeath and
        true == g_lglobal:getBattleGlobal():lIsGuildRobBattle() then

        local pHudLayer = self:getGameScene():getHudLayer()
        if false == pHudLayer:getIsAuto() then pHudLayer:enableChangeHeroIcon(true) end
    end

    return g_lglobal.tConstant.NOT_IMPL
end

function LDNDLayerPveGameFront:lAICtrlForPlayer()
    local pCurrHero = self:GetCurrentHero()
    local pBattleGlobal = g_lglobal:getBattleGlobal()

    if self.iAIStatus == DEF_AI_NONE then
        if self.iStattime > 0 then
            self.iStattime = self.iStattime - self.iDt
        else
            local isMe = g_lglobal:lIsMe(pCurrHero.iPlayerId)
            if true == isMe and true == self:getGameScene():getHudLayer().isWaitNet then
                self.iStattime = 1
                return
            end

            -- 如果在新手教学固定使用技能
            if g_lglobal:getNewTeachStep() < DNDGlobal.DEF_NEWTEACH_GUIDE_PVE_ADVENTURE then
                if g_lglobal:getNewTeachStep() == DNDGlobal.DEF_NEWTEACH_GUIDE_SHOOT then
                    -- 第一次普通攻击
                    self.iAIStatus = DEF_AI_SHOOT
                else
                    -- 后面两次技能组合
                    self.iAIStatus = DEF_AI_SKILL
                    self.iUseItemStep = 0
                end
            else
                self:lAICtrlNone(false)
            end
        end
        -- if self.iStattime > 0 then

    elseif self.iAIStatus == DEF_AI_MOVE_LEFT or self.iAIStatus == DEF_AI_MOVE_RIGHT then
        self:lAICtrlMove(false)

        -- 使用技能
    elseif self.iAIStatus == DEF_AI_SKILL then
        local isShowNoSkill = false;
        if pCurrHero.lIsShowEffectBySkillType ~= nil then
            isShowNoSkill = pCurrHero:lIsShowEffectBySkillType(LDNDWeaponSkill.E_WEAPONSKILL_TYPE_THUNDER_AND_NO_SKILL);
        end

        if pCurrHero:getWSLastSeal() > 0 or true == isShowNoSkill then
            self.iAIStatus = DEF_AI_SHOOT
            return
        end

        if self.iUseItemStep == 0 then
            local planLen = #pCurrHero.tAttackPlan
            self.iRandUseItemPlan = math.random(0, 100) % planLen
            self.iUseItemTime = .5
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
                if self.itemIndex >= 4 then
                    self.iAIStatus = DEF_AI_BIGSKILL
                    return
                end

                local skillId = -1
                local isUseNextSkill = true
                local isMe = false
                local pItemSkill = nil

                -- 如果在新手关卡固定技能使用
                if g_lglobal:getNewTeachStep() < DNDGlobal.DEF_NEWTEACH_GUIDE_PVE_ADVENTURE then
                    -- 加满体力
                    pCurrHero:setPF(100)

                    if g_lglobal:getNewTeachStep() == DNDGlobal.DEF_NEWTEACH_GUIDE_SKILL then
                        -- 第一轮使用技能
                        if self.itemIndex == 0 then
                            -- 使用技能第一次
                            if pCurrHero:getJobType() == DEF_JOB_1 then
                                -- 剑
                                skillId = 300
                            else
                                -- 抢
                                skillId = 300
                            end

                            -- 有外装的使用一次外装技能
                            local heroBuildInfo = pCurrHero:getCurrBuildInfo()

                            if true == heroBuildInfo.isWearPretend then
                                skillId = g_lglobal:lGetConfig('newTeachSkinSkillId')
                            end
                        else
                            -- 使用技能第二次
                            if pCurrHero:getJobType() == DEF_JOB_1 then
                                -- 剑
                                skillId = 660
                            else
                                -- 抢
                                skillId = 480
                            end

                            self.itemIndex = 4
                        end
                    else
                        -- 第一轮后
                        if self.itemIndex == 0 then
                            -- 使用技能第一次
                            if pCurrHero:getJobType() == DEF_JOB_1 then
                                -- 剑
                                skillId = 420
                            else
                                -- 抢
                                skillId = 420
                            end
                        else
                            -- 使用技能第二次
                            if pCurrHero:getJobType() == DEF_JOB_1 then
                                -- 剑
                                skillId = 660
                            else
                                -- 抢
                                skillId = 480
                            end

                            self.itemIndex = 4
                        end
                    end

                else
                    -- 自动战斗时，每回合只自动使用一个技能
                    isUseNextSkill = false
                    skillId = pCurrHero.tAttackPlan[self.iRandUseItemPlan][self.itemIndex]
                    pItemSkill = pBattleGlobal:getItemSkillWithId(skillId)
                    isMe = g_lglobal:lIsMe(pCurrHero:getPlayerId())

                    -- 如果是我自己在托管，需要检测能量是否足够
                    if true == isMe and(nil == pItemSkill or pCurrHero:getPF() < pItemSkill:getConsumePower()) then
                        skillId = -1
                    end
                end

                if skillId == -1 then
                    self.iAIStatus = DEF_AI_SHOOT
                    return
                end

                if nil == pItemSkill then
                    pItemSkill = pBattleGlobal:getItemSkillWithId(skillId)
                end

                if true == isMe then
                    pCurrHero:setPF(pCurrHero:getPF() - pItemSkill:getConsumePower())
                end

                self:SendMsgUseSkill(pCurrHero:getCharaType(), pCurrHero:getPlayerId(), skillId)

                local itemids = LShortVector.new()
                local isPretendSkills = LByteVector.new()
                itemids:push_back(skillId)
                isPretendSkills:push_back(0)
                self:sendProtocalSkillEquip(itemids, isPretendSkills, true, pCurrHero, 0)
                itemids:delete()
                isPretendSkills:delete()

                self.iUseItemTime = 1.0
                self.itemIndex = self.itemIndex + 1

                if false == isUseNextSkill then
                    self.iUseItemStep = 2
                end
            end
            -- self.iUseItemTime < 0

        elseif self.iUseItemStep == 2 then
            self.iUseItemTime = self.iUseItemTime - self.iDt

            if self.iUseItemTime <= .0 then
                self.iAIStatus = DEF_AI_SHOOT
            end
        end

    elseif self.iAIStatus == DEF_AI_BIGSKILL then
        self:lAICtrlBigSkill(false)

    elseif self.iAIStatus == DEF_AI_FLY then
        self:lAICtrlFly(false)

        -- 发动攻击
    elseif self.iAIStatus == DEF_AI_SHOOT then
        self:lAICtrlForShoot(pCurrHero)
        self.iAIStatus = DEF_AI_NONE
        self.iStattime = math.random(0, 2)
    end
end

function LDNDLayerPveGameFront:lAICtrlForShoot(pCurrHero)
    self:lOnAiShoot(pCurrHero, false)
end

-- 是否所有怪物都已死亡
function LDNDLayerPveGameFront:lAllGuaiIsDeath(pExceptGuai, isExceptGod)
    if bIsTimeout == true then
        return false;
    end
    if nil == isExceptGod then isExceptGod = false end

    local guaiCount = 0
    local deathCount = 0
    local pBattleGlobal = g_lglobal:lGetBattleGlobal()
    local myHeroCamp = pBattleGlobal:getMyHero():getCamp()
    local pGuai = nil
    local guaiList = pBattleGlobal:getGuaiList()

    for i = 0, guaiList:count() - 1 do
        while true do
            pGuai = clscast(guaiList:objectAtIndex(i), 'DNDMonster')

            if myHeroCamp ~= pGuai:getCamp() and pGuai:lIsBattleMonster() then
                if pGuai == pExceptGuai or (true == isExceptGod and pGuai:getGuaiType() == LDNDMonster.GUAI_TYPE_GOD) then 
                    break 
                end

                guaiCount = guaiCount + 1

                if (true == pGuai:hasTool(LDNDMonster.TOOL_GEN_SUMMON_GUAI) and true == pGuai:getIsCouldBuildGuai()) 
                        or pGuai:lGetIconName() == DND_ANI_BOSS_REVENGE_KING then

                    if (pGuai:getHP() <= 0 or true == pGuai:getIsDead()) and true == pGuai:getIsSucceedSummonGuai() then
                        deathCount = deathCount + 1
                    end
                elseif pGuai:getHP() <= 0 or true == pGuai:getIsDead() then
                    deathCount = deathCount + 1
                end
            end

            break --跳出while
        end --while
    end

    local isAllDeath = (nil ~= pExceptGuai or guaiCount > 0) and deathCount >= guaiCount
    return isAllDeath
end

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_PVE_GAMEFRONT] = LDNDLayerPveGameFront
-- endregion
