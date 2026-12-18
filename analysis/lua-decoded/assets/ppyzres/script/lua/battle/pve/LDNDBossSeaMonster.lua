--region LDNDBossSeaMonster.lua
--Author : sheng
--Date   : 2016/1/16
--鱼妖

LDNDBossSeaMonster = class("LDNDBossSeaMonster", function()
    return DNDBossSeaMonster:create()
end)

LDNDBossSeaMonster = LDNDBossSeaMonster.extend(LDNDMonster)

local m = LDNDBossSeaMonster

function LDNDBossSeaMonster:lOnEnter()
    self.pSelfChara = clscast(self, 'DNDCharacter')
    self.pSelfSprite = clscast(self, 'DNDSprite')
    self.pSelfNode = clscast(self, 'CCNode')
end

function LDNDBossSeaMonster:lOnExit()
end

function LDNDBossSeaMonster:lCreate(aniName)
    local pGuai = LDNDBossSeaMonster.new()
    local pGuaiSprite = clscast(pGuai, 'DNDSprite');

    pGuai:setIconName(aniName);
    pGuaiSprite:initArmature(UI_PATH_CHARACTER .. aniName);
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_NORMAL, "daiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_MOVE, "walk");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_START, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_REPEAT, "gongji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_END, "action");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_2, "gongji1");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_SHOOT_2_END, "action1");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT, "beiji");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_HURT_AIR, "beiji_air");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_TOGHOST, "death");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_RUSH_TO_CAVE, "chongzhuang");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_RUSH_TO_CAVE_START, "chongzhuang1");
    pGuaiSprite:addAnimationToDict(DNDMonster.DEF_RUSH_TO_CAVE_END, "action2");

    pGuai:setAnimation(DNDMonster.DEF_NORMAL);
    pGuaiSprite:playRepeat();
    pGuaiSprite:setMoverCenter(b2Vec2(0, 20));
    pGuaiSprite:setMoverRadius(10);
    pGuai:setIsInit(true)
    return pGuai;
end
--endregion
