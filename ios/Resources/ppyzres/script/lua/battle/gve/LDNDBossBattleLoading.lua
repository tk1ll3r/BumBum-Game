-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/7/18
-- 此文件由[BabeLua]插件自动生成

LDNDBossBattleLoading = class("LDNDBossBattleLoading", function()
    return LDNDBossBattleLoading:create()
end )

function LDNDBossBattleLoading:lOnEnter()
    g_lglobal:lSetIsloadingScene(true)
end

function LDNDBossBattleLoading:lOnExit()
    g_lglobal:lSetIsloadingScene(false)
end


-- endregion
