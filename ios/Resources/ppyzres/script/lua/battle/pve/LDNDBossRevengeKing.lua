--region LDNDBossRevengeKing.lua
--Author : sheng
--Date   : 2016/1/16
--复仇的帝王

LDNDBossRevengeKing = class("LDNDBossRevengeKing", function()
    return DNDBossRevengeKing:create()
end)

LDNDBossRevengeKing = LDNDBossRevengeKing.extend(LDNDMonster)

local m = LDNDBossRevengeKing

function LDNDBossRevengeKing:lOnEnter()
end

function LDNDBossRevengeKing:lOnExit()
end

function LDNDBossRevengeKing:lCreate(aniName)
    local pGuai = LDNDBossRevengeKing.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite');

    pGuai:setIconName(aniName);
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName);
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL_2, "daiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_WIN, "win");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_ITEMSKILL, "daoju");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT, "gongji01");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_REPEAT, "gongji01");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "action");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_START, "gongji01");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_REPEAT, "gongji01");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_END, "gongji01");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_CALL_MONSTER, "zhaohuan");

    pGuai:setAnimation(DNDMonster.DEF_NORMAL);
    pGuaiSprite:playRepeat();
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20));
    pGuaiSprite:setMoverRadius(10);
    pGuai:setIsInit(true)
    return pGuai;
end
--endregion
