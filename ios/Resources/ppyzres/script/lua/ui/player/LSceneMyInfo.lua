--[[
更换头像与系统设置
14\12\18 20：13
wm
]]--

LSceneMyInfo = class('LSceneMyInfo', function()
    return DNDScene:create(999)
end )

local m = LSceneMyInfo
m._super = nil;
m.isLoad = false;
m.pLanguagePanel = nil;
m.iChangeCarId = 20093;
m.pChangeCaridNum = nil;
m.pFieldName = nil;

m.tMsgUuid = { };

m.pLayout = nil;

m.pChangeNamePanel = nil

function LSceneMyInfo:lSetSuper(super)
    self._super = super;
end
function LSceneMyInfo:lOnNetRecv(buf)
    if buf.iMainType == MAIN_ERROR then
        if buf.iSubType == ERROR_ProtocolError then
            g_lglobal:lShowErrorMsg(buf);
            return;
        end
    end

    if buf.iMainType == CMD_MAIN_TASK then
        if buf.iSubType == CMD_TASK_TiroTaskOk then
            lSend(buf);
        end
    elseif buf.iMainType == MAIN_PLAYER then
        if buf.iSubType == PLAYER_UpdatePlayerName then
            self:lChangeNameOK(buf);
        end
    end
end


function LSceneMyInfo:lOnExit()
    g_lglobal:setTouchLayerIsTouch(true);
    cclog("%s", "LSceneMyInfo:lOnExit")
    -- 如果要释放资源的话记得设为空
    if nil ~= self.pLanguagePanel then
        -- _.removeFromParentAndCleanup(self.pLanguagePanel)
        CC_SAFE_RELEASE(clscast(self.pLanguagePanel, 'CCObject'))
        self.pLanguagePanel = nil
    end

    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = { }
    self:removeNetEventListener(MAIN_PLAYER, PLAYER_UpdatePlayerName);

    g_lglobal:lSetIsLandHaveLayout(false);
end 

function LSceneMyInfo:lOnEnter()
    g_lglobal:lSetIsLandHaveLayout(true);

    self:AddNetEventListener(MAIN_PLAYER, PLAYER_UpdatePlayerName);
    g_lglobal:setTouchLayerIsTouch(false);
    if (self.isLoad == true) then
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
        return;
    end
    self.isLoad = true;
    ActionManager:shareManager():playActionByName("UI_genghuantouxiang_pp.json", "onEnter")
    self:initBtn();
    self:lInitLanguage();
    self:lInitLpBoundAccount();
    self:lInitLoginOutAccount()

    -- 监听事件
    self.tMsgUuid = { };
    self.pChangeCaridNum = nil;
    local callback = function() self:lRefreshCarNum() end
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_UPDATEBAGCACHE, callback))
end

-- 设置头像
function LSceneMyInfo:setAvatar(id, jobType)
    cclog("avatarId:%d", id);
    local avatarPath = self:getAvatarNameById(id, jobType)
    clscast(self._pImgAvatar, 'ImageView'):loadTexture(avatarPath)
    cclog("avatarPath:%s", avatarPath)
end

-- 获取头像路径
function LSceneMyInfo:getAvatarNameById(id, jobType)
    local avatarPath = g_lglobal:getAvatarFileNameById(id, jobType);
    --    local arrAvatas = g_lglobal.arrAvatarsData
    --    if (id > 0 and id <= 4) then
    --        avatarPath = UI_AVATAR_PATH .. id .. '.jpg'
    --    else
    --        table.foreach(arrAvatas, function(i, v)
    --            if (v["id"] == id) then
    --                avatarPath = UI_PATH_HEAD .. v['icon']
    --            end
    --        end )
    --    end
    return avatarPath
end

