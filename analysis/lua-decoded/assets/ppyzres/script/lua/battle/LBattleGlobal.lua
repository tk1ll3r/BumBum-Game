-- region LBattleGlobal.lua
-- Author : sheng
-- Date   : 2015/9/1
-- 战斗类

LBattleGlobal = class("LBattleGlobal", function()
    return DNDBattleGlobal:create()
end )

local m = LBattleGlobal

-- 当前战斗的地图信息
m.pRealMapInfo = nil
-- 是否 正在发送数据
m.isBattleHuerData = false
-- 是否 正在发送数据
m.isBossBattleHuerData = false
-- 存储战斗数据 BATTLEHUERDATA
m.tBattleHuerData = { }
-- 存储战斗数据 BOSSMAPBATTLEHURT
m.tBossBattleHuerData = { }

m.battleRandNumIndex = 0
m.tBattleRandNum = { }
-- 英雄隐藏时最新的发射点的位置
m.tHideShootPos = { }
-- 战斗元素
m.tElementsInfo = { }
m.tBattleElements = { }

-- 聊天表情
m.pBattleChat = nil;
m.isTimeScale = false
m.isRestPlyaerLevel = false

m.iBattleModeType = 0
m.bStartBattle = false;
m.tHeros = { };
m.tMonsters = { };

function LBattleGlobal:lGetMonsters()
    if table.maxn(self.tMonsters) == 0 then
        -- 初始化monster列表
        local pMonsterList = self:getGuaiList();
        local heroCount = pMonsterList:count() -1;
        for i = 0, heroCount do
            local pMonster = clscast(pMonsterList:objectAtIndex(i), 'DNDMonster');

            if pMonster.lGetPlayerId == nil then
                pMonster.lGetPlayerId = function()
                    if pMonster.iPlayerId == nil or pMonster.iPlayerId == 0 then
                        pMonster.iPlayerId = pMonster:getPlayerId();
                    end
                    return pMonster.iPlayerId;
                end
            end
            local iPlayerId = pMonster:lGetPlayerId();
            self.tMonsters[iPlayerId] = pMonster;
        end
    end
    return self.tMonsters;
end

function LBattleGlobal:lGetMonsterById(iPlayerId)
    local tMonsters = self:lGetMonsters();
    local bFindNil = false;
    local ret = nil;
    local pMonster = tMonsters[iPlayerId];

    if pMonster ~= nil and pMonster.lGetPlayerId ~= nil then
        ret = pMonster;
    else
        bFindNil = true;
    end

    if true == bFindNil then
        self.tMonsters = { };
    end

    return ret;
end

function LBattleGlobal:lGetHeros()
    if table.maxn(self.tHeros) == 0 then
        -- 初始化英雄列表
        local pHeroList = self:getHeroList();
        local heroCount = pHeroList:count() -1;
        for i = 0, heroCount do
            local pHero = clscast(pHeroList:objectAtIndex(i), 'DNDHero');

            if pHero.lGetPlayerId == nil then
                pHero.lGetPlayerId = function()
                    if pHero.iPlayerId == nil or pHero.iPlayerId == 0 then
                        pHero.iPlayerId = pHero:getPlayerId();
                    end
                    return pHero.iPlayerId;
                end
            end
            local iPlayerId = pHero:lGetPlayerId();
            self.tHeros[iPlayerId] = pHero;
        end
    end
    return self.tHeros;
end

function LBattleGlobal:lGetHeroById(iPlayerId)
    local tHeros = self:lGetHeros();
    local bFindNil = false;
    local ret = nil;
    local pHero = tHeros[iPlayerId];
    if pHero ~= nil and pHero.lGetPlayerId ~= nil then
        ret = pHero;
    else
        bFindNil = true;
    end
    if true == bFindNil then
        self.tHeros = { };
    end
    return ret;
end

function LBattleGlobal:lEnd()
    self.tHideShootPos = { }
    self.tElementsInfo = { }
    self.tBattleElements = { }

    if self.pBattleChat ~= nil then
        self.pBattleChat:lRelease();
        CC_SAFE_RELEASE(clscast(self.pBattleChat, 'CCNode'));
    end

    self.pBattleChat = nil;
    self.isRestPlyaerLevel = false

    if self:lGetHudLayer() then
        local pPaoPaoAry = self.pHudLayer:getPaoPaoAry();
        if pPaoPaoAry then
            local count = pPaoPaoAry:count() -1;
            for i = 0, count do
                local pPao = clscast(pPaoPaoAry:objectAtIndex(i), 'DNDMsgPaoPao');
                pPao = clscast(pPao, 'Layout');
                pPao:removeAllChildren();
                pPao:removeFromParent();
            end
            pPaoPaoAry:removeAllObjects();
        end
        self.pHudLayer:setPaoPaoAry(nil);
    end

    --  local mapInfo = g_lglobal:getBattleGlobal():getCurrMapInfo()
    --  if mapInfo then
    --      CC_SAFE_DELETE(mapInfo)
    --      g_lglobal:getBattleGlobal():setCurrMapInfo(nil)
    --  end

    self.iBattleModeType = 0
    g_lglobal.iRealMapId = 0
    self.pRealMapInfo = nil
    self.pGameLayer = nil
    self.pHudLayer = nil
    -- 清除伤害发送协议
    self.bStartBattle = false;
    self.isBossBattleHuerData = false
    self.isBattleHuerData = false
    self.tHeros = { };
    self.tMonsters = { };
    collectgarbage("collect");
end

function LBattleGlobal:lStartBattle()
    self.bStartBattle = true;
end

--[[
function LBattleGlobal:lPreloadEffect()
end
--]]

