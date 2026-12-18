-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/9
-- 此文件由[BabeLua]插件自动生成
LSceneRecharge = class("LSceneRecharge", function()
    return DNDScene:create();
end );
local m = LSceneRecharge 
-- 定义变量
m.pUILayer = nil;
m.pLayout = nil;
m.pPanelRec = nil;
m.pPanelVip = nil;
--- 充值的Item
m.pListPanel = nil;
m.pRecImage = nil;
m.pRecImageLocal = nil;
-- 页面容器
m.pPagePanel = nil;

-- vip lev---
m.iViplev = 1;

m.pLiftBtn = nil;
m.pRightBtn = nil;
m.isLoadVipInfo = { };
m.iPage = -1;
m.isNoeLoad = true;
m.isLoad = false;

m.pHero = nil;
m.isDelay = false;

m.pVipWin = nil;
m.pVipPro = nil;
m.pVipMax = nil;
m.isMaxLv = false;

m.iPlayerLv = 0;
m.pArrItem = nil;

m.tMsgUuid = { };

m.tItemPrice = { };
m.isDouble = false;
m.iUpdateSchedule = 0;

m.iIsRefFrist = false;

-- SDK特殊处理直接显示VIP界面方法
function LSceneRecharge:lOnSdkShowVip()
    self.pPanelVip:setVisible(true);
    self.pPanelVip:setEnabled(true);
    self.pPanelVip:setScale(1);

    self.pPanelRec:setVisible(false);
    self.pPanelRec:setScale(0);

    self.pVipWin:setScale(1);
    self.pVipWin:setVisible(true);
    self:lSetLoadingProgressShow(false);

    self.pDoubleLabel:setScale(0);

    local pDNDAccount = g_lglobal:getAccount();
    local viplv = pDNDAccount:getPlayer():getVipLevel();
    if (viplv <= 0) then viplv = 1 end;
    clscast(self.pPagePanel, 'PageView'):moveToPage(viplv - 1);
    self:lCreateHero();
end

function LSceneRecharge:lOnEnter()

    if (g_lglobal.tSDKConfig.SDK_IOS_BUY == 1) then
        g_lglobal:lCheckIosPeoductData();

        if (#g_lglobal.tProductData.productId <= 0) then
            local node = LLayerSdkLoadIcon.new();
            pLNode = clscast(self, 'CCNode');
            pLNode:addChild(clscast(node, 'CCNode'));
            node:lSetLayoutTouch(false);
        end
        self:lOvertime();
    end

    local params = g_lglobal:getGotoSceneParams();
    if (params == nil) then
        return;
    end
    local taskId = params.taskId;
    if (taskId == 1) then clscast(self, 'CCNode'):setZOrder(1000); end

    -- 更新技能
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_INTOCHEGOLD);

    g_lglobal:lOnSceneEnter(g_lglobal.SCENEID_RECHARGE);
    -- 处理组队提示坐标
    if (g_lglobal.pParty ~= nil) then
        g_lglobal.pParty:lRefPosition(true);
    end

    if (self.isLoad == true) then
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        return;
    end
    self.isLoad = true;
    g_lglobal.pRecharLayer = self;
    self.iIsRefFrist = false;
    ---------------------------------------- 按钮回调 ----------------------------------------
    -- 关闭回调
    local onCloseBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
            -- g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil)
        end
    end

    -- vip特权界面回调
    local onVipBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then

            if (g_lglobal.pRechargeData == nil) then
                return;
            end

            self.pPanelVip:setVisible(true);
            self.pPanelVip:setEnabled(true);
            self.pPanelVip:setScale(1);

            self.pPanelRec:setVisible(false);
            self.pPanelRec:setScale(0);

            self.pVipWin:setScale(1);
            self.pVipWin:setVisible(true);
            self:lSetLoadingProgressShow(false);

            self.pDoubleLabel:setScale(0);

            local pDNDAccount = g_lglobal:getAccount();
            local viplv = pDNDAccount:getPlayer():getVipLevel();
            if (viplv <= 0) then viplv = 1 end;
            clscast(self.pPagePanel, 'PageView'):moveToPage(viplv - 1);
            self:lCreateHero();
        end
    end

    -- 充值界面回调
    local onRecBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local sdkMode = g_lglobal.tSDKConfig.SDK_MODE;
            if (sdkMode == "VN") then
                g_lglobal:lOnSdkPayment();
            else
                self.pPanelVip:setVisible(false);
                self.pPanelVip:setScale(0);

                self.pPanelRec:setVisible(true);
                self.pPanelRec:setEnabled(true);
                self.pPanelRec:setScale(1);

                self.pVipWin:setScale(0);
                self.pVipWin:setVisible(false);
                self:lSetLoadingProgressShow(true);

                self.pDoubleLabel:setScale(1);
            end

        end
    end
    -- 右转换回调
    local onRightBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local len = g_lglobal:getVipInfoNum();
            local page = clscast(self.pPagePanel, 'PageView'):getCurPageIndex() + 1;
            if (page >= len) then return; end
            clscast(self.pPagePanel, 'PageView'):scrollToPage(page);
        end
    end
    -- 左装回调
    local onLeftBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local page = clscast(self.pPagePanel, 'PageView'):getCurPageIndex() -1;
            if (page < 0) then return; end
            clscast(self.pPagePanel, 'PageView'):scrollToPage(page);
        end
    end

    -- 购买回调
    local onBuyBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
        end
    end
    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    -- 充值页面
    self.pPanelRec = self.pUILayer:getWidgetByName('Panel_Chongzhi');
    if (self.pPanelRec ~= nil) then
        self.pPanelRec:setVisible(true);
        self.pPanelRec:setEnabled(true);
    end

    -- vip特权页面
    self.pPanelVip = self.pUILayer:getWidgetByName('Panel_Tequan');
    if (self.pPanelVip ~= nil) then
        self.pPanelVip:setScale(0);
        self.pPanelVip:setVisible(false);
        self.pPanelVip:setEnabled(false);
    end

    -- 关闭按钮
    local pBtnClose = self.pUILayer:getWidgetByName('btnBack');
    if (pBtnClose ~= nil) then
        pBtnClose:setTouchEnabled(true);
        pBtnClose:addTouchEventListener(onCloseBtn);
    end

    -- vip特权按钮
    local pBtnVip = self.pUILayer:getWidgetByName('btnTequan');
    if (pBtnVip ~= nil) then
        pBtnVip:setTouchEnabled(true);
        pBtnVip:addTouchEventListener(onVipBtn);
    end

    -- 充值按钮
    local pBtnRec = self.pUILayer:getWidgetByName('btnChongzhizuan');
    if (pBtnRec ~= nil) then
        pBtnRec:setTouchEnabled(true);
        pBtnRec:addTouchEventListener(onRecBtn);
    end

    -- 转换按钮
    self.pLiftBtn = self.pUILayer:getWidgetByName('btnZuoan');
    self.pRightBtn = self.pUILayer:getWidgetByName('btnYouan');
    if ((self.pLiftBtn ~= nil) and(self.pRightBtn ~= nil)) then
        cclog("转换按钮加载");
        self.pLiftBtn:setTouchEnabled(true);
        self.pLiftBtn:addTouchEventListener(onLeftBtn);
        self.pRightBtn:setTouchEnabled(true);
        self.pRightBtn:addTouchEventListener(onRightBtn);
    end

    -- 双倍显示
    self.pDoubleLabel = _.getLabelByName(self.pLayout, 'Label_doubel');
    self.pDoubleLabel:setVisible(false);
    self.pDoubleLabel:setScale(1);

    -- 状态显示
    self.pVipWin = self.pUILayer:getWidgetByName('panelChibang');

    if (self.pVipWin ~= nil) then
        self.pVipWin:setScale(0);
        self.pVipWin:setVisible(false);
    end

    self.pVipPro = self.pUILayer:getWidgetByName('panelViptou');

    if (self.pVipPro ~= nil) then
        self.pVipPro:setScale(0);
        self.pVipPro:setVisible(false);
    end

    self.pVipMax = self.pUILayer:getWidgetByName('max_vip');

    if (self.pVipMax ~= nil) then
        self.pVipMax:setVisible(true);
        self.pVipMax:setEnabled(false);
    end

    local winIcon = self.pUILayer:getWidgetByName('imgitme');

    if (winIcon ~= nil) then
        local goods = DNDGoods:create(870, false);
        if (goods ~= nil) then
            clscast(winIcon, 'ImageView'):setOpacity(0);
            winIcon:addNode(clscast(goods, 'CCNode'));
            clscast(goods, 'CCNode'):setScale(0.75);
        end
    end

    -- 特权翻页容器
    self.pPagePanel = self.pUILayer:getWidgetByName('PagetView');
    self.pPagePanel:setVisible(true);
    -- 创建空页面
    self:lCreatePage();



    if (g_lglobal.pRechargeData ~= nil) then
        -- 是否显示双倍
        self:lIsShowDouble(g_lglobal.pRechargeData);
        self:lLoadUI();
    else
        local pData = LNetGetRechargeInfo.new();
        lSend(pData, self, false);
    end

    self:lAddMoney();

    -- 测试用的
    g_lglobal.pTestLayer = self;
    g_lglobal:lSetIsLandHaveLayout(true);
