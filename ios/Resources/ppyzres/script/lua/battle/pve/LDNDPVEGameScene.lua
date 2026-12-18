-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/6/24
-- 此文件由[BabeLua]插件自动生成

LDNDPVEGameScene = class("LDNDPVEGameScene", function()
    return clscast(DNDPVEGameScene:scene(), "DNDPVEGameScene")
end )

local m = LDNDPVEGameScene


function LDNDPVEGameScene:lInitHudLayer()
    collectgarbage("collect");
	local pBattleGlobal = g_lglobal:lGetBattleGlobal();
	--开始战斗
	pBattleGlobal:lStartBattle();
    ----------------STA 掠夺战多个英雄数据处理
    local buf = g_lglobal.theHerosData
    if nil ~= buf then
        local pHeroList = pBattleGlobal:getHeroList()
        local pHero = nil

        for i = 0, pHeroList:count() - 1 do
            pHero = clscast(pHeroList:objectAtIndex(i), 'DNDHero')

            if pHero:getPlayerId() == buf.playerId then
                local vMultBuildInfo = pHero:getVMultBuildInfo()

                for k, v in pairs(buf.tPretendIds) do
                    -- BUILDNEWHEROINFO
                    local info = vMultBuildInfo[k - 1]
                    local pretendId = buf.tPretendIds[k]

                    local suitIdList = LIntVector.new()
                    suitIdList:push_back(buf.tWingIds[k])
                    suitIdList:push_back(pretendId)

                    info.accessories = suitIdList
                    info.isWearPretend = pretendId > 0
                    info.pretendId = pretendId
                    info.skinId = buf.tSkinIds[k]
                    info.name = buf.tPlayerName[k]
                    info.level = buf.tLevel[k]
                    info.hp = buf.tHp[k]
                    info.attack = buf.tAttack[k]
                    info.orgAttack = info.attack
                    info.defend = buf.tDefend[k]
                    info.orgDefence = info.defend
                    info.crit = buf.tCrit[k]
                    info.luckyValue = buf.tCritrate[k]
                    
                    if k == 1 then
                        pHero:lOnChangeHeroAttributes(info)
                    end
                    vMultBuildInfo[k - 1] = pHero:lCreateBuildInfo(info)
                    suitIdList:delete()
                end

                --获取是指针向量，不需要设置
                --pHero:setVMultBuildInfo(vMultBuildInfo)
                break
            end
        end

        g_lglobal.theHerosData = nil
    end
    ----------------END 掠夺战多个英雄数据处理

    local pvpScene = clscast(self, 'DNDPVPGameScene')
    local selfNode = clscast(self, 'CCNode')
    pBattleGlobal:lGetGameLayer():setGravityFly(b2Vec2(0, g_lglobal:lGetConfig("gravityFly")))

    local pScale = LDNDNotScaleLayer.new()
    local pscaleNode = clscast(pScale, 'CCNode')
    self:setNotScaleLayer(pScale)
    pScale:setGameScene(pvpScene)
    pscaleNode:setContentSize(clscast(self:getGameLayer(), 'CCNode'):getContentSize())
    pscaleNode:setAnchorPoint(ccp(0.5, 0.5))
    selfNode:addChild(pScale, 9)

    CC_SAFE_RELEASE(self:getHudLayer())
    local hud = LDNDHud.new()
    self:setHudLayer(hud)
    hud:setGameScene(pvpScene)
    hud:setGameFrontLayer(pBattleGlobal:lGetGameLayer())
    if (g_lglobal.partyTable.partyNum > 0) then
        local layer = LLayerParty.new()
        layer:lSetMode(3)
        local node = hud:getRounNum():getParent()
        clscast(node, 'Layout'):addNode(clscast(layer, 'CCNode'), 15)
        local x, y = node:getPosition()
        clscast(layer, 'CCNode'):setPosition(ccp(x * -1, y * -1))
    end
    selfNode:addChild(hud, 10)

    -- 判断是否打开重编译按钮
    if CC_TARGET_PLATFORM == CC_PLATFORM_WIN32 then
        if (g_lglobal.tConstant.ISRESETBTN == true) then
            local nextScene = CCDirector:sharedDirector():getNextScene()
            lResetBtn(hud)
        end
    end


end

LSceneList[g_lglobal.SCENEID_PVEGAMESCENE] = LDNDPVEGameScene

-- endregion
