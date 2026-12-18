-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/27
-- 此文件由[BabeLua]插件自动生成
LSceneSignIn = class("LSceneSignIn", function()
    return DNDScene:create();
end );

local m = LSceneSignIn;

m.pUILayer = nil;
m.pPanelItem = nil;
-- 本轮累计天数
m.iAddUpDay = 0;
-- 宝箱信息
m.iBoxInfoId = { 964, 965, 966, 967, 968 };
-- 获取奖励的 任务 id
m.tTaskId = { };
-- 获取奖励的 shopID num
m.tShopId = { };
m.tShopCount = { };
-- 今天是否双倍奖励 vip等级
m.isDouble = 0;
-- 是否双倍奖励 vip等级
m.isDoubleShow = 0;
-- 签到的任务id
m.iSignInTaskId = 0;
-- 签到的奖励数量和id
m.iSingRewarId = 0;
m.iSingRewarCount = 0;
-- 7个签到数据信息
m.tSingInData = { };
-- 是否触发按钮
m.iSTouchBtn = false;
-- 显示签到奖励
m.pShowHint = nil;

SIGNOK = 0;
RESIGN = 1;
SIGN = 2;
NOTSIGN = 3;

-- 宝箱
m.pBox1 = nil;
m.pBox2 = nil;
m.pBox3 = nil;
m.pBox4 = nil;
m.pBox5 = nil;

--
m.isLoad = false;
m.iParamC = 0;


function LSceneSignIn:lInit()
    self.iTeachStep = 1
    self.isGuide = false
    if (g_lglobal:getIsNewMustTeach() and g_lglobal:getOptionsTeachStep() == 2 and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_TEACH_SIGNIN) then
        self.isGuide = true
    end
    self.tMsgUuid = { }
    self.tTaskId = { 0, 0, 0 };
    self.tSingInData = { };
    self.tShopCount = { };
    self.tShopId = { };
    self.iSTouchBtn = false;
    self.pShowHint = LLayerSignInDraw.new();
    self:AddNetEventListener(MAIN_TASK, TASK_SendSignTaskListOk);
    self:AddNetEventListener(MAIN_TASK, TASK_ShowRewardOk);

    -- 监听英雄转碎片
    self:AddNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetRoulettHeroChipOk);
    self:AddNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);


    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_qiandao_1.json");
    self.pUILayer:retain();
    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end

    self.pPanelItem = self.pUILayer:getWidgetByName("Panel_QDitem_0");
    self.pPanelItem:retain();
    self.pLayout = pLayout

    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    return false;
end


function LSceneSignIn:lOnEnter()
    -- 测试用的
    g_lglobal.pTestLayer = self;
    local params = g_lglobal:getGotoSceneParams();
    if (params == nil) then
        return;
    end
    self.iParamC = params.paramC;
    if self.iParamC == 1 then
        g_lglobal:lSetLayoutInListFrame(true);
    end

    g_lglobal:addGetPetNetEvent();
    g_lglobal:lOnSceneEnter(g_lglobal.SCENEID_SIGNIN);
    if (self.isLoad == true) then
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        return;
    end
    self.isLoad = true;
    -- 进入游戏
    local pBtnGoToPlaye = self.pUILayer:getWidgetByName("btnJinruyouxi");
    pBtnGoToPlaye:setVisible(true);
    -- 返回
    local pBtnBack = self.pUILayer:getWidgetByName('btnBack');
    -- 签到
    local pBtnSignIn = self.pUILayer:getWidgetByName("btnQiandao");
    pBtnSignIn:setVisible(true);
    pBtnSignIn:setEnabled(false);
    -- 回调
    local onBtnGoToPlaye = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            -- 引导
            if (self.isGuide) then
                g_lglobal:setTeachOver(g_lglobal.DEF_NEWTEACH_GUIDE_TEACH_SIGNIN)
            end
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end

    pBtnBack:setTouchEnabled(true);
    pBtnBack:addTouchEventListener(onBtnGoToPlaye);

    pBtnGoToPlaye:setTouchEnabled(true);
    pBtnGoToPlaye:addTouchEventListener(onBtnGoToPlaye);
    pBtnGoToPlaye:setEnabled(false);

    -- 加载宝箱信息
    self:lLaodBoxinfo();
    -- 加载信息
    if g_lglobal.tSignData['isloadData'] == false then
        local pData = LNetSendSignTask.new();
        lSend(pData, self, false);
    else
        -- 刷新签到列表
        self:lRefSignInList(true);
        self:lLoadUI();
    end
    g_lglobal:lSetIsLandHaveLayout(true);
end