end

-- 超时处理
function LSceneRecharge:lOvertime()

    if (#g_lglobal.tProductData.productId > 0) then
        return;
    end

    local run = function()
        if (#g_lglobal.tProductData.productId <= 0) then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_HIDEIC);
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_RE_PRODUCT"), 2);
        end
    end
    local pDelayTime = CCDelayTime:create(10);
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end

function LSceneRecharge:lAddMoney()
    local pMoney = self.pUILayer:getWidgetByName('panelZuanshi');
    if (pMoney ~= nil) then
        local node = DNDPlayerMoney:create();
        node:setMode(7);
        pMoney:addNode(clscast(node, 'CCNode'));
    end
end

function LSceneRecharge:lLoadUI()


    -- 充值的Item 放两个的item
    self.pListPanel = self.pUILayer:getWidgetByName('Panel_view');
    -- 充值的一个item
    self.pRecImage = self.pUILayer:getWidgetByName('imgTaocan00');
    self.pRecImageLocal = self.pUILayer:getWidgetByName('imgTaocan01');
    if ((self.pListPanel ~= nil) and(self.pRecImage ~= nil)) then
        cclog("充值Item....");
        self.pListPanel:setVisible(false);
        self.pRecImage:setVisible(false);
    end



    -- 设置进度条
    self:lLoadingProgress();
    -- 设置进度条的显示
    self:lSetLoadingProgressShow(true);


    local sdkMode = g_lglobal.tSDKConfig.SDK_MODE;
    -- 若是越南SDK模式则特殊处理
    if (sdkMode == "VN") then
        self:lOnSdkShowVip();
    else
        -- 加载充值界面
        self:lLoadingTechargeInfo();
    end

    -- 设置翅膀进度条的显示
    self:lSetVipWinShow();

end

-- 是否影藏按钮
function LSceneRecharge:lIsShowBtn(page)
    if (page == 0) then
        self.pLiftBtn:setEnabled(false);
    else
        self.pLiftBtn:setEnabled(true);
    end
    local len = g_lglobal:getVipInfoNum();
    if (page == len - 1) then
        self.pRightBtn:setEnabled(false);
    else
        self.pRightBtn:setEnabled(true);
    end

end

-- 初始化函数
function LSceneRecharge:lInit()
    cclog("进入充值界面");


    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();
    ----+1-----
    self.pUILayer:retain();

    self.pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Chongzhi_1.json");
    if (self.pLayout ~= nil) then
        self.pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        self.pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        self.pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(self.pLayout);
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    cclog("加载界面成功");
    self:AddNetEventListener(MAIN_PURCHASE, PURCHASE_GetVipInfoOk);
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);

    self.isNoeLoad = true;

    --    DNDUiHelper:showMessage("本测试版本暂不开放充值,请加入官方Q群领取钻石礼包吧!");
    return false;
end


-- 创建页数
function LSceneRecharge:lCreatePage()
    -- 回调
    local onEquipPageChange = function(pSend, iType)
        if (iType ~= PAGEVIEW_EVENT_TURNING) then return; end;
        local count = clscast(self.pPagePanel, 'PageView'):getCurPageIndex();
        if (count ~= self.iPage) then
            self:lloadPageInfo(count);
            self:lIsShowBtn(count);
            self.iPage = count;
        end
    end

    local pPageItem = self.pUILayer:getWidgetByName('pagItam');
    pPageItem:setVisible(true);
    self.isLoadVipInfo = { };
    local len = g_lglobal:getVipInfoNum();
    if (pPageItem == nil) then return; end
    for i = 1, len do
        local item = pPageItem:clone();
        clscast(self.pPagePanel, 'PageView'):addPage(clscast(item, 'Layout'));
        table.insert(self.isLoadVipInfo, 0);
    end

    clscast(self.pPagePanel, 'PageView'):addEventListenerPageView(onEquipPageChange);
    clscast(self.pPagePanel, 'PageView'):setTouchEnabled(false);
end

-- 加载一页
function LSceneRecharge:lloadPage(page)
    self:lloadPageInfo(page);
    self:lIsShowBtn(page);
end

-- 加载数据 
function LSceneRecharge:lloadPageInfo(iPage)
    local pItem = self.pUILayer:getWidgetByName('Panel_1');
    pItem:setVisible(false);
    local loading = function()
        local len = g_lglobal:getVipInfoNum();
        local loading = function(page)
            if (self.isLoadVipInfo[page + 1] == 0) then
                local item = pItem:clone();
                item:setVisible(true);
                self:lVipPrerogative(page + 1, item);
                local pPage = clscast(self.pPagePanel, 'PageView'):getPage(page);
                if (pPage == nil) or(item == nil) then return; end;
                clscast(pPage, "Layout"):addChild(item);
                item:setPosition(CCPoint(0, 0));
                self.isLoadVipInfo[page + 1] = 1;
                return true;
            end
            return false;
        end

        loading(iPage);
        if (iPage == clscast(self.pPagePanel, 'PageView'):getCurPageIndex()) and(self.isDelay == true) then
            self:addHero(iPage, iPage + 1);
        end


        if (iPage + 1) < len then
            loading(iPage + 1);
        end

        if (iPage - 1) > -1 then
            loading(iPage - 1);
        end

    end

    -- loading();

    local time = 0.3;
    if (self.isNoeLoad == true) then
        self.isNoeLoad = false;
        time = time * 0;
    end

    local pDelayTime = CCDelayTime:create(time);
    local pCallFunc = CCCallFunc:create(loading);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);

end


function LSceneRecharge:lSetLoadingProgressShow(isShow)
    if (isShow == true) then
        if (self.isMaxLv == true) then
            self.pVipPro:setScale(0);
            self.pVipPro:setVisible(false);
            self.pVipMax:setEnabled(true);
        else
            self.pVipPro:setScale(1);
            self.pVipPro:setVisible(true);
            self.pVipMax:setEnabled(false);
        end
    else
        self.pVipPro:setScale(0);
        self.pVipPro:setVisible(false);
        self.pVipMax:setEnabled(false);
    end
end

