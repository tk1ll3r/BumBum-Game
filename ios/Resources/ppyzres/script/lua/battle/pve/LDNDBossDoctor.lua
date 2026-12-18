--region LDNDBossDoctor.lua
--Author : sheng
--Date   : 2016/1/15
--博士

LDNDBossDoctor = class("LDNDBossDoctor", function()
    return DNDBossDoctor:create()
end)

LDNDBossDoctor = LDNDBossDoctor.extend(LDNDMonster)

local m = LDNDBossDoctor

function LDNDBossDoctor:lOnEnter()    
end

function LDNDBossDoctor:lOnExit()
end

function LDNDBossDoctor:lCreate(aniName)
    local pGuai = LDNDBossDoctor.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite');

    pGuai:setIconName(aniName);
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName);
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT, "tiaoqi");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji_ready");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_REPEAT, "action");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "action01");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_START, "daozhao");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_BIG_END, "dazhao_action");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_CALL_MONSTER, "zhaohuan");
    pGuaiSprite:addAnimationToDict(DNDBossDoctor.DEF_ST_INVINCIBLE, "wudi_xiaoshi");
   
    pGuai:setAnimation(DNDMonster.DEF_NORMAL);
    pGuaiSprite:playRepeat();
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20));
    pGuaiSprite:setMoverRadius(10);
    pGuai:setIsInit(true)
    return pGuai;
end

--endregion
