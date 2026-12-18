--region LDNDBossTrainConductor.lua
--Author : sheng
--Date   : 2016/1/16
--列车长

LDNDBossTrainConductor = class("LDNDBossTrainConductor", function()
    return DNDBossTrainConductor:create()
end)

LDNDBossTrainConductor = LDNDBossTrainConductor.extend(LDNDMonster)

local m = LDNDBossTrainConductor

function LDNDBossTrainConductor:lOnEnter()
end

function LDNDBossTrainConductor:lOnExit()
end

function LDNDBossTrainConductor:lCreate(aniName)
    local pGuai = LDNDBossTrainConductor.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite');

    pGuai:setIconName(aniName);
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName);
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_REPEAT, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "action");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_2, "zhuangji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_2_END, "action01");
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