function LSceneSignIn:lLoadUI()

    -- 签到
    local pBtnSignIn = self.pUILayer:getWidgetByName("btnQiandao");
    -- 进入游戏
    local pBtnGoToPlaye = self.pUILayer:getWidgetByName("btnJinruyouxi");

    local onBtnSignIn = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            pBtnGoToPlaye:setEnabled(true);
            pBtnSignIn:setEnabled(false);
            g_lglobal.tSignData['tTatus'][g_lglobal.tSignData['iDay']] = SIGNOK;
            self.tTaskId[1] = self.iSignInTaskId;
            self.isDoubleShow = self.isDouble;
            table.insert(self.tShopId, self.iSingRewarId);
            table.insert(self.tShopCount, self.iSingRewarCount);
            self.iAddUpDay = 0;
            self.iSTouchBtn = true;
            self:lWriteSignTime();
            -- 发送签到
            self:lSendSignData(self.iSignInTaskId, false);
            -- 进度
            g_lglobal.tSignData['iProgres'] = g_lglobal.tSignData['iProgres'] + 1;
            self:lRefSignInList(false);
            -- 显示奖励
            self:lRewardHint();
            g_lglobal.tSignData['isSing'] = true;
            self.iSTouchBtn = false;
            -- 引导
            if (self.isGuide) then
                self:lupdateTeachVectorPos()
            end
        end
    end

    -- 绑定事件
    if (g_lglobal.tSignData['isSing'] == false) then
        pBtnSignIn:setEnabled(true);
        pBtnGoToPlaye:setEnabled(false);
        pBtnSignIn:addTouchEventListener(onBtnSignIn);

        -- 引导签到
        if (self.isGuide) then
            self:lupdateTeachVectorPos()
        end

        local fun = function()
            if (self.isGuide) then
                self:lupdateTeachVectorPos()
            end
        end
        local msgUuId = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_DRAWOK, fun)
        table.insert(self.tMsgUuid, msgUuId)
    else
        pBtnGoToPlaye:setEnabled(true);
        pBtnSignIn:setEnabled(false);

        -- 引导签到
        if (self.isGuide) then
            self.iTeachStep = 0
            self:lupdateTeachVectorPos()
        end
    end
end

-- 刷新签到列表
function LSceneSignIn:lRefSignInList(isLoadSingInData)
    -- 加载 签到奖励
    local pListView = self.pUILayer:getWidgetByName('ListQiandao');
    clscast(pListView, 'ListView'):removeAllItems();

    if (isLoadSingInData == true) then
        for i = 1, 7 do
            self:lGetSignInData(g_lglobal.tSignData['tTaskId'][i]);
        end
    end

    if (g_lglobal.tSignData['iRefTime'] <= g_lglobal.iSysTime) and(g_lglobal.tSignData['iRefTime'] > 0) then
        local day = g_lglobal.tSignData['iDay'];
        if (g_lglobal.tSignData['tTatus'][day] == SIGN) then
            g_lglobal.tSignData['tTatus'][day] = RESIGN;
        end
        g_lglobal.tSignData['iDay'] = day + 1;
        if (g_lglobal.tSignData['iDay'] >= 8) then
            local pData = LNetSendSignTask.new();
            lSend(pData, self, false);
            return;
        end
        g_lglobal.tSignData['isSing'] = false;
        g_lglobal.tSignData['tTatus'][g_lglobal.tSignData['iDay']] = SIGN;
        g_lglobal.tSignData['iRefTime'] =(24 * 3600) + g_lglobal.tSignData['iRefTime'];
    end

    for i = 1, 7 do
        local item = self:lCreateItem(g_lglobal.tSignData['tTatus'][i], i);
        clscast(pListView, 'ListView'):pushBackCustomItem(item);
    end
    -- 初始化宝箱
    self:lInitBox(self.iAddUpDay);
    -- 初始化满月宝箱
    self:lInitAotalSignIn();
end

-- 补签提示

