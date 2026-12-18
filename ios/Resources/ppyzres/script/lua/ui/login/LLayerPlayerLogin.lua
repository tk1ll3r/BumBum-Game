LLayerPlayerLogin = class('LLayerPlayerLogin', function()
    return DNDScene:create(999)
end )

local m = LLayerPlayerLogin;
m.pUILayer = nil;
m.pLayout = nil;
m.pTxtAccount = nil;
m.pTxtPwd = nil;
m.pParentUILayer = nil;
m.isFastEnter =false;
m.strAccount = "";
m.strPwd = "";

function LLayerPlayerLogin:lOnEnter()
    self.pUILayer = TouchGroup:create();
    self.pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_denglu_login.json");
    if (self.pLayout ~= nil) then
        self.pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        self.pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        self.pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(self.pLayout);
    else
        return;
    end
    clscast(self, 'CCNode'):addChild(self.pUILayer);
    --连接游戏服务器,这是为了登录和注册新增加的流程，应该在关闭登录和注册界面的时候断开连接
    --local pConnectCenter = clscast(DNDConnectCenter:shareInstant(), "DNDConnectCenter");
    --pConnectCenter:connectGameServer();
    self:AddNetEventListener(MAIN_ACCOUNT, ACCOUNT_PlayerLogin);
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
    -- 注册账号按钮
    local pBtnRegister = clscast(self.pUILayer:getWidgetByName("btnZhu"), "Button");
    if (pBtnRegister ~= nil) then
        pBtnRegister:addTouchEventListener(self:lOnBtnRegisterClick());
    end
    -- 账号输入框
    self.pTxtAccount = clscast(self.pUILayer:getWidgetByName("txtAccount"), "TextField");
    if (self.pTxtAccount ~= nil) then
        self.pTxtAccount:addEventListenerTextField(self:lOnTxtAccountChange());
    end
    -- 密码输入框
    self.pTxtPwd = clscast(self.pUILayer:getWidgetByName("txtPassword"), "TextField");
    if (self.pTxtPwd ~= nil) then
        self.pTxtPwd:addEventListenerTextField(self:lOnTxtPwdChange());
    end
    -- 如果本地有玩家上一次登录的数据，直接将账户和密码填入输入框
    local strAccount = DNDUtil:readFile("ppyzxna");
    local strPwd = DNDUtil:readFile("ppyzxnp");
    if (strAccount ~= "" and strPwd ~= "") then
        self.pTxtAccount:setText(strAccount);
        self.pTxtPwd:setText(strPwd);
    end
end

function LLayerPlayerLogin:lInit()
end

function LLayerPlayerLogin:lOnExit()
    --local pConnectCenter = clscast(DNDConnectCenter:shareInstant(), "DNDConnectCenter");
    --pConnectCenter:connectGameServer();
    self:removeNetEventListener(MAIN_ACCOUNT, ACCOUNT_PlayerLogin);
end
function LLayerPlayerLogin:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_ACCOUNT) then
        if (buf.iSubType == ACCOUNT_PlayerLogin) then
            self:lLoginState(buf);
        end
    end
end

-- 关闭按钮回调
function LLayerPlayerLogin:lOnBtnCloseClick()
    return function(pSender, eventType)
        if (eventType ~= TOUCH_EVENT_ENDED) then return; end
        if (self.pParentUILayer ~= nil) then
            local pEnterGameLayer = clscast(self.pParentUILayer:getWidgetByName("panelform2"), "Layout");
            local pPanelLogin = clscast(self.pParentUILayer:getWidgetByName("panelLogin"), "Layout");
            if (pEnterGameLayer ~= nil and pPanelLogin ~= nil) then
                pEnterGameLayer:setScale(0);
                pPanelLogin:setScale(1);
            end
        end
        _.removeFromParentAndCleanup(self);
        -- 也可以写为self:removeFromParentAndCleanup(true),前面的写法可以容错
    end
end
-- 确定按钮回调
function LLayerPlayerLogin:lOnBtnOkClick()
    return function(pSender, eventType)
        if (eventType ~= TOUCH_EVENT_ENDED) then return; end
        local strAccount = self.pTxtAccount:getStringValue();
        local strPwd = self.pTxtPwd:getStringValue();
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
        local iPwdLen = string.len(strPwd);
        if (iPwdLen < 6 or iPwdLen > 16) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_PLAYERREGISTER3"));
            return;
        end
        -- 上面的检测都通过了就可以发送协议了,#账号和密码需要加密
        self.strAccount = strAccount;
        self.strPwd = strPwd;
        local pData = LNetPlayerLogin.new();
        pData.strAccount = self:lTransformToTable(DNDUtil:encryptToBytes(strAccount));
        pData.strPwd = self:lTransformToTable(DNDUtil:encryptToBytes(strPwd));
        lSend(pData, self, true);
    end
