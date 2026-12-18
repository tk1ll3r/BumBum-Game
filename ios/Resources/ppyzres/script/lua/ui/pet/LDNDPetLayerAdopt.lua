--region LDNDPetLayerAdopt.lua
--Author : sheng
--Date   : 2016/4/13
--此文件由[BabeLua]插件自动生成

LDNDPetLayerAdopt = class("LDNDPetLayerAdopt", function()
    return DNDScene:create()
end )

local m = LDNDPetLayerAdopt
m.pLayout = nil

function LDNDPetLayerAdopt:lInit(...)
    local args = {...}
    if #args < 2 then return end

    self.pLayout = args[1]
    local pImgFbshare = _.getImageViewByName(self.pLayout, 'imgFbshare')
    local petId = args[2]
    local iLevel = args[3]
    local iMainType = g_lglobal.tConstant.FB_MAINTYPE_CW
    local targetVal = "pet" .. petId
    local shareType = g_lglobal.tConstant.FB_SHARE_TYPE_7

    g_lglobal:lCheckShowSdkShare(iMainType, iLevel, targetVal, shareType, pImgFbshare)
end

--endregion