function LSceneSignIn:lRetroactiveHint(tTaskData)

    local iDiam = tTaskData.iResignDiam;
    local iTaskId = tTaskData.iTaskId;
    local iVipLv = tTaskData.iVipLv;

    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_qiandao_3.json");
    pUILayer:retain();
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(pUILayer, 101, 1934);

    local pImage = pUILayer:getWidgetByName('imgQDTCdi_0');
    local ainmation = DNDAnimation:create(clscast(pImage, 'CCNode'));
    ainmation:easebackout();

    local pBtnOK = pUILayer:getWidgetByName('btnQueding');
    local pBtnClose = pUILayer:getWidgetByName('btnQuxiao');
    local pTxtHint = pUILayer:getWidgetByName('txt50');

    local pDNDAccount = g_lglobal:getAccount();
    local iMyDiam = pDNDAccount:getPlayer():getTickets();

    -- 回调
    local onBtnOK = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then

            if (iMyDiam < iDiam) then
                g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
                --                DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_RESING"));
                clscast(self, 'CCNode'):removeChildByTag(1934, true);
                return;
            end
            pBtnOK:setTouchEnabled(false);
            for i = 1, 7 do
                if (g_lglobal.tSignData['tTaskId'][i] == iTaskId) then
                    g_lglobal.tSignData['tTatus'][i] = SIGNOK;
                    break;
                end
            end
            self.tTaskId[1] = iTaskId;
            self.isDoubleShow = iVipLv
            self.iAddUpDay = 0;
            self.iSTouchBtn = true;
            table.insert(self.tShopId, tTaskData.iGoodsId);
            table.insert(self.tShopCount, tTaskData.iCount);
            -- 发送签到
            self:lSendSignData(iTaskId, true);
            -- 进度
            g_lglobal.tSignData['iProgres'] = g_lglobal.tSignData['iProgres'] + 1;
            self:lRefSignInList(false);
            -- 消耗钻石增加道具的数据采集 lzy
            g_lglobal:lLogItemNumChange(-1, 1, iDiam, "", -1);
            -- 修改货币
            iMyDiam = iMyDiam - iDiam;
            pDNDAccount:getPlayer():setTickets(iMyDiam);
            clscast(self, 'CCNode'):removeChildByTag(1934, true);
            -- 显示奖励
            self:lRewardHint();
            self.iSTouchBtn = false;

        end
    end
    local onBtnClose = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeChildByTag(1934, true);
        end
    end
    -- 绑定事件
    pBtnOK:setTouchEnabled(true);
    pBtnClose:setTouchEnabled(true);
    pBtnOK:setTouchEnabled(true);
    pBtnOK:addTouchEventListener(onBtnOK)
    pBtnClose:addTouchEventListener(onBtnClose)

    -- 提示
    clscast(pTxtHint, 'Label'):setText(iDiam);

end

function LSceneSignIn:lRewardHint()
    self.pShowHint.isDouble = self.isDoubleShow;
    self.pShowHint.tData = { };
    self.pShowHint:lDrawOKShow(self, self.tTaskId[1], true, self.tShopCount, self.tShopId);
    self.tTaskId = { 0, 0, 0 };
    self.tShopCount = { };
    self.tShopId = { };
end

-- 查找奖品id 和其他信息
function LSceneSignIn:lGetSignInData(iTaskId)
    -- 找到对应数据id的数据
    local tTaskData = { iResignDiam = 0, iVipLv = - 1, iTaskId = 0, iGoodsId = 0, iCount = 0 };
    if (iTaskId == nil) then
        table.insert(self.tSingInData, tTaskData);
        cclog("签到天数的信息有问题");
        return;
    end
    local len = table.getn(g_lglobal.tViewS);
    for i = 1, len do
        if (g_lglobal.tViewS[i].td == iTaskId) then
            tTaskData.iTaskId = g_lglobal.tViewS[i].td;
            tTaskData.iResignDiam = g_lglobal.tViewS[i].rd;
            tTaskData.iVipLv = g_lglobal.tViewS[i].mv;
            break;
        end
    end

    -- 查找box id
    local iBoxId = 0;
    local taskData = g_lglobal:getTaskInfoById(tTaskData.iTaskId);
    if (taskData ~= nil) then
        iBoxId = taskData.boxId;
    end

    -- 查找goodId 和数量
    local iLen = g_lglobal:getBoxInfoNum();
    if (iLen == 0) then table.insert(self.tSingInData, tTaskData); return; end
    for i = 0, iLen - 1 do
        local boxInfo = g_lglobal:getBoxInfo(i);
        if (boxInfo ~= nil) then
            if (boxInfo.iBoxId == iBoxId) then
                tTaskData.iGoodsId = boxInfo.iItemId;
                tTaskData.iCount = boxInfo.iCount;
                break;
            end
        end
    end
    table.insert(self.tSingInData, tTaskData);
end

