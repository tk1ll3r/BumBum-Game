--region LDownloadResView.lua
--Author : sheng
--Date   : 2016/3/1
--下载资源包界面

LDownloadResView = class("LDownloadResView", function()
    return DNDScene:create(999)
end )

local m = LDownloadResView
m.tMsgUuid = {}
m.iTotalSize = 0
m.iBtnPercent = 0
-- 解压缩检查
m.isCheckUnZip = false
m.isDelayShow = true
--强制更新状态
m.isForceUpdate = false
m.isDownLoad = true
m.isDownloading = false
m.isDec = true
m.isSendReward = false
m.pUILayer = nil
m.pTipsPanel = nil
m.pTipsBtnPanel = nil
m.pLoadingPanel = nil
m.pLoadingBtnPanel = nil
m.pLoadingBar = nil
m.pTipsLabel = nil
m.pProcessLabel = nil
m.pCountLabel = nil
m.btnClose = nil
m.btnBackground = nil
m.btnCancel = nil
-- 入口按钮进度条
m.pBtnProgress = nil
m.downloadComplete = nil
m.needDownloadCallback = nil

m.FILE_NAME = "ingameversion.json"
m.PHPFILE_NAME = "getInGameVerJson.php"

m.DOWNLOAD_STATUS_INIT          = 0
m.DOWNLOAD_STATUS_START         = 1
m.DOWNLOAD_STATUS_DOWNLOAD_XML  = 2
m.DOWNLOAD_STATUS_NOTIFY        = 3
m.DOWNLOAD_STATUS_DOWNLOAD_PACK = 4
m.DOWNLOAD_STATUS_UNCOMPRESS    = 5
m.DOWNLOAD_STATUS_CHECK         = 6

m.PROCESS_START = 1     --开始下载
m.PROCESS_CONFIRM = 2   --确认下载
m.PROCESS_CANCEL = 3    --取消下载
m.PROCESS_CHECK = 4     --查检下载
m.PROCESS_CONTINUE = 5  --继续下载

m.isCanExit = false


-- 初始化函数
function LDownloadResView:lInit(isInitUI)
    if true == isInitUI then self:lInitUI() end

    local callback = function() 
        self:lUpdateNotify(g_lglobal.pSysMessge:getParams()) 
    end

    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_DOWNLOAD_UPDATENOTIFY, callback))
end

function LDownloadResView:lInitMsg()
    local that = self
    local callback2 = function()
        if that.isCanExit == true then
            local run = function()
                _.removeFromParentAndCleanup(that)
            end
            _.scheduleOnce(that, run, 0.1)
        end
    end
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_CLOSE_LAYOUT, callback2))
end

