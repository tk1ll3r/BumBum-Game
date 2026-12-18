LLayerPlayerRegister = class('LLayerPlayerRegister', function()
    return DNDScene:create(999)
end )

local m = LLayerPlayerRegister;
m.pUILayer = nil;
m.pLayout = nil;
m.isFastEnter = false;
m.pTxtAccount = nil;
m.pTxtPwd1 = nil;
m.pTxtPwd2 = nil;
m.strAccount = "";
m.strPwd = "";
m.pParentUILayer = nil;

function LLayerPlayerRegister:lOnEnter()
    self.pUILayer = TouchGroup:create();
    self.pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_denglu_zhuce.json");
    if (self.pLayout ~= nil) then
        self.pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        self.pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        self.pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(self.pLayout);
    else
        return;
    end
    clscast(self, "CCNode"):addChild(self.pUILayer);
    --连接游戏服务器,这是为了登录和注册新增加的流程，应该在关闭登录和注册界面的时候断开连接
    --local pConnectCenter = clscast(DNDConnectCenter:shareInstant(), "DNDConnectCenter");
    --pConnectCenter:connectGameServer();
    self:AddNetEventListener(MAIN_ACCOUNT, ACCOUNT_PlayerRegister);
    -- 初始化UI
    self:lInitUI();
end

function LLayerPlayerRegister:lInit()
end
function LLayerPlayerRegister:lOnExit()
    --local pConnectCenter = clscast(DNDConnectCenter:shareInstant(), "DNDConnectCenter");
    --pConnectCenter:closeGameServer();
    self:removeNetEventListener(MAIN_ACCOUNT, ACCOUNT_PlayerRegister);
end
function LLayerPlayerRegister:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_ACCOUNT) then
        if (buf.iSubType == ACCOUNT_PlayerRegister) then
            if (self.isFastEnter == false) then
                self:lRegisterState(buf);
            else
                self:lBindState(buf);
            end
        end
    end
end
-- 初始化UI
function LLayerPlayerRegister:lInitUI(buf)
    -- 账号输入框
    self.pTxtAccount = clscast(self.pUILayer:getWidgetByName("txtAccount"), "TextField");
    if (self.pTxtAccount ~= nil) then
        self.pTxtAccount:addEventListenerTextField(self:lOnTxtAccountChange());
    end
    -- 密码输入框1
    self.pTxtPwd1 = clscast(self.pUILayer:getWidgetByName("txtPassword1"), "TextField");
    if (self.pTxtPwd1 ~= nil) then
        self.pTxtPwd1:addEventListenerTextField(self:lOnTxtPwd1Change());
    end
    -- 密码输入框2
    self.pTxtPwd2 = clscast(self.pUILayer:getWidgetByName("txtPassword2"), "TextField");
    if (self.pTxtPwd2 ~= nil) then
        self.pTxtPwd2:addEventListenerTextField(self:lOnTxtPwd2Change());
    end
    -- 关闭按钮
    local pBtnClose = clscast(self.pUILayer:getWidgetByName("btnClose"), "Button");
    if (pBtnClose ~= nil) then
        pBtnClose:addTouchEventListener(self:lOnBtnCloseClick());
    end
    -- 确定按钮
    local pBtnOk = clscast(self.pUILayer:getWidgetByName("btnQue"), "Button");
    if (pBtnOk ~= nil) then
        pBtnOk:addTouchEventListener(self:lOnBtnOkClick());
    end
    -- 判断是注册还是绑定，显示不同的标题
    local pTitle1 = clscast(self.pUILayer:getWidgetByName("fntRegister"), "Label");
    local pTitle2 = clscast(self.pUILayer:getWidgetByName("fntBind"), "Label");
    if (pTitle1 ~= nil and pTitle2 ~= nil) then
        if (self.isFastEnter == false) then
            pTitle1:setVisible(true);
            pTitle2:setVisible(false);
        else
            pTitle1:setVisible(false);
            pTitle2:setVisible(true);
        end
    end
end
-- 账号输入框输入回调
function LLayerPlayerRegister:lOnTxtAccountChange()
    return function(pSender, eventType)
        if (eventType == TEXTFIELD_EVENT_INSERT_TEXT or eventType == TEXTFIELD_EVENT_DELETE_BACKWARD) then
            local strAccount = self.pTxtAccount:getStringValue();
            local strLen = string.len(strAccount);
            local pImgTick = clscast(self.pUILayer:getWidgetByName("imgGou1"), "ImageView");
            if (strLen >= 6 and strLen <= 16) then
                pImgTick:setVisible(true);
            else
                pImgTick:setVisible(false);
            end
            -- 限定最大长度为16*2位
            strAccount = DNDUiHelper:getLimitedTextCount(strAccount, 16);
            self.pTxtAccount:setText(strAccount);
        end
    end
