-- region LSceneLanguageDownload.lua
-- Author : sheng
-- Date   : 2016/3/1
-- 下载语言包界面

LSceneLanguageDownload = class("LSceneLanguageDownload", function()
    return DNDScene:create()
end )

local m = LSceneLanguageDownload
m.tMsgUuid = { }
m.iTotalSize = 0
m.iLan = 'EN'
m.isDownLoad = true
m.isDownloading = false
m.isDec = true
m.pUILayer = nil
m.pLoadingPanel = nil
m.pLoadingBar = nil
m.pTipsLabel = nil
m.pBarDesc = nil
m.pProcessLabel = nil
m.pCountLabel = nil
m.btnQueding = nil
m.btnCancel = nil

m.FILE_NAME = "ingamelanversion.json"
m.PHPFILE_NAME = "getInGameLanVerJson.php"
m.SO_NAME = "language.so"

m.DOWNLOAD_STATUS_INIT = 0
m.DOWNLOAD_STATUS_START = 1
m.DOWNLOAD_STATUS_DOWNLOAD_XML = 2
m.DOWNLOAD_STATUS_NOTIFY = 3
m.DOWNLOAD_STATUS_DOWNLOAD_PACK = 4
m.DOWNLOAD_STATUS_UNCOMPRESS = 5
m.DOWNLOAD_STATUS_CHECK = 6

m.PROCESS_START = 1     -- 开始下载
m.PROCESS_CONFIRM = 2   -- 确认下载
m.PROCESS_CANCEL = 3    -- 取消下载
m.PROCESS_CHECK = 4     -- 查检下载
m.PROCESS_CONTINUE = 5  -- 继续下载
m.PROCESS_ST_AND_DEL = 6-- 开始下载，并且删除.so文件


function LSceneLanguageDownload:lOnEnter()
    local pLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_tishilan_gadmaaan.json")
    if nil == pLayer then return end

    local lan = LSceneLanguage:lGetCurrLanguage()
    self.SO_NAME = lan..self.SO_NAME;

    pLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
    pLayer:setPositionX(- DNDUtil:getXEdgeCut())
    pLayer:setPositionY(- DNDUtil:getYEdgeCut())
    self.pUILayer = TouchGroup:create()
    self.pUILayer:addWidget(pLayer)
    _.addChild(self, self.pUILayer)

    self.pLoadingPanel = _.getPanelByName(pLayer, 'panelload')
    self.pLoadingPanel:setVisible(false)

    self.pTipsLabel = _.getLabelByName(pLayer, 'txtZi')
    self.pTipsLabel:setVisible(true)
    self.pTipsLabel:setText(g_lglobal:getClientText('CHANGE_LANGUAGE_CONFIRM'))

    -- 确定按钮
    self.btnQueding = _.getButtonByName(pLayer, 'btnQueding')
    _.bindEvent(self.btnQueding, self:lOnBtnQuedingClick())
    -- 取消下载按钮
    self.btnCancel = _.getButtonByName(pLayer, 'btnQuxiao')
    _.bindEvent(self.btnCancel, self:lOnBtnCancelClick())

    -- 进度条
    self.pLoadingBar = _.getLoadingBarByName(pLayer, 'barLoad')
    self.pLoadingBar:setPercent(3)
    -- 下载进程信息
    self.pBarDesc = _.getLabelByName(self.pLoadingPanel, 'txtBar')
    self.pBarDesc:setText("")
    -- 下载进度显示
    self.pProcessLabel = _.getLabelBMFontByName(pLayer, 'BitmapLabel_57')
    self.pProcessLabel:setText("0 %")
    -- 下载字节显示
    self.pCountLabel = _.getLabelByName(pLayer, 'txtShu')
    self.pCountLabel:setText("")

    local callback = function()
        self:lUpdateNotify(g_lglobal.pSysMessge:getParams())
    end
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_DOWNLOAD_LAN_UPDATENOTIFY, callback))
end

function LSceneLanguageDownload:lOnExit()
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = { }
end 

function LSceneLanguageDownload:lDisabledBtn()
    _.setTouchEnabled(self.btnQueding, false, false)
    _.setTouchEnabled(self.btnCancel, false, false)
end

function LSceneLanguageDownload:lShowLoadingBar()
    self.pTipsLabel:setVisible(false)
    self.pLoadingPanel:setVisible(true)
end

function LSceneLanguageDownload:lsetPercent(iProgress)
    if iProgress < 3 then iProgress = 3 end
    self.pLoadingBar:setPercent(iProgress)
end

-- 开始下载
function LSceneLanguageDownload:lStartLoading()
    self:lShowLoadingBar()
    self.isDownLoad = true
    self.isDownloading = true
    -- 确定下载
    self:lSendDownloadMsg(self.PROCESS_CONFIRM)
end

