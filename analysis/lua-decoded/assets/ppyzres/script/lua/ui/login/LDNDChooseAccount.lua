-- region LDNDChooseAccount.lua
-- Author : M.Wang
-- Date   : 2015/4/7
-- 登录与注册
LDNDChooseAccount = class('LDNDChooseAccount', function()
    return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_CHOOSEACCOUNT), "CCNode"):getChildByTag(g_lglobal.SCENEID_CHOOSEACCOUNT), "DNDScene");
end )


local m = LDNDChooseAccount;
m.arrLoginRespon = { };
m.enterGameLayer = nil; -- 进入游戏层
m.selectServerLayer = nil; -- 选择服务器层
m.pHttpConnect = nil; -- http连接
m.tTjsonTableCache = nil; -- 服务器列表缓存
m.m_pUILayer = nil;
m.curServerGroupIndex = -1;
m.tCurSelectServerInfo = nil;    -- 当前选中服务器信息

m.bIsTabInCachePage = false;    -- 是否在推荐服务器界面

m.bIsFirstLoad = true;

m.iUpdateSchedule = 0;

m.pEnterGameBtn = nil;

-- 最新请求服务器的serverId
m.iCurNewServerId = -1;
m.iTimeoutCount = 20;-- 3秒后自动再选择
m.iCheckTimes = 5;-- 重试3次

-- 服务器请求中
m.bConcentIng = false;
-- 登录注册相关
m.isFastEnter = false; -- 是否快速进入游戏
m.pPanelLogin = nil; -- 登录注册层
m.isConnect = false; -- 是否连接了服务器


LDNDChooseAccount._tAccountInfo = { }
LDNDChooseAccount._sAccount = ""
LDNDChooseAccount._sPwd = ""
LDNDChooseAccount._cacheFile = "ppyzaccount"
LDNDChooseAccount._REGMAX = 1

m.isRun = true

m.tMsgUuid = { };

m.isFail = false;
m.xSeverId = 0;
m.xAreaId = "";

function LDNDChooseAccount:lInit()
    -- 开发者模式直接进入游戏
    if (g_lglobal.tConstant.DEBUG == true) then
        g_lglobal:lGotoScene(g_lglobal.SCENEID_LOGIN, nil)
        return false
    end

    local sene = CCDirector:sharedDirector():getRunningScene();
    local secenTag = sene:getTag();

    if (secenTag == g_lglobal.SCENEID_LOGIN and g_lglobal.bIsDownload == true) then
        g_lglobal.bIsDownload = false;
        return false;
    end


    self._tAccountInfo = { }
    self._sAccount = ""
    self._sPwd = ""

    local sAccountInfo = DNDUtil:readFile(self._cacheFile)
    sAccountInfo = string.trim(sAccountInfo)
    if (sAccountInfo ~= "" and sAccountInfo ~= nil) then
        local temp = string.split(sAccountInfo, '|')
        table.foreach(temp, function(k, v)
            local temp2 = string.split(v, ',')
            if (table.length(temp2) == 2) then
                local account = {
                    username = temp2[1],
                    pwd = temp2[2]
                }

                table.insert(self._tAccountInfo, account)
            end
        end )
        if (self._tAccountInfo[1] ~= nil) then
            self._sAccount = self._tAccountInfo[1]['username']
            self._sPwd = self._tAccountInfo[1]['pwd']
        end
    end

    local laststServerInfo = self:lGetLatestServer();
    if laststServerInfo ~= nil then
        if laststServerInfo.areaName == nil then
            -- 判断缓存，是否清空
            local strKey = 'SERVER_CACHE_INFO';
            CCUserDefault:sharedUserDefault():setStringForKey(strKey, "");
        end
    end

end

function LDNDChooseAccount:lOnExit()
    self:removeNetEventListener(MAIN_ACCOUNT, ACCOUNT_PlayerRegister);
    self._tAccountInfo = { }
    self._sAccount = ""
    self._sPwd = ""

    -- [[
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
    end
    -- ]]

    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
end
function LDNDChooseAccount:lOnEnter()

    self.tMsgUuid = { };
    self:AddNetEventListener(MAIN_ACCOUNT, ACCOUNT_PlayerRegister);
    self.pHttpConnect = nil;

    -- 删掉主场景的npc
    g_lglobal:clearRankHeroInfo();
    g_lglobal:clearAllHeroInfo();
    g_lglobal:lClearRankListCache();

    self.m_pUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_choose_account.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        self.m_pUILayer:addWidget(lpLayer)
    else
        return
    end

    lpLayer:setTouchEnabled(true)

    clscast(self, 'CCNode'):addChild(self.m_pUILayer)

    -- 进入游戏层
    self.enterGameLayer = clscast(self.m_pUILayer:getWidgetByName("panelform2"), "Layout");
    self.enterGameLayer:setVisible(true);
    self.enterGameLayer:setScale(1);
    local pBtnEnter1 = clscast(UIHelper:seekWidgetByName(self.enterGameLayer, "btnEnterGame"), "Button");
    local pBtnEnter2 = clscast(UIHelper:seekWidgetByName(self.enterGameLayer, "btnEnterGame2"), "Button");
    local pBtnBind = clscast(UIHelper:seekWidgetByName(self.enterGameLayer, "btnBind"), "Button");
    if (pBtnBind ~= nil and pBtnEnter1 ~= nil and pBtnEnter2 ~= nil) then
        pBtnEnter1:setScale(1);
        pBtnEnter2:setScale(0);
        pBtnBind:setScale(0);

        pBtnEnter2:addTouchEventListener(self:onEnterTouch2());
        pBtnBind:addTouchEventListener(self:lOnBoundAccount());
    end

    -- 选服点击回调
    local imgSelectBtn = clscast(UIHelper:seekWidgetByName(self.enterGameLayer, "imgAccount"), "ImageView");
    imgSelectBtn:addTouchEventListener(self:onSelectServerBtnClick());


    -- 选择服务器层
    self.selectServerLayer = clscast(self.m_pUILayer:getWidgetByName("panelXuanfu"), "Layout");
    self.selectServerLayer:setVisible(false);
    self.selectServerLayer:setScale(0);

    -- 退出游戏按钮
    local backBtn = clscast(self.m_pUILayer:getWidgetByName("btnBack"), "Button");
    backBtn:addTouchEventListener(self:onHideSelectServerClick());

    -- 进入游戏按钮
    self.pEnterGameBtn = clscast(self.m_pUILayer:getWidgetByName("btnEnterGame"), "Button");
    self.pEnterGameBtn:setTouchEnabled(true);
    self.pEnterGameBtn:setBright(true);
    self.pEnterGameBtn:addTouchEventListener(self:onEnterTouch2());

    -- 用于移动端调用SDK进行登录
    g_lglobal:lCallJavaSdkFun(1, "no params");

    self:lInitLaststServer();

    local pPanVER = self.m_pUILayer:getWidgetByName('panelVersion');
    local txtVER = _.getLabelByName(pPanVER, 'txtZi');
    pPanVER:setVisible(true);
    local strVER = 'VER：' .. g_lglobal.lGetVersionInfo().dis_ver;
    txtVER:setText(strVER);

    -- 监听刷新
    local that = self;
    local callback = function()
        that:lInitLaststServer();
    end
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_REFSELECTSERVE, callback));

    self:lUpdateServerId();

    -- 定时更新
    -- [[
    local that = self;
    self.isRun = true
    local updateFun = function()
        if that.isRun == true then
            that:lCheckSameServerId();
        end
    end
    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(updateFun, 0.2, false);
    -- ]]


    if g_lglobal.tSDKConfig.SDK_MODE == 'OAS' then
        -- 自动登入
        self:lAutoLogin();
    elseif g_lglobal.tSDKConfig.SDK_MODE == 'VN' then
        -- 设置没有登入
        g_lglobal:lSetHasAccount(false)
        self:lVnMsgDispose()
        self.pEnterGameBtn:addTouchEventListener(self:onEnterTouch3());
    end


    if (g_lglobal.tSDKConfig.SDK_REGION == 1) then
        self:lAddCallback();
    end

    self:lShoeGg();

    if g_lglobal.tSDKConfig.SDK_SHOWSPANPVP == false then
        local Code = 'CN';
        if g_lglobal.tSDKConfig.SDK_MODE == 'OAS' then
            Code = 'BR';
        end
        CCUserDefault:sharedUserDefault():setStringForKey('DEF_AREA_CODE', Code);
    end

    self:lInitLanguagLayer();
    self:lInitSwitchAccount();

    if g_lglobal.tSDKConfig.SDK_MODE == 'ID' then
        self:lSendIdLoadResource();
    end

    self:lInitHelp(lpLayer)