-- 创建每一个签到页
function LSceneSignIn:lCreateItem(state, day)
    local pItem = self.pPanelItem:clone();
    pItem:setVisible(true);

    --------- 初始化ui -----------
    local node1 = _.getImageViewByName(pItem, 'imgQDban01');
    node1:setVisible(false);
    local node2 = _.getImageViewByName(pItem, 'imgQDban02');
    node2:setVisible(false);
    local node3 = _.getImageViewByName(pItem, 'imgQDban03');
    node3:setVisible(false);
    local node4 = _.getImageViewByName(pItem, 'imgShuangbeidi');
    node4:setVisible(false);
    local node5 = _.getButtonByName(pItem, 'btnBQ');
    node5:setVisible(false);
    local node6 = _.getImageViewByName(pItem, 'imgQDbanselect');
    node6:setVisible(false);
    local node7 = _.getImageViewByName(pItem, 'imgJL');
    node7:setVisible(false);
    local node8 = _.getLabelAtlasByName(pItem, 'txtTianshu');
    node8:setVisible(false);

    local tTaskData = self.tSingInData[day];
    if (tTaskData == nil) then return pItem; end;
    if (tTaskData.iTaskId == 0) then return pItem; end;

    -- 状态--    -- 0已签 1补签 2 可签 3不可签
    -- 以签
    local scale = 0.95;
    if (state == SIGNOK) then
        local pSignInOk = pItem:getChildByName('imgQDban01');
        local pSignInOkIcon = pItem:getChildByName('imgYiqian');
        pSignInOk:setVisible(true);
        pSignInOk:setScale(scale);
        pSignInOkIcon:setVisible(true);
        self.iAddUpDay = self.iAddUpDay + 1;

        if (g_lglobal.tSignData['iDay'] == day) then
            local pSignInIcon = pItem:getChildByName('imgQDbanselect');
            pSignInIcon:setVisible(true);
            pSignInIcon:setPositionY(pSignInIcon:getPositionY() + 2);
            pSignInOk:setScale(1);
        end

        -- 补签
    elseif (state == RESIGN) then
        local onBtnRetroactive = function(pSend, iType)
            if (iType == TOUCH_EVENT_ENDED) then
                self:lRetroactiveHint(tTaskData);
            end
        end
        local pRetroactive = pItem:getChildByName('imgQDban02');
        local pBtnRetroactive = pItem:getChildByName('btnBQ');
        pRetroactive:setVisible(true)
        pRetroactive:setScale(scale);
        pBtnRetroactive:setVisible(true);
        pBtnRetroactive:addTouchEventListener(onBtnRetroactive);
        -- 可以签到
    elseif (state == SIGN) then
        local pSignIn = pItem:getChildByName('imgQDban03');
        local pSignInIcon = pItem:getChildByName('imgQDbanselect');
        pSignIn:setVisible(true);
        pSignInIcon:setVisible(true);
        pSignIn:setPositionY(pSignIn:getPositionY() + 4);
        pSignInIcon:setPositionY(pSignInIcon:getPositionY() + 4);
        self.iSignInTaskId = tTaskData.iTaskId;
        self.isDouble = tTaskData.iVipLv;
        self.iSingRewarId = tTaskData.iGoodsId;
        self.iSingRewarCount = tTaskData.iCount;
        -- 不可以签
    elseif (state == NOTSIGN) then
        local pSignInNot = pItem:getChildByName('imgQDban01');
        pSignInNot:setScale(scale);
        pSignInNot:setVisible(true);
    end

    -- 查找奖励
    local iGoodsId = tTaskData.iGoodsId;
    local iGoodsNum = tTaskData.iCount;
    -- 礼品
    local goods = g_lglobal:getOriginalGoodsById(iGoodsId);
    if (goods == nil) then return item; end

    local pGoods = pItem:getChildByName('imgJL');
    local pGoodsName = pItem:getChildByName('txtJLname');
    local pGoodsNum = pItem:getChildByName('num');
    pGoods:setVisible(true);
    pGoodsName:setVisible(true);
    pGoodsNum:setVisible(true);
    if (iGoodsNum >= 10000) then pGoodsNum:setScale(0.6); end
    local goodsIcon = DNDGoods:create(iGoodsId, true);
    clscast(pGoods, 'CCNode'):addNode(clscast(goodsIcon, 'CCNode'));
    clscast(pGoodsName, 'Label'):setText(goods.name);
    clscast(pGoodsNum, 'LabelAtlas'):setStringValue(iGoodsNum);

    -- 第n天
    local str = string.format(g_lglobal:getClientText("E_SIGN_DAY"), day);
    local pTxtDay = pItem:getChildByName('txtTianshu');
    clscast(pTxtDay, 'Label'):setText(str);
    pTxtDay:setVisible(true);
    -- vip 特权
    if (tTaskData.iVipLv > 0) then
        local pPrivilege = pItem:getChildByName('imgShuangbeidi');
        local path = string.format("fntV1sb");
        local pVipIcon = pPrivilege:getChildByName(path);
        pPrivilege:setVisible(true);
        pVipIcon:setVisible(true);
        local vipLevelLabel = _.getLabelBMFontByName(pVipIcon, 'fntVIP1');
        vipLevelLabel:setText(string.format(g_lglobal:getClientText("E_VIP_TITLR"), tTaskData.iVipLv));
    end
    return pItem;
