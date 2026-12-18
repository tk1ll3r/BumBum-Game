-- region *.lua
-- Date
-- 此文件由[BabeLua]插件自动生成
LSceneKingPvp = class("LSceneKingPvp", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_KINGPVP), "CCNode"):getChildByTag(g_lglobal.SCENEID_KINGPVP), "DNDScene");
end );

local m = LSceneKingPvp;

m.pUILayer = nil;
m.tPretendItems = { };
m.pMyTeamItemTmp = nil;
m.tMsgUuid = { };
m.pStartBtn = nil;
m.pOpenTime = nil;
-- 胜场红点
m.iRedDot1 = nil;
-- 连胜红点
m.iRedDot2 = nil;

-- 星星
m.tStar = { };

-- 标志
m.pImgTeamModeIcon = nil;

-- 时间
m.pTimePanlen = nil;

m.BOX_TYPE_WIN = 85;
m.BOX_TYPE_CONTINUE = 86;

m.isOpen = false;
m.bIsLoad = false;
m.iPageIndex = 0;
m.iTotalPage = 0;

m.pLoadingBarAL = nil;
m.pLoadingVarAL = nil;
m.iTotalVar = 0;
m.iMyCurrIntgral = -1;
m.iUpdateSchedule = 0;

m.iUpdateScheduleTime = 0;
m.iRefTime = 0;
m.iLeftTime = -1;
m.sStrTietle = "";

m.iLegendPoint = 0; -- 当前传奇胜点

m.iMaxLevel = 22;

-- 初始化函数
function LSceneKingPvp:lInit()
    cclog("Init LSceneKingPvp");
    self.iTeachStep = 0
    self:AddNetEventListener(MAIN_ROOM, ROOM_GetRoomListOk);
    self:AddNetEventListener(MAIN_QUALIFYING, QUALIFYING_GetMyTTRankInfo);
    self:AddNetEventListener(MAIN_QUALIFYING, QUALIFYING_GetTTCountryRankList);
    self:AddNetEventListener(CMD_MAIN_TASK, TASK_GetActivityListOk);
    self:AddNetEventListener(MAIN_QUALIFYING, QUALIFYING_SendGameDay);
    return true;
end

function LSceneKingPvp:lInitArea()
    local pIconPanlen = self.pUILayer:getWidgetByName('imgTeamModeIcon');
    local pIconFlag = _.getImageViewByName(_.getButtonByName(pIconPanlen, 'btnFlag'), 'Image_red');

    local strCode = CCUserDefault:sharedUserDefault():getStringForKey('DEF_AREA_CODE');
    if strCode == nil or strCode == '' then
        pIconFlag:setVisible(true);
    else
        pIconFlag:setVisible(false);
    end

    local onBtn = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            local pNode = LSceneAreaCode.new()
            pNode:lInit(pSend);
            local red = _.getImageViewByName(pSend, 'Image_red');
            red:setVisible(false);
        end
    end

    _.getButtonByName(pIconPanlen, 'btnFlag'):addTouchEventListener(onBtn);
end

function LSceneKingPvp:lPayCheck()
    local pRight = ActionManager:shareManager():getActionByName('UI_pvp_18tianti2_dating.json', 'check');
    pRight:play();
end


