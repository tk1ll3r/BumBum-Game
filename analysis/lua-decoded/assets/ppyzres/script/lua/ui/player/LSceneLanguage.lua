-- region LSceneLanguage.lua
-- Author : sheng
-- Date   : 2016/4/6
-- 切换语言
LSceneLanguage = class("LSceneLanguage", function()
    return DNDScene:create()
end )
local m = LSceneLanguage
m.pLayout = nil

m.KEY_SHARED_USER = "current_language_"

function LSceneLanguage:lInit()
    local pUILayer = TouchGroup:create()

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_genghuantouxiang_yuyan.json")
    if nil ~= pLayout then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        pUILayer:addWidget(pLayout)
        self.pLayout = pLayout
    end

    local pNode = clscast(self, "CCNode")
    pNode:addChild(pUILayer)
    CCDirector:sharedDirector():getRunningScene():addChild(pNode)
    return false
end

function LSceneLanguage:lOnEnter()
    local onBtnCloseClick = function(pSender, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        _.removeFromParentAndCleanup(self)
    end

    -- 选择语言
    local onBtnLanClick = function(pSender, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        self:lOnChangeLan(clscast(pSender, 'Button'))
    end

    local btnClose = _.getButtonByName(self.pLayout, 'btnClose')
    _.bindEvent(btnClose, onBtnCloseClick)

    -- 获取当前语言
    local lan = self:lGetCurrLanguage()
    local isCheck = false;
    for i = 1, 2 do
        local btn = _.getButtonByName(self.pLayout, 'imgSetting0' .. i)
        btn:setTag(i)

        local labelFnt = _.getLabelBMFontByName(btn, 'Labelon')
        local str = 'E_LAN_' .. g_lglobal.tSDKConfig.LAN_TAB[i];
        labelFnt:setText(g_lglobal:getClientText(str))

        isCheck = lan == g_lglobal.tSDKConfig.LAN_TAB[i] and true or false;
        if isCheck == false then
            _.bindEvent(btn, onBtnLanClick)
        end

        local chb = _.getCheckBoxByName(btn, 'chbDLrencent')
        chb:setSelectedState(true)
        chb:setTouchEnabled(false)
        chb:setVisible(isCheck)
    end
end

function LSceneLanguage:lOnExit()
end

function LSceneLanguage:lOnChangeLan(btn)
    local panel = LSceneLanguageDownload.new()
    panel.iLan = g_lglobal.tSDKConfig.LAN_TAB[btn:getTag()];
    CCDirector:sharedDirector():getRunningScene():addChild(clscast(panel, 'CCNode'))
end

-- 获取当前语言
function LSceneLanguage:lGetCurrLanguage()
    local key = LSceneLanguage.KEY_SHARED_USER
    -- .. g_lglobal:getAccount():getPlayer():getPlayerId()
    local lan = CCUserDefault:sharedUserDefault():getStringForKey(key)
    if lan == nil or lan == "" then lan = g_lglobal.tSDKConfig.LAN_DEFAULT end

    return lan;
end

function LSceneLanguage:lSetCurrLanguage(lan)
    if g_lglobal.tSDKConfig.SDK_MODE == 'ID' then
        if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
            CCApplication:sharedApplication():callJavaMethod(LUA_IOS_SDKID_LG, lan);
        elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
            -- 安卓接口
            CCApplication:sharedApplication():callJavaMethod(31006, lan);
        end
    end

    local key = LSceneLanguage.KEY_SHARED_USER
    -- .. g_lglobal:getAccount():getPlayer():getPlayerId()
    CCUserDefault:sharedUserDefault():setStringForKey(key, lan)
end
-- endregion