-- 加载玩家vip的进度
function LSceneRecharge:lLoadingProgress()
    local iDiamond = g_lglobal.pRechargeData.iDiamond;
    local pDNDAccount = g_lglobal:getAccount();
    local iVipLev = pDNDAccount:getPlayer():getVipLevel();
    local tVipInfo = g_lglobal:getVipInfo(iVipLev + 1);

    if (tVipInfo == nil) then
        self.isMaxLv = true;
        return;
    end

    local ipercent = iDiamond / tVipInfo.needDiamond * 100;
    if (ipercent < 8) then ipercent = 8; end
    local pProgressBar = self.pVipPro:getChildByName('barVIP');
    clscast(pProgressBar, 'LoadingBar'):setPercent(ipercent);

    local pVipNowImage = self.pVipPro:getChildByName('imgVIP1');
    local pVipNowImage1 = self.pVipPro:getChildByName('imgVIP1_0');
    -- 设置vip图标
    if (iVipLev > 0) then
        local pth = string.format("imgVip%02d.png", iVipLev)
        clscast(pVipNowImage, 'ImageView'):loadTexture(pth, UI_TEX_TYPE_PLIST);
        pVipNowImage:setVisible(true);
        pVipNowImage1:setVisible(false);
    else
        pVipNowImage:setVisible(false);
        pVipNowImage1:setVisible(true);
    end

    pth = string.format("imgVip%02d.png", iVipLev + 1)
    local pVipNextImage = _.getImageViewByName(self.pVipPro, 'imgVIP2');
    clscast(pVipNextImage, 'ImageView'):loadTexture(pth, UI_TEX_TYPE_PLIST);

    -- 在充值多少升级
    local pAgainDiamond = _.getLabelAtlasByName(self.pVipPro, 'nlblvshuzhi');
    clscast(pAgainDiamond, 'LabelAtlas'):setStringValue((tVipInfo.needDiamond - iDiamond));
    -- 设置提示
    local pNowDiamond = self.pVipPro:getChildByName('AtlasLabel_18_0');
    clscast(pNowDiamond, 'LabelAtlas'):setStringValue(string.format("%d", iDiamond));

    local pNextDiamond = self.pVipPro:getChildByName('AtlasLabel_18');
    clscast(pNextDiamond, 'LabelAtlas'):setStringValue(string.format("%d", tVipInfo.needDiamond));

end


-- 加载充值信息
function LSceneRecharge:lLoadingTechargeInfo()

    if (#g_lglobal.tProductData.productId > 0) then
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_HIDEIC);
    end

    self.pArrItem = CCArray:create();
    self.pArrItem:retain();

    local len = g_lglobal:getRechargeInfoNum();
    -- 充值链表
    local listView = self.pUILayer:getWidgetByName('ListTaocan');
    listView:setVisible(true);
    clscast(listView, 'ListView'):setTouchEnabled(true);
    -- 拷贝一个容器
    local listPanel = nil;
    local n = 0;
    local dev = DNDUtil:getSystemName();
    local curLocal = g_lglobal:getLocal()
    self.tItemPrice = { };
    local playerLevel = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();

    for i = 0, len - 1 do
        if g_lglobal.tSDKConfig.SDK_MODE == 'ID' and CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID and playerLevel >= 6 then
            if n == 1 then
                local a, b = self:lCreateLocalRecharge(clscast(listView, 'ListView'), listPanel, n);
                n = a;
                listPanel = b;
            end
        end
        local info = g_lglobal:getRechargeInfo(i);
        local productLocal = g_lglobal:lGetProductLocal(info.id)
        local productDev = g_lglobal:lGetProductDev(info.id)
        if (productLocal == curLocal) and(productDev == dev) then
            local item = self:lCreateRecImage(info);
            item:setTouchEnabled(true);
            if (n % 2 == 0) then
                -- listView:pushBackCustomItem(item);
                if (listPanel ~= nil) then
                    clscast(listView, 'ListView'):pushBackCustomItem(listPanel);
                end
                listPanel = self.pListPanel:clone();
                listPanel:setVisible(true);
                listPanel:addChild(item);
                clscast(item, 'Button'):setPosition(CCPoint(220, 57));
                clscast(item, 'Button'):addTouchEventListener(self:lOnRecImage());
                self.pArrItem:addObject(item);
            else
                listPanel:addChild(item);
                clscast(item, 'Button'):setPosition(CCPoint(678, 57));
                clscast(item, 'Button'):addTouchEventListener(self:lOnRecImage());
                self.pArrItem:addObject(item);
            end
            n = n + 1;
        end
    end
    clscast(listView, 'ListView'):pushBackCustomItem(listPanel);
    -- 缩放不要让他们挡住 链表容器
    self.pRecImage:setScale(0);
    self.pRecImageLocal:setScale(0);
    self.pListPanel:setScale(0);

    local that = self;
    local run = function()
        that:lRefRecImagePriec();
    end

    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_UPDATA_PRICE, run));
end

-- vip特权----
function LSceneRecharge:lVipPrerogative(lev, item)
    local pVipinfo = g_lglobal:getVipInfo(lev);
    cclog("loading VIP%d data", lev);
    if (pVipinfo == nil) then return; end
    local str = pVipinfo.desc;
    local winId = pVipinfo.winId;

    -- vip图标
    local pVipImage = _.getImageViewByName(item, 'imgVIP1');
    local pth = string.format("imgVip%02d.png", lev)
    clscast(pVipImage, 'ImageView'):loadTexture(pth, UI_TEX_TYPE_PLIST);

    local tData = string.split(str, ';');

    local sLabelText = tData[1];
    -- 颜色--
    local sLabelColor = tData[2];
    --------读取文本-------
    local tLabeText = string.split(tData[1], '&');

    local tColor = { };
    --------读取颜色--------
    if (tData[2]) then
        tColor = string.split(tData[2], '&');
    end

    ----------导入信息----------
    local len = table.getn(tLabeText);
    local pListView1 = item:getChildByName('ListView_47');
    local pListView = pListView1;
    local pPlayerPanlen = item:getChildByName('panelJuese');
    local pPlayerItem = item:getChildByName('imgItemdi');

    local heroIcon = pPlayerPanlen:getChildByName('imgJuese');
    local titleLabel = _.getLabelByName(heroIcon, 'Label_20');
    titleLabel:setText(g_lglobal:getClientText("E_SYSTEM_LOADING"));

    if (winId > 0) then
        pPlayerPanlen:setVisible(true);
        pPlayerItem:setVisible(false);
    else
        pPlayerPanlen:setVisible(false);
        pPlayerItem:setVisible(true);
    end

    clscast(pListView, 'ListView'):setVisible(true);
    clscast(pListView, 'ListView'):removeAllItems();
    local pLabel = item:getChildByName('Label_text');
    local pPanelLabel = item:getChildByName('Panel_Label');

    for i = 1, len do
        pLabelCloneFa = pPanelLabel:clone();
        pLabelCloneSon = pLabel:clone();
        clscast(pLabelCloneSon, 'CCNode'):setPosition(CCPoint(0, 0));
        -- 处理文本
        local text = tLabeText[i] .. ";"
        if (tColor[i]) then
            text = text .. tColor[i];
        end
        DNDUiHelper:createTips(pLabelCloneFa, pLabelCloneSon, text);
        clscast(pListView, 'ListView'):pushBackCustomItem(pLabelCloneFa);
    end
    -- self:lLoadBoxInfo(pVipinfo.boxId, item);
    self:lLoadingBox(lev, item);


    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local viplv = player:getVipLevel();
    local pDrawBtn = item:getChildByName('btnGoumai');
    pDrawBtn:setTag(lev);

    local isBright = false;
    if (viplv >= lev) then
        if (self:lGetIsDarw(lev) == false) then
            pDrawBtn:addTouchEventListener(self:lonDraw());
            pDrawBtn:setTouchEnabled(true);
        else
            local draw = item:getChildByName('imgYigou');
            draw:setVisible(true);
            pDrawBtn:setVisible(false);
            pDrawBtn:setTouchEnabled(false);
        end
        isBright = false;
    else
        pDrawBtn:setTouchEnabled(false);
        pDrawBtn:setBright(false);
        isBright = true;
    end

    self:selPlayer(pPlayerPanlen, winId, isBright);
    self:setFreeItem(pPlayerItem, pVipinfo.freeBox, isBright);

    pLabel:setVisible(false);