end

function LDNDChooseAccount:lInitLanguagLayer()
    local languaLayer = clscast(self.m_pUILayer:getWidgetByName("panelLanguage"), "Layout");
    if nil == g_lglobal.tSDKConfig.SDK_CHANGE_LANGUAGE or false == g_lglobal.tSDKConfig.SDK_CHANGE_LANGUAGE then
        local btnLanguagePanel = _.getButtonByName(languaLayer, 'btnEnterGame');
        btnLanguagePanel:setScale(0);
        return;
    end

    -- 切换语言
    local onChangeLanguage = function(pSender, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        -- 如果正在下载资源包，暂时不能切换语言
        if true == g_lglobal.isDownloadRes then
            DNDUiHelper:showMessage(g_lglobal:getClientText("CHANGE_LANGUAGE_LOCK"))
            return
        end
        local pLanguagePanel = LSceneLanguage.new()
        pLanguagePanel:lInit()
    end

    -- 按钮
    local btnLanguagePanel = _.getButtonByName(languaLayer, 'btnEnterGame');
    btnLanguagePanel:addTouchEventListener(onChangeLanguage);
    btnLanguagePanel:setTouchEnabled(true);

    btnLanguagePanel:setScale(1);
    btnLanguagePanel:setVisible(true);

    -- languange Txt
    local labelText = _.getLabelBMFontByName(btnLanguagePanel, 'fntZi');
    local str = 'E_LAN_' .. LSceneLanguage:lGetCurrLanguage();
    labelText:setText(g_lglobal:getClientText(str));
end

function LDNDChooseAccount:lInitSwitchAccount()
    local languaLayer = clscast(self.m_pUILayer:getWidgetByName("panelLanguage"), "Layout");
    local btnSwitch = _.getButtonByName(languaLayer, 'btnHuanGame');
    if g_lglobal.tSDKConfig.SDK_MODE ~= 'ID' then
        btnSwitch:setScale(0);
        return;
    end

    local onSwitch = function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then
            return;
        end

        if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
            CCApplication:sharedApplication():callJavaMethod(-10016, "on ID switch account");
        elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
            -- 安卓接口
            -- CCApplication:sharedApplication():callJavaMethod(10004, "lInitSwitchAccount ");
            CCApplication:sharedApplication():callJavaMethod(31003, "SWITCH ACCOUNT");
        end
    end
    btnSwitch:addTouchEventListener(onSwitch);
    btnSwitch:setScale(1);
    btnSwitch:setVisible(true);
    btnSwitch:setTouchEnabled(true);
end

function LDNDChooseAccount:lShoeGg()
    local showGg = function()
        -- 显示公告
        local pNotice = LDNDLoginNotice.new();
        pNotice = clscast(pNotice, "CCNode");
        clscast(self, 'CCNode'):addChild(pNotice, 999);
    end

    if g_lglobal.tSDKConfig.SDK_MODE == 'OAS' or g_lglobal.tSDKConfig.SDK_MODE == 'ID' or g_lglobal.tSDKConfig.SDK_MODE == 'HK' or g_lglobal.tSDKConfig.SDK_MODE == 'VN' then
        showGg();
        return;
    end

    local strKeyPc = "PLAYE_PC_OK"
    local isShowPc = CCUserDefault:sharedUserDefault():getStringForKey(strKeyPc);
    if isShowPc == nil or isShowPc == "" then
        local pNotice = LLayerProtocol.new();
        pNotice.pParam = self;
        pNotice = clscast(pNotice, "CCNode");
        clscast(self, 'CCNode'):addChild(pNotice, 999);
    else
        showGg();
    end
end

-- 添加一些 Sdk的监听
function LDNDChooseAccount:lAddCallback()

    local that = self;

    local sendBuondData = function()
        that:lSendBoundData();
    end

    local ksLogin = function()
        that:lOnBtnFastEnterClick();
    end

    local fbLogin = function()
        that:lOnBtnFaceBook();
    end

    local gcLogin = function()
        that:lOnBtnGameCenter();
    end

    --    local xmLogin = function()
    --        that:lOnBtnJollity();
    --    end

    local fbBound = function()
        that:lOnFbBtnBindClick();
    end

    local gcBound = function()
        that:lOnGcBtnBindClick();
    end

    local showLogin = function()
        that:lShowLoginIcon();
    end

    local showTitle = function()
        that:lShowloadingIcon();
    end

    local showKsTitle = function()
        that:lShowKsTitle();
    end

    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SDK_ACCOUNRBOUND, sendBuondData));
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SDK_KSLOGIN, ksLogin));
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SDK_FBLOGIN, fbLogin));
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SDK_GCLOGIN, gcLogin));
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SDK_FBBOUND, fbBound));
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SDK_GCBOUND, gcBound));
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SDK_SHOWLOGIN, showLogin));

    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SDK_SHOWIC, showTitle));

    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SDK_SHOWTL, showKsTitle));

    --  table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SDK_JYLOGIN, xmLogin));
end

-- 显示提示 
function LDNDChooseAccount:lShowKsTitle()
    local node = LLayerSdkTitle.new();
    pLNode = clscast(self, 'CCNode');
    pLNode:addChild(clscast(node, 'CCNode'));
end

-- 显示Bound 
function LDNDChooseAccount:lOnBoundAccount()
    return function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            local node = LLayerSdkLogin.new();
            node.mode = 1;
            pLNode = clscast(self, 'CCNode');
            pLNode:addChild(clscast(node, 'CCNode'));

            local key = "BOUND_MODE";
            DNDUiHelper:setIntegerForKey(key, 0);
        end
    end
end

-- 显示load icon
function LDNDChooseAccount:lShowloadingIcon()
    local node = LLayerSdkLoadIcon.new();
    pLNode = clscast(self, 'CCNode');
    pLNode:addChild(clscast(node, 'CCNode'));
end

-- 隐藏load icon
function LDNDChooseAccount:lHideloadingIcon()
    local pPanelTouch = self.m_pUILayer:getWidgetByName("Tcouch");
    pPanelTouch:setTouchEnabled(false);
    local icon = _.getImageViewByName(pPanelTouch, 'eff');
    icon:removeAllNodes();
end

-- 显示login icon
function LDNDChooseAccount:lShowLoginIcon()
    local node = LLayerSdkLogin.new();
    pLNode = clscast(self, 'CCNode');
    pLNode:addChild(clscast(node, 'CCNode'));
end

-- 自动登入
function LDNDChooseAccount:lAutoLogin()
    CCApplication:sharedApplication():callJavaMethod(-10003, "on aout Login");
end

