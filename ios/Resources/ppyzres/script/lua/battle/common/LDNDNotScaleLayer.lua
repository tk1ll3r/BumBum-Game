--region LDNDNotScaleLayer.lua
--Author : sheng
--Date   : 2016/1/7
--战斗中不缩放层

LDNDNotScaleLayer = class("LDNDNotScaleLayer", function()
    return DNDNotScaleLayer:create()
end)

local m = LDNDNotScaleLayer
m.selfNode = nil
m.iUpdateSchedule = 0
m.isKingPvp = false
m.tShowBattleIcon = nil
m.tSignalEffect = nil

function LDNDNotScaleLayer:lOnEnter()
    self.selfNode = clscast(self, 'CCNode')

    self.isKingPvp = g_lglobal:getBattleGlobal():isKingPvp()
    self.tShowBattleIcon = {}
    self.tSignalEffect = {}

    -- 为英雄类赋值
    local pHero = nil
    local pPlayerName = nil
    local pPlayerNames = self:getNames()

    for i = 0, pPlayerNames:size() - 1 do
        pPlayerName = pPlayerNames[i]
        pHero = pPlayerName:getChara()
        if pHero:getCharaType() == DEF_WB_PLAYER then
            clscast(pHero, 'DNDHero').pPlayerName = pPlayerName
        end
    end

    local callback = function() self:lUpdate() end
    self.iUpdateSchedule = g_lglobal:lScheduleScriptFunc(callback);
end

function LDNDNotScaleLayer:lRemoveBuffIcon(lpChara)
   if lpChara:getCharaType() == DEF_WB_PLAYER then
        clscast(lpChara, 'DNDHero').pPlayerName = nil;
   end
   return g_lglobal.tConstant.NOT_IMPL 
end

function LDNDNotScaleLayer:lClearAllItemIcon(lpChara)
    if nil == lpChara then
        return;
    end

    local vItem = self:getItem();
    local iCharaType = lpChara:getCharaType();
    local iPlayerId = lpChara:getPlayerId();
    
    if nil ~= vItem then
        local len = vItem:size() - 1;
        for i = 0, len do
            local pItem = vItem[i];
            local itemChara = pItem:getChara();
            if itemChara:getCharaType() == iCharaType and 
            itemChara:getPlayerId() == iPlayerId then
                pItem:clearAllItems();
                lpChara:hideSpecialEffect();
                local lpHero = clscast(lpChara, "DNDHero");
                lpHero:lOnTouchControlEnd(false);
                --[[
                xpcall(function()
                    local lpHero = clscast(lpChara, "DNDHero");
                    lpHero:lOnTouchControlEnd(false);
                end, __G__TRACKBACK__);
                --]]
                break;
            end
        end
    end

    local vAngry = self:getAngryIconArr();

    if nil ~= vAngry then
        local pIcon = nil;
        local len = vAngry:count() - 1;
        for i = 0, len do
            pIcon = clscast(vAngry:objectAtIndex(i), "DNDItemIcon");
            local itemChara = pIcon:getChara();
            if itemChara:getCharaType() == iCharaType
                    and itemChara:getPlayerId() == iPlayerId then
                pIcon:clearAllItems();
                break;
            end
        end
    end
end

function LDNDNotScaleLayer:lOnExit()
    if self.iUpdateSchedule > 0 then
        g_lglobal:lUnscheduleScriptEntry(self.iUpdateSchedule)
    end

    for k, v in pairs(self.tSignalEffect) do
        _.removeFromParentAndCleanup(v)
        CC_SAFE_RELEASE(v)
        v = nil
    end
    self.tSignalEffect = nil
end

function LDNDNotScaleLayer:lUpdate()
    local pGameLayerNode = clscast(self:getGameScene():getGameLayer(), 'CCNode')
    local pHudLayer = self:getGameScene():getHudLayer()
    local gameScale = pGameLayerNode:getScale()
    self.selfNode:setPosition(pGameLayerNode:getPosition())
    self.selfNode:setScale(gameScale)
    local curScale = 1.0 / gameScale

    local x, y = 0
    local pChara = nil
    local pNames = self:getNames()
    local pName = nil
    local playerId = -1
    local pMyHero = g_lglobal:getBattleGlobal():getMyHero()
    local fScaleFactor = CCDirector:sharedDirector():getContentScaleFactor()
    local isPlayer = false

    for i = 0, pNames:size() - 1 do
        -- DNDPlayerName
        pName = pNames[i]
        pChara = pName:getChara()
        x, y = pChara:getPosition()
        playerId = pChara:getPlayerId()
        
        if true == pChara:getLoseNet() then
            if true == pName:isVisible() then
                pName:setVisible(false)
            end
        else
            isPlayer = pChara:getCharaType() == DEF_WB_PLAYER
            -- 显示战阶图标
            if true == isPlayer then
                if nil == self.tShowBattleIcon[playerId] then
                    self.tShowBattleIcon[playerId] = self.isKingPvp
                end

                if true == self.tShowBattleIcon[playerId] then
                    self.tShowBattleIcon[playerId] = false

                    local iIntegral = 0
                    for k0, v0 in pairs(g_lglobal.tKingData) do
                        if v0.playerId == playerId then
                            iIntegral = v0.iIntegral
                            break
                        end
                    end

