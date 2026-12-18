-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/9/18
-- 此文件由[BabeLua]插件自动生成

LFacebookBtn = class("LFacebookBtn", function()
    return DNDScene:create(999)
end )

local m = LFacebookBtn
m.isOpen = false
m.pUILayer = nil
m.pKai = nil
m.pGuang = nil

-- 初始化函数
function LFacebookBtn:lInitUI()
    if self.pUILayer then return end
    self.pUILayer = TouchGroup:create()
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_zhujie_shejiao.json")
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        self.pUILayer:addWidget(pLayout)
        self.pLayout = pLayout
    end

    ----------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(self.pUILayer)

    self.isOpen = false
    local onMoveBtn = _.getButtonByName(self.pLayout, 'btnFacebook')
    local onGotoFacebookBtn = _.getButtonByName(self.pLayout, 'btnFb')
    local onGotoFacebookSdkBtn = _.getButtonByName(self.pLayout, 'btnFb02')

    onMoveBtn:addTouchEventListener(self:lOnMoveBtn())
    onGotoFacebookBtn:addTouchEventListener(self:lOnGotoFacebookWeb())
    onGotoFacebookSdkBtn:addTouchEventListener(self:lOnGotFacebookSdk())

    g_lglobal.tFbBtnAnima = { }
    if self.pKai == nil then
        self.pKai = ActionManager:shareManager():getActionByName('UI_zhujie_shejiao.json', 'kai')
        self.pKai:retain()
        table.insert(g_lglobal.tFbBtnAnima, self.pKai)
    end

    if self.pGuang == nil then
        self.pGuang = ActionManager:shareManager():getActionByName('UI_zhujie_shejiao.json', 'guan')
        self.pGuang:retain()
        table.insert(g_lglobal.tFbBtnAnima, self.pGuang)
    end

    if g_lglobal.tSDKConfig.SDK_MODE == 'VN' then
        onGotoFacebookBtn:addTouchEventListener(self:lOnGotFacebookShare())
        onGotoFacebookSdkBtn:addTouchEventListener(self:lOnGotFacebookInvite())
    end
end

function LFacebookBtn:lOnEnter()
    self:lInitUI()
end


-- 移动动画
function LFacebookBtn:lOnMoveBtn()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        if self.isOpen == false then
            self.pKai:play()
            self.isOpen = true
        else
            self.pGuang:play()
            self.isOpen = false
        end
    end
end

-- 跳转到facebook 的官网
function LFacebookBtn:lOnGotoFacebookWeb()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        local url = 'https://www.facebook.com/256941691367506/'
        if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
            CCApplication:sharedApplication():callJavaMethod(LUA_IOS_SDKID_URL, url);
        elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
            -- CCApplication:sharedApplication():callJavaMethod(10004, "lOnGotoFacebookWeb ");
            CCApplication:sharedApplication():callJavaMethod(22001, url);
        end
    end
end

-- 跳转到facebook 社交
function LFacebookBtn:lOnGotFacebookSdk()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end

        if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
            CCApplication:sharedApplication():callJavaMethod(LUA_IOS_SDKID_FB, 'fb');
        elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
            -- 安卓接口
            local pPlayer = g_lglobal:getAccount():getPlayer();
            -- CCApplication:sharedApplication():callJavaMethod(10004, "lOnGotFacebookSdk ");
            CCApplication:sharedApplication():callJavaMethod(31001, pPlayer:getPlayerId() .. "|" .. pPlayer:getPlayerName() .. "|" .. DNDUtil:getServerId());
        end
    end
end

-- 跳转到 facebook 分享
function LFacebookBtn:lOnGotFacebookShare()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        local t = nil
        local curLocal = 'VN'
        -- g_lglobal:getLocal()
        for k, v in pairs(g_lglobal.tViewFBe) do
            if v.type == 17 and v.area == curLocal then
                t = v
                break
            end
        end
        if t == nil then
            DNDUiHelper:showMessage('space error', 2);
        end

        local imageUri = t.pic
        local title = t.title
        local description = t.description
        local contentUrl = t.linkage
        local splitChar = "|";
        g_lglobal:lCallJavaSdkFun(10, imageUri .. splitChar .. title .. splitChar .. description .. splitChar .. contentUrl);
    end
end

-- 跳转到 facebook 邀请
function LFacebookBtn:lOnGotFacebookInvite()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        g_lglobal:lFriendInvite()
    end
end
-- endregion