-- 初始化函数
function LSceneMyInfo:lInit()
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_genghuantouxiang_pp.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut());
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut());
        lpUILayer:addWidget(lpLayer);
        self.pLayout = lpLayer;
    end
    -------事件回调方法-------
    -- 关闭按钮回调
    local onCloseBtnTouch = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if (self._imgContainer:isVisible()) then
                self._imgContainer:setScale(0)
                self._imgContainer:setVisible(false)
            else
                -- self._uiLayer:removeFromParentAndCleanup(true)
                clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
            end
        end
    end
    local onChangeTouch = function(pSender, eType)
        if (eType ~= TOUCH_EVENT_ENDED) then return end
        self._imgContainer:setVisible(true);
        -- self._imgContainer:setScale(1);
        self._imgContainer:setTouchEnabled(true);
        ActionManager:shareManager():playActionByName("UI_genghuantouxiang_pp.json", "onShow")
    end
    local onNewAvatarTouch = function(pSender, eType)
        if (eType == TOUCH_EVENT_ENDED) then
            local node = clscast(pSender, 'CCNode')
            local iAvatarId = node:getTag()
            cclog("TagId:%d", iAvatarId)
            cclog("onNewAvatarTouch")

            -- 修改主场景头像
            local pDNDAccount = g_lglobal:getAccount()
            local pPlayerInfo = pDNDAccount:getPlayer()
            local avatarName = self:getAvatarNameById(iAvatarId, pPlayerInfo:getJobType())
            pPlayerInfo:setAvatarId(iAvatarId)
            self:setAvatar(iAvatarId, pPlayerInfo:getJobType())
            self._imgContainer:setScale(0)
            self._imgContainer:setVisible(false)

            self._super:lRefreshAvatar(avatarName);
            -- 发送修改头像协议
            local pData = LNetUpdateFace.new()
            pData.iFaceId = iAvatarId
            lSend(pData, self, true);
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_SET_AVATAR_SUCCESS"))
        end
    end

    -------节点查找-------
    local lLabName = lpUILayer:getWidgetByName('labName')
    local lLabID = lpUILayer:getWidgetByName('labID')
    local lLabLevel = lpUILayer:getWidgetByName('nLabLevel')
    local lLabExp = lpUILayer:getWidgetByName('labExp')
    local lImgVip = lpUILayer:getWidgetByName('imgVIP')
    local lImgAvatar = lpUILayer:getWidgetByName('imgAvatar')
    local lImgContainer = lpUILayer:getWidgetByName('imgContainer')
    local lImgAavtarTpl = lpUILayer:getWidgetByName('imgTouxiangTpl')
    local lBtnChangeAvatar = lpUILayer:getWidgetByName('btnChange')
    local lBtnSysSetting = lpUILayer:getWidgetByName('btnSysSetting')
    local lBtnClose = lpUILayer:getWidgetByName('btnClose')
    local lListViewMain = lpUILayer:getWidgetByName('ListViewMain')
    local lListViewTpl = lpUILayer:getWidgetByName('ListViewTpl')
    local lPanelSubItems = lpUILayer:getWidgetByName('subItems')
    local lImgAvatarBg = lpUILayer:getWidgetByName('imgMingl')

    -- 当前服务器
    local lCurServerLab = clscast(lpUILayer:getWidgetByName('txtCurServerName'), 'Label');
    lCurServerLab:setText(g_lglobal:lGetCurServerName());


    --------事件绑定-------
    lBtnClose:addTouchEventListener(onCloseBtnTouch)
    -- lBtnChangeAvatar:addTouchEventListener(onChangeTouch)
    --------属性设置-------
    local pDNDAccount = g_lglobal:getAccount()
    local pPlayerInfo = pDNDAccount:getPlayer()
    lImgContainer:setVisible(false);
    -- 暂时屏蔽头像
    lBtnChangeAvatar:setVisible(false);

    clscast(lLabID, 'Label'):setText(pPlayerInfo:getPlayerId())
    clscast(lLabLevel, 'LabelAtlas'):setStringValue(pPlayerInfo:getPlayerCurLevel())
    local sExp = g_lglobal:getPlayerUpdateProgress2(pPlayerInfo:getPlayerExp(), pPlayerInfo:getPlayerCurLevel())
    clscast(lLabExp, 'Label'):setText(sExp)
    -- 称号
    lImgAvatarBg = clscast(lImgAvatarBg, "ImageView")
    lImgAvatarBg:setVisible(false)
    local iLevel = pPlayerInfo:getPlayerCurLevel()
    local iMedalId = pPlayerInfo:getSuitMedalId();
    local iMedalLevel = g_lglobal:getAdvancedLevelById(iMedalId)
    local sName = pPlayerInfo:getPlayerName()
    local pTitle = DNDPlayerTitle:create(iLevel, 0, iMedalLevel, sName)
    local pParent = lImgAvatarBg:getParent()
    local positionX, positionY = lImgAvatarBg:getPosition()
    positionY = positionY - math.floor(pTitle:getContentSize().height * 0.5)
    pTitle:setPosition(CCPointMake(positionX, positionY))
    clscast(pParent, "ImageView"):addNode(pTitle)

    -- VIP
    local vipLevel = pPlayerInfo:getVipLevel()
    cclog("vipLevel:%d", vipLevel)
    lImgVip = clscast(lImgVip, "ImageView")
    if (vipLevel == 0) then
        lImgVip:setVisible(false)
    elseif (vipLevel > 1) then

        local vipLogoPath = string.format("imgVip%02d.png", vipLevel)
        clscast(lImgVip, 'ImageView'):loadTexture(vipLogoPath, UI_TEX_TYPE_PLIST);

        --        local  = UI_NORMAL_PATH .. "imgVIP" .. ..".png"
        --        lImgVip:loadTexture( vipLogoPath)

    end
    lBtnSysSetting:setVisible(false)
    lBtnSysSetting:setTouchEnabled(false)
    lBtnSysSetting:setBright(false)


    -- 更改名字
    local pChangeNameBtn = _.getButtonByName(lpLayer, 'btnGaiming');
    pChangeNameBtn:addTouchEventListener(self:lOnShowChangeName());

    -- 先屏蔽头像，以后打开的时需要做延时加，太卡了
    --[[
    local arrAvatas = g_lglobal.arrAvatarsData
    local count = 0
    local subList = clscast(lPanelSubItems:clone(), 'Widget')
    local mainList = clscast(lListViewMain, 'ListView')
    table.foreach(arrAvatas, function(i, v)
        count = count + 1;

        local pImg = clscast(lImgAavtarTpl:clone(), 'ImageView')

        if( v['icon'] ~= nil ) then
            local sAvatarPath = UI_AVATAR_PATH .. v['icon']
            local iWidth = pImg:getContentSize().width + 10
            local flag = count % 5

            pImg:loadTexture(sAvatarPath)
            pImg:setTag(v["id"])
            pImg:setTouchEnabled(true)
            pImg:addTouchEventListener(onNewAvatarTouch)
            pImg:setVisible(true)
            subList:addChild(pImg)

            if (flag > 0) then
                pImg:setPosition(CCPointMake((flag - 1) * iWidth, 0))
            end

            if (flag == 0) then
                pImg:setPosition(CCPointMake(4 * iWidth, 0))
                subList:setVisible(true)
                subList:setTouchEnabled(false)
                mainList:pushBackCustomItem(subList)
                subList = clscast(lPanelSubItems:clone(), 'Widget')
            end
        else
             cclog("id:%d icon is nil!!!", v['id'])
        end

    end )
    --]]
    --------缓存节点-------


    clscast(self, 'CCNode'):addChild(lpUILayer)

    self._pImgAvatar = lImgAvatar
    -- self._pImgAvatar:retain();
    self._imgContainer = lImgContainer;
    self._uiLayer = lpUILayer;

    self:setAvatar(pPlayerInfo:getAvatarId(), pPlayerInfo:getJobType());

    if g_lglobal.tSDKConfig.SDK_MODE == 'VN' then
        local pBtnFb = _.getButtonByName(lpLayer, 'btn_fb')
        pBtnFb:setVisible(true)
        pBtnFb:setTouchEnabled(true)
        pBtnFb:addTouchEventListener(self:lOnGotFacebookShare())
    else
        local pBtnFb = _.getButtonByName(lpLayer, 'btn_fb')
        if pBtnFb ~= nil then
            pBtnFb:setVisible(false)
            pBtnFb:setTouchEnabled(false)
        end
    end