--[[
function LBattleGlobal:lBuildHero(pReg, playerIndex)
    if playerIndex >= pReg:getPlayerCount() then return end

    local pHero = nil
    -- vector<BUILDNEWHEROINFO>
    local vInfo = vector_BUILDNEWHEROINFO_:new()
    local pretendNum = pReg:getPretendNum()[playerIndex]

    -- 创建英雄外装信息
    for i = 0, pretendNum - 1 do
        local info = self:getBuildHeroInfo(pReg, playerIndex, i)
        vInfo:push_back(info)
    end

    pHero = LDNDHero:lBuildHeroMult(vInfo)
    self:initHero(pHero, pReg, playerIndex)

    if pHero:getPlayerId() == g_lglobal:getAccount():getPlayer():getPlayerId() then
        local myHero = self:getMyHero()
        myHero = hero
    end

    self:getHeroList():addObject(clscast(pHero))

--    vInfo:remove()
end
--]]

--[[
function LBattleGlobal:lBuildHeroInPVE(pReg, playerIndex)
    local phero
    local info = self:getPveBuildHeroInfo(pReg, playerIndex)

    if info.accessories:size() == 0 then return end

    phero = DNDHero:BuildHero(info)
    initHero(phero, lpReg, playerIndex)

    if(phero->getPlayerId() == g_lglobal->m_account.m_pPlayer->getPlayerId())
    {
        myHero = phero
    }

    heros->addObject(phero)
end

function LBattleGlobal:lGetHero(pReg, playerIndex)
    local info = self:getPveBuildHeroInfo(pReg, playerIndex)
    return DNDHero:BuildHero(info)
end
--]]