function LSceneKingPvp:lOnEnter()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_pvp_18tianti2_dating.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    cclog("LSceneKingPvp is loaded successfully");


    local msgCallback = function()
        local pretendCount = 0;
        local tTeamIds = g_lglobal:lGetGuildFightTeamIds();
        for i = 1, #tTeamIds do
            if tTeamIds[i] >= 0 then
                pretendCount = pretendCount + 1;
            end
        end

        if pretendCount <= 0 then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_GUILD_NOT_HERO_TIP"));
            return;
        end

        g_lglobal:lGotoScene(g_lglobal.SCENEID_PVP_LOADING2, nil);
    end

    local msgCallback2 = function()
        self:lRefRedDot();
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_INTOBATTLE, msgCallback));
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_REFKINGPVPREDDOT, msgCallback2));

    -- 调整按钮
    --    local onBtnChangeTeam = function(pSender, eventType)
    --        if (eventType == TOUCH_EVENT_ENDED) then
    --            if (self:needGuide()) then
    --                self:nextGuide()
    --            end
    --            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, nil);
    --            cclog("onBtnChangeTeam click!!!");
    --        end
    --    end
    --    local changeTeamBtn = self.pUILayer:getWidgetByName("btnTiaozheng");
    --    changeTeamBtn:addTouchEventListener(onBtnChangeTeam);

    self.pTimePanlen = _.getPanelByName(pLayout, 'Panel_Daojishi');
    self.pTimePanlen:setVisible(false);

    -- 返回按钮
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if (self:needGuide()) then
                self.iTeachSetp = 99
                self:nextGuide()
            end
            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil);
        end
    end
    local btnBack = self.pUILayer:getWidgetByName("btnBack");
    btnBack:addTouchEventListener(onBtnClose);

    -- 开战按钮
    local onBtnStartGame = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("onBtnStartGame click!!!");

            local iLimit = nil ~= g_lglobal.tSDKConfig.SDK_SHOW_DOWNLOAD and g_lglobal.tSDKConfig.SDK_SHOW_DOWNLOAD or 0;
            if iLimit > 0 then
                if g_lglobal.bIsCheckDown == nil or g_lglobal.bIsCheckDown == false then
                    if self.iMyCurrIntgral == -1 then return; end
                    if self:lShowTiTile(self.iMyCurrIntgral) == true then return; end
                end
            end

            self:nextGuide()
            -- 没有出战的英雄

            --            -- 是否自动使用英雄技能
            --            local isAutoUseHeroSkill = clscast(self.pUILayer:getWidgetByName("chbGouxuan"), 'CheckBox');
            --            g_lglobal.bIsAutoUseHeroSkill = isAutoUseHeroSkill:getSelectedState();

            if (g_lglobal.partyTable.partyNum > 0) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_PARTY"), 2);
                return;
            end

            if g_lglobal:getAccount():getPveProgress(1) > g_lglobal.tConfig.limitPretendLevel then
                g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, nil)
            else
                msgCallback();
            end

        end
    end
    self.pStartBtn = clscast(self.pUILayer:getWidgetByName("btnKaizhan"), "Button");
    self.pStartBtn:addTouchEventListener(onBtnStartGame);
    self.pStartBtn:setTouchEnabled(false);
    self.pStartBtn:setBright(false);

    -- 开战时间
    self.pOpenTime = clscast(self.pUILayer:getWidgetByName("fntOpenTime"), "LabelBMFont");

    local onBox = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            --            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD, nil);
        end
    end
    -- 排行榜
    local pWinBox = self.pUILayer:getWidgetByName('btnJiangli2');
    pWinBox:setTouchEnabled(true);
    pWinBox:setVisible(true);
    self.iRedDot1 = _.getImageViewByName(pWinBox, 'imgRed');
    self.iRedDot1:setVisible(false);

    -- 连胜按钮
    local pContinuousBox = self.pUILayer:getWidgetByName('btnJiangli1');
    pContinuousBox:setTag(2);
    self.pContinuousBox = pContinuousBox
    self.iRedDot2 = _.getImageViewByName(pContinuousBox, 'imgRed');
    self.iRedDot2:setVisible(false);

    -- 赛季宝箱
    local pseasonBox = self.pUILayer:getWidgetByName('btnJiangli0');
    pseasonBox:setTag(3);
    pseasonBox:setScale(0);
    pseasonBox:setTouchEnabled(false);
    pseasonBox:addTouchEventListener(self:lOnCqBtn());


    pWinBox:addTouchEventListener(self:lOnRank());
    pContinuousBox:addTouchEventListener(self:lOnBoxBtn());

    --    -- 排行榜按钮
    --    local onGotoRank = function(pSender, eventType)
    --        if (eventType == TOUCH_EVENT_ENDED) then
    --            local pGotoParams = DNDGotoSceneParams:create();
    --            pGotoParams:setTaskId(-2);
    --            pGotoParams:setBackSceneId(g_lglobal.SCENEID_KINGPVP);
    --            g_lglobal:lGotoScene(g_lglobal.SCENEID_RANKINGS, pGotoParams);
    --        end
    --    end
    --    local pBtnRank = self.pUILayer:getWidgetByName('btnTTRank');
    --    if nil ~= pBtnRank then
    --        pBtnRank:addTouchEventListener(onGotoRank);
    --    end

    -- 规则
    local onHelp = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setParamA(10);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_PKBOOSEXPLAIN, pGotoParams);
        end
    end
    local pHelp = self.pUILayer:getWidgetByName('btnHelp');
    pHelp:addTouchEventListener(onHelp);

    -- mode
    self.pImgTeamModeIcon = self.pUILayer:getWidgetByName('imgTeamModeIcon');
    self.pImgTeamModeIcon = clscast(self.pImgTeamModeIcon, 'ImageView');

    -- 请求房间列表
    local pGetRoomList = LNetGetRoomList.new();
    pGetRoomList.sCacheVer = g_lglobal.sKingPvpListVer;
    pGetRoomList.bListType = 2;
    -- 请求工会竞技场列表
    lSend(pGetRoomList, self, false);
    self.pLayout = pLayout
    if g_lglobal.tKingPvpListCache ~= nil then
        -- 初始化战队列表
        self:lInitTeamModeInfo();
    end

    -- 商店
    local onGoto = function(pSend, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setTaskId(2);
            pGotoParams:setBackSceneId(g_lglobal.SCENEID_KINGPVP);
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_SHOPNEW, pGotoParams);
        end
    end

    -- 勋章属性
    local onGotoXZ = function(pSend, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_PLAYERINFO_MEDAL, nil);
        end
    end

    local pXz = _.getButtonByName(pLayout, 'btnChakan');
    pXz:addTouchEventListener(onGotoXZ);
    pXz:setTouchEnabled(true);

    local pGoto = _.getButtonByName(pLayout, 'btnBuy');
    pGoto:addTouchEventListener(onGoto);
    pGoto:setTouchEnabled(true);

    -- 奖牌
    local pJp = _.getLabelAtlasByName(pLayout, 'nlbMedalVal');
    pJp:setStringValue(g_lglobal:getAccount():getBagGoodsNumByShopId(g_lglobal.tConstant.ITEM_ID_COIN));


    self:lAddMoney();
    self:lOnGetListData();


    local onBtnPull = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            local pListPanlen = self.pUILayer:getWidgetByName('Panel_CountryRank');
            local pListView = _.getListViewByName(pListPanlen, 'ListView_Country')
            if self.isOpen == false then
                local pDown = ActionManager:shareManager():getActionByName('UI_pvp_18tianti2_dating.json', 'open');
                pDown:play();
                self:lLoadRankData();
                self.isOpen = true;
                pListView:setVisible(true);

            else
                local pUp = ActionManager:shareManager():getActionByName('UI_pvp_18tianti2_dating.json', 'close');
                pUp:play();
                self.isOpen = false;
                pListView:setVisible(false);
            end
        end
    end

    -- 下拉按钮
    local pBtnPull = _.getButtonByName(pLayout, 'btn01');
    pBtnPull:setTouchEnabled(true);
    pBtnPull:addTouchEventListener(onBtnPull);


    -- 下拉列表
    local pListPanlen = self.pUILayer:getWidgetByName('Panel_CountryRank');
    local pListView = _.getListViewByName(pListPanlen, 'ListView_Country');
    local pTemplate = _.getPanelByName(pListPanlen, 'imgCountryWin');
    pTemplate:setVisible(false);
    local scroListView = function(pSend, iType)
        local item = clscast(pListView, 'ListView'):getInnerContainer();
        local iY = clscast(item, 'CCNode'):getPositionY();
        if (iY < 40) or self.bIsLoad == false then return; end
        self.bIsLoad = false;
        self:lGetRankData();
    end
    pListView:addEventListenerScrollView(scroListView);

    -- 图标
    local pIconPanlen = self.pUILayer:getWidgetByName('imgTeamModeIcon');
    local pIconTitle = _.getImageViewByName(pIconPanlen, 'imgSS_icon');
    pIconTitle:setVisible(false);

    self:lInitControl();
    self:lInitArea();

    self:lISHowPvp();