end

-- 跳转到 facebook 分享
function LSceneMyInfo:lOnGotFacebookShare()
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

function LSceneMyInfo:initBtn()
    local pUILayer = self._uiLayer;
    local pMusic = DNDAudioManager:shareAudio();
    local openMusic = pMusic:getIsBackGroundMusicOpen();
    local openSund = pMusic:getIsSoundOpen();
    local onpenPicture = CCDirector:sharedDirector():isLowDev();
    -- 音乐
    local pMusicBtn = pUILayer:getWidgetByName('btnSetting01');
    local pSeting1 = pUILayer:getWidgetByName('imgSetting01');
    local on1 = pSeting1:getChildByName('Labelon');
    local off1 = pSeting1:getChildByName('Labeloff');
    on1:setVisible(false);
    off1:setVisible(false);
    if (openMusic == true) then
        on1:setVisible(true);
    else
        off1:setVisible(true);
    end

    local onBtnM = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        if (on1:isVisible() == true) then
            on1:setVisible(false);
            off1:setVisible(true);
            pMusic:SetBackGroundMusicOpen(false);
        else
            on1:setVisible(true);
            off1:setVisible(false);
            pMusic:SetBackGroundMusicOpen(true);
        end
    end
    pMusicBtn:addTouchEventListener(onBtnM);


    -- 音效
    local pSoundBtn = pUILayer:getWidgetByName('btnSetting02');
    local pSeting2 = pUILayer:getWidgetByName('imgSetting02');
    local on2 = pSeting2:getChildByName('Labelon');
    local off2 = pSeting2:getChildByName('Labeloff');
    on2:setVisible(false);
    off2:setVisible(false);
    if (openSund == true) then
        on2:setVisible(true);
    else
        off2:setVisible(true);
    end

    local onBtnS = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        if (on2:isVisible() == true) then
            on2:setVisible(false);
            off2:setVisible(true);
            pMusic:SetSoundOpen(false);
        else
            on2:setVisible(true);
            off2:setVisible(false);
            pMusic:SetSoundOpen(true);
        end
    end
    pSoundBtn:addTouchEventListener(onBtnS);

    -- 画质
    local pPictureBtn = pUILayer:getWidgetByName('btnSetting03');
    local pSeting3 = pUILayer:getWidgetByName('imgSetting03');
    local on3 = pSeting3:getChildByName('Labelon');
    local off3 = pSeting3:getChildByName('Labeloff');
    on3:setVisible(false);
    off3:setVisible(false);
    --    if (g_lglobal.isLowDev == true) then
    --        off3:setVisible(true);
    --        pPictureBtn:setBright(false);
    --        pPictureBtn:setTouchEnabled(true);
    --    else
    local key = 'isLowDev';
    if (onpenPicture == false) then
        on3:setVisible(true);
        CCUserDefault:sharedUserDefault():setIntegerForKey(key, 1);
    else
        off3:setVisible(true);
        CCUserDefault:sharedUserDefault():setIntegerForKey(key, 2);
    end

    local onBtnP = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        if (on3:isVisible() == true) then
            on3:setVisible(false);
            off3:setVisible(true);
            CCDirector:sharedDirector():setIsLowDev(true);
            CCUserDefault:sharedUserDefault():setIntegerForKey(key, 2);
        else
            on3:setVisible(true);
            off3:setVisible(false);
            CCDirector:sharedDirector():setIsLowDev(false);
            CCUserDefault:sharedUserDefault():setIntegerForKey(key, 1);
        end
    end
    pPictureBtn:addTouchEventListener(onBtnP);
    --    end

    -- 登入选角
    local pSelcetPlayerBtn = pUILayer:getWidgetByName('btnBacktojuese');
    -- 用户中心
    local pPlayerBtn = pUILayer:getWidgetByName('btnBacktojuese_0');

    if (g_lglobal.tSDKConfig.SDK_REGION == 1) then
        local font = _.getLabelBMFontByName(pPlayerBtn, 'LabelBacktojuese');
        local strF = g_lglobal:getClientText("E_CLEAR_ACCOUNT");
        font:setText(strF);
    end

    local onBtnSelect = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        g_lglobal:lEfunRequestEvent("logoutRole");
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        g_lglobal:lGotoScene(g_lglobal.SCENEID_LOGIN, nil)
        g_lglobal:getAccount():unregisterProtocolProcesser();
        -- g_lglobal:gotoFirstScene();
    end

    local onBtnPlayer = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        if (g_lglobal.tSDKConfig.SDK_REGION == 1) then
            local iskey = "IS_LOFIN_OUT";
            CCUserDefault:sharedUserDefault():setIntegerForKey(iskey, 1);
        end
        g_lglobal:showUserCenter();
    end

    pSelcetPlayerBtn:addTouchEventListener(onBtnSelect);
    pPlayerBtn:addTouchEventListener(onBtnPlayer);

    if g_lglobal.tSDKConfig.SDK_SHOWUSECENTER == true then
        pPlayerBtn:setBright(true);
        pPlayerBtn:setTouchEnabled(true);
    else
        pPlayerBtn:setBright(false);
        pPlayerBtn:setTouchEnabled(false);
    end