function LBattleGlobal:lGetGuai(aniName)
    local pGuai = nil
    local isClosePhysicalCheck = false
    local centerX = 0
    local centerY = 0
    local radiusFix = 0
    local bulletRadiusFix = 0

    -- BOSS - 火怪
    if aniName == DND_ANI_BOSS_FIRE_MONSTER or aniName == DND_ANI_B002c then
        pGuai = LDNDBossFireMonster:lCreate(aniName)
        centerY = 0.3
        radiusFix = 0.32
        isClosePhysicalCheck = true

        -- BOSS
    elseif aniName == DND_ANI_BOSS_B001a or aniName == DND_ANI_B012a then
        pGuai = LDNDBossMogu:lCreate(aniName)
        centerY = 0.3
        radiusFix = 0.38

        -- BOSS - 冰火怪
    elseif aniName == DND_ANI_BOSS_ICE_FIRE or aniName == DND_ANI_B004b then
        pGuai = LDNDBossIceFire:lCreate(aniName)
        centerX = 0.15
        centerY = 0.35
        radiusFix = 0.35
        isClosePhysicalCheck = true

        -- BOSS - 领主
    elseif aniName == DND_ANI_BOSS_LORDS or aniName == DND_ANI_B002b then
        pGuai = LDNDBossLords:lCreate(aniName)
        centerY = 0.5
        radiusFix = 0.35
        bulletRadiusFix = 0.35
        isClosePhysicalCheck = true

        -- BOSS - 大章鱼
    elseif aniName == DND_ANI_BOSS_OCTOPUS then
        pGuai = LDNDBossOctopus:lCreate(aniName)
        centerX = 0.15
        centerY = 0.3
        radiusFix = 0.36

        -- BOSS - 骨龙
    elseif aniName == DND_ANI_BOSS_BONE_DRAGON then
        pGuai = LDNDBossBoneDragon:lCreate(aniName)
        centerX = -0.08
        centerY = 0.32
        radiusFix = 0.25
        isClosePhysicalCheck = true

        -- BOSS - 博士
    elseif aniName == DND_ANI_BOSS_DOCTOR then
        pGuai = LDNDBossDoctor:lCreate(aniName)
        centerY = 0.32
        radiusFix = 0.45
        isClosePhysicalCheck = true

        -- BOSS - 复仇的帝王
    elseif aniName == DND_ANI_BOSS_REVENGE_KING then
        pGuai = LDNDBossRevengeKing:lCreate(aniName)
        centerX = 0.1
        centerY = 0.4
        radiusFix = 0.4

        -- BOSS - 变身的帝王
    elseif aniName == DND_ANI_BOSS_TURNED_KING then
        pGuai = LDNDBossTurnedKing:lCreate(aniName)
        centerX = 0.1
        centerY = 0.5
        radiusFix = 0.32
        isClosePhysicalCheck = true

        -- BOSS - 机械龙
    elseif aniName == DND_ANI_BOSS_MECHANICAL_DRAGON or aniName == DND_ANI_B007b then
        pGuai = LDNDBossMechanicalDragon:lCreate(aniName)
        centerX = -0.08
        centerY = 0.32
        radiusFix = 0.32

        -- BOSS - 冰妖王(冰女)
    elseif aniName == DND_ANI_B011b then
        pGuai = LDNDBossIceKing:lCreate(aniName)
        centerX = 0.15
        centerY = 0.42
        radiusFix = 0.38
        bulletRadiusFix = 0.28
        isClosePhysicalCheck = true

        -- BOSS - 鱼妖
    elseif aniName == DND_ANI_B015 then
        pGuai = LDNDBossSeaMonster:lCreate(aniName)
        centerX = 0.05
        centerY = 0.42
        radiusFix = 0.45
        isClosePhysicalCheck = true

        -- BOSS - 列车长
    elseif aniName == DND_ANI_B009a then
        pGuai = LDNDBossTrainConductor:lCreate(aniName)
        centerX = 0.15
        centerY = 0.42
        radiusFix = 0.38
        bulletRadiusFix = 0.28
        isClosePhysicalCheck = true

        -- BOSS - 娜迦女王
    elseif aniName == DND_ANI_B016 then
        pGuai = LDNDBossNagaQueen:lCreate(aniName)
        centerX = 0.0
        centerY = 0.35
        radiusFix = 0.32
        bulletRadiusFix = 0.32

        -- BOSS - 娜迦女王2
    elseif aniName == DND_ANI_B016b then
        pGuai = LDNDBossB016b:lCreate(aniName)
        centerX = 0.0
        centerY = 0.35
        radiusFix = 0.32
        bulletRadiusFix = 0.32

        -- BOSS - 圣诞老人
    elseif aniName == DND_ANI_B017 or aniName == DND_ANI_B018 then
        pGuai = LDNDBossSantaClaus:lCreate(aniName)
        centerX = 0.1
        centerY = 0.35
        radiusFix = 0.35
        bulletRadiusFix = 0.35

        -- BOSS - 鲨鱼怪
    elseif aniName == DND_ANI_B020 then
        pGuai = LDNDBossB020:lCreate(aniName)
        centerX = 0.1
        centerY = 0.35
        radiusFix = 0.35
        bulletRadiusFix = 0.35

        -- BOSS - 蝎子王
    elseif aniName == DND_ANI_B021 then
        pGuai = LDNDBossB021:lCreate(aniName)
        centerX = 0.1
        centerY = 0.35
        radiusFix = 0.35
        bulletRadiusFix = 0.35

        -- BOSS - 水晶龙
    elseif aniName == DND_ANI_B022 then
        pGuai = LDNDBossB022:lCreate(aniName)
        centerX = 0.1
        centerY = 0.35
        radiusFix = 0.35
        bulletRadiusFix = 0.35
        isClosePhysicalCheck = true

        -- BOSS - 红龙王
    elseif aniName == DND_ANI_B023 then
        pGuai = LDNDBossB023:lCreate(aniName)
        centerX = 0.1
        centerY = 0.35
        radiusFix = 0.35
        bulletRadiusFix = 0.35

        -- NPC
    elseif aniName == DND_ANI_ACTRESS or aniName == DND_ANI_B013a
        or aniName == DND_ANI_B013b or aniName == DND_ANI_NPC_001
        or aniName == DND_ANI_NPC_002 or aniName == DND_ANI_NPC_008
        or aniName == DND_ANI_NPC_004 then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.3
        radiusFix = 0.4

    elseif aniName == DND_ANI_C1_G003 or aniName == DND_ANI_G003b then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.33
        radiusFix = 0.46

    elseif aniName == DND_ANI_C1_G004 or aniName == DND_ANI_G004b then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.3
        radiusFix = 0.43

    elseif aniName == DND_ANI_C1_G001 or aniName == DND_ANI_G001b
        or aniName == DND_ANI_G062 or aniName == DND_ANI_G065 then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.25
        radiusFix = 0.35


    elseif aniName == DND_ANI_C1_G002 or aniName == DND_ANI_G002b then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.25
        radiusFix = 0.4

        -- 野猪、钢猪、猎狗、小石头人
    elseif aniName == DND_ANI_C1_G005 or aniName == DND_ANI_G005b
        or aniName == DND_ANI_C1_G006
        or aniName == DND_ANI_C2_G005 or aniName == DND_ANI_G016b
        or aniName == DND_ANI_C3_G006 or aniName == DND_ANI_G008d then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.27
        radiusFix = 0.44

    elseif aniName == DND_ANI_C2_G001 or aniName == DND_ANI_C2_G002 then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.2
        radiusFix = 0.32

    elseif aniName == DND_ANI_C2_G003 or aniName == DND_ANI_G017b then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.33
        radiusFix = 0.3

    elseif aniName == DND_ANI_C2_G004 or aniName == DND_ANI_G018b then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.35
        radiusFix = 0.35

    elseif aniName == DND_ANI_HOOK_SOLDIER_CAMP or aniName == DND_ANI_J003 then
        pGuai = LDNDMonster:lCreate(aniName)
        centerX = -0.1
        centerY = 0.35
        radiusFix = 0.35

        -- 罐
    elseif aniName == DND_ANI_HOOK_JAR then
        pGuai = LDNDMonster:lCreate(aniName)
        centerX = -0.1
        centerY = 0.1
        radiusFix = 0.3

    elseif aniName == DND_ANI_C2_J003 then
        pGuai = LDNDMonster:lCreate(aniName)

        -- 吞灵者
    elseif aniName == DND_ANI_C5_G002 or aniName == DND_ANI_G021b then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.2
        radiusFix = 0.45
        isClosePhysicalCheck = true

        -- 女鬼
    elseif aniName == DND_ANI_C5_G003 or aniName == DND_ANI_G022b then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.2
        radiusFix = 0.4
        isClosePhysicalCheck = true

        -- 黑暗大主教
    elseif aniName == DND_ANI_G027c then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.3
        radiusFix = 0.45

        -- 小飞龙、会飞的石头
    elseif aniName == DND_ANI_C3_G003 or aniName == DND_ANI_C2_J004
        or aniName == DND_ANI_G009b or aniName == DND_ANI_G009c
        or aniName == DND_ANI_F2_G002 or aniName == DND_ANI_G030b then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.2
        radiusFix = 0.5
        isClosePhysicalCheck = true

    elseif aniName == DND_ANI_G030c then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = -0.3
        radiusFix = 0.5
        isClosePhysicalCheck = true

        -- 机械龙维修站
    elseif aniName == DND_ANI_J002 then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.2
        radiusFix = 0.3
        -- pGuai:setScale(2.0f)
        isClosePhysicalCheck = true

    elseif aniName == DND_ANI_C6_G001 or aniName == DND_ANI_G023b
        or aniName == DND_ANI_C6_G002 or aniName == DND_ANI_G024b
        or aniName == DND_ANI_C6_G003 or aniName == DND_ANI_G025b
        or aniName == DND_ANI_C6_G004 or aniName == DND_ANI_G026b then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.27
        radiusFix = 0.43

    elseif aniName == DND_ANI_HOOK_MOVE_STAGE then
        pGuai = LDNDMonster:lCreate(aniName)

        -- 爆炸桶
    elseif aniName == DND_ANI_J001a
        or aniName == DND_ANI_J001b
        or aniName == DND_ANI_J001c
        or aniName == DND_ANI_J001d
        or aniName == DND_ANI_J001e then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 1
        radiusFix = 3.3

    elseif aniName == DND_ANT_RED_FRUIT then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.1
        radiusFix = 0.2
        isClosePhysicalCheck = true

    elseif aniName == DND_ANI_BLACK_FRUIT or aniName == DND_ANI_YELLOW_FRUIT then
        pGuai = LDNDMonster:lCreate(aniName)
        centerX = 0.01
        centerY = 0.04
        radiusFix = 0.18
        isClosePhysicalCheck = true

    elseif aniName == DND_ANI_TENT then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.35
        radiusFix = 0.4

    elseif aniName == DND_ANI_FIRE then
        pGuai = LDNDMonster:lCreate(aniName)

    elseif aniName == DND_ANI_BLACK_HOLE then
        pGuai = LDNDMonster:lCreate(aniName)

    elseif aniName == DND_ANI_GOLEM or aniName == DND_ANI_G008c then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.3
        radiusFix = 0.4

    elseif aniName == DND_ANI_PUPPETEERS or aniName == DND_ANI_G007d
        or aniName == DND_ANI_C3_G004 or aniName == DND_ANI_C3_G005 or aniName == DND_ANI_G007e then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.23
        radiusFix = 0.52
        isClosePhysicalCheck = true

    elseif aniName == DND_ANI_AIRSHIP then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.32
        radiusFix = 0.6
        isClosePhysicalCheck = true

    elseif aniName == DND_ANI_JIANG_SHI then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.25
        radiusFix = 0.5

    elseif aniName == DND_ANI_ZHU_JIAO or aniName == DND_ANI_DA_ZHU_JIAO or aniName == 'nvzhu_change' or aniName == 'nvzhu_qingren' then
        pGuai = LDNDMonster:lCreate(aniName)
        centerX = 0.1
        centerY = 0.2
        radiusFix = 0.4

    elseif aniName == DND_ANI_C4_G004 or aniName == DND_ANI_G046 then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.23
        radiusFix = 0.5
        isClosePhysicalCheck = true

    elseif aniName == DND_ANI_C4_G005 then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.38
        radiusFix = 0.45

    elseif aniName == DND_ANI_C4_G008 or aniName == DND_ANI_G042 then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.35
        radiusFix = 0.32

    elseif aniName == DND_ANI_C4_G007 or aniName == DND_ANI_G045 then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.32
        radiusFix = 0.5

    elseif aniName == DND_ANI_C4_G006 or aniName == DND_ANI_G051 then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.35
        radiusFix = 0.4
        isClosePhysicalCheck = true

    elseif aniName == DND_ANI_KU_LOU then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.25
        radiusFix = 0.35

    elseif aniName == DND_ANI_ROBOT or aniName == DND_ANI_SKELETON or aniName == DND_ANI_HEAVEN_GUN then
        pGuai = LDNDMonster:lCreate(aniName)

        -- 副本1(怪物与机关)
    elseif aniName == DND_ANI_F1_G001 or aniName == DND_ANI_F1_G002 or aniName == DND_ANI_F1_J001 or aniName == DND_ANI_G020b then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.35
        radiusFix = 0.35

        -- 副本2(怪物与机关)
    elseif aniName == DND_ANI_F2_G001 or aniName == DND_ANI_G029b then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.35
        radiusFix = 0.35

    elseif aniName == DND_ANI_G047 or aniName == DND_ANI_G048 or aniName == DND_ANI_G049 then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.23
        radiusFix = 0.38
        isClosePhysicalCheck = true

    elseif aniName == DND_ANI_G031a or aniName == DND_ANI_G032a or
        aniName == DND_ANI_G050 or aniName == DND_ANI_G052 or aniName == DND_ANI_G053 then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.23
        radiusFix = 0.38

    elseif aniName == DND_ANI_C8_G004 or aniName == DND_ANI_G034a
        or aniName == DND_ANI_G035a or aniName == DND_ANI_G036a or aniName == DND_ANI_G037a or aniName == DND_ANI_G038a
        or aniName == DND_ANI_G041a or aniName == DND_ANI_G043 or aniName == DND_ANI_G044 or aniName == DND_ANI_G056 then
        pGuai = LDNDMonster:lCreate(aniName)
        centerY = 0.35
        radiusFix = 0.35
    end

    if nil ~= pGuai then
        -- 物理重力
        pGuai:setIsClosePhysicalCheck(isClosePhysicalCheck)
        -- 设置碰撞区域
        local contentSize = clscast(pGuai, 'DNDSprite'):getArmature():getContentSize()
        local center = b2Vec2(contentSize.width * centerX, contentSize.height * centerY)
        if bulletRadiusFix == 0 then
            pGuai:setCollisionDomain(center, radiusFix)
        else
            pGuai:setCollisionDomain(center, radiusFix, bulletRadiusFix)
        end

        self.tMonsters = { };
    else
        cclog("error lGetGuai() guaiName:" .. aniName)
    end

    return pGuai