function LSceneLanguageDownload:lOnBtnQuedingClick()
    return function(pSender, eventType)
        if eventType ~= TOUCH_EVENT_ENDED then return end
        self:lDisabledBtn()
        -- 准备下载，资源包的大小等信息
        self:lSendDownloadMsg(self.PROCESS_ST_AND_DEL, self.FILE_NAME, self.PHPFILE_NAME, self.SO_NAME, self.iLan)
    end
end

function LSceneLanguageDownload:lOnBtnCancelClick()
    return function(pSender, eventType)
        if eventType ~= TOUCH_EVENT_ENDED then return end
        _.removeFromParentAndCleanup(self)
    end
end

function LSceneLanguageDownload:lSendDownloadMsg(iType, sParamG, sParamH, sParamI, sParamJ)
    local pSysMsg = g_lglobal:getSysMsg()
    local params = clscast(pSysMsg, 'DNDSysMessage'):getParamsTpl()
    params.iParamA = iType
    if nil ~= sParamG then params.sParamG = sParamG end
    if nil ~= sParamH then params.sParamH = sParamH end
    if nil ~= sParamI then params.sParamI = sParamI end
    if nil ~= sParamJ then params.sParamJ = sParamJ end
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_DOWNLOAD_LAN, params)
end

function LSceneLanguageDownload:lDownloadComplete()
    return function()
        _.removeFromParentAndCleanup(self)
        LSceneLanguage:lSetCurrLanguage(self.iLan)
        -- 更新完成，重新登录
        g_lglobal:lSetIsReleaseIsLand(true);
        g_lglobal:gotoFirstScene()
    end
end

-- 检查是否需要下载
function LSceneLanguageDownload:lCheckNeedDownload(callback)
    self:lSendDownloadMsg(self.PROCESS_CHECK, self.FILE_NAME, self.PHPFILE_NAME, self.SO_NAME, self.iLan)
end

function LSceneLanguageDownload:lUpdateNotify(params)
    local downloadType = params.iParamA
    local progress = params.iParamB
    local iTotalSize = params.iParamC
    local iProcessSize = params.iParamD

    -- 是否需要下载
    if downloadType == self.DOWNLOAD_STATUS_CHECK then

    elseif downloadType == self.DOWNLOAD_STATUS_NOTIFY then
        if false == self.isDownloading then
            self.iTotalSize = iTotalSize
            self:lStartLoading()
        end

    elseif downloadType == self.DOWNLOAD_STATUS_DOWNLOAD_PACK then
        if true == self.isDownLoad and progress > 0 and progress <= 100 then
            self.pBarDesc:setText(g_lglobal:getClientText("CHANGE_LANGUAGE_DOWNLOAD"))
            self.isDownLoad = false
        end

        if false == self.isDownLoad then
            self.pBarDesc:setText(g_lglobal:getClientText("CHANGE_LANGUAGE_DOWNLOAD"))
            self.pProcessLabel:setText(string.format("%0.2f%%", progress))
            self:lsetPercent(progress)
            if iProcessSize > self.iTotalSize then iProcessSize = self.iTotalSize end
            self:lShowCountLabel(iProcessSize, self.iTotalSize)
        end

    elseif downloadType == self.DOWNLOAD_STATUS_UNCOMPRESS then
        if true == self.isDec and progress > 0 and progress < 100 then
            self.pBarDesc:setText(g_lglobal:getClientText("CHANGE_LANGUAGE_UNZIP"))
            self.isDec = false
        end

        if false == self.isDec then
            self.pBarDesc:setText(g_lglobal:getClientText("CHANGE_LANGUAGE_UNZIP"))
            self.pProcessLabel:setText(string.format("%0.2f%%", progress))
            self:lsetPercent(progress)
            self:lShowCountLabel(iProcessSize, iTotalSize)
            self.pCountLabel:setVisible(false)
        end

        -- 下载解压完成，关闭面板
        if progress >= 100 and iProcessSize == 0 and iTotalSize == 0 then
            self:lsetPercent(progress);
            _.scheduleOnce(self, self:lDownloadComplete(), 2.0)
        end
    elseif downloadType == self.DOWNLOAD_STATUS_INIT then
        progress = progress * 0.5
        self.pBarDesc:setText(g_lglobal:getClientText("E_SYSTEM_PROCESSING"))
        self:lsetPercent(progress)
        self:lShowLoadingBar()
    elseif downloadType == self.DOWNLOAD_STATUS_DOWNLOAD_XML then
        progress = progress * 0.5 + 50
        self:lsetPercent(progress)
    end
end

-- 显示下载字节数
function LSceneLanguageDownload:lShowCountLabel(iProcessSize, iTotalSize)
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

    self.pCountLabel:setVisible(iTotalSize > 0)
    self.pCountLabel:setText(str)
end

-- endregion