end

function LSceneMyInfo:lInitLpBoundAccount()
    local label = _.getLabelByName(self.pLayout, 'Label_11')
    label:setVisible(false);
    local imageBA = _.getImageViewByName(self.pLayout, 'imgSetting05')
    imageBA:setScale(0);
    if g_lglobal.tSDKConfig.SDK_MODE == 'HK' then
        label:setVisible(true)
        imageBA:setScale(1);
        imageBA:setVisible(true)
        local btn = _.getButtonByName(imageBA, 'btnSetting');
        btn:setTouchEnabled(true)
        btn:addTouchEventListener(self:lOnBoundBtn())
    end
end

function LSceneMyInfo:lInitLoginOutAccount()
    local imageBA = _.getImageViewByName(self.pLayout, 'imgSetting06')
    if imageBA == nil then return end
    imageBA:setScale(0);
    if g_lglobal.tSDKConfig.SDK_MODE == 'VN' then
        imageBA:setScale(1);
        imageBA:setVisible(true)
        local btn = _.getButtonByName(imageBA, 'btnOut');
        btn:setTouchEnabled(true)
        btn:addTouchEventListener(self:lOnLoginOutBtn())
    end
end

function LSceneMyInfo:lOnLoginOutBtn()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then
            return;
        end
        g_lglobal:lCallJavaSdkFun(6, "SDK-logout");
        g_lglobal:gotoFirstScene();
    end