end

-- 初始化宝箱和进度条
function LSceneSignIn:lInitBox(day)
    -- 进度条
    local pAddUpBar = self.pUILayer:getWidgetByName('barQD');
    local plan = 0;
    if (day == 0) then
        plan = 4;
    elseif (day == 1) then
        plan = 12.5 * 1;
    elseif (day == 2) then
        plan = 12.5 * 2;
    elseif (day == 3) then
        plan = 12.5 * 4;
    elseif (day == 4) then
        plan = 12.5 * 5;
    elseif (day == 5) then
        plan = 12.5 * 6;
    elseif (day == 6) then
        plan = 12.5 * 7;
    elseif (day == 7) then
        plan = 12.5 * 8;
    end
    clscast(pAddUpBar, 'LoadingBar'):setPercent(plan);
    -- box 2day
    if (day >= 2) then
        clscast(self.pBox1, 'DNDSprite'):runAnimationsForSequenceNamed(OPEN_CCBI_BOX_SEQ);
        -- DNDUiHelper:addColorGray(clscast(self.pBox1, "DNDSprite"):getVirtualRenderer());
        local pTxtName = self.pUILayer:getWidgetByName('txtBXJL1');
        clscast(pTxtName, 'Label'):setText(g_lglobal:getClientText("E_SIGNOK"));
        if (g_lglobal.tSignData['tTatus'][8] ~= nil) then
            if (g_lglobal.tSignData['tTatus'][8] == 1) and(self.iSTouchBtn == true) then
                g_lglobal.tSignData['tTatus'][8] = 2
                self.tTaskId[2] = g_lglobal.tSignData['tTaskId'][8];
                self:lSendBoxData(self.tTaskId[2], 0);
            end
        else
            cclog("宝箱信息有问题1");
        end
    end
    -- box 3day
    if (day >= 3) then
        clscast(self.pBox2, 'DNDSprite'):runAnimationsForSequenceNamed(OPEN_CCBI_BOX_SEQ);

        local pTxtName = self.pUILayer:getWidgetByName('txtBXJL2');
        clscast(pTxtName, 'Label'):setText(g_lglobal:getClientText("E_SIGNOK"));
        if (g_lglobal.tSignData['tTatus'][9] ~= nil) then
            if (g_lglobal.tSignData['tTatus'][9] == 1) and(self.iSTouchBtn == true) then
                g_lglobal.tSignData['tTatus'][9] = 2
                self.tTaskId[2] = g_lglobal.tSignData['tTaskId'][9];
                self:lSendBoxData(self.tTaskId[2], 0);
            end
        else
            cclog("宝箱信息有问题2");
        end
    end
    -- box 5day
    if (day >= 5) then
        clscast(self.pBox3, 'DNDSprite'):runAnimationsForSequenceNamed(OPEN_CCBI_BOX_SEQ);

        local pTxtName = self.pUILayer:getWidgetByName('txtBXJL3');
        clscast(pTxtName, 'Label'):setText(g_lglobal:getClientText("E_SIGNOK"));
        if (g_lglobal.tSignData['tTatus'][10] ~= nil) then
            if (g_lglobal.tSignData['tTatus'][10] == 1) and(self.iSTouchBtn == true) then
                g_lglobal.tSignData['tTatus'][10] = 2
                self.tTaskId[2] = g_lglobal.tSignData['tTaskId'][10];
                self:lSendBoxData(self.tTaskId[2], 0);
            end
        else
            cclog("宝箱信息有问3");
        end
    end
    -- box 7day
    if (day >= 7) then
        clscast(self.pBox4, 'DNDSprite'):runAnimationsForSequenceNamed(OPEN_CCBI_BOX_SEQ);

        local pTxtName = self.pUILayer:getWidgetByName('txtBXJL4');
        clscast(pTxtName, 'Label'):setText(g_lglobal:getClientText("E_SIGNOK"));
        if (g_lglobal.tSignData['tTatus'][11] ~= nil) then
            if (g_lglobal.tSignData['tTatus'][11] == 1) and(self.iSTouchBtn == true) then
                g_lglobal.tSignData['tTatus'][11] = 2
                self.tTaskId[2] = g_lglobal.tSignData['tTaskId'][11];
                self:lSendBoxData(self.tTaskId[2], 0);
            end
        else
            cclog("宝箱信息有问题4");
        end
    end