end

function LSceneRecharge:setFreeItem(item, boxId, isBright)
    if (clscast(item, 'CCNode'):isVisible() == false) then return; end
    local imagIcon = _.getImageViewByName(item, 'item');
    local num = _.getLabelAtlasByName(item, 'nlb');
    local name = _.getLabelByName(item, 'itemname');
    local YL = _.getImageViewByName(item, 'imgYiling');

    local id, count = self:lGetBoxData(boxId);

    local goodsIcon = DNDGoods:create(id);
    if (goodsIcon) then
        imagIcon:addNode(clscast(goodsIcon, 'CCNode'));
    else
        imagIcon:setVisible(false);
    end

    if (count > 0) then
        num:setStringValue(count);
    else
        num:setVisible(false);
    end

    local goods = g_lglobal:getOriginalGoodsById(id);
    if (goods) then
        name:setText(goods.name);
    else
        name:setVisible(false);
    end

    if (isBright == true) then
        YL:setVisible(false);
    else
        YL:setVisible(true);
    end
end

function LSceneRecharge:lGetBoxData(boxId)
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();

    local l = g_lglobal:getBoxInfoNum();
    for j = 0, l - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if (box.iBoxId == boxId) then
                local goods = g_lglobal:getOriginalGoodsById(box.iItemId);
                if (goods ~= nil) then
                    if (goods.role == 0) or(goods.role == job) then
                        return goods.id, box.iCount;
                    end
                end
            end
        end
    end
    return 0, 0;
end

function LSceneRecharge:lGetIsDarw(vip)
    if (g_lglobal.pRechargeData == nil) then return true; end
    local tDrawId = g_lglobal.pRechargeData.tDrawId;
    for k, v in ipairs(tDrawId) do
        if (v == vip) then
            return true;
        end
    end
    return false;
end

function LSceneRecharge:selPlayer(pPlayerPanlen, winId, isBright)
    local node = pPlayerPanlen:getChildByName('imgWaidizuo');
    node:setTag(winId);

    -- 充值界面回调
    local onRecBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local sdkMode = g_lglobal.tSDKConfig.SDK_MODE;
            if (sdkMode == "VN") then
                g_lglobal:lOnSdkPayment();
            else
                self.pPanelVip:setVisible(false);
                self.pPanelVip:setScale(0);

                self.pPanelRec:setEnabled(true);
                self.pPanelRec:setVisible(true);
                self.pPanelRec:setScale(1);
                self.pVipWin:setScale(0);
                self.pVipWin:setVisible(false);

                self.pDoubleLabel:setScale(1);

                self:lSetLoadingProgressShow(true);
            end

        end
    end

    local pBtn = pPlayerPanlen:getChildByName('butHuode');
    local pYL = pPlayerPanlen:getChildByName('imgYiling_1');
    if (isBright == true) then
        pBtn:addTouchEventListener(onRecBtn);
        pBtn:setTouchEnabled(true);
        pYL:setVisible(false);
    else
        pBtn:setTouchEnabled(false);
        pBtn:setBright(false);
        pBtn:setVisible(false);
        pYL:setVisible(true);
    end
end

-- 领取奖励
function LSceneRecharge:lonDraw()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local diam = self:lGetBoxPrice(pSend:getTag());
        local iMyDiam = g_lglobal:getAccount():getPlayer():getTickets();
        if (diam > iMyDiam) then
            -- g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_BUYPOWER"));
            return;
        end

        local pData = LNetGetReward.new();
        pSend:setBright(false);
        pSend:setTouchEnabled(false);
        pData.iRewardType = 4;
        pData.iVipLevel = pSend:getTag();
        lSend(pData, self, false);

        table.insert(g_lglobal.pRechargeData.tDrawId, pSend:getTag());
        local pVipinfo = g_lglobal:getVipInfo(pSend:getTag());

        g_lglobal:getAccount():getPlayer():setTickets(iMyDiam - diam);

        if (pVipinfo ~= nil) then
            local boxId = pVipinfo.boxId

            local tCount = { };
            local tShopId = { };
            local pDNDAccount = g_lglobal:getAccount();
            local player = pDNDAccount:getPlayer();
            local job = player:getJobType();
            local l = g_lglobal:getBoxInfoNum();
            local n = 0;
            for j = 0, l - 1 do
                local box = g_lglobal:getBoxInfo(j);
                if (box ~= nil) then
                    if (box.iBoxId == boxId) then
                        local goods = g_lglobal:getOriginalGoodsById(box.iItemId);
                        if (goods ~= nil) then
                            if (goods.role == 0) or(goods.role == job) then
                                table.insert(tCount, box.iCount);
                                table.insert(tShopId, box.iItemId);
                                n = n + 1;
                                if (n == 6) then break; end
                            end
                        end
                    end
                end
            end

            local pData = LLayerSignInDraw.new();
            pData:lDrawOKShow(self, 0, false, tCount, tShopId);

        end

    end
end

-- 加载宝箱数据
function LSceneRecharge:lLoadBoxInfo(boxId, item)
    local tCount = { };
    local tShopId = { };
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();
    local l = g_lglobal:getBoxInfoNum();
    local n = 0;
    for j = 0, l - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if (box.iBoxId == boxId) then
                local goods = g_lglobal:getOriginalGoodsById(box.iItemId);
                if (goods ~= nil) then
                    if (goods.role == 0) or(goods.role == job) then
                        table.insert(tCount, box.iCount);
                        table.insert(tShopId, box.iItemId);
                        n = n + 1;
                        if (n == 6) then break; end
                    end
                end
            end
        end
    end

    n = #tCount;
    for i = 1, n do
        local str = 'imgBox' .. i;
        local pBox = item:getChildByName(str);
        pBox = clscast(pBox, 'ImageView');
        pBox:setOpacity(0);
        local goods = DNDGoods:create(tShopId[i]);
        if (goods ~= nil) then
            pBox:addNode(clscast(goods, 'CCNode'));
            clscast(goods, 'CCNode'):setScale(0.9);
        end

        local num = pBox:getChildByName('atlasLabel');
        clscast(num, 'LabelAtlas'):setStringValue(tCount[i]);
        pBox:setVisible(true);
    end

end