function LDownloadResView:lInitUI()
    local pLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW  .. "UI_tishilan_download.json")
    if nil == pLayer then return end

    pLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
    pLayer:setPositionX(-DNDUtil:getXEdgeCut())
    pLayer:setPositionY(-DNDUtil:getYEdgeCut())
    self.pUILayer = TouchGroup:create()
    self.pUILayer:addWidget(pLayer)
    _.addChild(self, self.pUILayer)    

    self.pTipsPanel = _.getPanelByName(pLayer, 'panelZi')
    self.pTipsBtnPanel = _.getPanelByName(pLayer, 'panelAn')
    self.pLoadingPanel = _.getPanelByName(pLayer, 'panelload' )
    self.pLoadingBtnPanel = _.getPanelByName(pLayer, 'panelAn2')
    self.pTipsPanel:setVisible(true)
    self.isCanExit = true
    self.pTipsBtnPanel:setVisible(true)
    self.pLoadingPanel:setScale(0)
    self.pLoadingBtnPanel:setScale(0)
    -- 奖品
    local pPrizeImg = _.getImageViewByName(pLayer, 'imgHD')
    local icon = _.getImageViewByName(pPrizeImg, 'imgItme')
    local num = _.getLabelAtlasByName(pPrizeImg, 'labelNun')
    local prizeData = { }
    if g_lglobal.tSDKConfig.SDK_MODE == 'ID' and g_lglobal.tSDKConfig.SDK_DOWNLOAD_GOOS ~= nil then
        prizeData.param_val = g_lglobal.tSDKConfig.SDK_DOWNLOAD_GOOS[1]
        prizeData.param_val_num = g_lglobal.tSDKConfig.SDK_DOWNLOAD_GOOS[2]
        num:setVisible(true)
        num:setStringValue(prizeData.param_val_num)
    else
        prizeData = g_lglobal.lGetPrizeData(g_lglobal.tConstant.ITEM_KEY_DOWNLOAD)
    end
    local pGoods = DNDGoods:create(prizeData.param_val, true)
    _.addNode(icon, pGoods)

    -- 关闭按钮
    self.btnClose = _.getButtonByName(pLayer, 'btnClose')
    -- 确认下载按钮
    local btnQueding = _.getButtonByName(pLayer, 'btnQueding')
    _.bindEvent(btnQueding, self:lOnBtnQuedingClick())
    _.delayBtn(btnQueding, 1)
    -- 后台下载按钮
    self.btnBackground = _.getButtonByName(pLayer, 'btnBackground')
    -- 取消下载按钮
    self.btnCancel = _.getButtonByName(pLayer, 'btnCancel')

    if true == self.isForceUpdate then
        self:lDisabledBtn()
    else
        _.bindEvent(self.btnClose, self:lOnBtnCloseClick())
        _.bindEvent(self.btnBackground, self:lOnBtnBackgroundClick())
        _.bindEvent(self.btnCancel, self:lOnBtnCancelClick())
    end

    local pLabel = _.getLabelByName(self.pTipsPanel, 'txtZi')
    local str = string.format(_.getStringValue(pLabel), g_lglobal.tSDKConfig.SDK_SHOW_DOWNLOAD)
    pLabel:setText(str)
    -- 进度条
    self.pLoadingBar = _.getLoadingBarByName(pLayer, 'barLoad')
    self.pLoadingBar:setPercent(3)
    -- 下载进程信息
    self.pTipsLabel = _.getLabelByName(self.pLoadingPanel, 'txtZi')
    self.pTipsLabel:setText("")
    -- 下载进度显示
    self.pProcessLabel = _.getLabelBMFontByName(pLayer, 'BitmapLabel_57')
    self.pProcessLabel:setText("0 %")
    -- 下载字节显示
    self.pCountLabel = _.getLabelByName(pLayer, 'txtShu')
    self.pCountLabel:setText("")

    self.pUILayer:setTouchPriority(-103)
    g_lglobal:setTouchLayerIsTouch(false)
    g_lglobal.isHaveDownloadLayout = true
end

function LDownloadResView:lOnExit()
    g_lglobal:setTouchLayerIsTouch(true)
    g_lglobal.isHaveDownloadLayout = false

    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = {}
end 

function LDownloadResView:lDisabledBtn()
    _.setTouchEnabled(self.btnClose, false, false)
    _.setTouchEnabled(self.btnBackground, false, false)
    _.setTouchEnabled(self.btnCancel, false, false)
end

-- 确认下载对话框
function LDownloadResView:lShowConfirm(iSize)
    local callback = function() self:lStartLoading() end
    local pConfirm = LDownloadConfirm.new()
    pConfirm.iTotalSize = iSize
    pConfirm.pOKCallback = callback
    pConfirm:lInit()
end

-- 开始下载
function LDownloadResView:lStartLoading()
    self.isCanExit = false
    self.pTipsPanel:setScale(0)
    self.pTipsBtnPanel:setScale(0)
    self.pLoadingPanel:setVisible(true)
    self.pLoadingBtnPanel:setVisible(true)
    self.pLoadingPanel:setScale(1)
    self.pLoadingBtnPanel:setScale(1)
    if nil ~= self.pBtnProgress then
        self.pBtnProgress:getParent():setVisible(true)
    end

    self.isDownLoad = true
    self.isDownloading = true

    -- 正在解压缩不需要发送确认下载消息
    --if false == self.isCheckUnZip then
        -- 确定下载
        self:lSendDownloadMsg(self.PROCESS_CONFIRM)
        -- 设置下载状态
        self:lUpdateGlobalStutus(true)
    --end
end

function LDownloadResView:lOnBtnCloseClick()
    return function(pSender, eventType)
        if eventType ~= TOUCH_EVENT_ENDED then return end
        if true == self.isDownloading then
            g_lglobal:lSetIsBgDownload(true)
            _.setScale(self, 0)
            g_lglobal:setTouchLayerIsTouch(true)
        else
            _.removeFromParentAndCleanup(self)
        end
    end