end

-- 由于isTimeScale没有导出pkg，因此需要保留一份在lua
function LBattleGlobal:lReduceTimeScale(scaleType)
    -- 低端机不支持慢镜头
    local isLowDev = g_lglobal.isLowDev
    if true == self.isTimeScale or isLowDev then return end

    self.isTimeScale = true
    return g_lglobal.tConstant.NOT_IMPL
end

function LBattleGlobal:lResumeTimeScale()
    -- 低端机不支持慢镜头
    local isLowDev = g_lglobal.isLowDev
    if false == self.isTimeScale or isLowDev then return end

    self.isTimeScale = false
    return g_lglobal.tConstant.NOT_IMPL
end

function LBattleGlobal:lCanBeAttack(pChara)
    if nil == pChara or nil == g_lglobal:getGameFrontLayer() then return false end

    local isCan = true
    local pCurrChara = g_lglobal:getGameFrontLayer():getCurrentChara()

    if pChara:getCharaType() == DEF_WB_PLAYER then
        local isTeam = false

        -- 判断怪物是否和被攻击的玩家是一队
        if (nil == pCurrChara or pCurrChara:getCharaType() == DEF_WB_GUAI) and pChara:getCamp() == 2 then
            isTeam = true
        end

        if pChara:getLoseNet() or pChara:getIsDead() or true == isTeam
            or pChara:getCtrlType() == DEF_WB_CTRL_ASSIST or true == pChara:getIsInvincible() then
            isCan = false
        end
    else
        local pGuai = clscast(pChara, 'DNDMonster')
        local isGuaiTeam = false

        -- 判断玩家是否和被攻击的怪物是一队
        if nil ~= pCurrChara and pCurrChara:getCharaType() == DEF_WB_PLAYER and pCurrChara:getCamp() == 2 then
            isGuaiTeam = true
        end

        if pChara:getPlayerId() == -1 or pChara:getIsDead()
            or true == pChara:getIsInvincible() or pGuai:getGuaiType() == LDNDMonster.GUAI_TYPE_GOD
            or pGuai:lGetIconName() == DND_ANI_FIRE or true == isGuaiTeam then
            isCan = false
        end

    end

    return isCan
