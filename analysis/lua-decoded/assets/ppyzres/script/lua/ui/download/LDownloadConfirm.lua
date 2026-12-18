-- region LDownloadConfirm.lua
-- Author : sheng
-- Date   : 2016/3/1
-- 下载确认对话框


LDownloadConfirm = class("LDownloadConfirm", function()
    return DNDScene:create(999)
end )

local m = LDownloadConfirm
m.iTotalSize = 0
m.pUILayer = nil
m.pOKCallback = nil

-- 初始化函数
function LDownloadConfirm:lInit()
    local pLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_tishilan_downtan.json")
    if nil == pLayer then return end

    pLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
    pLayer:setPositionX(- DNDUtil:getXEdgeCut())
    pLayer:setPositionY(- DNDUtil:getYEdgeCut())
    self.pUILayer = TouchGroup:create()
    self.pUILayer:addWidget(pLayer)
    local pLNode = clscast(self, 'CCNode')
    pLNode:addChild(self.pUILayer)
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode,1000)
    pLNode:setOrderOfArrival(1000);

    local btnClose = _.getButtonByName(pLayer, 'btnClose')
    _.bindEvent(btnClose, self:lOnBtnCloseClick())
    local btnQueding = _.getButtonByName(pLayer, 'btnChongzhi')
    _.bindEvent(btnQueding, self:lOnBtnQuedingClick())

    -- 显示资源包的大小
    local strSize = ""
    local c = 1024 * 1024
    if self.iTotalSize < c then
        strSize = string.format("%0.2fKB", self.iTotalSize/1024)
    else
        self.iTotalSize = self.iTotalSize / c
        strSize = string.format("%0.2fMB", self.iTotalSize)
    end
    local pTxtSize = _.getLabelByName(pLayer, 'txtMsgZi_0_1')
    pTxtSize:setText(strSize)

    self.pUILayer:setTouchPriority(-104)
end

function LDownloadConfirm:lOnBtnCloseClick()
    return function(pSender, eventType)
        if eventType ~= TOUCH_EVENT_ENDED then return end
        _.removeFromParentAndCleanup(self)
    end
end

function LDownloadConfirm:lOnBtnQuedingClick()
    return function(pSender, eventType)
        if eventType ~= TOUCH_EVENT_ENDED then return end
        if nil ~= self.pOKCallback then self.pOKCallback() end
        _.removeFromParentAndCleanup(self)
    end
end

-- endregion
