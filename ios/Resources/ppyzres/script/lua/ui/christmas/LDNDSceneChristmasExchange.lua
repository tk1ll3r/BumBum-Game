LDNDSceneChristmasExchange = class("LDNDSceneChristmasExchange", function()
    --return DNDScene:create(999);--层改为场景
    return clscast(clscast(DNDScene:scene(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASEXCHANGE), "CCNode"):getChildByTag(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASEXCHANGE), "DNDScene");
end );

local m = LDNDSceneChristmasExchange;
m.pUILayer = nil;
m.pPageViewReward = nil;
m.iGroup = 102;
m.iUpdateSchedule = 0;
m.iEndTime =0;
m.pLabelEndTime = nil;
m.RANKTYPE = 4;
m.tCanDraw = {}; --能够领取的奖励列表
m.iCurIndex = 0; --当前领取的奖励在tCanDraw中的索引
m.pBtnDraw = nil; --领取按钮
m.pLabelTip = nil; --可领通知
m.iBells = 0; --我的铃铛数
m.iScheduleCountDown = 0; --倒计时调用
m.iFirecrackerItemId = 20044; --春节炮仗物品ID
m.tMsgUuid = {};
m.uuId = 0; 
m.pImgDot = nil; --红点

function LDNDSceneChristmasExchange:lInit()
    --[[层改为场景
    local pLNode = clscast(self, "CCNode");
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    return false;
    --]]
    return true;
end
function LDNDSceneChristmasExchange:lOnExit()
    self:removeNetEventListener(MAIN_QUALIFYING, QUALIFYING_GetItemRankList);
    self:removeNetEventListener(CMD_MAIN_TASK, TASK_GetActivityListOk);
    self:removeNetEventListener(CMD_MAIN_TASK, TASK_CommitActivityTaskOk);
    if (self.iUpdateSchedule > 0) then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
    end
    if self.iScheduleCountDown > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iScheduleCountDown);
    end
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
end
function LDNDSceneChristmasExchange:lOnEnter()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Christmas03.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        self.pUILayer:addWidget(pLayout)
    else
        return;
    end

    local pNode = clscast(self,"CCNode");
    pNode:addChild(self.pUILayer);
    --显示钻石
    local pMoney = clscast(self.pUILayer:getWidgetByName("panelPlayerMoney"),"Layout");
    if (pMoney ~= nil) then
        local node = DNDPlayerMoney:create();
        --node:setMode(3);
        pMoney:addNode(clscast(node, 'CCNode'));
    end
    --返回按钮
    local pBtnBack = clscast(self.pUILayer:getWidgetByName("btnBack"),"Button");
    if (pBtnBack ~= nil) then
        pBtnBack:addTouchEventListener(self:lOnBtnBackClick());
    end
    --帮助按钮
    local pBtnHelp = clscast(self.pUILayer:getWidgetByName("btnHelp"),"Button");
    if (pBtnHelp ~= nil) then
        pBtnHelp:addTouchEventListener(self:lOnBtnHelpClick());
    end
    --红点
    self.pImgDot = clscast(self.pUILayer:getWidgetByName("imgRedDot"), "ImageView");
    if (self.pImgDot ~= nil) then
        self.pImgDot:setVisible(false);
    end
    --监听消息
    self:AddNetEventListener(MAIN_QUALIFYING, QUALIFYING_GetItemRankList);--排行榜返回监听
    self:AddNetEventListener(CMD_MAIN_TASK, TASK_GetActivityListOk);--获取任务列表返回监听
    self:AddNetEventListener(CMD_MAIN_TASK, TASK_CommitActivityTaskOk);--提交任务返回监听
    --先监听背包消息
    local runFirst = function()
        g_lglobal.pSysMessge:unsubscribe(self.uuId);
        self.uuId = 0;
        --我获得的铃铛数
        local bagInfo = g_lglobal:getAccount():getBagBaseInfo();
        if (bagInfo ~= nil) then
            local iLen = bagInfo.vItemId:size();
            for i = 1,iLen-1 do
                if (bagInfo.vItemId[i] == self.iFirecrackerItemId) then
                    self.iBells = bagInfo.vLastNum[i];
                    break;
                end
            end 
        end
        --获取数据
        self:lGetTaskData();
        self:lGetRankData();
    end
    self.uuId = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_ALLBAGDATA, runFirst);
    table.insert(self.tMsgUuid, self.uuId);
    g_lglobal:getAccount():getBagData();
