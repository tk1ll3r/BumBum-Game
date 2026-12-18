--region LDNDBossOctopus.lua
--Author : sheng
--Date   : 2016/1/16
--大章鱼

LDNDBossOctopus = class("LDNDBossOctopus", function()
    return DNDBossOctopus:create()
end)

LDNDBossOctopus = LDNDBossOctopus.extend(LDNDMonster)

local m = LDNDBossOctopus

function LDNDBossOctopus:lOnEnter()    
end

function LDNDBossOctopus:lOnExit()
end

function LDNDBossOctopus:lCreate(aniName)
    local pGuai = LDNDBossOctopus.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite');

    pGuai:setIconName(aniName);
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName);
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL_2, "daiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT, "gongji");        -- 跳起来震屏
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_2, "gongji02");    -- 下潜
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji02");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_REPEAT, "gongji01");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "gongji01");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_ANGRY, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MELEE_1, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MELEE_2, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MELEE_3, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_CALL_MONSTER, "tu");

    pGuai:setAnimation(DNDMonster.DEF_NORMAL);
    pGuaiSprite:playRepeat();
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20));
    pGuaiSprite:setMoverRadius(10);
    -- 特殊处理，在水下面一些
    pGuaiSprite:getArmature():setPosition(ccp(0, -60));
    pGuai:setIsInit(true)
    return pGuai;
end

--endregion