end

-- 检测碰撞到特效
function LBattleGlobal:lCheckCollisionEffect(pTarget, pEffect, targetRadius)
    local pNode = pEffect:getCCBNodeObject()
    if nil == pNode then return end

    local isLeft = clscast(pEffect, 'CCNode'):getRotation() == 180
    local s = _.getEffectContentSize(pEffect)
    local iWidth, iHeight = s.width, s.height
    local offsetX, offsetY = 0, 0
    local iAnchorPoint = clscast(pNode, 'CCNode'):getAnchorPoint()

    if iAnchorPoint.x == .5 then
        offsetX = iWidth * .5
    end

    if iAnchorPoint.y == .5 then
        offsetY = iHeight * .5
    end

    local ptX, ptY = _.getPosition(pEffect)

    if _.getParent(pEffect) ~= _.getParent(pTarget) then
        local pt = _.convertToWorldSpace(pEffect, ccp(0, 0))
        ptX = pt.x - offsetX
        ptY = pt.y - offsetY
        pt = _.convertToNodeSpace(_.getParent(pTarget), ccp(ptX, ptY))
    else
        ptX = ptX - offsetX
        ptY = ptY - offsetY
    end

    if true == isLeft then
        ptX = ptX - iWidth
    end

    local targetMoverPos = clscast(pTarget, 'DNDSprite'):getMoverPosition()
    if nil == targetRadius or 0 == targetRadius then
        pNodeObj = clscast(pTarget, "CCNode");
        if pNodeObj:getTag() == DEF_OBJ_TYPE_BULLET then
            targetRadius = pTarget:getExplodeRadius()
        else
            targetRadius = pTarget:getRadiusForBulletCollisionCheck()
        end
    end

    local rect = CCRectMake(ptX, ptY, iWidth, iHeight)
    local isCollision = DNDBattleUtil:RectAndCircleOvelap(targetMoverPos, targetRadius, rect)
    return isCollision
end


function LBattleGlobal:lCheckCollisionNode(pTarget, pNode, targetRadius)
    local isLeft = clscast(pNode, 'CCNode'):getRotation() == 180
    local s = _.getEffectContentSize(pNode)
    local iWidth, iHeight = s.width, s.height
    local offsetX, offsetY = 0, 0
    local iAnchorPoint = clscast(pNode, 'CCNode'):getAnchorPoint()

    if iAnchorPoint.x == .5 then
        offsetX = iWidth * .5
    end

    if iAnchorPoint.y == .5 then
        offsetY = iHeight * .5
    end

    local ptX, ptY = _.getPosition(pNode)

    if _.getParent(pNode) ~= _.getParent(pNode) then
        local pt = _.convertToWorldSpace(pNode, ccp(0, 0))
        ptX = pt.x - offsetX
        ptY = pt.y - offsetY
        pt = _.convertToNodeSpace(_.getParent(pTarget), ccp(ptX, ptY))
    else
        ptX = ptX - offsetX
        ptY = ptY - offsetY
    end

    if true == isLeft then
        ptX = ptX - iWidth
    end

    local targetMoverPos = clscast(pTarget, 'DNDSprite'):getMoverPosition()
    if nil == targetRadius or 0 == targetRadius then
        pNodeObj = clscast(pTarget, "CCNode");
        if pNodeObj:getTag() == DEF_OBJ_TYPE_BULLET then
            targetRadius = pTarget:getExplodeRadius()
        else
            targetRadius = pTarget:getRadiusForBulletCollisionCheck()
        end
    end

    local rect = CCRectMake(ptX, ptY, iWidth, iHeight)
    local isCollision = DNDBattleUtil:RectAndCircleOvelap(targetMoverPos, targetRadius, rect)
    return isCollision
end

function LBattleGlobal:lRemoveBattleElements(iType)
    self.tBattleElements[iType] = nil
end

-- 此函数只能在进入战斗中使用，如只遍历mapInfo请使用 g_lglobal:getMapInfoById()
-- 返回MAPINFO* 不是MAP_INFO*
function LBattleGlobal:lGetRealMapInfo()
    if nil ~= self.pRealMapInfo then return self.pRealMapInfo end

    local iMapId = g_lglobal.iRealMapId > 0 and g_lglobal.iRealMapId or self:getCurrMapInfo().id
    self.pRealMapInfo = g_lglobal:getMapInfoById(iMapId)

    return self.pRealMapInfo
end

-- 是否是公会掠夺战
function LBattleGlobal:lIsGuildRobBattle()
    if nil ~= self.pRealMapInfo and self.pRealMapInfo.chapterType == DEF_CHAPTER_TYPE_GUILDROB then
        return true
    end
    return false
end

-- 大BOSS，小关卡BOSS不算
function LBattleGlobal:lIsBigBoss(pChara)
    if pChara:getCharaType() == DEF_WB_GUAI then
        return pChara:getBossId() > 0
    end

    return false
end

function LBattleGlobal:lGetEffSkillBoxPos()
    return "-58,2"
end

-- PVP设定机器人的IQ
function LBattleGlobal:lGetIQ(seed)
    local iIQ = 99
    local iRandom = tonumber(self:lGetRandom(seed))

    if iRandom < 5000 then
        iIQ = 90
    end

    return iIQ