-- 创建一个充值按钮
function LSceneRecharge:lCreateRecImage(struct)
    -- itemIcon->loadTexture(path.c_str());
    local pImage = self.pRecImage:clone();
    if (pImage ~= nil) then
        pImage:setVisible(true);
        pImage:setTag(struct.id);
        -- 图标
        local pHeadImage = pImage:getChildByName('imgYuelibao');
        -- 推荐
        local pRecomImage = pImage:getChildByName('imgTuijianjiao');
        -- 冲多少钻
        local pDiamondNum = pImage:getChildByName('nlblvshuzhi_0');
        -- 礼包名字
        local pGiftBag = pImage:getChildByName('Label_17');
        -- 送的钻石
        local pGiveDiamond = pImage:getChildByName('Label_39');
        pGiveDiamond = clscast(pGiveDiamond, 'Label');
        -- 双倍
        local pImgDouble = _.getImageViewByName(pImage, 'imgDouble');
        pImgDouble:setVisible(self.isDouble);

        -- 设置
        if struct.code == 'S1001' then
            clscast(pHeadImage, 'ImageView'):loadTexture(UI_PATH_EQUIP .. string.format("%s.jpg", struct.code));
        else
            local eStr = g_lglobal:lGetProductIconName(struct.id);
            pHeadImage:setOpacity(0);
            local effect = DNDUiHelper:createCCBEffect(string.format("%s.ccbi", eStr));
            pHeadImage:setVisible(true);
            pHeadImage:addNode(clscast(effect, 'CCNode'));
            local pKuang = pImage:getChildByName('imgKuang');
            pKuang:setVisible(false);
        end

        if (struct.isRecommand == 0) then
            pRecomImage:setVisible(false);
        else
            pRecomImage:setVisible(true);
        end
        clscast(pDiamondNum, 'LabelAtlas'):setStringValue(struct.diamond);

        local sM = "0.00";
        if (g_lglobal.tSDKConfig.SDK_SHOW_CURRENCY == 1) then
            -- 冲多少钱
            local pMoneyNum = _.getLabelBMFontByName(pImage, 'fntYuanNum');
            local productId = g_lglobal:lGetProductName(struct.id);
            local t = g_lglobal:lGetProduct(productId);
            if t ~= nil then
                sM = self:lGetPriTxt(struct.id);
            else
                pImage:setTag(-1 * struct.id);
            end
            pMoneyNum:setText(sM);
            pMoneyNum:setVisible(true);

            local tMoneyNum = _.getLabelBMFontByName(pImage, 'fntYuanNum_cn');
            tMoneyNum:setVisible(false);
        elseif (g_lglobal.tSDKConfig.SDK_IOS_BUY == 1) then
            -- 冲多少钱
            local pMoneyNum = _.getLabelBMFontByName(pImage, 'fntYuanNum');
            local productId = g_lglobal:lGetProductName(struct.id);
            local t = g_lglobal:lGetProduct(productId);
            if t ~= nil then
                sM = "" .. t.icon .. t.price;
            else
                pImage:setTag(-1 * struct.id);
            end
            pMoneyNum:setText(sM);
            pMoneyNum:setVisible(true);

            local tMoneyNum = _.getLabelBMFontByName(pImage, 'fntYuanNum_cn');
            tMoneyNum:setVisible(false);
        else
            local pMoneyNum = _.getLabelBMFontByName(pImage, 'fntYuanNum_cn');
            sM = string.format(g_lglobal:getClientText("E_BUY_YUAN"), struct.needRmb);
            pMoneyNum:setText(sM);
            pMoneyNum:setVisible(true);
            local tMoneyNum = _.getLabelBMFontByName(pImage, 'fntYuanNum');
            tMoneyNum:setVisible(false);
        end


        clscast(pGiftBag, 'Label'):setText(struct.name);
        -- 首次充值要判断 传一个值给我 是否首次充值--
        if (struct.firstDesc == "") then
            pGiveDiamond:setText(struct.normalDesc);
        else
            if (self:lGetIsFrist(struct.id) == true) then
                pGiveDiamond:setText(struct.firstDesc);
            else
                pGiveDiamond:setText(struct.normalDesc);
            end
        end
    end

    table.insert(self.tItemPrice, pImage);
    return pImage;
end

function LSceneRecharge:lRefRecImagePriec()
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_HIDEIC);
    for k, pImage in pairs(self.tItemPrice) do
        local sM = "0.00";
        local itemId = math.abs(pImage:getTag());
        local struct = g_lglobal:getRechargeInfoById(itemId);
        if g_lglobal.tSDKConfig.SDK_SHOW_CURRENCY == 1 then
            -- 冲多少钱
            local pMoneyNum = _.getLabelBMFontByName(pImage, 'fntYuanNum');
            local productId = g_lglobal:lGetProductName(struct.id);
            local t = g_lglobal:lGetProduct(productId);
            if t ~= nil then
                sM = self:lGetPriTxt(struct.id);
                pImage:setTag(struct.id);
            else
                pImage:setTag(-1 * struct.id);
            end
            pMoneyNum:setText(sM);
            pMoneyNum:setVisible(true);

            local tMoneyNum = _.getLabelBMFontByName(pImage, 'fntYuanNum_cn');
            tMoneyNum:setVisible(false);

        elseif (g_lglobal.tSDKConfig.SDK_IOS_BUY == 1) then
            -- 冲多少钱
            local pMoneyNum = _.getLabelBMFontByName(pImage, 'fntYuanNum');
            local productId = g_lglobal:lGetProductName(struct.id);
            local t = g_lglobal:lGetProduct(productId);
            if t ~= nil then
                sM = "" .. t.icon .. t.price;
                pImage:setTag(struct.id);
            else
                pImage:setTag(-1 * struct.id);
            end
            pMoneyNum:setText(sM);
            pMoneyNum:setVisible(true);

            local tMoneyNum = _.getLabelBMFontByName(pImage, 'fntYuanNum_cn');
            tMoneyNum:setVisible(false);
        else
            local pMoneyNum = _.getLabelBMFontByName(pImage, 'fntYuanNum_cn');
            sM = string.format(g_lglobal:getClientText("E_BUY_YUAN"), struct.needRmb);
            pMoneyNum:setText(sM);
            pMoneyNum:setVisible(true);
            local tMoneyNum = _.getLabelBMFontByName(pImage, 'fntYuanNum');
            tMoneyNum:setVisible(false);
            pImage:setTag(struct.id);
        end
    end
end

function LSceneRecharge:lGetIsFrist(id)
    if g_lglobal.tSDKConfig.SDK_IS_ONE_DOUBLE == true and g_lglobal.pRechargeData.iDiamond > 0 then
        self.iIsRefFrist = true;
        return false;
    end
    local tFristId = g_lglobal.pRechargeData.tFristId;
    for k, v in ipairs(tFristId) do
        if (v == id) then
            return false;
        end
    end
    return true;
end

function LSceneRecharge:lCreateHero()
    if (self.pHero == nil) and(self.isDelay == false) then

        local build = function()
            local page = clscast(self.pPagePanel, 'PageView'):getCurPageIndex();
            self:addHero(page, vipLv);
            self.isDelay = true;
        end

        local pDelayTime = CCDelayTime:create(1);
        local pCallFunc = CCCallFunc:create(build);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
    end
end

function LSceneRecharge:addHero(page, vipLv)
    local pPage = clscast(self.pPagePanel, 'PageView'):getPage(page);
    local item = pPage:getChildByName('Panel_1');
    if (item == nil) then return; end
    local pPlayerPanLen = item:getChildByName('panelJuese');
    local pNode = pPlayerPanLen:getChildByName('imgWaidizuo');
    local winId = pNode:getTag();
    if (winId <= 0) then return; end
    local heroIcon = pPlayerPanLen:getChildByName('imgJuese');
    local title = heroIcon:getChildByName('Label_20');
    title:setVisible(false);
    title:setTag(20);
    heroIcon = clscast(heroIcon, 'ImageView');
    heroIcon:setOpacity(0);

    local goods = g_lglobal:getOriginalGoodsById(winId);
    if (goods ~= nil) then
        local name = heroIcon:getChildByName('wingname');
        clscast(name, 'Label'):setText(goods.name);
    end
    if (self.pHero ~= nil) then
        local icon = clscast(self.pHero, 'CCNode'):getParent();
        icon = clscast(icon, 'ImageView');
        if (icon ~= nil) then

            local tt = icon:getChildByName('Label_20');
            if (tt ~= nil) then
                if (tt:getTag() ~= 20) then
                    tt:setVisible(true);
                    icon:setOpacity(255);
                end
            end
        end

        local heroPar = clscast(clscast(self.pHero, 'CCNode'):getParent(), 'ImageView');
        clscast(self.pHero, 'CCNode'):removeFromParentAndCleanup(true);
        if (heroPar ~= nil) then
            heroPar:removeNodeByTag(88);
        end
        self.pHero = DNDHero:BuildHero(self:buildHeroData(winId));
        heroIcon:addNode(clscast(self.pHero, 'CCNode'), 1, 88);

    else
        self.pHero = DNDHero:BuildHero(self:buildHeroData(winId));
        heroIcon:addNode(clscast(self.pHero, 'CCNode'), 1, 88);
    end
    title:setTag(0);
    clscast(self.pHero, 'CCNode'):setPosition(CCPoint(0, -28));
    clscast(self.pHero, 'CCNode'):setScale(0.8);
    clscast(self.pHero, 'DNDHero'):setFlipX(true);
end