end

function LSceneKingPvp:lLoadRankData()
    if (self.iPageIndex == 0) then
        self:lGetRankData();
    end
end

function LSceneKingPvp:lGetRankData()
    if ((self.iPageIndex + 1) <= self.iTotalPage) or(self.iPageIndex == 0) then
        -- lSend();
        local pData = LNetKingPvpAreaRank.new();
        pData.iPageIndex = self.iPageIndex + 1;
        self.bIsLoad = false;
        lSend(pData, self, false);
    end
end

function LSceneKingPvp:lLoadList(tRankData)
    local pListPanlen = self.pUILayer:getWidgetByName('Panel_CountryRank');
    local pListView = _.getListViewByName(pListPanlen, 'ListView_Country');
    local pTemplate = _.getPanelByName(pListPanlen, 'imgCountryWin');
    pTemplate:setVisible(true);

    for k, v in pairs(tRankData.tRank) do
        local item = pTemplate:clone();
        item = clscast(item, 'CCNode');

        local ran = _.getLabelAtlasByName(item, 'nlbRank');
        local win = _.getLabelAtlasByName(item, 'nlbWins');
        local icon = _.getImageViewByName(item, 'imgFlag');

        ran:setStringValue(tRankData.tRank[k]);
        win:setStringValue(tRankData.tWin[k]);
        icon:loadTexture(UI_PATH_FLAG .. tRankData.tArea[k] .. '.png');
        pListView:pushBackCustomItem(item);
        self:lRefMyRankData(tRankData.tRank[k], tRankData.tWin[k], tRankData.tArea[k]);
    end
    pListView:refreshView();
    pTemplate:setVisible(false);

    self.bIsLoad = true;

end

-- 同步数据
function LSceneKingPvp:lRefMyRankData(rankNum, winNum, area)
    if (area == g_lglobal:lGetLoaclAreaCode()) then
        -- 地区信息
        local pPanelenInfo = self.pUILayer:getWidgetByName('imgMYCountry');
        -- 胜场
        local win = _.getLabelAtlasByName(pPanelenInfo, 'nlbWins');
        win:setStringValue(winNum);
        -- 排名
        local rank = _.getLabelAtlasByName(pPanelenInfo, 'nlbRank');
        rank:setStringValue(rankNum);
    end
end

function LSceneKingPvp:lOnGetListData()
    local pData = LNetKingPvp.new();
    lSend(pData, self, true);
end

function LSceneKingPvp:lOnRank()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end
        if self.iLeftTime == -1 then return; end
        LSceneRankKing:lGotoRevenge(self.iLeftTime, self.iLegendPoint);
    end
end

function LSceneKingPvp:lOnBoxBtn()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end
        if self.iLeftTime == -1 then return; end
        self:nextGuide()
        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setParamA(pSend:getTag());
        g_lglobal:lGotoScene(g_lglobal.SCENEID_KINGPVPBOX, pGotoParams);
    end
end

function LSceneKingPvp:lAddMoney()
    local pMoney = self.pUILayer:getWidgetByName('Panel_Huobi');
    if (pMoney ~= nil) then
        local node = DNDPlayerMoney:create();
        node:setMode(0);
        pMoney:addNode(clscast(node, 'CCNode'));
    end
end

function LSceneKingPvp:lOnExit()
    cclog("lOnExit LSceneKingPvp");
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end

    self:removeNetEventListener(MAIN_ROOM, ROOM_GetRoomListOk);
    self:removeNetEventListener(MAIN_QUALIFYING, QUALIFYING_GetMyTTRankInfo);
    self:removeNetEventListener(MAIN_QUALIFYING, QUALIFYING_GetTTCountryRankList);
    self:removeNetEventListener(CMD_MAIN_TASK, TASK_GetActivityListOk);
    self:removeNetEventListener(MAIN_QUALIFYING, QUALIFYING_SendGameDay);

    -- 停止刷新
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
    end

    if self.iUpdateScheduleTime > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateScheduleTime);
        self.iUpdateScheduleTime = 0;
    end

end


