--region LDNDBossIceFire.lua
--Author : sheng
--Date   : 2016/1/16
--冰火怪

LDNDBossIceFire = class("LDNDBossIceFire", function()
    return DNDBossIceFire:create()
end)

LDNDBossIceFire = LDNDBossIceFire.extend(LDNDMonster)

local m = LDNDBossIceFire

function LDNDBossIceFire:lOnEnter()    
end

function LDNDBossIceFire:lOnExit()
end

function LDNDBossIceFire:lCreate(aniName)
    local pGuai = LDNDBossIceFire.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite');

    pGuai:setIconName(aniName);
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName);
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk");
    -- 冰球攻击
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_2, "gongji01");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_2_END, "action01");
    -- 冰火球攻击
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_3, "gongji03");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_3_END, "action03");
    -- 火球攻击
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji02");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "action02");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_CALL_MONSTER, "gongji03");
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