-- 快速进入游戏回调
function LDNDChooseAccount:lOnBtnFastEnterClick()
    self.isFastEnter = true;
    -- self.enterGameLayer:setScale(1);
    -- local pBtnEnter1 = clscast(UIHelper:seekWidgetByName(self.enterGameLayer, "btnEnterGame"), "Button");
    -- local pBtnEnter2 = clscast(UIHelper:seekWidgetByName(self.enterGameLayer, "btnEnterGame2"), "Button");
    -- local pBtnBind = clscast(UIHelper:seekWidgetByName(self.enterGameLayer, "btnBind"), "Button");
    -- if (pBtnBind ~= nil and pBtnEnter1 ~= nil and pBtnEnter2 ~= nil) then
    --     pBtnEnter1:setScale(0)
    --     pBtnEnter2:setScale(1);
    --     pBtnBind:setScale(1);
    -- end
    -- CCApplication:sharedApplication():callJavaMethod(10004, "lOnBtnFastEnterClick");
    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
        CCApplication:sharedApplication():callJavaMethod(-10009, "on ks login");
    elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
        -- 安卓接口
        -- 直接设置账号然后通知java用于修改登录状态为快速登录
        g_lglobal:getAccount():setAccount(DNDUtil:GetUDID(), DNDUtil:GetUDID());
        CCApplication:sharedApplication():callJavaMethod(1, "FAST_LOGIN");
    end

end


-- sdk bound 成功回调
function LDNDChooseAccount:lBoundOKCallback()
    self.isFastEnter = false;
    self.enterGameLayer:setScale(1);
    local pBtnEnter1 = clscast(UIHelper:seekWidgetByName(self.enterGameLayer, "btnEnterGame"), "Button");
    local pBtnEnter2 = clscast(UIHelper:seekWidgetByName(self.enterGameLayer, "btnEnterGame2"), "Button");
    local pBtnBind = clscast(UIHelper:seekWidgetByName(self.enterGameLayer, "btnBind"), "Button");
    if (pBtnBind ~= nil and pBtnEnter1 ~= nil and pBtnEnter2 ~= nil) then
        pBtnEnter1:setScale(1)
        pBtnEnter2:setScale(0);
        pBtnBind:setScale(0);
    end
end


-- sdk 新马登入
-- function LDNDChooseAccount:lOnBtnJollity()
--    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
--        CCApplication:sharedApplication():callJavaMethod(-10014, "on game cent login");
--    elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
--        -- 安卓接口
--    end
-- end

-- sdk fb 登入回调
function LDNDChooseAccount:lOnBtnFaceBook()

    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
        CCApplication:sharedApplication():callJavaMethod(-10001, "on facebook login");
    elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
        -- 安卓接口
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_REMOVELOGIN);
        CCApplication:sharedApplication():callJavaMethod(1, "FACEBOOK_LOGIN");
    end
end

-- sdk game center 登入回调
function LDNDChooseAccount:lOnBtnGameCenter()

    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
        CCApplication:sharedApplication():callJavaMethod(-10006, "on game cent login");
    elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
        -- 安卓接口
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_REMOVELOGIN);
        CCApplication:sharedApplication():callJavaMethod(1, "GOOGLE_PLAY_LOGIN");
    end
end

-- faceBook 账号绑定
function LDNDChooseAccount:lOnFbBtnBindClick()

    if (self.isConnect == false) then
        -- 连接游戏服务器，这是在原来的流程上为了登录和注册新增加的一步，在登录成功后断开执行老的流程
        local pConnectCenter = clscast(DNDConnectCenter:shareInstant(), "DNDConnectCenter");
        pConnectCenter:connectGameServer();
        self.isConnect = true;
    end

    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
        CCApplication:sharedApplication():callJavaMethod(-10002, "on facebook bound");
    elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
        -- 安卓接口
        CCApplication:sharedApplication():callJavaMethod(1, "FACEBOOK_LOGIN,LOGIN_FOR_BOUND");
    end
end

-- game ceneter 绑定
function LDNDChooseAccount:lOnGcBtnBindClick()

    if (self.isConnect == false) then
        -- 连接游戏服务器，这是在原来的流程上为了登录和注册新增加的一步，在登录成功后断开执行老的流程
        local pConnectCenter = clscast(DNDConnectCenter:shareInstant(), "DNDConnectCenter");
        pConnectCenter:connectGameServer();
        self.isConnect = true;
    end

    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
        CCApplication:sharedApplication():callJavaMethod(-10007, "on game center bound");
    elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
        -- 安卓接口
        CCApplication:sharedApplication():callJavaMethod(1, "GOOGLE_PLAY_LOGIN,LOGIN_FOR_BOUND");
    end
end