end

function LSceneMyInfo:lOnBoundBtn()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then
            return;
        end

        if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
            CCApplication:sharedApplication():callJavaMethod(-10015, "on Lp bound Account");
        elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
            -- 安卓接口
            CCApplication:sharedApplication():callJavaMethod(115, "HK");
        end
    end
end

function LSceneMyInfo:lInitLanguage()
    local pImgLanguage = clscast(self._uiLayer:getWidgetByName('imgSetting04'), 'ImageView')
    local pLabel = clscast(self._uiLayer:getWidgetByName('Label_10'), 'Label')


    if nil == g_lglobal.tSDKConfig.SDK_CHANGE_LANGUAGE or false == g_lglobal.tSDKConfig.SDK_CHANGE_LANGUAGE then
        pImgLanguage:setVisible(false)
        pLabel:setVisible(false)
        return
    else
        pImgLanguage:setVisible(true)
        pLabel:setVisible(true)
    end

    pImgLanguage:setVisible(true)
    -- 切换语言
    local onChangeLanguage = function(pSender, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end

        -- 如果正在下载资源包，暂时不能切换语言
        if true == g_lglobal.isDownloadRes then
            DNDUiHelper:showMessage(g_lglobal:getClientText("CHANGE_LANGUAGE_LOCK"))
            return
        end

        CC_SAFE_RELEASE(clscast(self.pLanguagePanel, 'CCObject'))
        self.pLanguagePanel = LSceneLanguage.new()
        local pNode = clscast(self.pLanguagePanel, 'CCObject')
        pNode:retain()
        self.pLanguagePanel:lInit()
    end


    pImgLanguage:addTouchEventListener(onChangeLanguage)
    _.setTouchEnabled(pImgLanguage, true)

    --    for i = 0, pImgLanguage:getChildrenCount() -1 do
    --        local pChild = pImgLanguage:getChildren():objectAtIndex(i)
    --        _.setVisible(pChild, false)
    --    end

    -- 获取当前语言（默认为en）
    local lan = LSceneLanguage:lGetCurrLanguage()
    local label = _.getLabelBMFontByName(pImgLanguage, 'Labelon_EN')
    local str = 'E_LAN_' .. LSceneLanguage:lGetCurrLanguage();
    label:setText(g_lglobal:getClientText(str));
end

function LSceneMyInfo:lOnShowChangeName()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then
            return;
        end
        self:lIsShowMainLayer(false);
        self:lShowChangeName();
    end
end


function LSceneMyInfo:lIsShowMainLayer(isShow)
    local panel = self._uiLayer:getWidgetByName('Panel_10');
    if panel and isShow ~= nil then
        panel:setVisible(isShow);
    end
end

function LSceneMyInfo:lShowChangeName()
    local lpUILayer = TouchGroup:create()
    self.pChangeNamePanel = lpUILayer
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_gaiming.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut());
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut());
        lpUILayer:addWidget(lpLayer);
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(lpUILayer);

    local btnClose = _.getButtonByName(lpLayer, 'btnClose');
    btnClose:addTouchEventListener( function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            lpUILayer:removeFromParentAndCleanup(true)
            self:lIsShowMainLayer(true)
            self.pChangeCaridNum = nil
        end
    end );

    local btnAdd = _.getButtonByName(lpLayer, 'btnBuy');
    btnAdd:addTouchEventListener(self:lOnAddCar());

    local btnChange = _.getButtonByName(lpLayer, 'btnXiugai');
    btnChange:addTouchEventListener(self:lOnChageName());

    local fieldName = _.getTextFieldByName(lpLayer, 'TextField_4');
    fieldName:addEventListenerTextField(self:lOnTextChange());
    self.pFieldName = fieldName;

    -- 显示 拥有的数量
    self.pChangeCaridNum = _.getLabelByName(lpLayer, 'Label_shuliang');
    self:lRefreshCarNum();

    -- 创建物品
    local needIcon = _.getImageViewByName(lpLayer, 'imgGaimingka');
    local goodsIcon = DNDGoods:create(self.iChangeCarId);
    clscast(goodsIcon, 'CCNode'):setScale(0.7);
    needIcon:setOpacity(0);
    needIcon:addNode(clscast(goodsIcon, 'CCNode'));

