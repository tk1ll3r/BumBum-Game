--region LDNDBossBoneDragon.lua
--Author : sheng
--Date   : 2016/1/16
--骨龙

LDNDBossBoneDragon = class("LDNDBossBoneDragon", function()
    return DNDBossBoneDragon:create()
end)

LDNDBossBoneDragon = LDNDBossBoneDragon.extend(LDNDMonster)

local m = LDNDBossBoneDragon

function LDNDBossBoneDragon:lOnEnter()
end

function LDNDBossBoneDragon:lOnExit()
end

function LDNDBossBoneDragon:lCreate(aniName)
    local pGuai = LDNDBossBoneDragon.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite');

    pGuai:setIconName(aniName);
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName);
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_REPEAT, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "action");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_CALL_MONSTER, "zhaohuan");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_START, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_END, "action");
   
    pGuai:setAnimation(DNDMonster.DEF_NORMAL);
    pGuaiSprite:playRepeat();
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20));
    pGuaiSprite:setMoverRadius(10);
    pGuai:setIsInit(true)
    return pGuai;
end
--endregion