function LSceneKingPvp:lOnNetRecv(buf)
    cclog("lOnNetRecv LSceneKingPvp");

    if buf.iMainType == MAIN_ROOM then
        if buf.iSubType == ROOM_GetRoomListOk then
            -- 保存房间列表缓存版本
            g_lglobal.sKingPvpListVer = buf.sCacheVer;
            -- 缓存列表
            CC_SAFE_RELEASE(g_lglobal.tKingPvpListCache);
            g_lglobal.tKingPvpListCache = buf;
            clscast(g_lglobal.tKingPvpListCache, 'CCObject'):retain();

            -- 获取房间列表
            cclog("ROOM_GetRoomListOk");
            -- 初始化战队列表
            self:lInitTeamModeInfo();
        end
    elseif buf.iMainType == MAIN_QUALIFYING then
        if buf.iSubType == QUALIFYING_GetMyTTRankInfo then
            self.iMyCurrIntgral = buf.iIntegral;
            self:lDisposeIntegrel(buf);
            self:lRefPvpIcon(buf.iIntegral, false);
            self:lRefData(buf);
            self:lRefTime(buf.iDay);
            g_lglobal:lSetPvpWinDot(buf.iIntegral);
            self:lDisposeRot(buf.iIntegral);
            self:lCheckUp(buf);

            if (g_lglobal.tKingPvpTaskData == nil) then
                local pData = LNetGetActivityTaskList.new();
                pData.iType = 1;
                lSend(pData, self, true);
            end

            self.iLeftTime = buf.iDay;
            if self.iLeftTime < 0 then self.iLeftTime = 0 end
            self.iLegendPoint = buf.iLegendPoint;

            g_lglobal.iPvpLadderWinTimes = buf.iTodayWinTimes;

        elseif buf.iSubType == QUALIFYING_GetTTCountryRankList then
            self.iPageIndex = buf.iPageIndex;
            self.iTotalPage = buf.iTotalPage;

            if (buf.iTotalPage == 0) then
                self.iPageIndex = 0;
            end

            self:lLoadList(buf);
        end

    elseif buf.iMainType == CMD_MAIN_TASK then
        if buf.iSubType == TASK_GetActivityListOk then
            -- 缓存列表
            CC_SAFE_RELEASE(g_lglobal.tKingPvpTaskData);
            g_lglobal.tKingPvpTaskData = buf;
            clscast(g_lglobal.tKingPvpTaskData, 'CCObject'):retain();
            self:lRefTaskData();
            self:lRefRedDot();
        end
    end
end

function LSceneKingPvp:lInitTeamModeInfo()
    if g_lglobal.tKingPvpListCache == nil then
        return;
    end

    -- 排序
    self.tSortModeIdTmp = { };
    for i = 1, table.getn(g_lglobal.tKingPvpListCache.tModelId) do
        -- 房间Id
        local battleModeId = g_lglobal.tKingPvpListCache.tModelId[i];
        -- 房间信息(本地)
        local roomInfo = g_lglobal.lGetHallRoomInfoById(battleModeId);
        if roomInfo ~= nil then
            roomInfo.double_day = g_lglobal.tKingPvpListCache.tDoubleDay[i];
            roomInfo.double_time = g_lglobal.tKingPvpListCache.tDoubleTime[i];
            roomInfo.reward_item_id = g_lglobal.tKingPvpListCache.tRewardItemId[i];
            roomInfo.tree_times = g_lglobal.tKingPvpListCache.tTreetimes[i];
            roomInfo.open_day = g_lglobal.tKingPvpListCache.tOpenDay[i];
            roomInfo.open_time = g_lglobal.tKingPvpListCache.tOpenTime[i];

            g_lglobal.tConfig.sceneModel = roomInfo.battle_model;
            g_lglobal:getPlanConfig().sceneModel = roomInfo.battle_model;
            table.insert(self.tSortModeIdTmp, roomInfo);
        end
    end

    -- 没有房间列表返回
    if #self.tSortModeIdTmp < 1 then
        return;
    end

    local t = string.split(self.tSortModeIdTmp[1].open_time, ';');
    local strTime = '';
    for k, v in pairs(t) do
        if k > 1 then
            strTime = strTime .. ' ';
        end
        strTime = strTime .. v;
    end
    self.pOpenTime:setText(strTime);

    if self:lIsInOpenTime(self.tSortModeIdTmp[1].open_day, self.tSortModeIdTmp[1].open_time) then
        self.pStartBtn:setTouchEnabled(true);
        self.pStartBtn:setBright(true);
        self.iTeachStep = 1
    else
        self.pStartBtn:setTouchEnabled(false);
        self.pStartBtn:setBright(false);
        self.pStartBtn:setVisible(false);
        self.pTimePanlen:setVisible(true);
    end
end

-- 判断是否在时间段内
function LSceneKingPvp:lIsInOpenTime(dayStr, timeStr)
    local isOpen = false;
    -- 获取服务器时间
    local time = g_lglobal.iSysTime;
    -- 转换时间为秒
    local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
    -- 星期几(1-7 : 星期一至日)
    local weekDay = os.date("%w", time);
    if weekDay == "0" then
        weekDay = "7";
    end

    -- 先判断该星期是否开启
    local isOpenDay = false;
    local tWeek = string.split(dayStr, ',');
    for i = 1, table.getn(tWeek) do
        if weekDay == tWeek[i] then
            isOpenDay = true;
            break;
        end
    end

    -- 判断时间段(当天是开启的)
    if isOpenDay then
        local tTimes = LHintClass:countTime(timeStr);
        for i = 1, table.getn(tTimes) do
            if iNowDayTime >= tTimes[i].front and iNowDayTime <= tTimes[i].last then
                isOpen = true;
                break;
            end
        end
    end

    return isOpen;
end