end

function LDownloadResView:lOnBtnQuedingClick()
    return function(pSender, eventType)
        if eventType ~= TOUCH_EVENT_ENDED then return end
        if true == g_lglobal:lGetIsBgDownload() then 
            self:lStartLoading()
            if self.iBtnPercent > 0 then
                self.isCheckUnZip = true
                self.iTotalSize = g_lglobal.iDownloadTotalSize
                self.pProcessLabel:setText(string.format("%0.2f%%", self.iBtnPercent))
                self.pLoadingBar:setPercent(self.iBtnPercent)
                self:lShowCancelOrContinue(self.btnCancel, false)
            end
        else
             -- 显示提示下载，资源包的大小等信息
            self:lSendDownloadMsg(self.PROCESS_START, self.FILE_NAME, self.PHPFILE_NAME)
            _.delayBtn(pSender, 5)
        end

       
    end
end

function LDownloadResView:lOnBtnBackgroundClick()
    return function(pSender, eventType)
        if eventType ~= TOUCH_EVENT_ENDED then return end
        g_lglobal:lSetIsBgDownload(true)
        _.setScale(self, 0)
        g_lglobal:setTouchLayerIsTouch(true)
    end
end

function LDownloadResView:lOnBtnCancelClick()
    return function(pSender, eventType)
        if eventType ~= TOUCH_EVENT_ENDED then return end
        local btn = clscast(pSender, 'Button')
        local fntCancel = clscast(btn:getChildByName('fntCancel'), 'CCNode')
        local fntContinue = clscast(btn:getChildByName('fntContinue'), 'CCNode')
        if true == fntCancel:isVisible() then
            self:lShowCancelOrContinue(btn, false)
            -- 取消下载
            self:lSendDownloadMsg(self.PROCESS_CANCEL)
            -- 设置下载状态
            self:lUpdateGlobalStutus(false)
        else
            self:lShowCancelOrContinue(btn, true)
            self:lSendDownloadMsg(self.PROCESS_CONTINUE)
            -- 设置下载状态
            self:lUpdateGlobalStutus(true)
        end
    end
end

function LDownloadResView:lShowCancelOrContinue(btn, isShow)
    local fntCancel = clscast(btn:getChildByName('fntCancel'), 'CCNode')
    local fntContinue = clscast(btn:getChildByName('fntContinue'), 'CCNode')
    fntCancel:setVisible(true == isShow)
    fntContinue:setVisible(false == isShow)
end

function LDownloadResView:lShow()
    g_lglobal:setTouchLayerIsTouch(false)
    _.setScale(self, 1)
end

function LDownloadResView:lUpdateGlobalStutus(isDownload)
    -- 设置下载状态
    g_lglobal.isDownloadRes = isDownload
end

function LDownloadResView:lSendDownloadMsg(iType, sParamG, sParamH)
    local pSysMsg = g_lglobal:getSysMsg()
    local params = clscast(pSysMsg, 'DNDSysMessage'):getParamsTpl()
    params.iParamA = iType
    if nil ~= sParamG then params.sParamG = sParamG end
    if nil ~= sParamH then params.sParamH = sParamH end
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_DOWNLOAD_RES, params)
end

function LDownloadResView:lDownloadComplete()
    return function()
        -- 下载完成，请求奖励
        local pData = LNetGetReward.new()
        pData.iRewardType = 9
        lSend(pData, self, false)
        
        -- 设置下载状态
        self:lUpdateGlobalStutus(false)

        if nil ~= self.downloadComplete then self.downloadComplete() end
        _.removeFromParentAndCleanup(self)
        g_lglobal:lSetIsBgDownload(false)
        -- 下载完成标识
        g_lglobal:lSetIsDownloadComplete(true)
    end
end

-- 检查是否需要下载
function LDownloadResView:lCheckNeedDownload(callback)
    self.needDownloadCallback = callback
    self:lSendDownloadMsg(self.PROCESS_CHECK, self.FILE_NAME, self.PHPFILE_NAME)
end