end

-- 根据数据查找 任务ID
function LSceneSignIn:lGetTaskId(iDataId)
    local len = table.getn(g_lglobal.tViewS);
    for i = 1, len do
        if (g_lglobal.tViewS[i].id == iDataId) then
            return g_lglobal.tViewS[i].td;
        end
    end
    return 0;
end

-- 个宝箱加上提示
function LSceneSignIn:lLaodBoxinfo()

    for i = 1, 5 do
        local goodsId = self.iBoxInfoId[i]
        local goods = g_lglobal:getOriginalGoodsById(goodsId);
        if (goods ~= nil) then
            local pTxtStr = string.format("txtBXJL%d", i);
            local pGoodsStr = string.format("boxInfo%d", i);
            local pGoodsName = self.pUILayer:getWidgetByName(pTxtStr);
            local pGoods = self.pUILayer:getWidgetByName(pGoodsStr);
            local goodsIcon = DNDGoods:create(goodsId, true);
            clscast(pGoods, 'CCNode'):addNode(clscast(goodsIcon, 'CCNode'));
            clscast(pGoodsName, 'Label'):setText(goods.name);

        end
    end
    -- 宝箱特效

    local pPanel = self.pUILayer:getWidgetByName('Panel_Qiandao');
    self.pBox1 = self:lCreateBoxEffBox(1, pPanel);
    self.pBox2 = self:lCreateBoxEffBox(2, pPanel);
    self.pBox3 = self:lCreateBoxEffBox(3, pPanel);
    self.pBox4 = self:lCreateBoxEffBox(4, pPanel);
    self.pBox5 = self:lCreateBoxEffBox(5, pPanel);

end

function LSceneSignIn:lCreateBoxEffBox(index, item)
    local name = string.format("effBox0%d", index);
    local pBoxIcon = self.pUILayer:getWidgetByName(name);

    local effectName = string.format("UI_Baobox_%d.ccbi", index);
    local effect = DNDUiHelper:createCCBEffect(effectName);

    item:addNode(clscast(effect, 'CCNode'));
    effect:setPosition(CCPoint(pBoxIcon:getPositionX(), pBoxIcon:getPositionY()));
    clscast(effect, 'DNDSprite'):runAnimationsForSequenceNamed(STATIC_CCBI_BOX_SEQ);
    -- +1--
    clscast(effect, 'DNDSprite'):retain();
    clscast(effect, 'DNDSprite'):setScale(0.65);
    return effect;
end

-- 初始化 总签到天数
function LSceneSignIn:lInitAotalSignIn()
    -- 总签到
    local pTxtAotalDay = self.pUILayer:getWidgetByName('txtZQDtianshu');
    local iProgres = g_lglobal.tSignData['iProgres'];
    local iTotalProgres = g_lglobal.tSignData['iTotalProgres'];
    local str = string.format("%d/%d", iProgres, iTotalProgres);
    clscast(pTxtAotalDay, 'Label'):setText(str);
    -- 奖品
    if ((iTotalProgres > 0)) then
        if (iProgres >= iTotalProgres) then
            if (g_lglobal.tSignData['tTatus'][12] == 1) and(self.iSTouchBtn == true) then
                g_lglobal.tSignData['tTatus'][12] = 2
                self.tTaskId[3] = g_lglobal.tSignData['tTaskId'][12];
                self:lSendBoxData(self.tTaskId[3], 0);
                -- 重置进度
                local nextTaskId = g_lglobal:getNextTaksId(g_lglobal.tSignData['tTaskId'][12]);
                if (nextTaskId ~= 0) then
                    local len = table.getn(g_lglobal.tViewS);
                    for i = 1, len do
                        if (g_lglobal.tViewS[i].td == nextTaskId) then
                            g_lglobal.tSignData['iTotalProgres'] = g_lglobal.tViewS[i].day;
                            g_lglobal.tSignData['tTaskId'][12] = nextTaskId;
                            local iProgres = g_lglobal.tSignData['iProgres'];
                            local iTotalProgres = g_lglobal.tSignData['iTotalProgres'];
                            local str = string.format("%d/%d", iProgres, iTotalProgres);
                            local pTxtAotalDay1 = self.pUILayer:getWidgetByName('txtZQDtianshu');
                            clscast(pTxtAotalDay1, 'Label'):setText(str);
                        end
                    end
                end
                --
            end
        end
    else
        cclog("宝箱信息有问题5");
    end
end