function LSceneKingPvp:lInitControl()
    -- 地区信息
    local pPanelenInfo = self.pUILayer:getWidgetByName('imgMYCountry');
    pPanelenInfo:setVisible(false);

    -- 阶段
    local pIconPanlen = self.pUILayer:getWidgetByName('imgTeamModeIcon');
    pIconPanlen:setVisible(false);

    -- 服务器
    local pNode = self.pUILayer:getWidgetByName('imgRank');
    local ar = _.getLabelByName(pNode, 'Label_fwqame');
    ar:setText("(S" .. DNDUtil:getServerId() .. ")");


    -- 中间图标点击
    local imgIcon = self.pUILayer:getWidgetByName('imgTeamModeIcon')
    local onImgIconTouch = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED and self.myRankInfoCache ~= nil) then
            cclog("--------------imgTeamModeIcon Touch-----------------")
            local layer = DNDLayerPvpLadderRank:new()
            layer:lInit(self:lGetDayAndDay(self.myRankInfoCache.day), self.myRankInfoCache.win, self.myRankInfoCache.loser, self.myRankInfoCache.integral)
        end
    end
    _.setTouchEnabled(imgIcon, true)
    _.bindEvent(imgIcon, onImgIconTouch)

    local pLabelZl = _.getLabelByName(self.pLayout, 'Label_Zl');
    pLabelZl:setVisible(false);
end

-- 刷新数据
function LSceneKingPvp:lRefData(buf)

    -- 获胜场数
    local pWinNum = self.pUILayer:getWidgetByName('imgShengchang');
    pWinNum = _.getLabelAtlasByName(pWinNum, 'nlbWin');
    -- 排行
    local pMaxWinNum = self.pUILayer:getWidgetByName('imgRank');
    pMaxWinNum = _.getLabelAtlasByName(pMaxWinNum, 'nlbRank');
    -- 当前连胜
    local pContinueNum = self.pUILayer:getWidgetByName('imgLianshengNow');
    pContinueNum = _.getLabelAtlasByName(pContinueNum, 'nlbWin');
    -- 地区信息
    local pPanelenInfo = self.pUILayer:getWidgetByName('imgMYCountry');
    pPanelenInfo:setVisible(true);
    -- 图标
    local icon = _.getImageViewByName(pPanelenInfo, 'imgFlag');
    -- 胜场
    local win = _.getLabelAtlasByName(pPanelenInfo, 'nlbWins');
    win:setStringValue(buf.contryWinTimes);
    -- 排名
    local rank = _.getLabelAtlasByName(pPanelenInfo, 'nlbRank');
    rank:setStringValue(buf.countryRank);


    pWinNum:setStringValue(buf.iWinNum);
    pMaxWinNum:setStringValue(buf.iRank);
    pContinueNum:setStringValue(buf.iContiNueWin);
    icon:loadTexture(UI_PATH_FLAG .. g_lglobal:lGetLoaclAreaCode() .. '.png');
    win:setStringValue(buf.iCountryWinTimes);
    rank:setStringValue(buf.iCountryRank);

    -- pDay:setStringValue(buf.iDay);
    -- pRank:setStringValue(buf.iRank);

    self:lPayCheck();
end

function LSceneKingPvp:lDisposeRot(iMyIntegral)
    if (g_lglobal.tKingPvpTaskData == nil) then return; end;

    local modeLevel = g_lglobal.lGetKingPhasesLevel(iMyIntegral);

    for k, v in pairs(g_lglobal.tKingPvpTaskData.tIds) do
        local info = g_lglobal:getTaskInfoById(v);
        if (info.group == self.BOX_TYPE_CONTINUE) then
            if (info.finishNum <= modeLevel) then
                if (g_lglobal.tKingPvpTaskData.tStatus[k] ~= 3) then
                    g_lglobal.tKingPvpTaskData.tStatus[k] = 2;
                end
            end
        end
    end

    self:lRefRedDot();
end

-- 刷新红点
function LSceneKingPvp:lRefRedDot()
    if (g_lglobal.tKingPvpTaskData == nil) then return; end
    self.iRedDot2:setVisible(false);

    for k, v in pairs(g_lglobal.tKingPvpTaskData.tIds) do
        local info = g_lglobal:getTaskInfoById(v);
        if (g_lglobal.tKingPvpTaskData.tStatus[k] == 2) then
            self.iRedDot2:setVisible(true);
            break;
        end
    end

end

-- 更新显示战斗力
function LSceneKingPvp:lUpdateFightPower()
    local tTeamIds = g_lglobal:lGetGuildFightTeamIds();
    local fightPower = g_lglobal:lGetGuildPvpFightPower(tTeamIds);
    self.pFightPowerLabel:setStringValue(tostring(fightPower));
end

function LSceneKingPvp:needGuide()
    local result = false
    local oTeachStep = g_lglobal:getOptionsTeachStep()
    local nTeachStep = g_lglobal:getNewTeachStep()
    if (g_lglobal:getIsNewMustTeach() and(
        (oTeachStep == 2 and nTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_HIGH_LADDER) or
        (oTeachStep == 1 and nTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP))) or
        (oTeachStep == 2 and nTeachStep == DEF_NEWTEACH_LADDER_PRIZES) then
        result = true
    end

    return result
end

