--region LDNDBossTurnedKing.lua
--Author : sheng
--Date   : 2016/1/16
--变身的帝王

LDNDBossTurnedKing = class("LDNDBossTurnedKing", function()
    return DNDBossTurnedKing:create()
end)

LDNDBossTurnedKing = LDNDBossTurnedKing.extend(LDNDMonster)

local m = LDNDBossTurnedKing

function LDNDBossTurnedKing:lOnEnter()
end

function LDNDBossTurnedKing:lOnExit()
end

function LDNDBossTurnedKing:lCreate(aniName)
    local pGuai = LDNDBossTurnedKing.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite');

    pGuai.pSelfSprite = pGuaiSprite
    pGuai:setIconName(aniName);
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName);
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "action");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_2, "ydgongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_2_END, "ydgongji_action");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MELEE_1, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MELEE_2, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MELEE_3, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_CALL_MONSTER, "fenshen");
   
    pGuai:setAnimation(DNDMonster.DEF_NORMAL);
    pGuaiSprite:playRepeat();
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20));
    pGuaiSprite:setMoverRadius(10);
    pGuai:setIsInit(true)
    return pGuai;
end

function LDNDBossTurnedKing:lProcessStatusPre()
    local re = true
    local iRunStatus = self:getRunStatus()

   if iRunStatus == DNDMonster.DEF_ST_FLASH_TO_CHARA then
        local aniId = self.pSelfSprite:getPlayingAniID()
        local posX, posY = _.getPosition(self)
        self.pSelfSprite:setMoverPosition(b2Vec2(posX, posY))

        if aniId == LDNDMonster.DEF_SHOOT_START and true == self.pSelfSprite:isCurrentAnimationDone() then
            self.pSelfSprite:setAnimation(LDNDMonster.DEF_SHOOT_END)

        elseif aniId == LDNDMonster.DEF_SHOOT_END then
            local iCount = self:getAttackCount()
            iCount = iCount + 1
            local VAttackFrames = self:getAttackFrames()
            local len = VAttackFrames:size()

            for i = 0, len - 1 do
                if iCount == VAttackFrames[i] then
                    self:rangeAttackHurt(0, 400, -1)
                    break
                end
            end

            if true == self.pSelfSprite:isCurrentAnimationDone() then
                iCount = 0
                self:lReBack()
            end

            self:setAttackCount(iCount)
        end
    else
        re = false
    end

    return re
end

function LDNDBossTurnedKing:lPropertyRoundClear()
    self:lReBack()
    return g_lglobal.tConstant.NOT_IMPL
end

function LDNDBossTurnedKing:lReBack()
    self:setMeleeRunning(false)
    self:setIsClosePhysicalCheck(self:getOrgIsClosePhysicalCheck())
    self:endCurrentEvent()
    local b2v = self:getPosRest()
    _.setPosition(self, ccp(b2v.x, b2v.y))
    self.pSelfSprite:setMoverPosition(b2v)
    self:SendMsgNormal()
    self:setAttackCount(0)
end
--endregion