function LSceneSignIn:lOnNetRecv(buf)
    if buf.iMainType == MAIN_TASK then
        if buf.iSubType == TASK_SendSignTaskListOk then
            self:lOrderData(buf);
        end
        if buf.iSubType == TASK_ShowRewardOk then
            self:lShowBoxData(buf);
        end

    elseif (buf.iMainType == MAIN_TRATE) then
        if (buf.iSubType == TRATE_BuyPretendOk) then
            -- 添加一个外装数据
            g_lglobal:addDress(buf.iShopItemId, buf.iLevel, buf.iPretendId, buf.leftTime, buf.toolsItemNum, 0, buf.iStar, buf.iQuailty);
        end
    else
        g_lglobal:lOnReceiveInviteCallback(buf);
    end
end

function LSceneSignIn:lShowBoxData(buf)

    local pNode = clscast(self, 'CCNode');
    local pItem = pNode:getChildByTag(9990);
    if (pItem ~= nil) then
        local tData = { self, buf.iTaskId, false, buf.tShopCount, buf.tShopId };
        table.insert(self.pShowHint.tData, tData);
    else
        self.pShowHint = LLayerSignInDraw.new();
        self.pShowHint.tData = { };
        self.pShowHint:lDrawOKShow(self, buf.iTaskId, false, buf.tShopCount, buf.tShopId);
    end
end

function LSceneSignIn:lOrderData(buf)
    local len = table.getn(buf.tTaskId);
    g_lglobal.tSignData['tTaskId'] = { };
    for i = 1, len do
        local len = table.getn(g_lglobal.tViewS);
        for j = 1, len do
            if (g_lglobal.tViewS[j].td == buf.tTaskId[i]) then
                if (g_lglobal.tViewS[j].type == 1) then
                    local day = g_lglobal.tViewS[j].day;
                    g_lglobal.tSignData['tTaskId'][day] = buf.tTaskId[i];
                    -- 0已签 1补签 2 可签 3不可签
                    if (buf.tStatus[i] == 1) then
                        if (buf.iDay > day) then
                            g_lglobal.tSignData['tTatus'][day] = RESIGN;
                        elseif (buf.iDay == day) then
                            g_lglobal.tSignData['tTatus'][day] = SIGN;
                            g_lglobal.tSignData['isSing'] = false;
                        elseif (buf.iDay < day) then
                            g_lglobal.tSignData['tTatus'][day] = NOTSIGN;
                        end
                    else
                        g_lglobal.tSignData['tTatus'][day] = SIGNOK;
                    end
                    break;
                elseif (g_lglobal.tViewS[j].type == 2) then
                    local index = 0;
                    if (g_lglobal.tViewS[j].day == 2) then
                        index = 8;
                    elseif (g_lglobal.tViewS[j].day == 3) then
                        index = 9;
                    elseif (g_lglobal.tViewS[j].day == 5) then
                        index = 10;
                    elseif (g_lglobal.tViewS[j].day == 7) then
                        index = 11;
                    end
                    if (index ~= 0) then
                        g_lglobal.tSignData['tTaskId'][index] = buf.tTaskId[i];
                        g_lglobal.tSignData['tTatus'][index] = buf.tStatus[i];
                        break;
                    end
                elseif (g_lglobal.tViewS[j].type == 3) then
                    g_lglobal.tSignData['tTaskId'][12] = buf.tTaskId[i];
                    g_lglobal.tSignData['tTatus'][12] = buf.tStatus[i];
                    g_lglobal.tSignData['iProgres'] = buf.tProgress[i];
                    g_lglobal.tSignData['iTotalProgres'] = g_lglobal.tViewS[j].day;
                    break;
                end
            end
        end
    end
    g_lglobal.tSignData['iDay'] = buf.iDay;
    g_lglobal.tSignData['isloadData'] = true;
    -- 刷新签到列表
    self:lWriteRefTime();
    self:lRefSignInList(true);
    self:lLoadUI();
    -- 兼容老号
    local pDNDAccount = g_lglobal:getAccount();
    local iPlayerId = pDNDAccount:getPlayer():getPlayerId();
    local keyTime = SYSSIGNTIME .. iPlayerId;
    local iSignTime = DNDUiHelper:getIntegerForKey(keyTime);
    if (g_lglobal.tSignData['isSing'] == true) then
        self:lWriteSignTime();
    end
end


function LSceneSignIn:lSendSignData(iTaskId, isResing)
    local pData = LNetSign.new();
    pData.iTaskId = iTaskId;
    pData.bIsResing = isResing;
    lSend(pData, self, false);
end

function LSceneSignIn:lSendBoxData(iTaskId, isShowOk)
    local pData = LNetSignComnitTask.new();
    pData.iTaskId = iTaskId;
    pData.iType = isShowOk;
    lSend(pData, self, false);
end

