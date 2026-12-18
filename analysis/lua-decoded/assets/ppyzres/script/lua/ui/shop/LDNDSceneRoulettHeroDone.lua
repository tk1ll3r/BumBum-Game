--region LDNDSceneRoulettHeroDone.lua
--Author : sheng
--Date   : 2016/4/12
--此文件由[BabeLua]插件自动生成

LDNDSceneRoulettHeroDone = class("LDNDSceneRoulettHeroDone", function()
    return DNDScene:create()
end )

local m = LDNDSceneRoulettHeroDone
m.pLayout = nil

function LDNDSceneRoulettHeroDone:lInit(...)
    local args = {...}
    if #args < 2 then return end

    self.pLayout = args[1]
    local pImgFbshare = _.getImageViewByName(self.pLayout, 'imgFbshare')
    local pretendId = args[2]
    local iMainType = g_lglobal.tConstant.FB_MAINTYPE_HERO
    local targetVal = g_lglobal.tConstant.FB_VAL_HEROSHARE
    local shareType = g_lglobal.tConstant.FB_SHARE_TYPE_0

    g_lglobal:lCheckShowSdkShare(iMainType, pretendId, targetVal, shareType, pImgFbshare)
end

--endregion