function LSceneRecharge:buildHeroData(winId)
    local pDNDAccount = g_lglobal:getAccount();
    local info = pDNDAccount:getBuildHeroInfo();
    local pretendId = pDNDAccount:getPlayer():getSuitPretend();
    local skinId = pDNDAccount:getPlayer():getSkinId();
    info.accessories:push_back(pretendId);
    if (pretendId > 0) then
        info.isWearPretend = true;
    else
        info.isWearPretend = false;
    end
    info.accessories:push_back(winId);
    info.randEffect:clear();
    info.pretendId = pretendId;
    info.skinId = skinId;
    info.zhLevel = pDNDAccount:getPlayer():getBattleSpiritsLv();

    if g_lglobal:lGetWingIsFly(winId) == true then
        info.randEffect:push_back(DNDHero.DEF_FLOAT_POSE);
        info.randEffect:push_back(DNDHero.DEF_FLY_NORMAL);
        info.hasWing = true;
        info.mode = DEF_HERO_MODE_E;
    else
        info.randEffect:push_back(DNDHero.DEF_STANDING);
        info.randEffect:push_back(DNDHero.DEF_POSE);
        info.hasWing = false;
        info.mode = DEF_HERO_MODE_A;
    end

    return info;
end

function LSceneRecharge:lSetVipWinShow()
    local len = g_lglobal:getVipInfoNum();
    local n = len - 5;
    local pDNDAccount = g_lglobal:getAccount();
    local playerVipLv = pDNDAccount:getPlayer():getVipLevel();

    local vipLv = 0;
    local pro = 0;

    local a = math.floor((playerVipLv) / 5);
    a = a * 5;

    if (a + 5) < len then
        vipLv = a;
    else
        vipLv = n;
    end

    local onBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        clscast(self.pPagePanel, 'PageView'):moveToPage(pSend:getTag() -1);
    end

    for i = 1, 6 do
        local str = 'btnVip0' .. i;
        local node = self.pVipWin:getChildByName(str);
        if (node ~= nil) then
            node:setTouchEnabled(true);
            node:addTouchEventListener(onBtn);
            node:setTag(vipLv);
            local dot = node:getChildByName('imgDian');
            dot:removeNodeByTag(99);
            dot:removeNodeByTag(100);
            local vipIvon = node:getChildByName('imgVip');
            if (playerVipLv >= vipLv) then
                clscast(dot, "ImageView"):setColor(ccc3(114, 255, 0));
            else
                clscast(dot, "ImageView"):setColor(ccc3(139, 171, 97));
            end

            if (playerVipLv >= vipLv) and(i ~= 1) then
                pro = 20 + pro;
            end

            if (playerVipLv == vipLv) and(playerVipLv > 0) then
                local effect = DNDUiHelper:createCCBEffect('ui_vip.ccbi');
                if effect then
                    dot:addNode(clscast(effect, 'CCNode'), 1, 100);
                    clscast(effect, 'CCNode'):setScale(0.96);
                end
            end

            local pVipinfo = g_lglobal:getVipInfo(vipLv);
            if (pVipinfo ~= nil) then
                local winId = pVipinfo.winId;
                if (winId > 0) then
                    local goods = DNDGoods:create(winId);
                    if (goods ~= nil) then
                        dot:addNode(clscast(goods, 'CCNode'), 2, 99);
                        clscast(goods, 'CCNode'):setScale(0.44);
                    end
                    dot:setVisible(true);
                end
            end

            if (vipLv > 0) then
                local pth = string.format("imgVip%02d.png", vipLv)
                clscast(vipIvon, 'ImageView'):loadTexture(pth, UI_TEX_TYPE_PLIST);
                vipIvon:setVisible(true);
                if (vipLv > playerVipLv) then
                    DNDUiHelper:addColorGray(clscast(vipIvon, 'ImageView'):getVirtualRenderer());
                else
                    DNDUiHelper:removeColorGray(clscast(vipIvon, 'ImageView'):getVirtualRenderer());
                end
            else
                vipIvon:setVisible(false);
                node:setTouchEnabled(false);
            end

            vipLv = vipLv + 1;
        end
    end

    local bar = self.pVipWin:getChildByName('barHyd1');
    if (bar ~= nil) then
        if (pro < 100) then
            local iDiamond = g_lglobal.pRechargeData.iDiamond;
            local tVipInfo = g_lglobal:getVipInfo(playerVipLv + 1);
            local a = 0;
            local tVipNow = g_lglobal:getVipInfo(playerVipLv);
            if (tVipNow) then
                a = tVipNow.needDiamond;
            end

            if (tVipInfo) then
                local ipercent =(iDiamond - a) /(tVipInfo.needDiamond - a) * 16;
                if (ipercent > 0) then
                    pro = pro + ipercent;
                end
            end
        end
        clscast(bar, 'LoadingBar'):setPercent(pro);
    end

    self.iPlayerLv = playerVipLv;

end

-- 充值按钮函数回调
function LSceneRecharge:lOnRecImage()
    return function(pSender, eventType)

        if (eventType == TOUCH_EVENT_ENDED) then
            local id = clscast(pSender, "CCNode"):getTag();
            local pData = DNDPayManager:shareInstance();
            if (pData ~= nil) then
                local pay = DNDPayInfo:create();
                local info = g_lglobal:getRechargeInfoById(id);
                if (info ~= nil) then
                    pay:setMoney(info.needRmb);
                    -- 多少钱
                    cclog('Recharge >> %d rmb', info.needRmb);

                    -- 获得多少钻石
                    local diamond = info.diamond;

                    if (self:lGetIsFrist(id) == true) then
                        diamond = info.firstGive + diamond;
                    else
                        diamond = info.normalGive + diamond;
                    end

                    pay:setItemId(id);
                    pay:setTicket(diamond);
                    --

                    pData:pay(pay);
                end


            end
        end

    end
end



------------------------------------事件处理----------------------------------------
function LSceneRecharge:lOnNetRecv(buf)
    if buf.iMainType == MAIN_PURCHASE then
        if buf.iSubType == PURCHASE_GetVipInfoOk then

            if (g_lglobal.pRechargeData ~= nil) then
                CC_SAFE_RELEASE(clscast(g_lglobal.pRechargeData, 'CCObject'));
                g_lglobal.pRechargeData = nil;
            end

            g_lglobal.pRechargeData = buf;
            clscast(g_lglobal.pRechargeData, 'CCObject'):retain();

            -- 是否显示双倍
            self:lIsShowDouble(g_lglobal.pRechargeData);
            self:lLoadUI();
        end
    end
end

function LSceneRecharge:refVipInfo(page)
    local pPage = clscast(self.pPagePanel, 'PageView'):getPage(page);
    local item = pPage:getChildByName('Panel_1');
    if (item == nil) then
        return;
    end
    local pPlayerPanLen = item:getChildByName('panelJuese');
    local pBtn = pPlayerPanLen:getChildByName('butHuode');
    local pYL = pPlayerPanLen:getChildByName('imgYiling_1');

    local pPlayerItem = item:getChildByName('imgItemdi');
    local pYL2 = pPlayerItem:getChildByName('imgYiling');
    pYL2:setVisible(true);

    pYL:setVisible(true);
    pBtn:setTouchEnabled(false);
    pBtn:setBright(false);
    pBtn:setVisible(false);

    local pDrawBtn = item:getChildByName('btnGoumai');

    pDrawBtn:addTouchEventListener(self:lonDraw());
    pDrawBtn:setTouchEnabled(true);
    pDrawBtn:setBright(true);

end

