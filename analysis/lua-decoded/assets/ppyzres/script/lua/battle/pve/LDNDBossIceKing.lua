--region LDNDBossIceKing.lua
--Author : sheng
--Date   : 2016/1/16
--冰妖王(冰女)

LDNDBossIceKing = class("LDNDBossIceKing", function()
    return DNDBossIceKing:create()
end)

LDNDBossIceKing = LDNDBossIceKing.extend(LDNDMonster)

local m = LDNDBossIceKing

function LDNDBossIceKing:lOnEnter()
end

function LDNDBossIceKing:lOnExit()
end

function LDNDBossIceKing:lCreate(aniName)
    local pGuai = LDNDBossIceKing.new()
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

    pGuai:setAnimation(DNDMonster.DEF_NORMAL);
    pGuaiSprite:playRepeat();
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20));
    pGuaiSprite:setMoverRadius(10);
    pGuai:setIsInit(true)
    return pGuai;
end
--endregion
