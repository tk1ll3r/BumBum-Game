--region LDNDMonsterGod.lua
--Author : sheng
--Date   : 2016/1/4
--新手关BOSS

LDNDMonsterGod = class("LDNDMonsterGod", function()
    return DNDMonsterGod:create()
end)

LDNDMonsterGod = LDNDMonsterGod.extend(LDNDMonster)

local m = LDNDMonsterGod

function LDNDMonsterGod:lOnEnter()
end

function LDNDMonsterGod:lOnExit()
end
--endregion
