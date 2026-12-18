--region LDNDBossMechanicalDragon.lua
--Author : sheng
--Date   : 2016/1/16
--机械龙

LDNDBossMechanicalDragon = class("LDNDBossMechanicalDragon", function()
    return DNDBossMechanicalDragon:create()
end)

LDNDBossMechanicalDragon = LDNDBossMechanicalDragon.extend(LDNDMonster)

local m = LDNDBossMechanicalDragon

function LDNDBossMechanicalDragon:lOnEnter()
end

function LDNDBossMechanicalDragon:lOnExit()
end

function LDNDBossMechanicalDragon:lCreate(aniName)
    local pGuai = LDNDBossMechanicalDragon.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite');

    pGuai:setIconName(aniName);
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName);
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_CALL_MONSTER, "zhaohuan");
    -- 喷火攻击
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "penhuo");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "action1");
    -- 地震攻击
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_3, "dizheng");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_3_END, "action2");
    pGuaiSprite:addAnimationToDict(DNDBossMechanicalDragon.DEF_DIZHENG_ACTION3, "action3");
    -- 钢铁之爪攻击
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_2, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_2_END, "action");
    -- 闪到目标身边攻击
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_FLASH_ATTACK, "action");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TREATMENT, "jiaxue");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MELEE_1, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MELEE_END, "action");

    pGuai:setAnimation(DNDMonster.DEF_NORMAL);
    pGuaiSprite:playRepeat();
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20));
    pGuaiSprite:setMoverRadius(10);
    pGuai:setIsInit(true)
    return pGuai;
end

--endregion