end
-- 密码输入框1输入回调
function LLayerPlayerRegister:lOnTxtPwd1Change()
    return function(pSender, eventType)
        if (eventType == TEXTFIELD_EVENT_INSERT_TEXT or eventType == TEXTFIELD_EVENT_DELETE_BACKWARD) then
            local strPwd1 = self.pTxtPwd1:getStringValue();
            local strLen = string.len(strPwd1);
            local pImgTick = clscast(self.pUILayer:getWidgetByName("imgGou2"), "ImageView");
            local pImgTick3 = clscast(self.pUILayer:getWidgetByName("imgGou3"), "ImageView");
            if (strLen >= 6 and strLen <= 16) then
                pImgTick:setVisible(true);
                self.pTxtPwd2:setTouchEnabled(true);
            else
                pImgTick:setVisible(false);
                self.pTxtPwd2:setTouchEnabled(false);
            end
            -- 限定最大长度为16*2位
            strPwd1 = DNDUiHelper:getLimitedTextCount(strPwd1, 16);
            self.pTxtPwd1:setText(strPwd1);
            self.pTxtPwd2:setText("");
            pImgTick3:setVisible(false);
        end
    end
end
-- 密码输入框2输入回调
function LLayerPlayerRegister:lOnTxtPwd2Change()
    return function(pSender, eventType)
        if (eventType == TEXTFIELD_EVENT_INSERT_TEXT or eventType == TEXTFIELD_EVENT_DELETE_BACKWARD) then
            local strPwd1 = self.pTxtPwd1:getStringValue();
            local strPwd2 = self.pTxtPwd2:getStringValue();
            local strLen = string.len(strPwd2);
            local pImgTick = clscast(self.pUILayer:getWidgetByName("imgGou3"), "ImageView");
            local pTxtTips = clscast(self.pUILayer:getWidgetByName("txtTishi2"), "Label");
            if (strLen >= 6 and strLen <= 16 and strPwd1 == strPwd2) then
                pImgTick:setVisible(true);
                pTxtTips:setVisible(false);
            else
                pImgTick:setVisible(false);
                pTxtTips:setVisible(true);
            end
            -- 限定最大长度为16*2位
            strPwd2 = DNDUiHelper:getLimitedTextCount(strPwd2, 16);
            self.pTxtPwd2:setText(strPwd2);
        end
    end
end
-- 关闭按钮回调
function LLayerPlayerRegister:lOnBtnCloseClick()
    return function(pSender, eventType)
        if (eventType ~= TOUCH_EVENT_ENDED) then return; end
        if (self.isFastEnter == false) then
            if (self.pParentUILayer ~= nil) then
                local pEnterGameLayer = clscast(self.pParentUILayer:getWidgetByName("panelform2"), "Layout");
                local pPanelLogin = clscast(self.pParentUILayer:getWidgetByName("panelLogin"), "Layout");
                if (pEnterGameLayer ~= nil and pPanelLogin ~= nil) then
                    pEnterGameLayer:setScale(0);
                    pPanelLogin:setScale(1);
                end
            end
        end
        _.removeFromParentAndCleanup(self);
        -- 也可以写为self:removeFromParentAndCleanup(true),前面的写法可以容错
    end
end
-- 确定按钮点击回调
function LLayerPlayerRegister:lOnBtnOkClick()
    return function(pSender, eventType)
        if (eventType ~= TOUCH_EVENT_ENDED) then return; end
        local strAccount = self.pTxtAccount:getStringValue();
        local strPwd1 = self.pTxtPwd1:getStringValue();
        local strPwd2 = self.pTxtPwd2:getStringValue();
        -- 判断账号是否全为英文字母和数字组成,以及长度是否合法
        local iAccountLen = string.len(strAccount);
        if (iAccountLen < 6 or iAccountLen > 16) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_PLAYERREGISTER1"));
            return;
        end
        for i = 1, iAccountLen do
            local ASCCode = string.byte(strAccount, i)
            if (ASCCode < 48 or(ASCCode > 57 and ASCCode < 65) or(ASCCode > 90 and ASCCode < 97) or ASCCode > 122) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_PLAYERREGISTER2"));
                return;
            end
        end
        -- 判断密码长度是否合法
        local iPwd1Len = string.len(strPwd1);
        if (iPwd1Len < 6 or iPwd1Len > 16) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_PLAYERREGISTER3"));
            return;
        end
        -- 判断两次输入密码是否相同
        if (strPwd1 ~= strPwd2) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_PLAYERREGISTER4"));
            return;
        end
        -- 上面的检测都通过了就可以发送协议了
        self.strAccount =strAccount;
        self.strPwd = strPwd1;
        local pData = nil;
        if (self.isFastEnter == true) then
            pData = LNetPlayerRegister.new();
            pData.strAccount = self:lTransformToTable(DNDUtil:encryptToBytes(strAccount));
            pData.strPwd = self:lTransformToTable(DNDUtil:encryptToBytes(strPwd1));
            pData.strVersion = LConnectCenter:lGetVersionFormat();
            pData.strModel = DNDUtil:getSystemName();
            pData.iChannel = DNDUtil:GetChannelId();
            pData.strUDID = DNDUtil:GetUDID();
        else
            pData = LNetPlayerRegister.new();
            pData.strAccount = self:lTransformToTable(DNDUtil:encryptToBytes(strAccount));
            pData.strPwd = self:lTransformToTable(DNDUtil:encryptToBytes(strPwd1));
            pData.strVersion = LConnectCenter:lGetVersionFormat();
            pData.strModel = DNDUtil:getSystemName();
            pData.iChannel = DNDUtil:GetChannelId();
        end
        lSend(pData, self, true);
    end