function LSceneKingPvp:nextGuide()
    if (self:needGuide() ~= true) then return end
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
    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP) then
        if (self.iTeachStep == 0) then
            local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer")
            local lTeachCallBack = function()
                cclog("lTeachCallBack")
            end
            local pCallFunc = CCCallFunc:create(lTeachCallBack);
            local isShow = teachLayer:showTeachConversation(g_lglobal.DEF_NEWTEACH_GUIDE_HIGH_LADDER, self.iTeachStep, pCallFunc)
            if (isShow) then
                clscast(self, "CCNode"):addChild(teachLayer)
            end
            g_lglobal:setTeachOver(g_lglobal.DEF_NEWTEACH_GUIDE_HIGH_LADDER)

            return
        elseif (self.iTeachStep == 1) then
            local p = self.pStartBtn:getWorldPosition()
            p = self.pLayout:convertToNodeSpace(p)
            self.m_teachVector:setPosition(p)
            _.setVisible(self.m_teachVector, true)
            self.iTeachStep = self.iTeachStep + 1
        end
    elseif (g_lglobal:getNewTeachStep() == DEF_NEWTEACH_LADDER_PRIZES) then
        if (self.iTeachStep == 0 or self.iTeachStep == 1) then
            local p = self.pContinuousBox:getWorldPosition()
            p = self.pLayout:convertToNodeSpace(p)
            self.m_teachVector:setPosition(p)
            _.setVisible(self.m_teachVector, true)
            self.iTeachStep = 2
        elseif (self.iTeachStep == 2) then
            _.setVisible(self.m_teachVector, false)
        end
    end

end

-- 刷新icon
function LSceneKingPvp:lRefPvpIcon(integral, isUp)

    if g_lglobal.iPvpLadderIntegral ~= -1 then
        local level1 = g_lglobal.lGetKingPhasesLevel(integral);
        local level2 = g_lglobal.lGetKingPhasesLevel(g_lglobal.iPvpLadderIntegral);
        if level1 == level2 and level2 == self.iMaxLevel then
            g_lglobal.iPvpLadderIntegral = integral;
        end
    end

    local that = self;

    local iNowIntgral = integral;

    local isDown = false;

    if g_lglobal.iPvpLadderIntegral ~= -1 and g_lglobal.iPvpLadderIntegral < integral then
        integral = g_lglobal.iPvpLadderIntegral;
    elseif g_lglobal.iPvpLadderIntegral > integral then
        local level1 = g_lglobal.lGetKingPhasesLevel(integral);
        local level2 = g_lglobal.lGetKingPhasesLevel(g_lglobal.iPvpLadderIntegral);
        if level1 ~= level2 then
            isDown = true;
        end
    end

    local pIconPanlen = self.pUILayer:getWidgetByName('imgTeamModeIcon');
    pIconPanlen:setVisible(true);

    local pIconFlag = _.getImageViewByName(_.getButtonByName(pIconPanlen, 'btnFlag'), 'imgFlag');
    local pIconTitle = _.getImageViewByName(pIconPanlen, 'imgSS_icon');
    local pNameFont = _.getLabelBMFontByName(pIconPanlen, 'fntLV_Name');
    local pLoadPanlen = _.getImageViewByName(pIconPanlen, 'imgJindu');

    local pLoadingBar = _.getLoadingBarByName(pLoadPanlen, 'barJindu');
    local pStarVar = _.getLabelAtlasByName(pLoadPanlen, 'nlb01');
    local pEndVar = _.getLabelAtlasByName(pLoadPanlen, 'nlb02');
    local pVarIcon = _.getImageViewByName(pLoadPanlen, 'Image_14');
    local pFull = _.getLabelBMFontByName(pLoadPanlen, 'fntFull');
    local pLabelZl = _.getLabelByName(self.pLayout, 'Label_Zl');
    pLabelZl:setVisible(false);

    local pBuff = self.pUILayer:getWidgetByName('imgBuff');

    if self.sStrTietle == "" then
        self.sStrTietle = pLabelZl:getStringValue();
    end

    local pPanName = _.getPanelByName(pBuff, 'Panel_naem');
    local pTitle = DNDPlayerTitle:create(g_lglobal:getAccount():getPlayer():getPlayerCurLevel(), 0, g_lglobal:getAccount():getPlayer():getMedalLevel(), g_lglobal:getAccount():getPlayer():getPlayerName());
    pPanName:addNode(clscast(pTitle, 'CCNode'));


    local level = g_lglobal.lGetKingPhasesLevel(integral);
    local currInfo = g_lglobal.lGetKingPhasesData(level);
    local nextInfo = g_lglobal.lGetKingPhasesData(level + 1);

    pIconFlag:loadTexture(UI_PATH_FLAG .. g_lglobal:lGetLoaclAreaCode() .. '.png');
    pIconTitle:setVisible(true);
    pIconTitle:setOpacity(0);
    pNameFont:setText(currInfo.name);

    local pZlData = g_lglobal.lGetPrizeData('pvp_avg_fighting');
    if pZlData then
        local tZlData = string.split(pZlData.param_val, ',');
        if tonumber(tZlData[level]) ~= nil and tonumber(tZlData[level]) > 0 then
            local strZl = string.format(self.sStrTietle, tZlData[level]);
            pLabelZl:setText(strZl);
            pLabelZl:setVisible(true);
        end
    end

    local effInfo = g_lglobal.lGetKingPvpDataByLevel(level);
    if effInfo then
        local effect = nil;
        if isDown == false then
            if isUp == false then
                effect = DNDUiHelper:createCCBEffect(effInfo.eff_normal);
            else
                local runAn = function()
                    local layer = DNDLayerPvpLadderRankUpgrade:new()
                    layer:lInit(iNowIntgral)
                end
                local pDelayTime = CCDelayTime:create(1);
                local pCallFunc = CCCallFunc:create(runAn);
                local arr = CCArray:create();
                arr:addObject(pDelayTime);
                arr:addObject(pCallFunc);
                local pSequence = CCSequence:create(arr);
                clscast(self, 'CCNode'):runAction(pSequence);
                effect = DNDUiHelper:createCCBEffect(effInfo.eff_up);
            end
        else
            if effInfo.eff_down == nil or effInfo.eff_down == '' then
                effect = DNDUiHelper:createCCBEffect(effInfo.eff_normal);
            else
                effect = DNDUiHelper:createCCBEffect(effInfo.eff_down);
            end
        end
        clscast(effect, 'CCNode'):setScale(0.7);
        pIconTitle:removeAllNodes();
        pIconTitle:addNode(clscast(effect, 'CCNode'));
    end

    if currInfo and nextInfo then
        local totalVar = currInfo.max_point;
        local currVar = integral;
        pEndVar:setStringValue(totalVar);
        pStarVar:setStringValue(currVar);

        local p = math.floor(currVar / totalVar * 100);
        if p < 1 then p = 1; end

        pLoadingBar:setPercent(p);

        self.pLoadingBarAL = pLoadingBar;
        self.pLoadingVarAL = pStarVar;
        self.iTotalVar = totalVar;
    else
        pStarVar:setStringValue(integral);
        pEndVar:setVisible(false);
        pLoadingBar:setPercent(100);
        pFull:setVisible(true);
    end

