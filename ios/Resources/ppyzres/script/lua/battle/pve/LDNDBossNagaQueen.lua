--region LDNDBossNagaQueen.lua
--Author : sheng
--Date   : 2016/1/15
--娜迦女王

LDNDBossNagaQueen = class("LDNDBossNagaQueen", function()
    return DNDBossNagaQueen:create()
end)

LDNDBossNagaQueen = LDNDBossNagaQueen.extend(LDNDMonster)

local m = LDNDBossNagaQueen

function LDNDBossNagaQueen:lOnEnter()
end

function LDNDBossNagaQueen:lOnExit()
end

function LDNDBossNagaQueen:lCreate(aniName)
    local pGuai = LDNDBossNagaQueen.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite');

    pGuai:setIconName(aniName);
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName);
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_REPEAT, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "action");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_START, "gongji_shifa");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_END, "action1");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_CALL_MONSTER, "zhaohuan");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TREATMENT, "jiaxue");
   
    pGuai:setAnimation(DNDMonster.DEF_NORMAL);
    pGuaiSprite:playRepeat();
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20));
    pGuaiSprite:setMoverRadius(10);
    pGuai:setIsInit(true)
    return pGuai;
end

--endregion