-- 记录签到的时间
function LSceneSignIn:lWriteSignTime()
    local pDNDAccount = g_lglobal:getAccount();
    local iPlayerId = pDNDAccount:getPlayer():getPlayerId();
    local keyTime = SYSSIGNTIME .. iPlayerId;
    local refTime = 0;
    local timeDispose = LLoginDispose.new();
    refTime = timeDispose:lCountRefTimes();
    DNDUiHelper:setIntegerForKey(keyTime, refTime);
end


function LSceneSignIn:lOnExit()

    g_lglobal:lSetIsLandHaveLayout(false);
    g_lglobal:lSetLayoutInListFrame(false);

    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    g_lglobal:lOnSceneExit(g_lglobal.SCENEID_SIGNIN);
    CC_SAFE_RELEASE(self.pUILayer);
    CC_SAFE_RELEASE(self.pPanelItem);
    self:removeNetEventListener(MAIN_TASK, TASK_SendSignTaskListOk);
    self:removeNetEventListener(MAIN_TASK, TASK_ShowRewardOk);
    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);
    CC_SAFE_RELEASE(self.pBox1);
    CC_SAFE_RELEASE(self.pBox2);
    CC_SAFE_RELEASE(self.pBox3);
    CC_SAFE_RELEASE(self.pBox4);
    CC_SAFE_RELEASE(self.pBox5);

    self.pUILayer = nil;
    self.pPanelItem = nil;
    self.pBox1 = nil;
    self.pBox2 = nil;
    self.pBox3 = nil;
    self.pBox4 = nil;
    self.pBox5 = nil;

    g_lglobal:removeGetPetNetEvent();

    if (self.iParamC == 1) then
        g_lglobal:lCallBackFrame();
    end

    -- 测试用的
    g_lglobal.pTestLayer = nil;

    -- 刷新签到红点
    local sene = CCDirector:sharedDirector():getRunningScene();
    local secenTag = sene:getTag();
    if (secenTag == g_lglobal.SCENEID_ISLAND) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_ISLAND), "DNDSceneIsLand");
        if (layer ~= nil) then
            layer:lRefSignDot();
        end
    end

end

-- 记入重置的时间
function LSceneSignIn:lWriteRefTime()
    -- 设置重置的时间
    local refTime = 0;
    local timeDispose = LLoginDispose.new();
    refTime = timeDispose:lCountRefTimes();
    g_lglobal.tSignData['iRefTime'] = refTime;
end

-- 更新引导位置
function LSceneSignIn:lupdateTeachVectorPos()
    if (self.m_teachVector == nil) then
        local m_teachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
        m_teachVector = clscast(m_teachVector, 'DNDSprite')
        m_teachVector:playRepeat()
        m_teachVector:setTag(9999)
        self.m_teachVector = m_teachVector
        self.pLayout:addNode(m_teachVector, 9999)
        self.m_teachVector:setScale(0.8)
        _.setVisible(self.m_teachVector, false)
    end

    if (self.iTeachStep == 0) then
        local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer")
        local lTeachCallBack = function()
            cclog("lTeachCallBack")
        end
        local pCallFunc = CCCallFunc:create(lTeachCallBack);
        local isShow = teachLayer:showTeachConversation(g_lglobal.DEF_NEWTEACH_GUIDE_TEACH_SIGNIN, self.iTeachStep, pCallFunc)
        if (isShow) then
            clscast(self, "CCNode"):addChild(teachLayer)
        end
        g_lglobal:setTeachOver(g_lglobal.DEF_NEWTEACH_GUIDE_TEACH_SIGNIN)
    elseif (self.iTeachStep == 1) then
        local pBtnOK = self.pUILayer:getWidgetByName('btnQiandao')
        if (pBtnOK ~= nil) then
            local p = pBtnOK:getWorldPosition()
            p = self.pLayout:convertToNodeSpace(p)
            self.m_teachVector:setPosition(p)
            _.setVisible(self.m_teachVector, true)
            self.iTeachStep = self.iTeachStep + 1
        end
    elseif (self.iTeachStep == 2) then
        _.setVisible(self.m_teachVector, false)
        self.iTeachStep = self.iTeachStep + 1
    elseif (self.iTeachStep == 3) then
        _.setVisible(self.m_teachVector, true)
        self.iTeachStep = self.iTeachStep + 1
    elseif (self.iTeachStep == 4) then
        g_lglobal:setTeachOver(g_lglobal.DEF_NEWTEACH_GUIDE_TEACH_SIGNIN)
    end
end

LSceneList[g_lglobal.SCENEID_SIGNIN] = LSceneSignIn;
-- endregion