end
--获取排行数据
function LDNDSceneChristmasExchange:lGetRankData()
    --如果没有缓存数据，则向服务器申请，如果有数据就不用申请直接更新UI
    if (g_lglobal.tChristmasBellRankData == nil) then
        local pData = LNetGetChristmasBellRankData.new();
        pData.iPageNo = 1;
        lSend(pData, self, true);
    elseif (g_lglobal.tChristmasBellRankData ~= nil and (math.floor(g_lglobal.tChristmasBellRankData.iWriteTime / 3600) < math.floor(g_lglobal.iSysTime / 3600))) then --每个整点刷新一次数据
        local pData = LNetGetChristmasBellRankData.new();
        pData.iPageNo = 1;
        lSend(pData, self, true);
    else
        self:lInitUI(g_lglobal.tChristmasBellRankData);
    end
end
--获取任务数据
function LDNDSceneChristmasExchange:lGetTaskData()
    --如果没有缓存数据，则向服务器申请，如果有数据就不用申请直接更新UI
    if (g_lglobal.tChristmasTaskCache == nil) then
        local pData = LNetGetActivityTaskList.new();
        pData.iType = 2;
        lSend(pData, self, true);
    else
        self:lInitPagesUI();
    end
end

function LDNDSceneChristmasExchange:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_QUALIFYING) then
        if (buf.iSubType == QUALIFYING_GetItemRankList and buf.iPageNo == 1) then
            if (g_lglobal.tChristmasBellRankData ~= nil) then
                CC_SAFE_RELEASE(clscast(g_lglobal.tChristmasBellRankData, 'CCObject'));
                g_lglobal.tChristmasBellRankData = nil;
            end
            g_lglobal.tChristmasBellRankData = buf;
            clscast(g_lglobal.tChristmasBellRankData, 'CCObject'):retain();
            self:lInitUI(buf);
        end
    elseif (buf.iMainType == CMD_MAIN_TASK) then
        if (buf.iSubType == TASK_GetActivityListOk and buf.iType == 2) then
            --先缓存数据再更新UI
            local temp = {};
            temp.tIds = buf.tIds;
            temp.tStatus = buf.tStatus;
            temp.tProgress = buf.tProgress;
            temp.tMapId = buf.tMapId;
            temp.tStarTime = buf.tStarTime;
            temp.tEndtime = buf.tEndtime;
            temp.tTime = buf.tTime;
            temp.tActivity = buf.tActivity;
            temp.tActivityTime = buf.tActivityTime;
            temp.iType = buf.iType;
            g_lglobal.tChristmasTaskCache = temp;
            self:lInitPagesUI();
        elseif (buf.iSubType == TASK_CommitActivityTaskOk) then
            --如果有未领完的奖励,重新把按钮状态设为可领
            if (self.iCurIndex < #self.tCanDraw) then
                self.pBtnDraw:setTouchEnabled(true);
            else
                self.pImgDot:setVisible(false);
                self.pLabelTips:setVisible(false);
                self.pBtnDraw:setTouchEnabled(false);
                DNDUiHelper:addColorGray(self.pBtnDraw:getVirtualRenderer());
            end
        end
    end
end

--初始化UI界面
function LDNDSceneChristmasExchange:lInitUI(buf)
    --我的排名
    local pLabelMyRank = clscast(self.pUILayer:getWidgetByName("nlbPaiming"),"LabelAtlas");
    local pLabelNoRank = clscast(self.pUILayer:getWidgetByName("Label_Paiming2"),"LabelBMFont");
    if (pLabelMyRank ~= nil and pLabelNoRank ~= nil) then
        if (buf.iMyRank == -1) then
            pLabelMyRank:setVisible(false);
            pLabelNoRank:setVisible(true);
        else
            pLabelMyRank:setVisible(true);
            pLabelMyRank:setStringValue(buf.iMyRank);
            pLabelNoRank:setVisible(false);
        end
    end
    local pLabelMyBell = clscast(self.pUILayer:getWidgetByName("Label_Lingdanshu"),"LabelAtlas");
    if (pLabelMyBell ~= nil) then
        pLabelMyBell:setStringValue(self.iBells);
    end
    --前三名玩家
    local playerNum = #buf.tPalyerId;
    for i = 1,3 do
        --奖励
        local pDNDAccount = g_lglobal:getAccount();
        local player = pDNDAccount:getPlayer();
        local job = player:getJobType();
        local pRankReward = g_lglobal:getRankAwardInfo(i, self.RANKTYPE);
        local pRewardGoods = {};
        iLen = g_lglobal:getBoxInfoNum();
        for i = 0, iLen - 1 do
            local boxInfo = g_lglobal:getBoxInfo(i);
            if (boxInfo ~= nil) then
                if (boxInfo.iBoxId == pRankReward.iBoxId) then
                    local goods = g_lglobal:getOriginalGoodsById(boxInfo.iItemId);
                    if (goods ~= nil and (goods.role == 0 or goods.role == job)) then
                        table.insert(pRewardGoods, boxInfo);
                    end
                end
            end
        end
        if (#pRewardGoods >= 3) then --**(#pRewardGoods == 3)
            --奖励物品1
            local pGiftPacks = clscast(self.pUILayer:getWidgetByName( string.format("imgJiangliA%d",i) ),"ImageView");
            local pLabel1 = clscast(self.pUILayer:getWidgetByName( string.format("nlbShuliangA%d",i) ),"LabelAtlas");
            if (pGiftPacks ~= nil and pLabel1 ~= nil) then
                local goods1 = clscast(DNDGoods:create(pRewardGoods[2].iItemId,true),"CCNode");
                if (goods1 ~= nil) then
                    goods1:setScale(0.9);
                    pGiftPacks:addNode(goods1);
                    pLabel1:setStringValue(pRewardGoods[2].iCount);
                end
            end
            --奖励宝宝
            local pImgPet = clscast(self.pUILayer:getWidgetByName( string.format("imgPet%d",i) ),"ImageView");
            if (pImgPet ~= nil) then
                local pPet = LDNDPet:lCreate(pRewardGoods[1].iItemId,1);
                if (pPet ~= nil) then
                    local node = clscast(pPet, "CCNode");
                    node:setScale(1.2);
                    pImgPet:addNode(node);
                    pImgPet:setOpacity(0)
                    pImgPet:setPositionY(-20)
                end
            end
            --宝宝星级
            local petInfo = g_lglobal:getOriginalGoodsById(pRewardGoods[1].iItemId);
            local starLevel = 1;
            if (petInfo ~= nil) then
                starLevel = petInfo.quality + petInfo.level;
                if (starLevel > 3) then
                    starLevel = 3;
                end
            end
            local strNot = 'Panel_NO' .. i;
            local nodeNot = self.pUILayer:getWidgetByName(strNot);
            for j = 1, starLevel do
                local pImgStar = _.getImageViewByName(nodeNot, ("ImagePetStar2"..j));
                if (pImgStar ~= nil) then
                    pImgStar:setVisible(true);
                end
            end
            
            --奖励物品2
            local pGold = clscast(self.pUILayer:getWidgetByName( string.format("imgJiangliB%d",i) ),"ImageView");
            local pLabel2 = clscast(self.pUILayer:getWidgetByName( string.format("nlbShuliangB%d",i) ),"LabelAtlas");
            if (pGold ~= nil and pLabel2 ~= nil) then
                local goods2 = clscast(DNDGoods:create(pRewardGoods[3].iItemId,true),"CCNode");
                if (goods2 ~= nil) then
                    goods2:setScale(0.9);
                    pGold:addNode(goods2);
                    pLabel2:setStringValue(pRewardGoods[3].iCount);
                end
            end
        end
        --铃铛数量
        local pLabelBells = clscast(self.pUILayer:getWidgetByName( string.format("Label_LDshuliang%d",i) ),"Label");
        if (pLabelBells ~= nil) then
            if (playerNum >= i) then
                pLabelBells:setText(buf.tScore[i]);
            else
                pLabelBells:setText("");
            end
        end
        --玩家名字
        local pLabelName = clscast(self.pUILayer:getWidgetByName( string.format("Label_Name%d",i) ),"Label");
        if (pLabelName ~= nil) then
            if (playerNum >= i) then
                pLabelName:setText(buf.tNames[i]);
            else
                pLabelName:setText(g_lglobal:getClientText("E_FRIENDINFO_NEW_NOTITLE"));
            end
        end
    end
end

function LDNDSceneChristmasExchange:lInitPagesUI()
    --活动剩余时间
    local iSeverTime =g_lglobal.iSysTime;
    local remainTime = 0;
    if ( #g_lglobal.tChristmasTaskCache.tActivityTime > 0) then
        remainTime = self:lGetEndTime(g_lglobal.tChristmasTaskCache.tActivityTime[self.iGroup]) - iSeverTime
    end
    self.pLabelEndTime = clscast(self.pUILayer:getWidgetByName("txt_time"),"LabelBMFont");
    if (self.pLabelEndTime ~= nil) then
        if (remainTime <=0) then
            self.pLabelEndTime:setText("00:00:00");
        elseif(remainTime >86400) then --大于一天，“xx天xx小时”格式
            local  str1 = string.format("%d",math.floor(remainTime/86400))..g_lglobal:getClientText("E_TXTTPL_3")..string.format("%d",math.floor((remainTime%86400)/3600))..g_lglobal:getClientText("E_TXTTPL_4");
            self.pLabelEndTime:setText(str1);
        elseif(remainTime > 0 and remainTime <= 86400) then --小于一天，“xx:xx:xx”格式
            local countFunc = function ()
                if (self.pLabelEndTime == nil) then
                    return;
                end
                if (remainTime <= 0) then
                    self.pLabelEndTime:setText("00:00:00");
                else
                    local hour = math.floor(remainTime/3600);
                    local minute = math.floor((remainTime%3600)/60);
                    local second = remainTime%60;
                    local str2 = hour..":"..minute..":"..second;
                    self.pLabelEndTime:setText(str2);
                    remainTime = remainTime -1;
                end
            end
            --要在合适的时候调用CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iScheduleCountDown);
            self.iScheduleCountDown = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(countFunc, 1, false);
        end
    end
    --获取所有的奖励物品（以任务达成的形式）
    local tData = {};
    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == self.iGroup and data.showLevel ~= 99 and data.finishNum ~= 99999999) then
                table.insert(tData, data);
            end
        end
    end
    local pPanelItemTemp = clscast(self.pUILayer:getWidgetByName("Panel_LDjiangliWuPing"),"Layout");
    if (pPanelItemTemp ~= nil) then
        pPanelItemTemp:setVisible(false);
    end
    local pPanelPageTemp = clscast(self.pUILayer:getWidgetByName("PanelPage"),"Layout");
    local positionY = 0;
    if (pPanelPageTemp ~= nil) then
        pPanelPageTemp:removeAllChildrenWithCleanup(true);
        positionY = pPanelPageTemp:getPositionY();
    end
    self.pPageViewReward = clscast(self.pUILayer:getWidgetByName("PagetViewReward"),"PageView");
    if (self.pPageViewReward ~= nil) then
        self.pPageViewReward:addEventListenerPageView(self:onPageViewRewardTouch());
    end
    local iDataLen = #tData;
    local iCurNumber = 0;
    local pItem = nil;
    local pPanelPage = nil;
    for i = 1, iDataLen do
        if (iCurNumber == 0 and pPanelPageTemp ~= nil) then
            pPanelPage = pPanelPageTemp:clone();
        end
        if (pPanelItemTemp ~= nil) then
            pItem = pPanelItemTemp:clone();
            pItem:setVisible(true);
            --铃铛数量
            local pLabelBellNum = clscast(UIHelper:seekWidgetByName(pItem, "Label_LDshuliang"), "Label");
            if (pLabelBellNum ~= nil) then
                pLabelBellNum:setText(tData[i].finishNum);
            end
            --奖励物品的图标
            local pImgIcon = _.getImageViewByName(_.getImageViewByName(pItem, 'imgJiangli'), 'imgKuang');
            if (pImgIcon ~= nil) then
                local pIcon = clscast(DNDGoods:create(tData[i].shopItemId1, false), 'CCNode');
                if (pIcon ~= nil) then
                    pImgIcon:addNode(pIcon);
                end
            end
            --奖励物品的数量
            local pLabelRewardNum = clscast(UIHelper:seekWidgetByName(pItem, "nlbShuliang"), "LabelAtlas");
            if (pLabelRewardNum ~= nil) then
                pLabelRewardNum:setStringValue(tData[i].shopItemNum1);
            end
            pItem:setPositionX(103 * iCurNumber);
            pItem:setPositionY(positionY + 60);
            pPanelPage:addChild(pItem);
            --判断物品领取状态
            local pImgDontReach = clscast(UIHelper:seekWidgetByName(pItem, "imgDrawState1"), "ImageView");
            local pImgCanDraw = clscast(UIHelper:seekWidgetByName(pItem, "imgDrawState2"), "ImageView");
            local pImgAlreadyDraw = clscast(UIHelper:seekWidgetByName(pItem, "imgDrawState3"), "ImageView");
            local state = self:lCheckState(tData[i].id);
            if (pImgDontReach ~= nil and pImgCanDraw ~= nil and pImgAlreadyDraw ~= nil) then
                pImgDontReach:setVisible(true);
                pImgDontReach:setScale(0);
                pImgCanDraw:setVisible(true);
                pImgCanDraw:setScale(0);
                pImgAlreadyDraw:setVisible(true);
                pImgAlreadyDraw:setScale(0);
                pItem:setTag(tData[i].id);
                if (state == 1) then --未达成
                    pImgDontReach:setScale(1);
                elseif (state == 2) then --已达成，未领取
                    pImgCanDraw:setScale(1);
                    table.insert(self.tCanDraw, pItem);
                elseif (state == 3) then --已达成，已领取
                    pImgAlreadyDraw:setScale(1);
                end
            end
 
        end
        iCurNumber = iCurNumber + 1;
        --每一页放6个
        if (iCurNumber >= 6 or i == iDataLen) then
            iCurNumber = 0;
            self.pPageViewReward:addPage(clscast(pPanelPage,"Layout"));
        end
    end
    --左右翻页按钮
    local pBtnLeft = clscast(self.pUILayer:getWidgetByName("btnZuoan"),"Button");
    if (pBtnLeft ~= nil) then
        pBtnLeft:addTouchEventListener(self:onBtnLeftClick());
        --初始状态向左按钮不可点
        pBtnLeft:setBright(false);
        pBtnLeft:setTouchEnabled(false); 
    end
    local pBtnRight = clscast(self.pUILayer:getWidgetByName("btnYouan"),"Button");
    if (pBtnRight ~= nil) then
        pBtnRight:addTouchEventListener(self:onBtnRightClick());
        --初始状态，如果总页数小于等于1，向右的按钮不可点
        if (self.pPageViewReward:getPages():count() <= 1) then
            pBtnRight:setBright(false);
            pBtnRight:setTouchEnabled(false);
        end
    end
    --领取按钮
    self.pBtnDraw = clscast(self.pUILayer:getWidgetByName("btnDrawAllReward"),"Button");
    self.pLabelTips = clscast(self.pUILayer:getWidgetByName("labeHaveRewardDraw"),"Label");
    if (self.pBtnDraw ~= nil and self.pLabelTips ~= nil) then
        self.pBtnDraw:addTouchEventListener(self:lOnBtnDrawClick());
        if (#self.tCanDraw > 0) then
            self.pBtnDraw:setTouchEnabled(true);
            self.pImgDot:setVisible(true);
        else
            self.pLabelTips:setVisible(false);
            self.pBtnDraw:setTouchEnabled(false);
            DNDUiHelper:addColorGray(self.pBtnDraw:getVirtualRenderer());
        end
    end
end
--判断奖品状态
function LDNDSceneChristmasExchange:lCheckState(id)
    if (g_lglobal.tChristmasTaskCache == nil) then return 1; end
    local ids = g_lglobal.tChristmasTaskCache.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            if (g_lglobal:getTaskInfoById(v).finishNum <= self.iBells and g_lglobal.tChristmasTaskCache.tStatus[k] == 1) then
                return 2; --如果任务的finishNum小于玩家当前铃铛数，且状态为未完成，返回状态2（可领取）
            else
                return g_lglobal.tChristmasTaskCache.tStatus[k];
            end
        end
    end
    return 3;
end
--领取按钮点击回调
function LDNDSceneChristmasExchange:lOnBtnDrawClick()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        --改变按钮状态
        self.pBtnDraw:setTouchEnabled(false);
        --发送领取协议
        self.iCurIndex = self.iCurIndex + 1;
        self:lSendGetReward(self.tCanDraw[self.iCurIndex]:getTag());
    end
end
--发送领取协议
function LDNDSceneChristmasExchange:lSendGetReward(id)
    --修改可领标签
    local pItem = self.tCanDraw[self.iCurIndex];
    local pImgCanDraw = clscast(UIHelper:seekWidgetByName(pItem, "imgDrawState2"), "ImageView");
    local pImgAlreadyDraw = clscast(UIHelper:seekWidgetByName(pItem, "imgDrawState3"), "ImageView");
    if (pImgCanDraw ~= nil and pImgAlreadyDraw ~= nil) then
        pImgCanDraw:setScale(0);
        pImgAlreadyDraw:setScale(1);
    end
    --发送协议
    local pData = LNetCommitActivityTask.new();
    pData.iTaskId = id;
    pData.isShow = 3;
    lSend(pData, self, false);
    self:lSetTaskState(id);
    --领奖弹窗
    local pLayer = LLayerSignInDraw.new();
    pLayer:lDrawOKShowByTaskId(self, id);
end
--设置任务状态 
function LDNDSceneChristmasExchange:lSetTaskState(id)
    local ids = g_lglobal.tChristmasTaskCache.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            g_lglobal.tChristmasTaskCache.tStatus[k] = 3;
            break;
        end
    end
end
--翻页容器翻页回调
function LDNDSceneChristmasExchange:onPageViewRewardTouch()
    return function (pSend, iType)
        if (iType ~= PAGEVIEW_EVENT_TURNING) then return; end
        local pPageView = clscast(pSend,"PageView");
        local iPagesNum = self.pPageViewReward:getPages():count();
        local iCurPage = pPageView:getCurPageIndex();
        local pBtnLeft = clscast(self.pUILayer:getWidgetByName("btnZuoan"),"Button");
        if (pBtnLeft ~= nil) then
            if (iCurPage > 0) then
                pBtnLeft:setBright(true);
                pBtnLeft:setTouchEnabled(true); 
            else
                pBtnLeft:setBright(false);
                pBtnLeft:setTouchEnabled(false); 
            end
        end
        local pBtnRight = clscast(self.pUILayer:getWidgetByName("btnYouan"),"Button");
        if (pBtnRight ~= nil) then
            if (iCurPage < iPagesNum - 1) then
                pBtnRight:setBright(true);
                pBtnRight:setTouchEnabled(true);
            else
                pBtnRight:setBright(false);
                pBtnRight:setTouchEnabled(false);
            end
        end
    end
end
--向左翻页回调
function LDNDSceneChristmasExchange:onBtnLeftClick()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self.pPageViewReward:scrollToPage(self.pPageViewReward:getCurPageIndex() -1);
    end
end
--向右翻页回调
function LDNDSceneChristmasExchange:onBtnRightClick()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self.pPageViewReward:scrollToPage(self.pPageViewReward:getCurPageIndex() +1);
    end
end
--返回按钮回调
function LDNDSceneChristmasExchange:lOnBtnBackClick()
    return function(pSened, iType)
        if (iType == TOUCH_EVENT_ENDED) then 
            if self.iScheduleCountDown > 0 then
                CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iScheduleCountDown);
            end
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASENTRANCE, nil, true);
        end
    end
end
--帮助按钮回调
function LDNDSceneChristmasExchange:lOnBtnHelpClick()
    return function(pSened, iType)
        if (iType == TOUCH_EVENT_ENDED) then 
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMAS_RANK, nil);
        end
    end
end
--将逗号隔开的字符串转化为数字,获取活动结束时间
function LDNDSceneChristmasExchange:lGetEndTime(strTime)
    local t = string.split(strTime,',');
    return tonumber(t[2])
end

LSceneList[g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASEXCHANGE] = LDNDSceneChristmasExchange;