-- 检测本地选择与服务器选择同步
function LDNDChooseAccount:lCheckSameServerId()
    --    cclog("test update serverId+++++++++++++++++++++");

    if self.tCurSelectServerInfo == nil then
        return;
    end

    self.iCurNewServerId = DNDUtil:getServerId();

    local serverIdVal =((self.tCurSelectServerInfo["groupIndex"] -1) * 10) + self.tCurSelectServerInfo["serverIndex"];
    --    cclog(serverIdVal);

    -- 如果同步
    if self.iCurNewServerId == tonumber(self.tCurSelectServerInfo["sid"]) or(#self.arrLoginRespon > 0 and self.arrLoginRespon[1] == '-1') then
        self.pEnterGameBtn:setTouchEnabled(true);
        self.pEnterGameBtn:setBright(true);
        self.iTimeoutCount = 20;
        self.iCheckTimes = 5;

        if self.isFail == true then
            self.isFail = false;
            self:lInitLaststServer();
        end
    else
        self.iTimeoutCount = self.iTimeoutCount - 1;
        self.pEnterGameBtn:setTouchEnabled(false);
        self.pEnterGameBtn:setBright(false);
        -- 3秒检测一次是否选对了服务器
        if (self.iTimeoutCount <= 0 and self.iCheckTimes > 0) then
            self.iTimeoutCount = 20;
            self.iCheckTimes = self.iCheckTimes - 1;
            self:lHttpChangeServer(tonumber(self.tCurSelectServerInfo["sid"]));
        end
    end

end

-- 切换服务器与服务器同步
function LDNDChooseAccount:lUpdateServerId(bIsRequest)
    -- 判断是否已选择服务器
    if self.tCurSelectServerInfo == nil then
        -- 如果本地没选择，进入服务器默认选择的
        local serverId = DNDUtil:getServerId();

        if (serverId == 0 and self.xSeverId > 0) then
            serverId = self.xSeverId;
        end

        local pConnectCenter = clscast(DNDConnectCenter:shareInstant(), "DNDConnectCenter");
        local serverName = pConnectCenter:getServerName();
        local areaName = pConnectCenter:lGetAreaName();
        if serverName ~= "" then
            -- 全局保存服务器id
            g_lglobal:lSetCurServerId(serverId);

            -- 伪造本地选择数据
            local curSelectInfo = { };
            curSelectInfo["area"] = "";
            curSelectInfo["name"] = serverName;
            curSelectInfo["sid"] = serverId;
            curSelectInfo["status"] = 0;
            curSelectInfo["areaName"] = areaName;

            local iServerIndex = serverId - 1;
            if iServerIndex < 0 then
                iServerIndex = 0;
            end
            iServerIndex = math.mod(iServerIndex, 10) + 1;

            local iGroupIndex = serverId - 1;
            if iGroupIndex < 0 then
                iGroupIndex = 0;
            end
            iGroupIndex = math.floor(iGroupIndex / 10) + 1;


            curSelectInfo["groupIndex"] = iGroupIndex;
            curSelectInfo["serverIndex"] = iServerIndex;

            self.tCurSelectServerInfo = curSelectInfo;

        end
    end



    local groupIndex = self.tCurSelectServerInfo["groupIndex"];
    local serverIndex = self.tCurSelectServerInfo["serverIndex"];
    local serverIdVal = tostring(self.tCurSelectServerInfo["sid"]);
    local oldServerIdVal = tostring(g_lglobal:lGetCurServerId());

    -- 全局保存服务器id
    g_lglobal:lSetCurServerId(serverIdVal);

    if (bIsRequest and oldServerIdVal ~= serverIdVal) or(self.tCurSelectServerInfo["areaName"] == 0) then
        self:lHttpChangeServer(serverIdVal);
    end
    --    --清除缓存
    --    local strKey = 'SERVER_CACHE_INFO';
    ----    CCUserDefault:sharedUserDefault():setStringForKey(strKey, "");
end

-- 请求切换服务器http
function LDNDChooseAccount:lHttpChangeServer(serverId)
    --[[
    if self.pHttpConnect ~= nil then
        CC_SAFE_RELEASE(clscast(self.pHttpConnect, "CCObject"));
        self.pHttpConnect = nil;
    end
    --]]

    local serverTemp = DNDUtil:getServerId();
    local areaId = DNDUtil:getAreaId();

    if (serverTemp == 0 and self.xAreaId ~= "") then
        areaId = self.xAreaId;
    end

    self.bConcentIng = true;
    self.iCurNewServerId = -1;
    local bUseSsl = g_lglobal.tSDKConfig.SDK_USE_SSL;
    local strHead = "http://";
    if bUseSsl ~= nil and true == bUseSsl then
        strHead = "https://";
    end
    local serverUrl = string.format(strHead .. "%s:%s/setplayserverid?", LConnectCenter:lGetIp(), LConnectCenter:lGetPort());
    serverUrl = serverUrl .. "id=" .. serverId .. "&a=" .. areaId .. "&c=" .. DNDUtil:GetChannelId();
    cclog("lHttpChangeServer::%s", serverUrl);

    self.pEnterGameBtn:setTouchEnabled(false);
    self.pEnterGameBtn:setBright(false);
    self.pHttpConnect = HttpConnection:create(serverUrl);
    self.pHttpConnect:retain();
    self.pHttpConnect:registerConnectSucceedCallback(self:lChangeServerConnectSucceed());
    self.pHttpConnect:registerConnectFailedCallback(self:lConnectFailed());

    self.pHttpConnect:synConnectUrl();

    -- 重新连接
    local pConnectCenter = clscast(DNDConnectCenter:shareInstant(), "DNDConnectCenter");
    pConnectCenter:connectCenterServer();
end

---------------------------HTTP回调------------------------------
function LDNDChooseAccount:lChangeServerConnectSucceed()
    return function()
        if self.pHttpConnect ~= nil then
            local responStr = self.pHttpConnect:getRequestBody();
            local arrStr = string.split(responStr, ";");

            if (arrStr[1] == "-1") then
                self.arrLoginRespon = arrStr;
                self.bConcentIng = false;
                return;
            else
                self.arrLoginRespon = { };
            end

            self.bConcentIng = false;
        end
    end
end

-- 初始化服务器列表
function LDNDChooseAccount:lInitSeverList()
    if self.tTjsonTableCache == nil then
        return;
    end
    -- 列表按十个一组
    local listCount = self.tTjsonTableCache[self.curServerGroupIndex][1].group;
    -- #self.tTjsonTableCache;

    local groupSite = math.ceil(listCount / 10);

    local onGroupItemClick = self:lOnGroupItemClick();
    -- 创建列表
    local groupListItem = clscast(self.m_pUILayer:getWidgetByName("bntServerItemTmp"), "Button");
    groupListItem:setScale(0);
    local groupListView = clscast(self.m_pUILayer:getWidgetByName("listviewServer"), "ListView");
    for i = groupSite, 1, -1 do
        local pGroupItem = clscast(groupListItem:clone(), "Button");
        pGroupItem:setScale(1);
        pGroupItem:setTag(i);
        pGroupItem:setVisible(true);

        -- 名称
        -- 起始位置
        local starPos =((i - 1) * 10) + 1;
        -- 结束位置
        local endPos = starPos + 9;

        local serverName = clscast(UIHelper:seekWidgetByName(pGroupItem, "txtTips"), "Label");
        local nameFormatStr = serverName:getStringValue();
        serverName:setText(string.format(nameFormatStr, starPos, endPos));

        pGroupItem:addTouchEventListener(onGroupItemClick)

        groupListView:pushBackCustomItem(pGroupItem);
    end

    -- 初始化列表事件
    local onServerItemClick = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local curSelect = clscast(pSender, "Button");
            local serverIndex = curSelect:getTag();
            if self.bConcentIng == true then
                return;
            end

            self:lUpdateSelectView(serverIndex);
            self:hideSelectServerLayer();


        end
    end
    for i = 0, 9 do
        local pServerBtn = clscast(UIHelper:seekWidgetByName(self.selectServerLayer, "bntFu" .. i), "Button");
        pServerBtn:setVisible(false);
        pServerBtn:setTouchEnabled(false);
        pServerBtn:addTouchEventListener(onServerItemClick);
    end

    -- 获取最近登录的服务器
    local laststServerInfo = self:lGetLatestServer();
    local curServerInfoLab = clscast(self.m_pUILayer:getWidgetByName("txtCurSeverInfo"), "Label");
    local bntCurServer = clscast(self.m_pUILayer:getWidgetByName("bntCurServer"), "Button");
    bntCurServer:addTouchEventListener(self:lOnBntCurServer());

    if laststServerInfo ~= nil then

        self.tCurSelectServerInfo = laststServerInfo;

        local curServerInfoLab = clscast(self.m_pUILayer:getWidgetByName("txtCurSeverInfo"), "Label");
        local serverIdVal =((laststServerInfo["groupIndex"] -1) * 10) + laststServerInfo["serverIndex"];
        if laststServerInfo["sid"] == "" then
            laststServerInfo["sid"] = serverIdVal;
        end
        local serverInfoStr = string.format(g_lglobal:getClientText("E_CHOOSE_SERVER_UNIT"), laststServerInfo["areaName"]);
        serverInfoStr = serverInfoStr .. "   " .. laststServerInfo["name"];
        curServerInfoLab:setText(serverInfoStr);
        self:lSetLabelColor(curServerInfoLab, laststServerInfo["status"]);

        -- 上次登录服务器btn
        -- 区
        local serverIdLab = clscast(UIHelper:seekWidgetByName(bntCurServer, "txtTips"), "Label");
        serverIdLab:setText(string.format(g_lglobal:getClientText("E_CHOOSE_SERVER_UNIT"), laststServerInfo.areaName));
        self:lSetLabelColor(serverIdLab, laststServerInfo.status);
        -- 名称
        local serverNameLab = clscast(UIHelper:seekWidgetByName(bntCurServer, "txtTips_1"), "Label");
        serverNameLab:setText(laststServerInfo.name);
        self:lSetLabelColor(serverNameLab, laststServerInfo.status);
        -- 状态
        local serverStateLab = clscast(UIHelper:seekWidgetByName(bntCurServer, "txtTips_1_2"), "Label");
        self:lSetLabelColor(serverStateLab, laststServerInfo.status);
        serverStateLab:setText(g_lglobal:getClientText("E_CHOOSE_SERVER_STATUS" .. laststServerInfo.status));

        curServerInfoLab:setVisible(true);
        bntCurServer:setVisible(true);
    else
        --        curServerInfoLab:setVisible(false);
        bntCurServer:setVisible(false);
    end

    -- 推荐服务器按钮事件
    local onBntOldServer = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local curSelect = clscast(pSender, "Button");
            -- 先隐藏所有服务器item
            for i = 0, 9 do
                local pServerBtn = clscast(UIHelper:seekWidgetByName(self.selectServerLayer, "bntFu" .. i), "Button");
                pServerBtn:setVisible(false);
                pServerBtn:setTouchEnabled(false);
            end
            self:updateLoggedServer();

            -- 隐藏选中
            self:lUnSelectTab();

            local imgDise = clscast(UIHelper:seekWidgetByName(curSelect, "imgdise"), "ImageView");
            imgDise:setVisible(true);
        end
    end
    -- 推荐服务器按钮
    local bntOldServer = clscast(self.m_pUILayer:getWidgetByName("bntOldServer"), "Button");
    bntOldServer:addTouchEventListener(onBntOldServer);

end

-- 初始化最后一次登录服务器(服务器返回)
function LDNDChooseAccount:lInitLaststServer()
    -- 获取最近登录的服务器
    local serverId = DNDUtil:getServerId();
    local pConnectCenter = clscast(DNDConnectCenter:shareInstant(), "DNDConnectCenter");
    local serverName = pConnectCenter:getServerName();
    local areaName = pConnectCenter:lGetAreaName();

    if (areaName == nil) or areaName == 0 then
        self.isFail = true;
        self.xAreaId = DNDUtil:getAreaId();
        self.xSeverId = serverId;
        DNDUtil:saveServerInfo(0, "");
    end


    local curServerInfoLab = clscast(self.m_pUILayer:getWidgetByName("txtCurSeverInfo"), "Label");

    local laststServerInfo = self:lGetLatestServer();

    if laststServerInfo ~= nil then
        if laststServerInfo.sid == serverId then
            if laststServerInfo.areaName == nil or laststServerInfo.name ~= serverName then
                -- 判断缓存，是否清空
                local strKey = 'SERVER_CACHE_INFO';
                CCUserDefault:sharedUserDefault():setStringForKey(strKey, "");
                laststServerInfo = nil;
            end
        end
    end

    if laststServerInfo ~= nil then


        local curSelectInfo = { };

        curSelectInfo["area"] = laststServerInfo.area;
        curSelectInfo["name"] = laststServerInfo.name;
        curSelectInfo["sid"] = laststServerInfo.sid;
        curSelectInfo["status"] = laststServerInfo.status;
        curSelectInfo["areaName"] = laststServerInfo.areaName;

        curSelectInfo["groupIndex"] = laststServerInfo.groupIndex;
        curSelectInfo["serverIndex"] = laststServerInfo.serverIndex;

        local curServerInfoLab = clscast(self.m_pUILayer:getWidgetByName("txtCurSeverInfo"), "Label");
        local serverIdVal =((curSelectInfo["groupIndex"] -1) * 10) + curSelectInfo["serverIndex"];
        if curSelectInfo["sid"] == "" then
            curSelectInfo["sid"] = serverIdVal;
        end
        local serverInfoStr = string.format(g_lglobal:getClientText("E_CHOOSE_SERVER_UNIT"), curSelectInfo["areaName"]);
        serverInfoStr = serverInfoStr .. "   " .. curSelectInfo["name"];
        curServerInfoLab:setText(serverInfoStr);
        self:lSetLabelColor(curServerInfoLab, curSelectInfo.status);

        self.tCurSelectServerInfo = curSelectInfo;

        curServerInfoLab:setVisible(true);

    elseif serverName ~= "" then

        local serverInfoStr = string.format(g_lglobal:getClientText("E_CHOOSE_SERVER_UNIT"), areaName);
        serverInfoStr = serverInfoStr .. "   " .. serverName;
        curServerInfoLab:setText(serverInfoStr);
        self:lSetLabelColor(curServerInfoLab, 0);


        -- 初始化默认选择数据
        -- 伪造本地选择数据
        local curSelectInfo = { };
        curSelectInfo["area"] = "";
        curSelectInfo["name"] = serverName;
        curSelectInfo["sid"] = serverId;
        curSelectInfo["status"] = 0;
        curSelectInfo["areaName"] = areaName;

        local iServerIndex = serverId - 1;
        if iServerIndex < 0 then
            iServerIndex = 0;
        end
        iServerIndex = math.mod(iServerIndex, 10) + 1;

        local iGroupIndex = serverId - 1;
        if iGroupIndex < 0 then
            iGroupIndex = 0;
        end
        iGroupIndex = math.floor(iGroupIndex / 10) + 1;


        curSelectInfo["groupIndex"] = iGroupIndex;
        curSelectInfo["serverIndex"] = iServerIndex;

        self.tCurSelectServerInfo = curSelectInfo;



        curServerInfoLab:setVisible(true);

    else
        curServerInfoLab:setVisible(false);

    end
end

-- 刷新登录过的服务器
function LDNDChooseAccount:updateLoggedServer()
    -- 获取缓存
    local readCacheTable = { };
    local strKey = 'SERVER_CACHE_INFO';
    local serverCacheJson = CCUserDefault:sharedUserDefault():getStringForKey(strKey);
    if serverCacheJson ~= "" then
        readCacheTable = json.decode(serverCacheJson);
    end

    local curListIndex = 0;
    for key, value in ipairs(readCacheTable) do
        local curServerInfo = value;
        local pServerBtn = clscast(UIHelper:seekWidgetByName(self.selectServerLayer, "bntFu" .. curListIndex), "Button");
        local groupIndex = curServerInfo["groupIndex"];
        local serverIndex = curServerInfo["serverIndex"];
        -- 计算服务器id
        local serverIdVal = tostring(((groupIndex - 1) * 10) + serverIndex);

        if pServerBtn ~= nil then
            pServerBtn:setTag(key);

            -- 开启的服务区
            pServerBtn:setVisible(true);
            pServerBtn:setTouchEnabled(true);

            -- 区
            local serverIdLab = clscast(UIHelper:seekWidgetByName(pServerBtn, "txtTips"), "Label");
            if curServerInfo["sid"] == "" then
                curServerInfo["sid"] = serverIdVal;
            end
            serverIdLab:setText(string.format(g_lglobal:getClientText("E_CHOOSE_SERVER_UNIT"), curServerInfo["areaName"]));
            self:lSetLabelColor(serverIdLab, curServerInfo.status);
            -- 名称
            local serverNameLab = clscast(UIHelper:seekWidgetByName(pServerBtn, "txtTips_1"), "Label");
            serverNameLab:setText(curServerInfo.name);
            self:lSetLabelColor(serverNameLab, curServerInfo.status);
            -- 状态
            local serverStateLab = clscast(UIHelper:seekWidgetByName(pServerBtn, "txtTips_1_2"), "Label");
            self:lSetLabelColor(serverStateLab, curServerInfo.status);
            serverStateLab:setText(g_lglobal:getClientText("E_CHOOSE_SERVER_STATUS" .. curServerInfo.status));

            curListIndex = curListIndex + 1;
        end


    end

    local serverTitleTip = clscast(self.m_pUILayer:getWidgetByName("txtTitleTips"), "Label");
    local serverOldTitleTip = clscast(self.m_pUILayer:getWidgetByName("txtOldTitleTips"), "Label");
    serverTitleTip:setVisible(false);
    serverOldTitleTip:setVisible(true);

    self.bIsTabInCachePage = true;

end

-- 更新选中的服务器显示
function LDNDChooseAccount:lUpdateSelectView(serverIndex)
    local curSelectInfo = { };
    local curCachedata = nil;
    if self.bIsTabInCachePage == false then
        curCachedata = self.tTjsonTableCache[self.curServerGroupIndex];
        curCachedata = curCachedata[1].areaList;
    else
        local readCacheTable = { };
        local strKey = 'SERVER_CACHE_INFO';
        local serverCacheJson = CCUserDefault:sharedUserDefault():getStringForKey(strKey);
        if serverCacheJson ~= "" then
            readCacheTable = json.decode(serverCacheJson);
        end
        curCachedata = readCacheTable;
    end

    if curCachedata == nil then
        return;
    end

    curSelectInfo["area"] = curCachedata[serverIndex].area;
    curSelectInfo["name"] = curCachedata[serverIndex].name;
    curSelectInfo["sid"] = curCachedata[serverIndex].sid;
    curSelectInfo["status"] = curCachedata[serverIndex].status;
    curSelectInfo["areaName"] = curCachedata[serverIndex].areaName;
    if self.bIsTabInCachePage == false then
        curSelectInfo["groupIndex"] = self.curServerGroupIndex;
        curSelectInfo["serverIndex"] = serverIndex;
    else
        curSelectInfo["groupIndex"] = curCachedata[serverIndex].groupIndex;
        curSelectInfo["serverIndex"] = curCachedata[serverIndex].serverIndex;
    end

    self.tCurSelectServerInfo = curSelectInfo;

    local curServerInfoLab = clscast(self.m_pUILayer:getWidgetByName("txtCurSeverInfo"), "Label");
    local serverIdVal =((curSelectInfo["groupIndex"] -1) * 10) + curSelectInfo["serverIndex"];
    local serverInfoStr = string.format(g_lglobal:getClientText("E_CHOOSE_SERVER_UNIT"), curSelectInfo["areaName"]);
    serverInfoStr = serverInfoStr .. "   " .. curSelectInfo["name"];
    curServerInfoLab:setText(serverInfoStr);
    self:lSetLabelColor(curServerInfoLab, curSelectInfo.status);
    curServerInfoLab:setVisible(true);

    -- 更步选中服务器
    self:lUpdateServerId(true);
end

-- 关闭按钮回调
function LDNDChooseAccount:lOnGroupItemClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local curSelect = clscast(pSender, "Button");

            local gruopIndex = curSelect:getTag();
            if self.tTjsonTableCache[gruopIndex] ~= nil then
                self.curServerGroupIndex = gruopIndex;
                self:lUpdateGroupListByIndex(gruopIndex);
            else
                self:lHttpReconnection(gruopIndex);
            end

            -- 隐藏选中
            self:lUnSelectTab();
            local imgDise = clscast(UIHelper:seekWidgetByName(curSelect, "imgdise"), "ImageView");
            imgDise:setVisible(true);
        end
    end
end

-- 切换服务器列表
function LDNDChooseAccount:lUpdateGroupListByIndex(index)
    if self.tTjsonTableCache[index][1].areaList == nil then
        return;
    end
    -- 刚进来不初始化
    if index <= 0 then
        return;
    end

    local serverSize = #self.tTjsonTableCache[index][1].areaList;
    -- 起始位置
    local starPos = 1;
    -- 结束位置
    local endPos = 10;

    --    if endPos > serverSize then
    --        endPos = serverSize;
    --    end

    local serverTitleTip = clscast(self.m_pUILayer:getWidgetByName("txtTitleTips"), "Label");
    local serverOldTitleTip = clscast(self.m_pUILayer:getWidgetByName("txtOldTitleTips"), "Label");
    serverTitleTip:setVisible(true);
    serverOldTitleTip:setVisible(false);
    serverTitleTip:setText(string.format(g_lglobal:getClientText("E_CHOOSE_SERVER_RANGE"),((index - 1) * 10) + starPos,((index - 1) * 10) + endPos));

    -- 当前列表索引
    local curListIndex = 0;
    for i = starPos, endPos do
        local pServerBtn = clscast(UIHelper:seekWidgetByName(self.selectServerLayer, "bntFu" .. curListIndex), "Button");
        pServerBtn:setTag(i);
        if pServerBtn ~= nil then
            if i <= serverSize then
                -- 开启的服务区
                pServerBtn:setVisible(true);
                pServerBtn:setTouchEnabled(true);

                -- 区
                local serverIdLab = clscast(UIHelper:seekWidgetByName(pServerBtn, "txtTips"), "Label");
                local serverIdVal =((index - 1) * 10) + i
                serverIdLab:setText(string.format(g_lglobal:getClientText("E_CHOOSE_SERVER_UNIT"), self.tTjsonTableCache[index][1].areaList[i].areaName));
                self:lSetLabelColor(serverIdLab, self.tTjsonTableCache[index][1].areaList[i].status);
                -- 名称
                local serverNameLab = clscast(UIHelper:seekWidgetByName(pServerBtn, "txtTips_1"), "Label");
                serverNameLab:setText(self.tTjsonTableCache[index][1].areaList[i].name);
                self:lSetLabelColor(serverNameLab, self.tTjsonTableCache[index][1].areaList[i].status);
                -- 状态
                local serverStateLab = clscast(UIHelper:seekWidgetByName(pServerBtn, "txtTips_1_2"), "Label");
                self:lSetLabelColor(serverStateLab, self.tTjsonTableCache[index][1].areaList[i].status);
                serverStateLab:setText(g_lglobal:getClientText("E_CHOOSE_SERVER_STATUS" .. self.tTjsonTableCache[index][1].areaList[i].status));

            else
                -- 隐藏未开启的服务区
                pServerBtn:setVisible(false);
                pServerBtn:setTouchEnabled(false);
            end
        end

        curListIndex = curListIndex + 1;
    end

    self.bIsTabInCachePage = false;
end

-- 取消列表选中
function LDNDChooseAccount:lUnSelectTab()
    local groupListView = clscast(self.m_pUILayer:getWidgetByName("listviewServer"), "ListView");
    local items = clscast(groupListView, 'ListView'):getItems();
    local l = items:count();
    for i = 0, l - 1 do
        local node = items:objectAtIndex(i);
        local pButton = clscast(node, 'Button');
        if (pButton ~= nil) then
            local imgdise = pButton:getChildByName('imgdise');
            if (imgdise ~= nil) then
                imgdise:setVisible(false);
            end
        end
    end
end

-- 请求http
function LDNDChooseAccount:lHttpReconnection(groupIndex)

    --[[
    if self.pHttpConnect ~= nil then
        CC_SAFE_RELEASE(clscast(self.pHttpConnect, "CCObject"));
        self.pHttpConnect = nil;
    end
    --]]

    if groupIndex <= 0 then
        groupIndex = 1;
    end

    self.curServerGroupIndex = groupIndex;

    local serverid =((groupIndex - 1) * 10) + 1;
    local bUseSsl = g_lglobal.tSDKConfig.SDK_USE_SSL;
    local strHead = "http://";
    if bUseSsl ~= nil and true == bUseSsl then
        strHead = "https://";
    end
    local serverUrl = string.format(strHead .. "%s:%s/getgrouplist?", LConnectCenter:lGetIp(), LConnectCenter:lGetPort());
    serverUrl = serverUrl .. "channel=" .. DNDUtil:GetChannelId();
    serverUrl = serverUrl .. "&serverid=" .. serverid;
    serverUrl = serverUrl .. "&id=" .. DNDUtil:encryptToString(DNDUtil:GetUDID());
    -- DNDUtil:getServerId();
    cclog("%s", serverUrl);


    self.pHttpConnect = HttpConnection:create(serverUrl);
    self.pHttpConnect:retain();
    self.pHttpConnect:registerConnectSucceedCallback(self:lConnectSucceed());
    self.pHttpConnect:registerConnectFailedCallback(self:lConnectFailed());
    self.pHttpConnect:synConnectUrl();

end

-- 设置文本颜色
function LDNDChooseAccount:lSetLabelColor(pObj, status)
    if status == 0 then
        pObj:setColor(ccc3(59, 255, 0));
    elseif status == 1 then
        pObj:setColor(ccc3(255, 183, 0));
    elseif status == 2 then
        pObj:setColor(ccc3(255, 40, 44));
    end
end

---------------------------HTTP回调------------------------------
function LDNDChooseAccount:lConnectSucceed()
    return function()
        cclog("lConnectSucceed");
        if self.tTjsonTableCache == nil then
            self.tTjsonTableCache = { };
        end
        if self.pHttpConnect ~= nil then
            local requestStr = self.pHttpConnect:getRequestBody();
            cclog("%s", requestStr);
            self.tTjsonTableCache[self.curServerGroupIndex] = json.decode(requestStr);
            --            cclog(#self.tTjsonTableCache);

            if self.bIsFirstLoad == true then
                self.bIsFirstLoad = false;
                self:lInitSeverList();
                -- 第一次请求先显示已登录的服务器
                self:updateLoggedServer();
            else
                self:lUpdateGroupListByIndex(self.curServerGroupIndex);
            end

            -- CC_SAFE_RELEASE(clscast(self.pHttpConnect, "CCObject"));
            -- self.pHttpConnect = nil;
        end
    end
end

function LDNDChooseAccount:lConnectFailed()
    return function()
        self.bConcentIng = false;
        -- CC_SAFE_RELEASE(clscast(self.pHttpConnect, "CCObject"));
        -- self.pHttpConnect = nil;
        cclog("lConnectFailed");
    end
end

----------------------------UI回调--------------------------------
-- 进入按钮回调
function LDNDChooseAccount:onEnterTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self:onLeyerTouch()(pSender, eventType)
            if (self._sAccount == "" or self._sAccount == nil) then
                local msg = g_lglobal:getClientText("E_TXTTPL_8")
                DNDUiHelper:showMessage(msg)
            else
                print("onEnterTouch")
                self:writeCache()
                local account = g_lglobal:getAccount()
                clscast(account, 'DNDAccount'):setAccount(self._sAccount, self._sPwd)
                g_lglobal:lGotoScene(g_lglobal.SCENEID_LOGIN, nil)
            end
        end
    end
end
-- 按配置文件方式登录按钮回调（开发测试）
function LDNDChooseAccount:onEnterTouch2()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if (self.isConnect == true) then
                local pConnectCenter = clscast(DNDConnectCenter:shareInstant(), "DNDConnectCenter");
                pConnectCenter:closeGameServer();
            end

            if (self.isFastEnter == true) then
                CCApplication:sharedApplication():callJavaMethod(-10005, "on face book");
            end

            if #self.arrLoginRespon > 0 and self.arrLoginRespon[1] == "-1" then
                local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_messageBox.json")
                if (lpLayer ~= nil) then
                    lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
                    lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
                    lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
                    self.m_pUILayer:addWidget(lpLayer)

                    -- 退出按钮
                    local pCloseBtn = _.getButtonByName(lpLayer, "btnX");
                    local that = self;
                    pCloseBtn:addTouchEventListener( function(pSender, eventType)
                        if (eventType == TOUCH_EVENT_ENDED) then
                            that.m_pUILayer:removeWidget(lpLayer)
                        end
                    end );

                    -- 确认按钮
                    local pOkBtn = _.getButtonByName(lpLayer, "btnQue");
                    pOkBtn:addTouchEventListener( function(pSender, eventType)
                        if (eventType == TOUCH_EVENT_ENDED) then
                            g_lglobal:lGotoScene(g_lglobal.SCENEID_SPLASH, nil);
                        end
                    end );

                    -- 提示消息
                    local pMsgText = _.getLabelByName(lpLayer, "txtMsgZi");
                    pMsgText:setText(self.arrLoginRespon[2]);
                    return;
                end
            end

            local curSelect = clscast(pSender, "Button");
            curSelect:setTouchEnabled(false);

            -- 判断是否已选择服务器
            if self.tCurSelectServerInfo == nil then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_CHOOSE_SERVER_TIP"));
                curSelect:setTouchEnabled(true);
                return;
            end

            -- 保存当前进入的服务器信息
            local readCacheTable = { };
            local strKey = 'SERVER_CACHE_INFO';
            local serverCacheJson = CCUserDefault:sharedUserDefault():getStringForKey(strKey);
            if serverCacheJson ~= "" then
                readCacheTable = json.decode(serverCacheJson);
            end

            --            CCUserDefault:sharedUserDefault():setStringForKey(strKey, "");

            local groupIndex = self.tCurSelectServerInfo["groupIndex"];
            local serverIndex = self.tCurSelectServerInfo["serverIndex"];
            --            local serverIdVal = tostring(((groupIndex - 1) * 10) + serverIndex);
            --            local oldServerIdVal = tostring(g_lglobal:lGetCurServerId());
            --            --全局保存服务器id
            --            g_lglobal:lSetCurServerId(serverIdVal);
            --            if serverIdVal ~= oldServerIdVal then
            --                --重新连接
            --                local pConnectCenter = clscast(DNDConnectCenter:shareInstant(), "DNDConnectCenter");
            --                pConnectCenter:connectToIPD();
            --            end

            if self:checkHasServer(readCacheTable, groupIndex, serverIndex) == false then
                -- 如果不存在该缓存则添加
                self.tCurSelectServerInfo["enterTime"] = os.time();
                table.insert(readCacheTable, self.tCurSelectServerInfo);
                -- 限制最多保存10个
                if #readCacheTable > 10 then
                    table.remove(readCacheTable, 1);
                end


            else
                self:lUpdateCacheEnterTime(readCacheTable, groupIndex, serverIndex);
            end

            -- 转换为json保存
            local strData = json.encode(readCacheTable);
            cclog("server cache info:::%s", strData);
            CCUserDefault:sharedUserDefault():setStringForKey(strKey, strData);

            -- 缓存服务器名称
            CCUserDefault:sharedUserDefault():setStringForKey('SERVER_CACHE_NAME', self.tCurSelectServerInfo["name"]);

            --            g_lglobal:setNewTeachStep(g_lglobal.DEF_NEWTEACH_GUIDE_TALENT_SKILL)
            --            g_lglobal:setOptionsTeachStep(2)
            g_lglobal:lGotoScene(g_lglobal.SCENEID_LOGIN, nil);

            if g_lglobal.tSDKConfig.SDK_MODE == 'VN' then
                g_lglobal:lSetHasAccount(true)
            end
        end
    end
end

-- 判断是否已经缓存该区
function LDNDChooseAccount:checkHasServer(jsonCache, groupIndex, serverIndex)
    local hasServer = false;
    for key, value in ipairs(jsonCache) do
        local curServerInfo = value;
        if curServerInfo.groupIndex == groupIndex and curServerInfo.serverIndex == serverIndex then
            hasServer = true;
            break;
        end
    end

    return hasServer;
end

-- 更新已有缓存服务器的时间
function LDNDChooseAccount:lUpdateCacheEnterTime(jsonCache, groupIndex, serverIndex)

    for key, value in ipairs(jsonCache) do
        local curServerInfo = value;
        if curServerInfo.groupIndex == groupIndex and curServerInfo.serverIndex == serverIndex then
            curServerInfo["enterTime"] = os.time();
            curServerInfo["area"] = self.tCurSelectServerInfo["area"];
            curServerInfo["name"] = self.tCurSelectServerInfo["name"];
            curServerInfo["sid"] = self.tCurSelectServerInfo["sid"];
            curServerInfo["status"] = self.tCurSelectServerInfo["status"];
            curServerInfo["areaName"] = self.tCurSelectServerInfo["areaName"];
        end
    end

end

-- 返回最近登录的服务器
function LDNDChooseAccount:lGetLatestServer()
    local lastServer = nil;

    -- 获取缓存
    local readCacheTable = { };
    local strKey = 'SERVER_CACHE_INFO';
    local serverCacheJson = CCUserDefault:sharedUserDefault():getStringForKey(strKey);
    if serverCacheJson ~= "" then
        readCacheTable = json.decode(serverCacheJson);
    end

    if #readCacheTable <= 0 then
        return nil;
    end

    local maxTime = 0;
    -- 当前最大时间
    for key, value in ipairs(readCacheTable) do
        if value.enterTime > maxTime then
            maxTime = value.enterTime;
            lastServer = value;
        end
    end


    return lastServer;
end

-- 选服按钮回调
function LDNDChooseAccount:onSelectServerBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local curSelect = clscast(pSender, "ImageView");
            self:showSelectServerLayer();
        end
    end
end

-- 选服背景点击回调
function LDNDChooseAccount:onHideSelectServerClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self:hideSelectServerLayer();
        end
    end
end

-- 上一次登录按钮回调
function LDNDChooseAccount:lOnBntCurServer()

    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then

            local laststServerInfo = self:lGetLatestServer();
            if laststServerInfo ~= nil then


                local curSelectInfo = { };

                curSelectInfo["area"] = laststServerInfo.area;
                curSelectInfo["name"] = laststServerInfo.name;
                curSelectInfo["sid"] = laststServerInfo.sid;
                curSelectInfo["status"] = laststServerInfo.status;
                curSelectInfo["areaName"] = laststServerInfo.areaName;

                curSelectInfo["groupIndex"] = laststServerInfo.groupIndex;
                curSelectInfo["serverIndex"] = laststServerInfo.serverIndex;

                self.tCurSelectServerInfo = curSelectInfo;

                local curServerInfoLab = clscast(self.m_pUILayer:getWidgetByName("txtCurSeverInfo"), "Label");
                local serverIdVal =((curSelectInfo["groupIndex"] -1) * 10) + curSelectInfo["serverIndex"];
                local serverInfoStr = string.format(g_lglobal:getClientText("E_CHOOSE_SERVER_UNIT"), curSelectInfo["areaName"]);
                serverInfoStr = serverInfoStr .. "   " .. curSelectInfo["name"];
                curServerInfoLab:setText(serverInfoStr);
                self:lSetLabelColor(curServerInfoLab, curSelectInfo.status);
                curServerInfoLab:setVisible(true);

                -- 同步选中服务器
                self:lUpdateServerId(true);

            end

            self:hideSelectServerLayer();
        end
    end

end

-- 显示选服界面
function LDNDChooseAccount:showSelectServerLayer()

    -- 第一次进请求
    if self.tTjsonTableCache == nil then
        self:lHttpReconnection(DNDUtil:getServerId());
    end

    self.enterGameLayer:setVisible(false);
    self.enterGameLayer:setScale(0);

    self.selectServerLayer:setVisible(true);
    self.selectServerLayer:setScale(1);
end

-- 隐藏选服界面
function LDNDChooseAccount:hideSelectServerLayer()
    self.enterGameLayer:setVisible(true);
    self.enterGameLayer:setScale(1);

    self.selectServerLayer:setVisible(false);
    self.selectServerLayer:setScale(0);
end


------------------------------------------------------------
function LDNDChooseAccount:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_ACCOUNT) then
        if (buf.iSubType == ACCOUNT_PlayerRegister) then
            if (self.isFastEnter == true) then
                self:lBindState(buf);
            end
        end
    end
end

function LDNDChooseAccount:lBindState(buf)
    CCApplication:sharedApplication():callJavaMethod(10004, "lBindState");
    if (buf.iState == 1) or(buf.iState == 0) then
        self:lBoundOKCallback();
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_BOUND_SUCCEED"));
        if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
            CCApplication:sharedApplication():callJavaMethod(-10004, "on bound succeed");
        elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
            -- 安卓回调绑定成功接口
            CCApplication:sharedApplication():callJavaMethod(10004, "lBindState success");
            CCApplication:sharedApplication():callJavaMethod(22, "success");
        end
    elseif (buf.iState == 2) then
        local pBtnBind = clscast(UIHelper:seekWidgetByName(self.enterGameLayer, "btnBind"), "Button");
        pBtnBind:setTouchEnabled(true);
        pBtnBind:setBright(true);
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_BOUND_FAIL"));

        if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
            CCApplication:sharedApplication():callJavaMethod(-10005, "on bound fail");
        elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
            -- 安卓回调绑定失败接口
            CCApplication:sharedApplication():callJavaMethod(10004, "lBindState fail");
            CCApplication:sharedApplication():callJavaMethod(22, "fail");
        end
    end
end


function LDNDChooseAccount:lSendBoundData()
    local lTransformToTable = function(bData)
        local size = bData:size();
        local tTrans = { };
        for i = 0, size - 1 do
            tTrans[i] = bData[i];
        end
        return tTrans;
    end

    pData = LNetPlayerRegister.new();
    pData.strAccount = lTransformToTable(DNDUtil:encryptToBytes(g_lglobal.sBoundId));
    pData.strPwd = lTransformToTable(DNDUtil:encryptToBytes('11'));
    pData.strVersion = LConnectCenter:lGetVersionFormat();
    pData.strModel = DNDUtil:getSystemName();
    pData.iChannel = DNDUtil:GetChannelId();
    pData.strUDID = DNDUtil:GetUDID();
    lSend(pData, self, false);
end

-- 派发加载资源完成的事件
function LDNDChooseAccount:lSendIdLoadResource()
    local strKeyID = "ID_RES_OK"
    local isShowId = CCUserDefault:sharedUserDefault():getStringForKey(strKeyID);
    if isShowId == nil or isShowId == "" then
        if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
            local event = 'RS-a,RS-a';
            CCApplication:sharedApplication():callJavaMethod(LUA_IOS_SDKID_RS, event);
        elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
            CCApplication:sharedApplication():callJavaMethod(31004, "RS-a");
        end
    else
        return;
    end
    CCUserDefault:sharedUserDefault():setStringForKey(strKeyID, 1);
end

function LDNDChooseAccount:lInitHelp(pLayout)
    local pPanel4 = _.getPanelByName(pLayout, 'Panel_4_0')
    if pPanel4 == nil then return end
    local help = _.getListViewByName(pLayout, 'ListView');
    local verIcon = _.getPanelByName(pLayout, 'panelVersion')
    if g_lglobal.tSDKConfig.SDK_MODE ~= 'ID' or g_lglobal.tConfig.isShowPretend == false then
        help:setScale(0);
        return;
    else
        verIcon:setPositionY(pPanel4:getPositionY() + 20);
        help:setVisible(true);
    end
    local helpBtn = _.getButtonByName(help, 'btn01');
    helpBtn:setTouchEnabled(true);
    helpBtn:addTouchEventListener(self:lOnGotoHelp());
end

function LDNDChooseAccount:lOnGotoHelp()
    return function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            local url = 'https://www.facebook.com/256941691367506/';
            if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
                CCApplication:sharedApplication():callJavaMethod(LUA_IOS_SDKID_URL, url);
            elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
                -- CCApplication:sharedApplication():callJavaMethod(10004, "lOnGotoHelp ");
                CCApplication:sharedApplication():callJavaMethod(22001, url);
            end
        end
    end
end  

-- 按配置文件方式登录按钮回调（开发测试）
function LDNDChooseAccount:onEnterTouch3()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
                -- 越南安卓登陆接口
                local sdkmode = g_lglobal.tSDKConfig.SDK_MODE;
                -- CCApplication:sharedApplication():callJavaMethod(10004, "VN-LOGIN");
                if (sdkmode == "VN") then
                    CCApplication:sharedApplication():callJavaMethod(1, "VN-LOGIN");
                end

            else
                CCApplication:sharedApplication():callJavaMethod(-10003, "on aout Login");
            end
        end
        pSender:setTouchEnabled(false)
        pSender:setBright(false)
        self.isRun = false

        local fun = function()
            pSender:setTouchEnabled(true)
            pSender:setBright(true)
            self.isRun = true
        end

        _.scheduleOnce(self, fun, 2)
    end
end

function LDNDChooseAccount:lVnMsgDispose()
    local that = self
    local into = function()
        if g_lglobal:lGetHasAccount() == false then
            that:onEnterTouch2()(that.pEnterGameBtn, TOUCH_EVENT_ENDED)
        end
    end
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SDK_VNLOFIN, into));
end

LSceneList[g_lglobal.SCENEID_CHOOSEACCOUNT] = LDNDChooseAccount;
-- endregion
