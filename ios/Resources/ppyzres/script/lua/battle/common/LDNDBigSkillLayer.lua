-- region LDNDBigSkillLayer.lua
-- Author : sheng
-- Date   : 2016/1/5
-- 大招类

LDNDBigSkillLayer = class("LDNDBigSkillLayer", function()
    return DNDBigSkillLayer:create()
end )

local m = LDNDBigSkillLayer
m.touchSeconds = 2.5

function LDNDBigSkillLayer:lOnEnter()
    local callback = function()
        self:onScheduleEnd(0)
    end
    DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_BATTLE_BIGSKILL);
    self:showBackGround();
    self:getHero():showJumpEffect();
    -- 容错，防止出现大招不结束
    self:setIsEnd(true)
    _.scheduleOnce(self, callback, self.touchSeconds * 5)

    -- 聊天表情
    if g_lglobal:lGetBattleGlobal().pBattleChat ~= nil then
        g_lglobal:lGetBattleGlobal().pBattleChat:lGetButton():setTouchEnabled(false);
        g_lglobal:lGetBattleGlobal().pBattleChat:lGetButton():setVisible(false);
    end
end

function LDNDBigSkillLayer:lOnExit()
end

function LDNDBigSkillLayer:lOnCloseupComplete()
--cclog("onCloseupcomple 1");
    local pExplodeNode = self:getExplodeNode();
--cclog("onCloseupcomple 2");
    if nil ~= pExplodeNode then
--cclog("onCloseupcomple 3");
        _.removeFromParentAndCleanup(pExplodeNode);
        CC_SAFE_RELEASE(pExplodeNode);
        self:setExplodeNode(nil);
    end
--cclog("onCloseupcomple 4");
    _.removeFromParentAndCleanup(self:getCcbiLayer());
--cclog("onCloseupcomple 5");
    self:initTouchAttack();
--cclog("onCloseupcomple 6");
    if g_lglobal:getIsNewMustTeach() 
        and g_lglobal:getNewTeachStep() == DNDGlobal.DEF_NEWTEACH_GUIDE_ANGER 
        and g_lglobal:getOptionsTeachStep() == 1 then
--cclog("onCloseupcomple 7");
        self:showBigSkillTeach(true);
    else
        self:drawLinesEnabled();
--cclog("onCloseupcomple 8");

        if not (true == self:getIsMe() and self:getHero():getCtrlType() ~= DEF_WB_CTRL_AI) then
--cclog("onCloseupcomple 9");
            self:simulateTouchEvents();
        end
--cclog("onCloseupcomple 10");
        self:showAttack();
    end
end

-- DNDHero *pHero
function LDNDBigSkillLayer:lCreate(pHero)
    local onEndCallback = function()
        pHero:lOnEndBigSkill()
    end

    local itemId = clscast(pHero, 'DNDCharacter'):getDNDItem(0):getId()
    local pLayer = LDNDBigSkillLayer.new()
    pLayer:setHero(pHero)
    pLayer:registerEndHandler(onEndCallback)
    pLayer:getDrawLinesLayer():setHero(pHero)
    pLayer:setBigSkillInfo(g_lglobal:getSkillById(itemId))
    pLayer:setIsMe(g_lglobal:lIsMe(pHero.iPlayerId))

    if nil ~= pLayer:getBigSkillInfo() then
        -- 第二个参数是互动时间，需要除以100后转成"秒"
        self.touchSeconds = pLayer:getBigSkillInfo().param2 * 0.01
        pLayer:setTouchSeconds(self.touchSeconds)
    else
        pLayer:setTouchSeconds(self.touchSeconds)
    end

    pHero:getGameFrontLayer():getGameScene():getNotScaleLayer():clearAllItemIcon(pHero)
    -- pLayer:setTouchSeconds(1000) //Testing...
    return pLayer
end
-- endregion
