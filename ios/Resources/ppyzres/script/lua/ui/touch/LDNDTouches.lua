--region NewFile_1.lua
--Author : sevenstarsok
--Date   : 2016/5/27
--此文件由[BabeLua]插件自动生成

LDNDTouches = class("LDNDTouches", function()
    return {}
end);

m = LDNDTouches;

function LDNDTouches:lOnBind()
    --[[
    if g_lglobal.pTouchObj == nil and g_lglobal.bindSceneIsLand ~= nil then
        g_lglobal.pTouchObj = self;
    end
    --]]
end

--[[
在touch里重载这个方法，并且不更到旧版上去
--]]
function LSceneRoulette:lLockZh()
    return true;
end
--endregion