end
-- 登录返回状态判断
function LLayerPlayerRegister:lRegisterState(buf)
    -- buf.iState 0注册失败，1注册成功，2账号已注册
    if (buf.iState == 1) then
        DNDUtil:writeFile("ppyzxna", self.strAccount);
        DNDUtil:writeFile("ppyzxnp", self.strPwd);
        local pLogin = LLayerPlayerLogin.new();
        pLogin.pParentUILayer = self.pParentUILayer;
        pLogin = clscast(pLogin, "CCNode");
        clscast(clscast(self, 'CCNode'):getParent(), 'CCNode'):addChild(pLogin);
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_PLAYERREGISTER7"), 2);
        --#延迟0.2秒再从父节点移除，不然会出现宕机的现象（迭代器报错），不能在接收协议处理的地方马上将自身移除
        local removeSelf = function()
            _.removeFromParentAndCleanup(self);
        end
        local pDelayTime = CCDelayTime:create(0.2);
        local pCallFunc = CCCallFunc:create(removeSelf);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
    elseif (buf.iState == 2) then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_PLAYERREGISTER5"), 2);
    elseif (buf.iState == 0) then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_PLAYERREGISTER6"), 2);
    end
end
-- 绑定返回状态判断
function LLayerPlayerRegister:lBindState(buf)
    -- buf.iState 0账号已经被绑定，1绑定成功，2账号已经被注册
    if (buf.iState == 1) then
        --写入本地玩家信息缓存文件,如果绑定成功，则标记为玩家已经用账号和密码登录过游戏了，并把账号和密码保存到本地
        local strKey = "LOGIN_WITH_ACCOUNT_AND_PASSWORD";
        CCUserDefault:sharedUserDefault():setStringForKey(strKey, "13579");
        local strKey = "BIND_ACCOUNT_AND_PASSWORD";
        CCUserDefault:sharedUserDefault():setStringForKey(strKey, "13579");
        DNDUtil:writeFile("ppyzxna", self.strAccount);
        DNDUtil:writeFile("ppyzxnp", self.strPwd);
        --将绑定按钮变灰
        local pBtnBind = clscast(self.pParentUILayer:getWidgetByName("btnBind"), "Button");
        local pTxtBind = UIHelper:seekWidgetByName(pBtnBind, "fntZi0");
        local pTxtHadBind = UIHelper:seekWidgetByName(pBtnBind, "fntZi1");
        clscast(pBtnBind,"CCNode"):setBright(false);
        pBtnBind:setTouchEnabled(false);
        clscast(pTxtBind,"CCNode"):setVisible(false);
        clscast(pTxtHadBind,"CCNode"):setVisible(true);
        --#延迟0.2秒再从父节点移除，不然会出现宕机的现象（迭代器报错），不能在接收协议处理的地方马上将自身移除
        local pLogin = LLayerPlayerLogin.new();
        pLogin.pParentUILayer = self.pParentUILayer;
        pLogin.isFastEnter =true;
        pLogin = clscast(pLogin, "CCNode");
        clscast(clscast(self, 'CCNode'):getParent(), 'CCNode'):addChild(pLogin);
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_PLAYERREGISTER7"), 2);
        local removeSelf = function()
            _.removeFromParentAndCleanup(self);
        end
        local pDelayTime = CCDelayTime:create(0.2);
        local pCallFunc = CCCallFunc:create(removeSelf);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
    elseif (buf.iState == 0) then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_PLAYERREGISTER8"), 2);
    elseif (buf.iState == 2) then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_PLAYERREGISTER5"), 2);
    end
end
--将bData指向的数据转化成table型数据，否则在发送数据的时候会出错
function LLayerPlayerRegister:lTransformToTable(bData)
    local size = bData:size();
    local tTrans = {};
    for i = 0,size-1 do
        tTrans[i] = bData[i];
    end
    return tTrans;
end