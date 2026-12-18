--region LBattleIcon.lua
--Author : sheng
--Date   : 2016/3/7
--战阶图标

LBattleIcon = class("LBattleIcon", function()
    return DNDScene:create()
end )

local m = LBattleIcon
m.iIntegral = 0

function LBattleIcon:lOnEnter()
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_NORMAL_PATH .. "imgTTicon_Small.plist")
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_wanjiach_battleIcon.json")
    local pIcon = clscast(_.getImageViewByName(pLayout, 'imgZZicon'):clone(), 'ImageView')
    local pLevelLabel = _.getLabelAtlasByName(pIcon, 'nlbLevel')
    _.addChild(self, pIcon)

    local iLevel = g_lglobal.lGetKingPhasesLevel(self.iIntegral)
    local data = g_lglobal.lGetKingPhasesData(iLevel)
    -- 显示图标
    pIcon:loadTexture(data.icon .. "_s.png", UI_TEX_TYPE_PLIST)
    -- 显示等级
    pLevelLabel:setStringValue(tostring(iLevel))
end

--endregion