--                    local pBattleIcon = LBattleIcon.new()
--                    pBattleIcon.iIntegral = iIntegral
--                    _.setPosition(pBattleIcon, ccp(-98, -15))
--                    _.addChild(pName, pBattleIcon)
                end
            end
           
            if self:getUpdateBossHP() > 0 and pChara:isBoss() and playerId ~= -1 and true == pChara:getIsShowBossBar() then
                if false == pHudLayer.isAniBossHP then
                    self:setUpdateBossHP(self:getUpdateBossHP() - 1)
                    pHudLayer:lUpdateBossBloodBar(pChara)
                end
            end

            if true == pName:isVisible() then
                if true == pChara:getIsHide() and pChara:getCamp() ~= pMyHero:getCamp() then
                    pName:setVisible(false)
                end
            else
                if true == pChara:getIsHide() and pChara:getCamp() == pMyHero:getCamp() then
                    pName:setVisible(true)
                elseif false == pChara:getIsHide() then
                    pName:setVisible(true)
                end
            end

            if false == pChara:isHaveTAttackParamsByOther(DNDWeaponSkill.E_WEAPONSKILL_TYPE_TO_SHEEP) then
                pName:setVisible(pChara:isVisible())
            end

            -- 玩家高度
            local playerHeight = pChara:getArmature():getContentSize().height * pChara:getScale() * pChara:getArmatureScale() + 30
            pName:setPosition(ccp(x, y + playerHeight / fScaleFactor))

            if 0 ~= self:getScale() then
                pName:setScale(curScale)
            else
                pName:setScale(1.0)
            end

            if true == pChara:getIsHide() then
                if pMyHero:getCamp() == pChara:getCamp() then
                    DNDUiHelper:setOpacity(pName, 0.5 * 255)
                else
                    DNDUiHelper:setOpacity(pName, 0)
                end
            else
                DNDUiHelper:setOpacity(pName, 255)
            end

        end --else
        
    end --for
    
    local pItems = self:getItem()
    local pIcon = nil

    for i = 0, pItems:size() - 1 do
        if true == pItems[i]:isVisible() then
            pIcon = pItems[i]
            x, y = pIcon:getChara():getPosition()
            pIcon:setPosition(ccp(x, y + 100.0 / fScaleFactor))

            if 0 ~= self:getScale() then
                pIcon:setScale(curScale)
            else
                pIcon:setScale(1.0)
            end

            if true == pIcon:getChara():getIsHide() then
                if pMyHero:getCamp() == pIcon:getChara():getCamp() then
                    DNDUiHelper:setOpacity(pIcon, 0.5 * 255)
                else
                    DNDUiHelper:setOpacity(pIcon, 0)
                end
            else
                DNDUiHelper:setOpacity(pIcon, 255)
            end

        end --if
    end --for

    local pNodes = self:getSkillNameLayer():getChildren()
    -- CCNodeRGBA*
    local pNode = nil
    -- DNDHero*
    local pHero = nil
    -- DNDNumberAni*
    local pNumberAni = nil

    for i = 0, self:getSkillNameLayer():getChildrenCount() - 1 do
        pNode = clscast(pNodes:objectAtIndex(i), 'CCNodeRGBA')
        pNode:setScale(curScale)
        --[[
        pNumberAni = clscast(pNodes:objectAtIndex(i), 'DNDNumberAni')

        if(pNumberAni) continue

        pHero = dynamic_cast<DNDHero*>(pNode:getUserObject())

        if(pHero && pHero:getIsHide())
        {
            if(g_global:m_lpBattleGlobal:myHero:getCamp() == pHero:getCamp())
            {
                DNDUiHelper::setOpacity(pNode, 0.5f * 255)
            }
            else
            {
                DNDUiHelper::setOpacity(pNode, 0)
            }
        }
        else
        {
            if(pNode:getOpacity() != 255)
            {
                DNDUiHelper::setOpacity(pNode, 255)
            }
        }
        --]]
    end
    
end

function LDNDNotScaleLayer:lShowNetSpeed(playerId, isShow)
    if true == isShow then
        local pName = self:lGetNameByPlayerId(playerId)
        if nil == pName then return false end

        if nil == self.tSignalEffect[playerId] then
            local pEff = DNDUiHelper:createCCBEffect("ui_wifi_s")
            pEff:retain()
            _.setScale(pEff, 0.5)
            _.setPosition(pEff, ccp(12, 28))
            _.addChild(pName, pEff)
            self.tSignalEffect[playerId] = pEff
        end
    else
        local pEff = self.tSignalEffect[playerId]
        if nil ~= pEff then
            _.removeFromParentAndCleanup(pEff)
            CC_SAFE_RELEASE(pEff)
            pEff = nil
            self.tSignalEffect[playerId] = nil
        end
    end
end

function LDNDNotScaleLayer:lGetNameByPlayerId(playerId)
    local pPlayerNames = self:getNames()

    for i = 0, pPlayerNames:size() - 1 do
        local pName = pPlayerNames[i]
        if pName:getChara():getPlayerId() == playerId then
            return pName
        end
    end

    return nil
end

function LDNDNotScaleLayer:lUpdateBlood()
    local pName = self:getNames();
    local size = pName:size();
    for i = 0 , size - 1 do
        local plyaerName = clscast(pName[i], 'DNDPlayerName');
        local lpChara = clscast(plyaerName:getChara(), 'DNDCharacter');

        local per = lpChara:getHP() * 100 / lpChara:getMaxHP()
        if per < 5 and per > 0 then per = 5 end;
        plyaerName:setLoadingPercent(per);

        if lpChara:isBoss() and (lpChara:getPlayerId() ~= -1) and lpChara:getIsShowBossBar() then
            local boosHp = self:getUpdateBossHP();
            if boosHp < 3 then
                self:setUpdateBossHP(boosHp + 1);
            end
        end
    end
end

--endregion
