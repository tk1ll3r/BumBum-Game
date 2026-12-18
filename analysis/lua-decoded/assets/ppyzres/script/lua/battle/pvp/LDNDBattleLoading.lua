-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/10/28
-- 此文件由[BabeLua]插件自动生成
LDNDBattleLoading = class("LDNDBattleLoading", function()
    return LDNDBattleLoading:create()
end )

function LDNDBattleLoading:lOnEnter()
    g_lglobal:lSetIsloadingScene(true)
end

function LDNDBattleLoading:lInitBattleMode()
    local layer = clscast(self:getPUILayer(), 'TouchGroup')
    -- 地图
    local mapImage = layer:getWidgetByName("imgDtSmallBg")
    mapImage = clscast(mapImage, 'ImageView')
    local mapInfo = g_lglobal:getMapInfoById(g_lglobal.iPvpRoomMapId)
    if mapInfo then
        local path = UI_NORMAL_PATH .. 'ditu/small/' .. mapInfo.mapCode .. '.jpg'
        mapImage:loadTexture(path)
    end

    self:setPointByIndex(0, 0)
    self:setPointByIndex(1, 1)
    self:setPointByIndex(2, 2)
    self:setPointByIndex(3, 3)


    return g_lglobal.tConstant.NOT_IMPL
end

function LDNDBattleLoading:lOnExit()
    g_lglobal:lSetIsloadingScene(false)
end

-- endregion