end

function LSceneKingPvp:lRefTime(time)
    if time < 0 then time = 0 end
    if time > 3600 then
        local str = self:lGetDayAndDay(time);
        local pTimePanlen = self.pUILayer:getWidgetByName('imgSeasonTime');
        local pTime = _.getLabelByName(pTimePanlen, 'Label_Time');
        pTime:setText(str);
    else
        local that = self;
        local pTimePanlen = self.pUILayer:getWidgetByName('imgSeasonTime');
        that.pTime = _.getLabelByName(pTimePanlen, 'Label_Time');
        that.iRefTime = time + 1;
        local runA = function()
            that.iRefTime = that.iRefTime - 1;
            if that.iRefTime < 0 then that.iRefTime = 0 end
            local m = math.floor(that.iRefTime / 60);
            local s = that.iRefTime % 60;
            local str = string.format("%02d:%02d", m, s);
            that.pTime:setText(str);
            if that.iRefTime <= 0 then
                if that.iUpdateScheduleTime > 0 then
                    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(that.iUpdateScheduleTime);
                    that.iUpdateScheduleTime = 0;
                end
                that.pTime:setColor(g_lglobal.tConstant.COLOR_RED);
            end
        end
        runA();
        self.iUpdateScheduleTime = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(runA, 1, false);
    end
end

-- 获取 时间范围
function LSceneKingPvp:lGetDayAndDay(day)
    --    local time = g_lglobal.iSysTime;
    --    local time1 =(day - 1) * 24 * 3600;
    --    local time2 =(g_lglobal.tConfig.pvp_continue_day - 1) * 24 * 3600;

    --    -- 去除时间的零头
    --    local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
    --    time = time - iNowDayTime;

    --    local endTime = time + time1;
    --    local start = endTime - time2;

    --    local d1 = os.date("%m", start);
    --    local d2 = os.date("%d", start);
    --    local d3 = os.date("%m", endTime);
    --    local d4 = os.date("%d", endTime);

    --    if d1 == nil or d2 == nil then return; end

    --    local str = string.format(g_lglobal:getClientText("E_TIME_MONTH_DAY"), d1, d2) .. "-" .. string.format(g_lglobal:getClientText("E_TIME_MONTH_DAY"), d3, d4);

    local str = "";
    local lastTiem = day;

    if lastTiem <= 3600 then
        str = g_lglobal:getClientText('E_END_SECOND');
    else
        local day = math.floor(lastTiem /(3600 * 24));
        local h = math.floor((lastTiem - day * 24 * 3600) / 3600);
        if day > 0 then
            str = string.format(g_lglobal:getClientText('E_EXCHANGE_ITEM_LIMIT_DAY'), day);
        end
        if h > 0 then
            str = str .. string.format(g_lglobal:getClientText('E_EXCHANGE_ITEM_LIMIT_HOUR'), h);
        end
    end

    return str;
end

-- 生成赛事任务
function LSceneKingPvp:lRefTaskData()
    if (g_lglobal.tKingPvpTaskData == nil) then return; end;

    local tId = { };
    local tIdOk = string.split(g_lglobal.tKingPvpTaskData.sTaskOk, ',');
    local modeLevel = g_lglobal.lGetKingPhasesLevel(g_lglobal:lGetPvpWinDot());

    for k, v in pairs(g_lglobal.tKingPvpTaskData.tIds) do
        local info = g_lglobal:getTaskInfoById(v);
        if (info.group == self.BOX_TYPE_CONTINUE) then
            table.insert(tId, info.id);
        end
    end

    local isHave = function(id, tData)
        for k, v in pairs(tData) do
            local n = tonumber(v);
            if n == nil then n = 0; end
            if n == id then
                return true;
            end
        end
        return false;
    end

    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == self.BOX_TYPE_CONTINUE) and data.showLevel ~= 99 then
                if isHave(data.id, tId) == false then
                    local state = 3;
                    table.insert(g_lglobal.tKingPvpTaskData.tIds, data.id);
                    table.insert(g_lglobal.tKingPvpTaskData.tStatus, state);
                    table.insert(g_lglobal.tKingPvpTaskData.tProgress, 0);
                    table.insert(g_lglobal.tKingPvpTaskData.tTime, "");
                    table.insert(g_lglobal.tKingPvpTaskData.tMapId, 0);
                end
            end
        end
    end

end