function LSceneRecharge:lPayOk(buf)

    local startVip = self.iPlayerLv;
    local endVip = buf.iVip;

    g_lglobal.pRechargeData.iDiamond = buf.iDiamond;
    table.insert(g_lglobal.pRechargeData.tFristId, buf.iId);
    table.insert(g_lglobal.pRechargeData.tFristId, g_lglobal.lGetOtherRechId(buf.iId));

    if (self.iPlayerLv < buf.iVip) then
        for i = self.iPlayerLv + 1, buf.iVip do
            self:refVipInfo(i - 1);
        end
        self.iPlayerLv = buf.iVip;
        local pDNDAccount = g_lglobal:getAccount();
        pDNDAccount:getPlayer():setVipLevel(buf.iVip);
    end
    -- 设置翅膀进度条的显示
    self:lSetVipWinShow();

    local listView = self.pUILayer:getWidgetByName('ListView_shuxing');
    if (listView ~= nil) then
        clscast(listView, 'ListView'):refreshView();
    end

    if g_lglobal.tSDKConfig.SDK_IS_ONE_DOUBLE == true then
        if buf.iDiamond > 0 and self.iIsRefFrist == false then
            self:lRefRecItemDouble()
        end
        -- 设置进度条
        self:lLoadingProgress();
    else
        local sdkMode = g_lglobal.tSDKConfig.SDK_MODE;
        if (sdkMode ~= "VN") then
            -- 设置进度条
            self:lLoadingProgress();
            self:lRefRecItem(buf.iId);
            self:lRefRecItem(g_lglobal.lGetOtherRechId(buf.iId));
        end
    end

    if self.pPanelRec:getScale() > 0 then
        self:lSetLoadingProgressShow(true);
    end

    local bufID = buf.iId;
    local run = function()
        cclog("startvip = %d, endVip = %d", startVip + 1, endVip);

        local isPushYk = false;
        local info = g_lglobal:getRechargeInfoById(bufID);
        if (info ~= nil) then
            if (info.code == 'S1001') then
                if (g_lglobal.pRechargeData.iLastDay <= 30) then
                    isPushYk = true;
                end
            end
        end

        if (startVip + 1) > endVip then
            if (isPushYk == true) then
                LLayerYk:lShowYKDraw(self);
            end
        else
            LLayerVipReward:lShowVipDraw(self, startVip + 1, endVip, isPushYk);
        end
    end

    local pDelayTime = CCDelayTime:create(0.3);
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);

end


function LSceneRecharge:lRefRecItem(id)

    -- self.pArrItem = clscast(self.pArrItem, 'CCArray');
    local len = self.pArrItem:count();

    for i = 0, len - 1 do
        local item = clscast(self.pArrItem:objectAtIndex(i), 'Button');
        if (item:getTag() == id) then

            local struct = g_lglobal:getRechargeInfoById(id);

            if (struct == nil) then break; end

            -- 送的钻石
            local pGiveDiamond = item:getChildByName('Label_39');
            pGiveDiamond = clscast(pGiveDiamond, 'Label');

            -- 首次充值要判断 传一个值给我 是否首次充值--
            if (struct.firstDesc == "") then
                pGiveDiamond:setText(struct.normalDesc);
            else
                if (self:lGetIsFrist(struct.id) == true) then
                    pGiveDiamond:setText(struct.firstDesc);
                else
                    pGiveDiamond:setText(struct.normalDesc);
                end
            end
            break;
        end
    end

end


function LSceneRecharge:lGetBoxPrice(lev)
    local vipInfo = g_lglobal:getVipInfo(lev);
    if (vipInfo == nil) then return 0; end;

    local iBoxId = vipInfo.boxId;
    local iLen = g_lglobal:getBoxInfoNum();

    local count = 0;

    for i = 0, iLen - 1 do
        local box = g_lglobal:getBoxInfo(i);
        if (box ~= nil) then
            if (box.iBoxId == iBoxId) then
                count = box.iBoxOpenDiamond;
                break;
            end
        end
    end
    return count;
end

-- 加载vip宝箱
function LSceneRecharge:lLoadingBox(lev, item)
    local vipInfo = g_lglobal:getVipInfo(lev);
    if (vipInfo == nil) then return; end;
    local iBoxId = vipInfo.boxId;

    local count = self:lGetBoxPrice(lev);
    local node = item:getChildByName('imgDi2');
    local pItem = node:getChildByName('Panel_Libao');
    -- 价格
    local pCount = pItem:getChildByName('nlbjinbi2');
    if (pCount ~= nil) then
        clscast(pCount, 'LabelAtlas'):setStringValue(count);
    end
    -- 原价
    local pCountTxt = pItem:getChildByName('nlbjinbi2_1');
    clscast(pCountTxt, 'LabelAtlas'):setStringValue(string.format("%d", count * 2));
    -- vip图标
    local pVipIcon = pItem:getChildByName('imgVip1_1');
    if (pVipIcon ~= nil) then
        local pth = string.format("imgVip%02d.png", lev)
        clscast(pVipIcon, 'ImageView'):loadTexture(pth, UI_TEX_TYPE_PLIST);
    end



    -- 宝箱
    local pBoxIcon = pItem:getChildByName('imgBox');
    if (pBoxIcon ~= nil) then
        -- 回调
        local onBox = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return; end;
            self:lCreateBoxInfo(pSend:getTag(), lev);
        end

        pBoxIcon:setTouchEnabled(true);
        pBoxIcon:addTouchEventListener(onBox);
        pBoxIcon:setTag(iBoxId);
        self:lBoxEffect(pBoxIcon, pItem, true, true);

        -- 查看
        local pCkBox = pItem:getChildByName('Button_7');
        pCkBox:setVisible(true);
        pCkBox:setTouchEnabled(true);
        pCkBox:setTag(iBoxId);
        pCkBox:addTouchEventListener(onBox);
    end

    return count;
end

function LSceneRecharge:lBoxEffect(object, item, isShowEff, isWM)
    local effect = DNDUiHelper:createCCBEffect("ui_baobox_5.ccbi");
    item:addNode(clscast(effect, 'CCNode'));
    effect:setPosition(CCPoint(object:getPositionX(), object:getPositionY()));

    if (isShowEff == true) then
        local effect2 = DNDUiHelper:createCCBEffect("ui_shengji_c.ccbi");
        item:addNode(clscast(effect2, 'CCNode'));
        if (isWM == true) then
            clscast(effect2, 'CCNode'):setScale(0.5);
        else
            clscast(effect2, 'CCNode'):setScale(0.75);
        end
        effect2:setPosition(CCPoint(object:getPositionX(), object:getPositionY()));
        effect2:setZOrder(98);
    end
    if (isWM == true) then
        clscast(effect, 'CCNode'):setScale(0.8);
    end
    effect:setZOrder(99);
    object:setZOrder(100);
    object:setVisible(false);
    clscast(effect, 'DNDSprite'):runAnimationsForSequenceNamed(STATIC_CCBI_BOX_SEQ);
end

-- 创建宝箱信息
function LSceneRecharge:lCreateBoxInfo(iBoxId, vipLev)
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Baoxiang.json");
    pUILayer:retain();
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(pUILayer, 101, 1934);

    local pBtnClose = pUILayer:getWidgetByName('btnFan');
    if (pBtnClose ~= nil) then
        local onBtnClose = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return; end;
            clscast(self, 'CCNode'):removeChildByTag(1934, true);
        end
        pBtnClose:setTouchEnabled(true);
        pBtnClose:addTouchEventListener(onBtnClose);
    end

    local pImage = pUILayer:getWidgetByName('Image_1');
    local ainmation = DNDAnimation:create(clscast(pImage, 'CCNode'));
    ainmation:easebackout();

    local pListView = pUILayer:getWidgetByName('ListView');

    if (pListView == nil) then return; end;

    local iLen = g_lglobal:getBoxInfoNum();

    local n = 0;

    for i = 0, iLen - 1 do
        local box = g_lglobal:getBoxInfo(i);
        if (box ~= nil) then
            if (box.iBoxId == iBoxId) then
                local item = self:lCreateBoxInfoItem(box, pUILayer);
                if (item ~= nil) then
                    clscast(pListView, 'ListView'):pushBackCustomItem(item);
                    n = n + 1;
                end
            end
        end
    end

    if (n < 6) then
        n = 6 - n;
        local x = n * 49;
        local a = math.floor(n * 0.5) * 5;
        x = x + a;
        pListView = clscast(pListView, 'ListView');
        pListView:setPositionX(pListView:getPositionX() + x);
    end

    local pBoxIcon = pUILayer:getWidgetByName('imgBox');
    self:lBoxEffect(pBoxIcon, pImage, true, false);

    -- vip图标
    local pVipIcon = pUILayer:getWidgetByName('imgVip1');
    if (pVipIcon ~= nil) then
        local pth = string.format("imgVip%02d.png", vipLev)
        clscast(pVipIcon, 'ImageView'):loadTexture(pth, UI_TEX_TYPE_PLIST);
    end