end

-- 根据智商(0 ~ 100)计算命中率（落点半径范围）
function LBattleGlobal:lGetAIHitRadiusOffset(iIQ)
    return(100 - iIQ) * 6
end

-- 获取战斗随机数
function LBattleGlobal:lGetRandom(iSeed, iEnd)

    local index = iSeed

    if nil == iSeed or iSeed == 0 then
        index = self.battleRandNumIndex + 1
    elseif iSeed < 0 then
        index = math.abs(iSeed)
    end

    local len = #self.tBattleRandNum
    local randIndex = index % len
    if randIndex <= 0 then randIndex = 1 end
    local iRandom = tonumber(self.tBattleRandNum[randIndex])

    -- 取两值之间的随机数
    if nil ~= iEnd and iEnd > 0 then
        if iRandom < 5000 then
            if iSeed <= 0 then iSeed = iEnd end
            iRandom = iRandom % math.abs(iSeed)
            if iSeed < 0 then iRandom = iRandom * -1 end

        else
            iRandom = iRandom % math.abs(iEnd)
            if iEnd < 0 then iRandom = iRandom * -1 end
        end
    end

    return iRandom
end

function LBattleGlobal:lGetRandomInTable(tBattleRandNum, iSeed, iEnd)

    local index = iSeed

    if nil == iSeed or iSeed == 0 then
        index = self.battleRandNumIndex + 1
    elseif iSeed < 0 then
        index = math.abs(iSeed)
    end

    local len = #tBattleRandNum
    local randIndex = index % len
    if randIndex <= 0 then randIndex = 1 end
    local iRandom = tonumber(tBattleRandNum[randIndex])

    -- 取两值之间的随机数
    if nil ~= iEnd and iEnd > 0 then
        if iRandom < 5000 then
            if iSeed <= 0 then iSeed = iEnd end
            iRandom = iRandom % math.abs(iSeed)
            if iSeed < 0 then iRandom = iRandom * -1 end

        else
            iRandom = iRandom % math.abs(iEnd)
            if iEnd < 0 then iRandom = iRandom * -1 end
        end
    end

    return iRandom
end

function LBattleGlobal:lGetCloneBattleRandNum()
    return clone(self.tBattleRandNum);
end

-- 每回合设置随机数下标
function LBattleGlobal:lSetBattleRandNumIndex(index)
    self.battleRandNumIndex = index
end

-- 每回合设置随机数数组
function LBattleGlobal:lSetBattleRandNum(strRandNums)
    self.tBattleRandNum = string.split(strRandNums, ",")
end

function LBattleGlobal:lSetMaxWindLevel(level)
    self.maxWindLevel = level
end

function LBattleGlobal:lGetMaxWinLevel()
    local max = self.maxWindLevel
    if nil == max then max = 3 end
    return max
end

-- 发送PVP战斗数据 BATTLEHUERDATA*
function LBattleGlobal:lSendBattleHurtProtocol(data)
    local tTmpPlayerIds = { }
    local tTmpHurtvalues = { }
    local tTmpPretendIds = { }
    local len = data.vPlayerIds:size();

    for i = 0, len - 1 do

        local iHurt = data.vHurtvalue[i]
        if iHurt < 0 then iHurt = 0 end
        table.insert(tTmpHurtvalues, iHurt)
        table.insert(tTmpPlayerIds, data.vPlayerIds[i])
        table.insert(tTmpPretendIds, data.vPretendIds[i])
    end

    local tData = {
        iBattleId = data.iBattleId,
        iCurrentId = data.iPlayerId,
        iCurrPretendId = data.iCurrPretendId,
        tPlayerIds = tTmpPlayerIds,
        tHurtvalues = tTmpHurtvalues,
        tPretendIds = tTmpPretendIds,
        iHurtToBloodRate = data.iHurtToBloodRate,
        iAdditionalHurt = data.iAdditionalHurt,
        iHurtCount = 1,
    }

    if self.isBattleHuerData == false then
        self.isBattleHuerData = true
        self.tBattleHuerData = { }
        table.insert(self.tBattleHuerData, tData)

        local callback = function()
            self:lSendBattleHurtProtocolCallback()
        end
        _.scheduleOnce(g_lglobal:getGameFrontLayer(), callback, 0.5)

    else
        table.insert(self.tBattleHuerData, tData)
    end
end

function LBattleGlobal:lRemoveMonster(lpGuai)
    if nil == lpGuai then return end;
    _.scheduleOnce(lpGuai, function()
        local lpSpriteGuai = clscast(lpGuai, "DNDSprite");
        lpSpriteGuai:remove();
        _.removeFromParentAndCleanup(lpGuai);
        self:getGuaiList():removeObject(clscast(lpGuai, "CCObject"));
    end , 5);
end