end


function LSceneMyInfo:lRefreshCarNum()
    if self.pChangeCaridNum then
        local carNum = g_lglobal:getAccount():getBagLastNumByItemId(self.iChangeCarId);
        if carNum > 0 then
            self.pChangeCaridNum:setColor(g_lglobal.tConstant.COLOR_GREEN);
        else
            carNum = 0;
            self.pChangeCaridNum:setColor(g_lglobal.tConstant.COLOR_RED);
        end
        self.pChangeCaridNum:setText(carNum);
    end
end

-- 购买回调方法
function LSceneMyInfo:lBuyOk2(data)

end

function LSceneMyInfo:lOnTextChange()
    return function(pSend, iType)
        if (iType == TEXTFIELD_EVENT_INSERT_TEXT) or(iType == TEXTFIELD_EVENT_DELETE_BACKWARD) then
            local str =(clscast(pSend, 'TextField'):getStringValue());
            str = DNDUiHelper:getLimitedTextCount(str, 6);
            clscast(pSend, 'TextField'):setText(str);
        end
    end
end

function LSceneMyInfo:lOnAddCar()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_QTSHOP, nil);
            return;
        end
    end
end


function LSceneMyInfo:lChangeNameOK(buf)
    g_lglobal:getAccount():refreshBagItemByItemId(self.iChangeCarId, -1);
    local key = 'Default_name';
    DNDUiHelper:setStringForKey(key, buf.sName);
    self:lShowTiTile()
    if self.pChangeNamePanel then
        clscast(self.pChangeNamePanel, "CCNode"):removeFromParentAndCleanup(true);
    end
end

function LSceneMyInfo:lShowTiTile()
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_messageBox.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        pUILayer:addWidget(pLayout);
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(pUILayer);

    local onBtn = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            clscast(self, "CCNode"):removeFromParentAndCleanup(true);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_LOGIN, nil)
            g_lglobal:getAccount():unregisterProtocolProcesser();
            -- 删掉主场景的npc
            g_lglobal:clearRankHeroInfo();
            g_lglobal:clearAllHeroInfo();
            g_lglobal:lClearRankListCache();
        end
    end

    local pBtnOk = _.getButtonByName(pLayout, 'btnQue');
    local pCloseBtn = _.getButtonByName(pLayout, 'btnX');
    pCloseBtn:addTouchEventListener(onBtn);
    pBtnOk:addTouchEventListener(onBtn);
    local pLabel = _.getLabelByName(pLayout, 'txtMsgZi');
    pLabel:setText(g_lglobal:getClientText('E_CHANGE_NAME_TITLE3'));
    return true;
end

function LSceneMyInfo:lOnChageName()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then
            return;
        end

        local carNum = g_lglobal:getAccount():getBagLastNumByItemId(self.iChangeCarId);
        if carNum < 1 then
            local goods = g_lglobal:getOriginalGoodsById(self.iChangeCarId);
            local str = string.format(g_lglobal:getClientText('E_GOODS_NUMBET_LACK'), goods.name);
            DNDUiHelper:showMessage(str);
            return;
        end

        local needChangeName = self.pFieldName:getStringValue();

        if needChangeName == '' then
            DNDUiHelper:showMessage(g_lglobal:getClientText('E_CHANGE_NAME_TITLE1'));
            return;
        end

        if needChangeName == g_lglobal:getAccount():getPlayer():getPlayerName() then
            DNDUiHelper:showMessage(g_lglobal:getClientText('E_CHANGE_NAME_TITLE2'));
            return;
        end

        local pData = LNetChangeName.new()
        pData.sName = needChangeName;
        lSend(pData, self, true);

    end
end