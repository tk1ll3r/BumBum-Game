--region LDNDBossLords.lua
--Author : sheng
--Date   : 2016/1/16
--领主

LDNDBossLords = class("LDNDBossLords", function()
    return DNDBossLords:create()
end)

LDNDBossLords = LDNDBossLords.extend(LDNDMonster)

local m = LDNDBossLords

function LDNDBossLords:lOnEnter()    
end

function LDNDBossLords:lOnExit()
end

function LDNDBossLords:lCreate(aniName)
    local pGuai = LDNDBossLords.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite');

    pGuai:setIconName(aniName);
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName);
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_REPEAT, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "none");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_START, "dazhao");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_END, "action");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_CALL_MONSTER, "fenshen");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TREATMENT, "jiaxue");
   
    pGuai:setAnimation(DNDMonster.DEF_NORMAL);
    pGuaiSprite:playRepeat();
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20));
    pGuaiSprite:setMoverRadius(10);
    self.isInit = true
    pGuai:setIsInit(true)
    return pGuai;
end

--[[
function LDNDBossLords:lUpdate(dt)
    if false == self.isInit then return end

    self.dt = dt
    self:setDetaTime(dt)
    self:ProcessMessage();
    self:ProcessStatus();
end
--]]
--endregion