-- 发送PVE、GVE战斗数据 BOSSMAPBATTLEHURT*
function LBattleGlobal:lSendBossMapBattleHurtProtocol(data)
    local tTmpPlayerIds = { }
    local tTmpHurtvalues = { }
    local tTmpPretendIds = { }
    local tTmpGuaiBattleIds = { }
    local tTmpGuaiHurtvalues = { }

    for i = 0, data.vPlayerIds:size() -1 do
        table.insert(tTmpPlayerIds, data.vPlayerIds[i])
    end

    for i = 0, data.vHurtvalue:size() -1 do
        local iHurt = data.vHurtvalue[i]
        if iHurt < 0 then iHurt = 0 end
        table.insert(tTmpHurtvalues, iHurt)
    end

    for i = 0, data.vPretendIds:size() -1 do
        table.insert(tTmpPretendIds, data.vPretendIds[i])
    end

    for i = 0, data.vGuaiBattleIds:size() -1 do
        table.insert(tTmpGuaiBattleIds, data.vGuaiBattleIds[i])
    end

    for i = 0, data.vGuaiHurtvalue:size() -1 do
        local iHurt = data.vGuaiHurtvalue[i]
        if iHurt < 0 then iHurt = 0 end
        table.insert(tTmpGuaiHurtvalues, iHurt)
    end

    local tData = {
        iBattleId = data.iBattleId,
        iPlayerOrGuai = data.iPlayerOrGuai,
        iCurrentId = data.iCurrentId,
        iCurrPretendId = data.iCurrPretendId,
        tPlayerIds = tTmpPlayerIds,
        tHurtvalues = tTmpHurtvalues,
        tPretendIds = tTmpPretendIds,
        tGuaiBattleIds = tTmpGuaiBattleIds,
        tGuaiHurtvalues = tTmpGuaiHurtvalues,
        iHurtToBloodRate = data.iHurtToBloodRate,
        iAdditionalHurt = data.iAdditionalHurt,
        iHurtCount = 1,
    }

    if self.isBossBattleHuerData == false then
        self.isBossBattleHuerData = true
        self.tBossBattleHuerData = { }
        table.insert(self.tBossBattleHuerData, tData)
        local fDelay = true == clscast(g_lglobal:getGameFrontLayer(), 'DNDLayerPveGameFront'):lAllGuaiIsDeath() and 0 or 1.0
        local callback = function()
            self:lSendBossMapBattleHurtProtocolCallback()
        end
        _.scheduleOnce(g_lglobal:getGameFrontLayer(), callback, fDelay)

    else
        table.insert(self.tBossBattleHuerData, tData)
    end
end

-- 发送 战斗数据 回调
function LBattleGlobal:lSendBattleHurtProtocolCallback()
    self.isBattleHuerData = false
    local tHurtData = { }

    -- 把同一个人产生的伤害信息放到一起
    for k, v in pairs(self.tBattleHuerData) do
        -- 是否有这么一个家伙已经加入了
        local hasGuy = false

        for k1, v1 in pairs(tHurtData) do

            if v.iCurrentId == v1.iCurrentId then
                hasGuy = true
                -- 更新数据
                v1.iCurrPretendId = v.iCurrPretendId
                v1.iHurtToBloodRate = v.iHurtToBloodRate
                v1.iAdditionalHurt = v.iAdditionalHurt
                v1.iHurtCount = v1.iHurtCount + 1;
                -- 合并伤害数量

                -- 处理被击的英雄伤害
                for i = 1, #v.tPlayerIds do
                    -- 是否有伤害统计
                    local hasHurt = false
                    local iPlayerId = v.tPlayerIds[i]
                    local iHurtVal = v.tHurtvalues[i]
                    local iPretendId = v.tPretendIds[i]

                    for j = 1, #v1.tPlayerIds do
                        -- 有角色在，伤害累计
                        if v1.tPlayerIds[j] == iPlayerId then
                            hasHurt = true
                            v1.tHurtvalues[j] = v1.tHurtvalues[j] + iHurtVal
                        end
                    end

                    if false == hasHurt then
                        table.insert(v1.tPlayerIds, iPlayerId)
                        table.insert(v1.tHurtvalues, iHurtVal)
                        table.insert(v1.tPretendIds, iPretendId)
                    end
                end

                break;
            end
        end

        -- 没找到就放入新的信息
        if false == hasGuy then
            table.insert(tHurtData, v)
        end
    end

    for k, v in pairs(tHurtData) do
        local sendData = LNetPVPHurt.new()
        sendData.iBattleId = v.iBattleId
        sendData.iCurrentId = v.iCurrentId
        sendData.tPlayerIds = v.tPlayerIds
        sendData.tHurtvalues = v.tHurtvalues
        sendData.iHurtToBloodRate = v.iHurtToBloodRate
        sendData.iAdditionalHurt = v.iAdditionalHurt
        sendData.tPretendIds = v.tPretendIds
        sendData.iCurrentPretendId = v.iCurrPretendId
        sendData.iHurtCount = v.iHurtCount;

        lSend(sendData, self, false)
    end
end

-- 发送 战斗数据 回调
function LBattleGlobal:lSendBossMapBattleHurtProtocolCallback()
    self.isBossBattleHuerData = false
    local tHurtData = { }

    -- 把同一个人产生的伤害信息放到一起
    for k, v in pairs(self.tBossBattleHuerData) do
        -- 是否有这么一个家伙已经加入了
        local hasGuy = false

        for k1, v1 in pairs(tHurtData) do

            if v.iCurrentId == v1.iCurrentId then
                hasGuy = true
                -- 更新数据
                v1.iCurrPretendId = v.iCurrPretendId
                v1.iHurtToBloodRate = v.iHurtToBloodRate
                v1.iAdditionalHurt = v.iAdditionalHurt
                v1.iHurtCount = v1.iHurtCount + 1;

                -- 处理被击的英雄伤害
                for i = 1, #v.tPlayerIds do
                    -- 是否有伤害统计
                    local hasHurt = false
                    local iPlayerId = v.tPlayerIds[i]
                    local iHurtVal = v.tHurtvalues[i]
                    local iPretendId = v.tPretendIds[i]

                    for j = 1, #v1.tPlayerIds do
                        -- 有角色在，伤害累计
                        if v1.tPlayerIds[j] == iPlayerId then
                            hasHurt = true
                            v1.tHurtvalues[j] = v1.tHurtvalues[j] + iHurtVal
                        end
                    end

                    if false == hasHurt then
                        table.insert(v1.tPlayerIds, iPlayerId)
                        table.insert(v1.tHurtvalues, iHurtVal)
                        table.insert(v1.tPretendIds, iPretendId)
                    end
                end

                -- 处理被击的怪物伤害
                for i = 1, #v.tGuaiBattleIds do
                    -- 是否有伤害统计
                    local hasHurt = false
                    local iGuaiId = v.tGuaiBattleIds[i]
                    local iHurtVal = v.tGuaiHurtvalues[i]

                    for j = 1, #v1.tGuaiBattleIds do
                        -- 有角色在，伤害累计
                        if v1.tGuaiBattleIds[j] == iGuaiId then
                            hasHurt = true
                            v1.tGuaiHurtvalues[j] = v1.tGuaiHurtvalues[j] + iHurtVal
                        end
                    end

                    if false == hasHurt then
                        table.insert(v1.tGuaiBattleIds, iGuaiId)
                        table.insert(v1.tGuaiHurtvalues, iHurtVal)
                    end
                end
            end
        end

        -- 没找到就放入新的信息
        if false == hasGuy then
            table.insert(tHurtData, v)
        end
    end

    for k, v in pairs(tHurtData) do
        local sendData = LNetPVEHurt.new()
        sendData.iBattleId = v.iBattleId
        sendData.iPlayerOrGuai = v.iPlayerOrGuai
        sendData.iCurrentId = v.iCurrentId
        sendData.tPlayerIds = v.tPlayerIds
        sendData.tHurtvalues = v.tHurtvalues
        sendData.tGuaiBattleIds = v.tGuaiBattleIds
        sendData.tGuaiHurtvalues = v.tGuaiHurtvalues
        sendData.iHurtToBloodRate = v.iHurtToBloodRate
        sendData.iAdditionalHurt = v.iAdditionalHurt
        sendData.tPretendIds = v.tPretendIds
        sendData.iCurrentPretendId = v.iCurrPretendId
        sendData.iHurtCount = v.iHurtCount;
        lSend(sendData, self, false)
    end
