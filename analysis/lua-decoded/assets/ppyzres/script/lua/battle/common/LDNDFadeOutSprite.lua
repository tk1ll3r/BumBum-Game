--region LDNDFadeOutSprite.lua
--Author : sheng
--Date   : 2016/1/20
--此文件由[BabeLua]插件自动生成

LDNDFadeOutSprite = class("LDNDFadeOutSprite", function()
    return DNDFadeOutSprite:create()
end)

local m = LDNDFadeOutSprite
m.pSelfNode = nil

function LDNDFadeOutSprite:lOnEnter()
    self.pSelfNode = clscast(self, 'CCNode')
    local pChara = self:getChara()

    if nil ~= pChara and true == pChara:getIsHide() then
        local pMyHero = g_lglobal:getBattleGlobal():getMyHero()

        if pMyHero:getCamp() == pChara:getCamp() then
            DNDUiHelper:setOpacity(self, 128)
        else
            _.setVisible(self, false)
        end
    end

    local callback = function()
        self:lOnDelayFadeOut()
    end
    local y = self:getheight2() * 0.5
    local pMoveBy = CCMoveBy:create(1.2, ccp(0, y))
    local pFunc = CCCallFunc:create(callback)
    local pDelay = CCDelayTime:create(1.0)
    local pArr = CCArray:create()
    self.pSelfNode:runAction(pMoveBy)
    _.scheduleOnce(self, callback, 1.0)
end

function LDNDFadeOutSprite:lOnDelayFadeOut()
    DNDUiHelper:fadeOut(self.pSelfNode, 1.0)
    _.removeFromParentAndCleanup(self)
end
--endregion
