--region LDNDBossFireMonster.lua
--Author : sheng
--Date   : 2016/1/4
--新手关BOSS

LDNDBossFireMonster = class("LDNDBossFireMonster", function()
    return DNDBossFireMonster:create()
end)

LDNDBossFireMonster = LDNDBossFireMonster.extend(LDNDMonster)

local m = LDNDBossFireMonster

function LDNDBossFireMonster:lOnEnter()
end

function LDNDBossFireMonster:lOnExit()
end

function LDNDBossFireMonster:lCreate(aniName)
    local pGuai = LDNDBossFireMonster.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite');

    pGuai:setIconName(aniName);
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName);
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk");
    -- 冰球攻击
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_2, "gongji01");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_2_END, "action01");
    -- 冰火球攻击
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_3, "gongji02");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_3_END, "action02");
    -- 火球攻击
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji01");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "action01");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_START, "gongji03");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_END, "action03");
   
    pGuai:setAnimation(DNDMonster.DEF_NORMAL);
    pGuaiSprite:playRepeat();
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20));
    pGuaiSprite:setMoverRadius(10);
    pGuai:setIsInit(true)
    return pGuai;
end

--endregion