-- 升级
function LSceneKingPvp:lCheckUp(buf)
    self.myRankInfoCache = {
        win = buf.iWinNum,
        loser = buf.iTotalTimes - buf.iWinNum,
        integral = buf.iIntegral,
        day = buf.iDay
    }
    local fn = function()
        self:nextGuide()
    end
    -- 战阶升级提示(mw 16/3/1)
    if (g_lglobal.iPvpLadderIntegral ~= -1 and g_lglobal.iPvpLadderIntegral < buf.iIntegral) then
        local lvA = g_lglobal.lGetKingPhasesLevel(g_lglobal.iPvpLadderIntegral)
        local lvB = g_lglobal.lGetKingPhasesLevel(buf.iIntegral)

        if lvA == lvB and lvA == self.iMaxLevel then
            return;
        end

        local total = 0;
        if (buf.iIntegral > self.iTotalVar) then
            total = self.iTotalVar;
        else
            total = buf.iIntegral;
        end

        local effect = DNDUiHelper:createCCBEffect("ui_tianti_loading.ccbi");
        self.pLoadingBarAL:addNode(clscast(effect, 'CCNode'), 1, 88);
        local width = self.pLoadingBarAL:getSize().width;
        effect:setPositionX(self.pLoadingBarAL:getPercent() * 0.01 * width - width * 0.51);

        if (lvB > lvA) then
            self:lUpdataAnimaA(true, g_lglobal.iPvpLadderIntegral, total);
        else
            self:lUpdataAnimaA(false, g_lglobal.iPvpLadderIntegral, total);
        end
        --        _.scheduleOnce(self, fn, 2)
    else
        fn()
    end
    g_lglobal.iPvpLadderIntegral = buf.iIntegral
end


-- 升级动画 A
function LSceneKingPvp:lUpdataAnimaA(isUp, nowVar, endVar)
    local that = self;
    that.iUpAnBegin = nowVar;
    that.iUpAnEnd = endVar;
    that.isUpMode = isUp;

    local n =((endVar - nowVar) / 75);

    local run = function()
        that.iUpAnBegin = that.iUpAnBegin + n;
        local p = math.floor(that.iUpAnBegin / that.iTotalVar * 100);
        if p < 1 then p = 1; end
        that.pLoadingBarAL:setPercent(p);
        local node = that.pLoadingBarAL:getNodeByTag(88);
        if node then
            local width = that.pLoadingBarAL:getSize().width;
            node:setPositionX(that.pLoadingBarAL:getPercent() * 0.01 * width - width * 0.51);
        end

        local var = math.floor(that.iUpAnBegin);
        that.pLoadingVarAL:setStringValue(var);
        if (that.iUpAnBegin >= that.iUpAnEnd) then
            if that.iUpdateSchedule > 0 then
                CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(that.iUpdateSchedule);
                that.iUpdateSchedule = 0;
                that.pLoadingBarAL:removeAllNodes();
            end

            if that.isUpMode == true then
                that:lUpdataAnimaB();
            else
                that:lCheckNexGuide();
            end
        end
    end

    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(run, 0, false);
end

-- 升级动画 B
function LSceneKingPvp:lUpdataAnimaB()
    g_lglobal.iPvpLadderIntegral = self.iMyCurrIntgral;
    self:lRefPvpIcon(self.iMyCurrIntgral, true);
    self:lCheckNexGuide();
end

function LSceneKingPvp:lCheckNexGuide()
    local fn = function()
        self:nextGuide()
    end
    _.scheduleOnce(self, fn, 1)
end

function LSceneKingPvp:lDisposeIntegrel(buf)
    if buf.isReset == true then
        local node = LSceneResetTitle.new();
        node:lInit(buf.iIntegral, buf.iLastLegendPoint);
        g_lglobal.iPvpLadderIntegral = -1;
    end
end

function LSceneKingPvp:lOnCqBtn()
    return function(pSend, iType)
        -- if (iType ~= TOUCH_EVENT_ENDED) then
        --    return;
        -- end
        -- if self.iLeftTime == -1 then return; end
        -- local node = LSceneMyLegend.new();
        -- node:lInit();
    end
end

function LSceneKingPvp:lShowTiTile(iMyIntegral)

    if g_lglobal.lGetKingPhasesLevel(iMyIntegral) < 10 then
        return false;
    end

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

    local onClose = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            clscast(pUILayer, "CCNode"):removeFromParentAndCleanup(true);
        end
    end

    local onBtn = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setTaskId(-88);
            pGotoParams:setParamA(-88);
            pGotoParams:setParamB(-88);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, pGotoParams);
            pSend:setTouchEnabled(false);
        end
    end

    local pCloseBtn = _.getButtonByName(pLayout, 'btnX');
    pCloseBtn:addTouchEventListener(onClose);

    local pBtnOk = _.getButtonByName(pLayout, 'btnQue');
    pBtnOk:setName("btn");
    pBtnOk:addTouchEventListener(onBtn);

    local pLabel = _.getLabelByName(pLayout, 'txtMsgZi');
    pLabel:setText(g_lglobal:getClientText("E_GOJI_PVP"));

    return true;
end

function LSceneKingPvp:lISHowPvp()
    local isShow = g_lglobal.tSDKConfig.SDK_SHOWSPANPVP;
    if isShow == false then
        local btnf = _.getButtonByName(self.pLayout, 'btnFlag');
        btnf:setTouchEnabled(false);

        local btnDown = _.getButtonByName(self.pLayout, 'btn01');
        btnDown:setScale(0);
        btnDown:setTouchEnabled(false);

        local panlen1 = _.getPanelByName(self.pLayout, 'imgMYCountry');
        local panlen2 = _.getPanelByName(self.pLayout, 'Panel_CountryRank_up');
        local panlen3 = _.getPanelByName(self.pLayout, 'Panel_CountryRank');
        panlen1:setScale(0);
        panlen2:setScale(0);
        panlen3:setScale(0);
    end
end

LSceneList[g_lglobal.SCENEID_KINGPVP] = LSceneKingPvp;
-- endregion