function LDownloadResView:lUpdateNotify(params)
    local downloadType = params.iParamA
    local progress = params.iParamB
    local iTotalSize = params.iParamC
    local iProcessSize = params.iParamD

    if downloadType == self.DOWNLOAD_STATUS_CHECK then
        if nil ~= self.needDownloadCallback then
            self.needDownloadCallback(progress == 1)
        end

    elseif downloadType == self.DOWNLOAD_STATUS_NOTIFY then
        if false == self.isDownloading then
            self.iTotalSize = iTotalSize
            g_lglobal.iDownloadTotalSize = iTotalSize

            -- [[
            if iTotalSize <= 0 then 
                self:lStartLoading();
                --_.removeFromParentAndCleanup(self)
                return 
            end
            --]]

            self:lShowConfirm(iTotalSize)
        end

    elseif downloadType == self.DOWNLOAD_STATUS_DOWNLOAD_PACK then
        if true == self.isDownLoad and progress > 0 and progress < 100 then
            self.pTipsLabel:setText(g_lglobal:getClientText("E_SYSTEM_LOADING_DOWN"))
            self.isDownLoad = false
        end

        if false == self.isDownLoad then
            self.pTipsLabel:setText(g_lglobal:getClientText("E_SYSTEM_LOADING_DOWN"))
            self.pProcessLabel:setText(string.format("%0.2f%%", progress))
            self.pLoadingBar:setPercent(progress)
            if iProcessSize > self.iTotalSize then iProcessSize = self.iTotalSize end
            self:lShowCountLabel(iProcessSize, self.iTotalSize)
            if nil ~= self.pBtnProgress then self.pBtnProgress:setPercent(progress) end
        end

    elseif downloadType == self.DOWNLOAD_STATUS_UNCOMPRESS then
        if true == self.isDec and progress > 0 and progress < 100 then
            if true == self.isCheckUnZip then
                self.isDelayShow = true
                _.scheduleOnce(self, function() self:lDelayShowStartLoading() end, 1.5)
            end

            self:lDisabledBtn()
            self.pTipsLabel:setText(g_lglobal:getClientText("E_SYSTEM_LOADING_UNZIP"))
            self.isDec = false
        end

        if false == self.isDec then
            self.pTipsLabel:setText(g_lglobal:getClientText("E_SYSTEM_LOADING_UNZIP"))
            self.pProcessLabel:setText(string.format("%0.2f%%", progress))
            self.pLoadingBar:setPercent(progress)
            self:lShowCountLabel(iProcessSize, iTotalSize)
            self.pCountLabel:setVisible(false)
            if nil ~= self.pBtnProgress then self.pBtnProgress:setPercent(progress) end
        end

        -- 下载解压完成，关闭面板
        if false == self.isSendReward and progress >= 100 and iProcessSize == 0 and iTotalSize == 0 then
            self.isDelayShow = false
            self.isSendReward = true
            _.scheduleOnce(self, self:lDownloadComplete(), 2.0)
        end

    elseif downloadType == self.DOWNLOAD_STATUS_INIT then
        progress = progress * 0.5
        self.pTipsLabel:setText(g_lglobal:getClientText("E_SYSTEM_LOADING_UPDATE_CHECK"))
        self.pLoadingBar:setPercent(progress)
        if nil ~= self.pBtnProgress and self.pBtnProgress:getPercent() <= 0 then 
            self.pBtnProgress:setPercent(progress) 
        end

    elseif downloadType == self.DOWNLOAD_STATUS_DOWNLOAD_XML then
        progress = progress * 0.5 + 50
        self.pLoadingBar:setPercent(progress)
    end
end

function LDownloadResView:lDelayShowStartLoading()
    if false == self.isDelayShow then 
        _.removeFromParentAndCleanup(self)
        return 
    end
     
     self:lStartLoading()
     _.setScale(self, 1)
end

-- 显示下载字节数
function LDownloadResView:lShowCountLabel(iProcessSize, iTotalSize)
    local c = 1024 * 1024
    local str = ""

    if iTotalSize > c then
        if iProcessSize > c then
            str = string.format("%.2fMB/%.2fMB", iProcessSize / c, iTotalSize / c)
        else
            str = string.format("%.2fKB/%.2fMB", iProcessSize / 1024, iTotalSize / c)
        end
    
    elseif iTotalSize > 1024 then
        str = string.format("%.2fKB/%.2fKB", iProcessSize / 1024, iTotalSize / 1024)

    else
        str = string.format("%dB/%dB", iProcessSize, iTotalSize)
    end

    self.pCountLabel:setText(str)
end

--endregion