end

function LBattleGlobal:lGetGameLayer()
    -- 战斗开始了，才可以获取gamelayer。防止战斗结束后再次初始化对象
    if nil == self.pGameLayer and self.bStartBattle == true then
        self.pGameLayer = g_lglobal:getGameFrontLayer()
        cclog("init game layer-------------------------------------------------------------");
        cclog("gamelyaer obj = " .. tostring(self.pGameLayer));
    end
    return self.pGameLayer
end

function LBattleGlobal:lGetHudLayer()
    if nil == self.pHudLayer and self.bStartBattle == true then
        self.pHudLayer = self:lGetGameLayer():getGameScene():getHudLayer()
    end
    return self.pHudLayer
end

function LBattleGlobal:lSetBattleModeType(iType)
    self.iBattleModeType = iType
end

function LBattleGlobal:lGetBattleModeType()
    return self.iBattleModeType
end


function LBattleGlobal:lAddEarthquakeEffect(object)
    -- 特效播放完的特效
    local lEndRoundCallback = function()
        clscast(object, 'CCNode'):removeChildByTag(6688, true);
    end

    -- 特效对象
    local pGetBuyOKEffect = DNDSprite:create();
    -- 注册 购买物品图标对象
    local pGoodsIcon = CCNode:create();
    pGetBuyOKEffect:registerCCBNodeObject('imgIcon', pGoodsIcon);
    -- 注册获得数量文本数量
    local pGoodsNum1 = CCLabelTTF:create();
    pGetBuyOKEffect:registerCCBNodeObject('txtZi01', pGoodsNum1);
    local pGoodsNum2 = CCLabelTTF:create();
    pGetBuyOKEffect:registerCCBNodeObject('txtZi02', pGoodsNum2);
    -- 获取播放特效
    DNDUiHelper:createCCBEffect("ui_tt_dizhen.ccbi", pGetBuyOKEffect);

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_NORMAL_PATH .. "imgTTskill.plist")
    local pImgIcon = ImageView:create()
    pImgIcon:loadTexture("imgTT_dizhen.png", UI_TEX_TYPE_PLIST)

    -- 设置图标对象
    local pIconNode = pGoodsIcon:getUserObject();
    if nil ~= pIconNode then
        _.addChild(pIconNode, pImgIcon)
    end
    -- 设置数量
    local pGoodsNumNode1 = pGoodsNum1:getUserObject();
    local pGoodsNumNode2 = pGoodsNum2:getUserObject();

    if pGoodsNumNode1 then
        local pBMFont = Label:create()
        pBMFont:setText(g_lglobal:getClientText("TT_DZ_NAME"))
        pBMFont:setFontSize(20)
        _.addChild(pGoodsNumNode1, pBMFont)
    end
    if pGoodsNumNode2 then
        local pBMFont = Label:create()
        pBMFont:setText(g_lglobal:getClientText("E_EARTH_QUAKE"))
        pBMFont:setFontSize(20)
        _.addChild(pGoodsNumNode2, pBMFont)
    end

    clscast(object, 'CCNode'):removeChildByTag(6688, true);
    clscast(object, 'CCNode'):addChild(pGetBuyOKEffect, 9999, 6688);
    -- 注册特效播放完的操作
    pGetBuyOKEffect:registerEndHandler(lEndRoundCallback);
    pGetBuyOKEffect:setPosition(CCPoint(DNDUtil:GetWindowSizeInPixels().width * 0.5, DNDUtil:GetWindowSizeInPixels().height * 0.75));
end

function LBattleGlobal:lBuildHero(pMakePairOk, iPlayerIndex)
    if self.isRestPlyaerLevel == false then
        local mapInfo = g_lglobal:getBattleGlobal():getCurrMapInfo()
        if mapInfo then
            if mapInfo.type == DEF_MAP_TYPE_NORMAL and g_lglobal:lGetBattleGlobal():lGetBattleModeType() == g_lglobal.tConstant.PVP_MODE_TYPE_INDIS then
                local vPlayerLevel = pMakePairOk:getPlayerLevel()
                local count = vPlayerLevel:size() -1
                for i = 0, count do
                    vPlayerLevel[i] = 30
                end

                local vSkillItems = pMakePairOk:getItem_id()
                count = vSkillItems:size() -1
                for i = 0, count do
                    local skillInfo = g_lglobal:getSkillByIdAndLevel(vSkillItems[i], 30)
                    if skillInfo ~= nil then
                        skillInfo[i] = skillInfo.id
                    end
                end
            end
        end
        self.isRestPlyaerLevel = true
    end
    return g_lglobal.tConstant.NOT_IMPL
end

-- endregion