end
-- 注册按钮回调
function LLayerPlayerLogin:lOnBtnRegisterClick()
    return function(pSender, eventType)
        if (eventType ~= TOUCH_EVENT_ENDED) then return; end
        local pRegister = LLayerPlayerRegister.new();
        pRegister.isFastEnter = false;
        pRegister.pParentUILayer = self.pParentUILayer;
        pRegister = clscast(pRegister, "CCNode");
        -- ##必须等上面两句赋值语句执行完再类型转换，不然不能正常给pRegister层传递参数
        clscast(clscast(self, 'CCNode'):getParent(), 'CCNode'):addChild(pRegister);
        _.removeFromParentAndCleanup(self);
    end
end
-- 账号输入框输入回调
function LLayerPlayerLogin:lOnTxtAccountChange()
    return function(pSender, eventType)
        if (eventType == TEXTFIELD_EVENT_INSERT_TEXT or eventType == TEXTFIELD_EVENT_DELETE_BACKWARD) then
            local strAccount = self.pTxtAccount:getStringValue();
            --            local strLen = string.len(strAccount);
            --            local pImgTick = clscast(self.pUILayer:getWidgetByName("imgGou1"),"ImageView");
            --            if (strLen >=6 and strLen <=16) then
            --                pImgTick:setVisible(true);
            --            else
            --                pImgTick:setVisible(false);
            --            end
            -- 限定最大长度为16*2位
            strAccount = DNDUiHelper:getLimitedTextCount(strAccount, 16);
            self.pTxtAccount:setText(strAccount);
        end
    end
end
-- 密码输入框输入回调
function LLayerPlayerLogin:lOnTxtPwdChange()
    return function(pSender, eventType)
        if (eventType == TEXTFIELD_EVENT_INSERT_TEXT or eventType == TEXTFIELD_EVENT_DELETE_BACKWARD) then
            local strPwd = self.pTxtPwd:getStringValue();
            --            local strLen = string.len(strPwd);
            --            local pImgTick = clscast(self.pUILayer:getWidgetByName("imgGou2"),"ImageView");
            --            if (strLen >=6 and strLen <=16) then
            --                pImgTick:setVisible(true);
            --            else
            --                pImgTick:setVisible(false);
            --            end
            -- 限定最大长度为16*2位
            strPwd = DNDUiHelper:getLimitedTextCount(strPwd, 16);
            self.pTxtPwd:setText(strPwd);
        end
    end
end
function LLayerPlayerLogin:lLoginState(buf)
    -- buf.iState 1登录成功，0登录失败
    if (buf.iState == 1) then
        --写入本地玩家信息缓存文件,表示玩家已经用账号和密码登录过游戏了
        local strKey = "LOGIN_WITH_ACCOUNT_AND_PASSWORD";
        CCUserDefault:sharedUserDefault():setStringForKey(strKey, "13579");
        -- 如果登录成功，把账号和密码保存到本地,然后跳转到选服界面
        local strAccount = self.pTxtAccount:getStringValue();
        local strPwd = self.pTxtPwd:getStringValue();
        if (strAccount ~= "" and strPwd ~= "") then
            DNDUtil:writeFile("ppyzxna", strAccount);
            DNDUtil:writeFile("ppyzxnp", strPwd);
            -- 兼容原来的流程，设置账号和密码
            g_lglobal:getAccount():setAccount(strAccount, strPwd)
        end
        --断开游戏服务器连接，执行老的流程
        local pConnectCenter = clscast(DNDConnectCenter:shareInstant(), "DNDConnectCenter");
        pConnectCenter:closeGameServer();
        --#延迟0.2秒再从父节点移除，不然会出现宕机的现象（迭代器报错）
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
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_PLAYERREGISTER9"), 2);
    end
end
function LLayerPlayerLogin:lTransformToTable(bData)
    local size = bData:size();
    local tTrans = {};
    for i = 0,size-1 do
        tTrans[i] = bData[i];
    end
    return tTrans;
end