end

-- 创建一个宝箱信息的奖励
function LSceneRecharge:lCreateBoxInfoItem(boxInfo, pPenlen)
    local pListItemTpl = pPenlen:getWidgetByName("panelListItemTpl");
    if (pListItemTpl == nil) then return nil; end;

    local pItem = pListItemTpl:clone();
    pItem:setVisible(true);
    local pTxtName = pItem:getChildByName("Label_ItemName");
    local pImgPrize = pItem:getChildByName("imgItem");
    local pTxtNum = pItem:getChildByName("labNum");
    local goods = g_lglobal:getOriginalGoodsById(boxInfo.iItemId);

    local role = g_lglobal:getAccount():getPlayer():getJobType();

    if (goods.role == 0 or role == goods.role) then
        if (goods) then
            clscast(pTxtName, 'Label'):setText(goods.name);
            DNDUiHelper:setFontColorByQuality(pTxtName, goods.border);
            clscast(pTxtNum, 'Label'):setText(string.format("x%d", boxInfo.iCount));

            local goodsIcon = DNDGoods:create(boxInfo.iItemId);
            pImgPrize:setOpacity(0);
            clscast(pImgPrize, 'CCNode'):addNode(clscast(goodsIcon, 'CCNode'));
        else
            cclog("not goods .......................");
        end
    else
        return nil;
    end
    return pItem;
end

function LSceneRecharge:lOnExit()
    cclog("退出充值界面");
    g_lglobal:lOnSceneExit(g_lglobal.SCENEID_RECHARGE);
    CC_SAFE_RELEASE(self.pUILayer);

    if (self.pArrItem ~= nil) then
        self.pArrItem:removeAllObjects();
        CC_SAFE_RELEASE(self.pArrItem);
        self.pArrItem = nil;
    end

    self.pUILayer = nil;
    self.pLayout = nil;
    self.pPanelRec = nil;
    self.pPanelVip = nil;
    self.pListPanel = nil;
    self.pRecImage = nil;
    self.pPagePanel = nil;
    self.pLiftBtn = nil;
    self.pRightBtn = nil;

    self:removeNetEventListener(MAIN_PURCHASE, PURCHASE_GetVipInfoOk);
    g_lglobal.pRecharLayer = nil;

    -- 处理组队提示坐标
    if (g_lglobal.pParty ~= nil) then
        g_lglobal.pParty:lRefPosition(false);
    end

    -- 测试用的
    g_lglobal.pTestLayer = nil;

    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end

    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
        self.iUpdateSchedule = 0;
    end
    g_lglobal:lSetIsLandHaveLayout(false);
end 

function LSceneRecharge:lGetPriTxt(id)
    for k, v in pairs(g_lglobal.tRechargeDate) do
        if v.id == id then
            return v.price_txt;
        end
    end

    return "";
end


-- 是否显示双倍活动
function LSceneRecharge:lIsShowDouble(buf)
    self.isDouble = false;
    self.iUpdateSchedule = 0;
    local tiem = buf.iDoubleTime - g_lglobal.iSysTime;
    if tiem > 0 then
        self.pLastTiem = _.getLabelByName(self.pDoubleLabel, 'Label_59_0');
        self.pDoubleLabel:setVisible(true);
        self.isDouble = true;
        self:lTime(tiem);
    end
end

-- 时间
function LSceneRecharge:lTime(time)
    self.pLastTiem:setVisible(true);
    local t = 24 * 3600;

    if (time / t) >= 1 then
        local n = math.floor(time / t);
        local str = string.format(g_lglobal:getClientText("E_END_DAY"), n);
        self.pLastTiem:setText(str);
    elseif (time / 3600) >= 1 then
        local n = math.floor(time / 3600);
        local str = string.format(g_lglobal:getClientText("E_END_HOUR"), n);
        self.pLastTiem:setText(str);
    else
        self.leftTime = time + 1;
        local that = self;
        local run = function()
            that:lRefTime();
        end
        that:lRefTime();
        self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(run, 1, false);
        self.pLastTiem:setColor(ccc3(255, 0, 15));
    end
end

function LSceneRecharge:lRefTime()
    self.leftTime = self.leftTime - 1;
    if (self.leftTime < 0) then self.leftTime = 0; end
    local str = string.format("%02d:%02d", math.floor(self.leftTime / 60), self.leftTime % 60);
    self.pLastTiem:setText(str);
    if (self.leftTime == 0) then
        if self.iUpdateSchedule > 0 then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
            self.iUpdateSchedule = 0;
        end
    end
end

function LSceneRecharge:lCreateLocalRecharge(listView, listPanel, n)
    for i = 1, 3 do
        local item = self:lCreateLocalRechargeItem(i);
        if (n % 2 == 0) then
            if (listPanel ~= nil) then
                clscast(listView, 'ListView'):pushBackCustomItem(listPanel);
            end
            listPanel = self.pListPanel:clone();
            listPanel:setVisible(true);
            listPanel:addChild(item);
            clscast(item, 'Button'):setPosition(CCPoint(220, 57));
        else
            listPanel:addChild(item);
            clscast(item, 'Button'):setPosition(CCPoint(678, 57));
        end
        n = n + 1;
    end
    return n, listPanel;
end

function LSceneRecharge:lCreateLocalRechargeItem(n)
    local item = self.pRecImageLocal:clone();
    item:setTag(n);
    item:setTouchEnabled(true);
    local onBtn = function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return; end
        local pNode = LSceneLocalRecharge:new()
        pNode.iSelectType = pSend:getTag()
        pNode.isDouble = self.isDouble;
        local pLNode = clscast(self, "CCNode");
        pLNode:addChild(clscast(pNode, 'CCNode'));
    end
    item:addTouchEventListener(onBtn);
    local image = _.getImageViewByName(item, 'imgIdtu01');
    local str = 'imgIdtu_0' .. n .. '.jpg';
    local phat = UI_PATH_COCOUINEW .. 'huodong/id/' .. str;
    image:loadTexture(phat);

    -- 双倍
    local pImgDouble = _.getImageViewByName(item, 'imgDouble');
    pImgDouble:setVisible(self.isDouble);

    -- 推荐
    local pRecomImage = _.getImageViewByName(item, 'imgTuijianjiao');
    if n == 1 then
        pRecomImage:setVisible(true);
    else
        pRecomImage:setVisible(false);
    end
    return item;
end

function LSceneRecharge:lRefRecItemDouble()
    local len = self.pArrItem:count();
    for i = 0, len - 1 do
        local item = clscast(self.pArrItem:objectAtIndex(i), 'Button');
        local struct = g_lglobal:getRechargeInfoById(item:getTag());
        if (struct ~= nil) then
            -- 送的钻石
            local pGiveDiamond = item:getChildByName('Label_39');
            pGiveDiamond = clscast(pGiveDiamond, 'Label');

            -- 首次充值要判断 传一个值给我 是否首次充值--
            if (struct.firstDesc == "") then
                pGiveDiamond:setText(struct.normalDesc);
            else
                if (self:lGetIsFrist(struct.id) == true) then
                    pGiveDiamond:setText(struct.firstDesc);
                else
                    pGiveDiamond:setText(struct.normalDesc);
                end
            end
        end
    end
end

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_RECHARGE] = LSceneRecharge;

-- endregion
