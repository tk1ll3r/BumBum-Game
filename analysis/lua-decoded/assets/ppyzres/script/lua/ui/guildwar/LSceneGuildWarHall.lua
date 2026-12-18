-- region *.lua
-- Date
-- 此文件由[BabeLua]插件自动生成
LSceneGuildWarHall = class("LSceneGuildWarHall", function()
    return  clscast(clscast(DNDScene:scene(g_lglobal.tSceneId.SCENEID_LUA_GUILDWAR_HALL), "CCNode"):getChildByTag(g_lglobal.tSceneId.SCENEID_LUA_GUILDWAR_HALL), "DNDScene");
end );

local m = LSceneGuildWarHall;

m.pUILayer = nil;
m.pCountDownFnt = nil; --倒计时
m.pApplyTimeFnt = nil; --报名截止时间
m.iUpdateSchedule = 0;
m.iApplySchedule = 0;
m.pStarBtn = nil; --开始按钮
m.pApplyBtn = nil; --报名按钮

m.tMsgUuid = { }; -- 事件监听

m.iCountDown = 0;
m.iApplyTime = 0;

m.tLevelList = {}; --难度列表
m.iCurSelectLevel = 1; --当前选中难度

m.vLevelColor = {{52,255,22},    --绿色
                {47,162,255},   --蓝色
                {255,158,0},    --黄色
                {255,75,250},   --紫色
                {255,25,25}     --红
               };               --难度颜色

m.pPanelOpen = nil;
m.pPanelClose = nil;
m.bLevelPanelIsOpen = false;

-- 秘境最高难度
m.MAX_DIFFICULT_LEVEL = 5

-- 初始化函数
function LSceneGuildWarHall:lInit()
    self:AddNetEventListener(MAIN_ROOM, ROOM_GetRoomListOk);
    return true;
end

function LSceneGuildWarHall:lOnNetRecv(buf)
    cclog("lOnNetRecv LSceneGuildWarHall");

    if buf.iMainType == MAIN_ROOM then
        if buf.iSubType == ROOM_GetRoomListOk then
--            -- 保存房间列表缓存版本
--            g_lglobal.sGuildWarListVer = buf.sCacheVer;
            -- 缓存列表
            CC_SAFE_RELEASE(clscast(g_lglobal.tGuildWarListCache, 'CCObject'));
            g_lglobal.tGuildWarListCache = buf;
            clscast(g_lglobal.tGuildWarListCache, 'CCObject'):retain();

--            -- 获取房间列表;
--            cclog("ROOM_GetRoomListOk");
            -- 初始化战队列表
            self:lInitRoomInfo(buf);
        end
    end
end


function LSceneGuildWarHall:lOnEnter()
    -- 战报红点
    g_lglobal.pMyGuildInfo:lSetGuildZBRedDot(false);

    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_GongHuiZhan_1dating.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
 
     ----------------按钮回调------------------
    -- 返回按钮
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD, nil);
        end
    end
    --奖金池
    local onBtnCoinPool = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local coinPoolLayer = LDNDLayerCoinPool.new();
            pLNode:addChild(clscast(coinPoolLayer, 'CCNode'), 9999);

        end
    end

    --进入地图
    local onEnterClick = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_GULIDGVE, nil);
        end
    end

    --进入战绩
    local onBtnZhanJi = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_GUILDWAR_RANKLOG, nil);
        end
    end

    --进入奖励
    local onBtnJiangLi = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local pLayer = LDNDLayerGuildBattleScoreReward.new();
            pLayer.iMyScore = 0;
            clscast(self, "CCNode"):addChild(clscast(pLayer, "CCNode"), 9999);
        end
    end


    --会长报名
    local onBtnApply = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local pSendData = LNetStartGuildMatch.new();
            pSendData.bDifficulty = self.iCurSelectLevel;
            g_lglobal.pMyGuildInfo.bGuildWardApplyLevel = pSendData.bDifficulty;
            lSend(pSendData, self, false);

            --报名panel（会长、副会长）
            local baomingPanel = clscast(self.pUILayer:getWidgetByName("Panel_Baoming"), "Layout");
            --会员倒计时界面
            local daojishiPanel = clscast(self.pUILayer:getWidgetByName("Panel_Daojishi"), "Layout");

            daojishiPanel:setScale(1);
            baomingPanel:setScale(0);

            self:lUpdateApplyLevel();

        end
    end

    --难度选择
    local onDiffChangeClick = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self:lOpanOrClosePanel(true);
        end
    end
    --关闭
    local onDiffCloseClick = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self:lOpanOrClosePanel(false);
        end
    end


    --------------UI初始化--------------
    -- 关闭按钮
    local btnBack = self.pUILayer:getWidgetByName("btnClose");
    btnBack:addTouchEventListener(onBtnClose);

    --公会奖池
    local btnCoinPool = clscast(self.pUILayer:getWidgetByName("btnJiangchi"), 'Button');
    btnCoinPool:addTouchEventListener(onBtnCoinPool);
    btnCoinPool:setVisible(false);
    btnCoinPool:setTouchEnabled(false);

    --战绩
    local btnZhanJi = clscast(self.pUILayer:getWidgetByName("btnZhanJi"), 'Button');
    btnZhanJi:addTouchEventListener(onBtnZhanJi);

    --奖励
    local btnJiangLi = clscast(self.pUILayer:getWidgetByName("btnJiangli"), 'Button');
    btnJiangLi:addTouchEventListener(onBtnJiangLi);
    --奖励红点
    if g_lglobal.pMyGuildInfo ~= nil then
        if g_lglobal.pMyGuildInfo:lGetGuildWarRewardRedDot() == true then
            local redDotImg = _.getImageViewByName(btnJiangLi, "imgRed");
            redDotImg:setVisible(true);
        end
    end

    --刷新红点
    local callBack = function ()
        local redDotImg = _.getImageViewByName(btnJiangLi, "imgRed");
        redDotImg:setVisible(false);
    end
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_REFGOULIDJFAWARD, callBack));

    --会长报名
    self.pApplyBtn = clscast(self.pUILayer:getWidgetByName("btnJoin"), 'Button');
    self.pApplyBtn:addTouchEventListener(onBtnApply);

    --倒计时
    self.pCountDownFnt = self.pUILayer:getWidgetByName("fntStartCountDown");
    self.pCountDownFnt:setVisible(false);
    --报名截止时间
    self.pApplyTimeFnt = self.pUILayer:getWidgetByName("fntApplyCountDown");
    self.pApplyTimeFnt:setVisible(false);
    --开始按钮 
    self.pStarBtn = clscast(self.pUILayer:getWidgetByName("btnGo"), 'Button');
    self.pStarBtn:setVisible(false);
    self.pStarBtn:setTouchEnabled(false);
    self.pStarBtn:addTouchEventListener(onEnterClick);

    --选择难度
    self.pDiffChange = clscast(self.pUILayer:getWidgetByName("btnChange"), 'Button');
    self.pDiffChange:addTouchEventListener(onDiffChangeClick);
    --关闭面板
    self.pDiffClose = clscast(self.pUILayer:getWidgetByName("btnUp"), 'Button');
    self.pDiffClose:addTouchEventListener(onDiffCloseClick);


    -- 规则
    local onHelp = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setParamA(12);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_PKBOOSEXPLAIN, pGotoParams);
        end
    end
    local pHelp = clscast(self.pUILayer:getWidgetByName('btnHelp'), 'Button');
    pHelp:addTouchEventListener(onHelp);

    --报名panel（会长、副会长）
    local baomingPanel = clscast(self.pUILayer:getWidgetByName("Panel_Baoming"), "Layout");
    baomingPanel:setScale(0);
    baomingPanel:setVisible(true);
    --会员倒计时界面
    local daojishiPanel = clscast(self.pUILayer:getWidgetByName("Panel_Daojishi"), "Layout");
    daojishiPanel:setScale(0);
    daojishiPanel:setVisible(true);

    -- 请求房间列表
    local pGetRoomList = LNetGetRoomList.new();
    pGetRoomList.sCacheVer = 0;--g_lglobal.sGuildListVer;
    pGetRoomList.bListType = 6;
    -- 请求工会竞技场列表
    lSend(pGetRoomList, self, false);

    --test 积分池
--    local coinPoolLayer = LDNDLayerCoinPool.new();
--     pLNode:addChild(clscast(coinPoolLayer, 'CCNode'), 9999);

    local curLevel = 0;
    if g_lglobal.pMyGuildInfo ~= nil then
        curLevel = g_lglobal.pMyGuildInfo.bGuildWarCurLevel;

        if curLevel > 5 then
            curLevel = 5;
        end
    end

    self.pPanelOpen = ActionManager:shareManager():getActionByName('UI_GongHuiZhan_1dating.json', 'panelDown');
    self.pPanelClose = ActionManager:shareManager():getActionByName('UI_GongHuiZhan_1dating.json', 'panelUp');
    
    self:lInitLevel(curLevel);

    self:lOpanOrClosePanel(false);

    self:lAddEffect();
end


--打开关闭难度面板
function LSceneGuildWarHall:lOpanOrClosePanel(isOpen)
    
    if isOpen == self.bLevelPanelIsOpen then
        return;
    end

    self.pPanelOpen:stop();
    self.pPanelClose:stop();

    if isOpen == true then
        self.pPanelOpen:play();
    else
        self.pPanelClose:play();
    end

    self.bLevelPanelIsOpen = isOpen;
end

-- 判断是否是会长和副会长
function LSceneGuildWarHall:lIsAtevent()
    local isAtevent = false;

    local myRoleId = g_lglobal.pMyGuildInfo:lGetMyRoleId();

    if myRoleId == 1 or myRoleId == 2 then
        isAtevent = true;
    end

    return isAtevent;
end

--初始化难度(curLevel 当前难度)
function LSceneGuildWarHall:lInitLevel(curLevel)

    --难度列表 
    local pListviewLevel = clscast(self.pUILayer:getWidgetByName("listviewLevel"), "ListView");
    --item模板
    local pLevelItem = clscast(self.pUILayer:getWidgetByName("panelNanduTmp"), "Layout");
    pLevelItem:setScale(0);

    for i=1, 5 do
        self.tLevelList[i] = clscast(pLevelItem:clone(), 'Layout');
        self.tLevelList[i]:setScale(1);
        self.tLevelList[i]:setTag(i);
        --难度文本
        local levelNameLab = _.getLabelByName(self.tLevelList[i], 'Label_now');
        levelNameLab:setText(g_lglobal:getClientText('E_GUILDBATTLE_DIFFICULT' .. i));
        local tColor = self.vLevelColor[i];
        levelNameLab:setColor(ccc3(tColor[1], tColor[2], tColor[3]));
        --描述状态
        local stateLab = _.getLabelByName(self.tLevelList[i], 'Label_1');
        --高亮
        local lightBg = _.getImageViewByName(self.tLevelList[i], 'imgSelect');
        lightBg:setVisible(false);
        --复选框
        local pLevelChb = _.getCheckBoxByName(self.tLevelList[i], 'chb01');
        pLevelChb:setTag(i);
        pLevelChb:addEventListenerCheckBox(self:lOnTabTouch() )
        --锁
        local pLockImg = _.getImageViewByName(self.tLevelList[i], 'imgSuo');
        pLockImg:setVisible(false);
        if curLevel <  i then
            --未开启
            pLevelChb:setScale(0);
            pLockImg:setVisible(true);
            --通关上一个难度后开启
            stateLab:setText(g_lglobal:getClientText('E_GUILDWAR_LEVEL_LOCK_TIP'));
            stateLab:setColor(ccc3(255,158,0));
        else
            if curLevel == i then
                --可选择
                stateLab:setText(g_lglobal:getClientText('E_GUILDWAR_NEW_LEVEL_TIP'));
            else
                --该难度已通关
                stateLab:setText(g_lglobal:getClientText('E_GUILDWAR_WIN_TIP'));
                
            end
        end

        pListviewLevel:pushBackCustomItem(self.tLevelList[i])
    end

    --默认选中最高难度
    self:lChangeTabByIndex(curLevel);
end

function LSceneGuildWarHall:lOnTabTouch()
    return function(pSend, iType)
        if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
            clscast(pSend, 'CheckBox'):setSelectedState(true);
            return;
        end

        local tabIndex = clscast(pSend, 'CheckBox'):getTag();

--        self:lcheck(pSend, iType);
        self:lChangeTabByIndex(tabIndex);
    end
end

function LSceneGuildWarHall:lChangeTabByIndex(index)

    self.iCurSelectLevel = index;

    for i=1, 5 do
        --高亮
        local lightBg = _.getImageViewByName(self.tLevelList[i], 'imgSelect');
        
        --复选框
        local pLevelChb = _.getCheckBoxByName(self.tLevelList[i], 'chb01');
        pLevelChb:addEventListenerCheckBox(self:lOnTabTouch() )

        if index == i then
            lightBg:setVisible(true);
            pLevelChb:setSelectedState(true);
        else
            pLevelChb:setSelectedState(false);
            lightBg:setVisible(false);
        end
    end

    self:lUpdateCurLevelFnt(index);
end

--更新当前选中难度字体
function LSceneGuildWarHall:lUpdateCurLevelFnt(index)
    if index > 5 then
        index = 5;
    end

    --当前选中难度
    local levelFnt = clscast(self.pUILayer:getWidgetByName("fntNandu"), "LabelBMFont");

    levelFnt:setText(g_lglobal:getClientText('E_GUILDBATTLE_DIFFICULT' .. index));
    local tColor = self.vLevelColor[index];
    levelFnt:setColor(ccc3(tColor[1], tColor[2], tColor[3]));

end

--初始化房间信息
function LSceneGuildWarHall:lInitRoomInfo(buf)

    if buf == nil then
        return;
    end

    local isApply = false; --是否已报名

    if g_lglobal.pMyGuildInfo ~= nil and g_lglobal.pMyGuildInfo.bGuildWardApplyLevel > 0 then
        isApply = true;
        --刷新报名难度
        self:lUpdateApplyLevel();
    end

    --报名panel（会长、副会长）
    local baomingPanel = clscast(self.pUILayer:getWidgetByName("Panel_Baoming"), "Layout");
    --会员倒计时界面
    local daojishiPanel = clscast(self.pUILayer:getWidgetByName("Panel_Daojishi"), "Layout");

    --没有房间数据提示
    local notHasRoomTip = clscast(self.pUILayer:getWidgetByName("txtNotHasRoomTip"), "Label");
    notHasRoomTip:setVisible(false);

    if isApply == true then
        --已报名显示倒计时
        daojishiPanel:setScale(1);
    else
        --未报名显示报名界面
        baomingPanel:setScale(1);

        

        if self:lIsAtevent() == true then
            --会长或副会长可以报名
            self.pApplyBtn:setTouchEnabled(true);
            self.pApplyBtn:setBright(true);
        else
            self.pApplyBtn:setTouchEnabled(false);
            self.pApplyBtn:setBright(false);
        end

    end

--    if self:lIsAtevent() == true then
--        --会长或副会长
--        baomingPanel:setScale(1)
--    else
--        daojishiPanel:setScale(1);
--    end

    -- 排序
    self.tSortModeIdTmp = { };
    for i = 1, table.getn(buf.tModelId) do
        -- 房间Id
        local battleModeId = buf.tModelId[i];
        -- 房间信息(本地)
        local roomInfo = g_lglobal.lGetHallRoomInfoById(battleModeId);
        if roomInfo ~= nil then
            roomInfo.double_day = buf.tDoubleDay[i];
            roomInfo.double_time = buf.tDoubleTime[i];
            roomInfo.reward_item_id = buf.tRewardItemId[i];
            roomInfo.tree_times = buf.tTreetimes[i];
            roomInfo.open_day = buf.tOpenDay[i];
            roomInfo.open_time = buf.tOpenTime[i];
            table.insert(self.tSortModeIdTmp, roomInfo);
        end
    end

    -- 没有房间列表返回
    if #self.tSortModeIdTmp < 1 then
        daojishiPanel:setScale(0);
        baomingPanel:setScale(0);
        notHasRoomTip:setVisible(true);
        return;
    end

    -- 只读取第一个数据
    --    local roomId = sortModeIdTmp[1].id;
    --    local roomInfo = g_lglobal.lGetHallRoomInfoById(roomId);
    --    if roomInfo == nil then
    --        return;
    --    end


    -- 开战时间
    local openTimeFnt = clscast(self.pUILayer:getWidgetByName("labTips1"), "Label");
    local formatStr = openTimeFnt:getStringValue();
    local strTiem = self:getOpenDays(self.tSortModeIdTmp[1].open_day) .. ' ' .. self.tSortModeIdTmp[1].open_time .. ' ';
    strTiem = string.format(g_lglobal:getClientText('E_HALL_MATCH_OPENDAY_TIP'), strTiem);
    openTimeFnt:setText(string.format(formatStr, strTiem));
    openTimeFnt:setVisible(false);

    if self:lIsInOpenTime(self.tSortModeIdTmp[1].open_day, self.tSortModeIdTmp[1].open_time) then
        self.pStarBtn:setVisible(true);
        self.pStarBtn:setTouchEnabled(true);
    else
        self.pStarBtn:setVisible(false);
        self.pStarBtn:setTouchEnabled(false);

        local openTime = self:lGetCountDownTime(self.tSortModeIdTmp[1].open_day, self.tSortModeIdTmp[1].open_time);
        if openTime > 0 then
            self.iCountDown = openTime;
            local lUpdate = function(dt)
                self:lUpdateCountDown(dt);
            end

            self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(lUpdate, 1.0, false);
            self:lUpdateCountDown(0);
        else
            if openTime == -1 then
                self.pCountDownFnt:setVisible(false);
            end
        end
    end
 
    --公会报名
    if self:lIsInOpenTime(self.tSortModeIdTmp[1].double_day, self.tSortModeIdTmp[1].double_time) then
        --报名时间段
        self.pApplyTimeFnt:setVisible(true);

        local applyTime = self:lGetApplyTime(self.tSortModeIdTmp[1].double_day, self.tSortModeIdTmp[1].double_time);
        if applyTime > 0 then
            self.iApplyTime = applyTime;

            local lUpdate = function(dt)
                self:lUpdateApplyTime(dt);
            end

            self.iApplySchedule  = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(lUpdate, 1.0, false);
        else
            if applyTime == -1 then
                self.pApplyTimeFnt:setVisible(false);
                self.pApplyBtn:setTouchEnabled(false);
                self.pApplyBtn:setBright(false);
            end
        end


    else
        self.pApplyTimeFnt:setVisible(false);
        self.pApplyBtn:setTouchEnabled(false);
        self.pApplyBtn:setBright(false);
        --报名时间
        local openTimeFnt = clscast(self.pUILayer:getWidgetByName("labApplyTips1"), "Label");
        local strTiem = self:getOpenDays(self.tSortModeIdTmp[1].double_day) .. ' ' .. self.tSortModeIdTmp[1].double_time .. ' ';
        openTimeFnt:setText(strTiem);
    end
end

function LSceneGuildWarHall:lUpdateCountDown(dt)
    self.iCountDown = self.iCountDown - 1;
    if self.iCountDown >= 0 then
        self.pCountDownFnt:setVisible(true);
        self:lSetCountTimeLay(self.pCountDownFnt, self.iCountDown);
    else
        if self.iUpdateSchedule > 0 then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
            self.iUpdateSchedule = 0;
        end
        self.pCountDownFnt:setVisible(false);
        self.pStarBtn:setVisible(true);
        self.pStarBtn:setTouchEnabled(true);
    end
end

function LSceneGuildWarHall:lUpdateApplyTime(dt)
    self.iApplyTime = self.iApplyTime - 1;
    if self.iApplyTime >= 0 then
        self.pApplyTimeFnt:setVisible(true);
        self:lSetCountTimeLay(self.pApplyTimeFnt, self.iApplyTime);

        if g_lglobal.pMyGuildInfo.bGuildWardApplyLevel > 0 then
            --收到同步报名协议
            --报名panel（会长、副会长）
            local baomingPanel = clscast(self.pUILayer:getWidgetByName("Panel_Baoming"), "Layout");
            --会员倒计时界面
            local daojishiPanel = clscast(self.pUILayer:getWidgetByName("Panel_Daojishi"), "Layout");

            daojishiPanel:setScale(1);
            baomingPanel:setScale(0);

            if self.iApplySchedule > 0 then
                CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iApplySchedule);
                self.iApplySchedule = 0;
            end

            self:lUpdateApplyLevel();

        end

    else
        if self.iApplySchedule > 0 then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iApplySchedule);
            self.iApplySchedule = 0;
        end
        self.pApplyTimeFnt:setVisible(false);
        self.pApplyBtn:setTouchEnabled(false);
        self.pApplyBtn:setBright(false);
    end
end

function LSceneGuildWarHall:lOnExit()
    cclog("lOnExit LSceneGuildWarHall");
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end

    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
    end

    if self.iApplySchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iApplySchedule);
    end

end 

--更新报名难度
function LSceneGuildWarHall:lUpdateApplyLevel()
    --会员倒计时界面
    local daojishiPanel = clscast(self.pUILayer:getWidgetByName("Panel_Daojishi"), "Layout");

    --难度
    local levelDescLab = _.getLabelByName(daojishiPanel, 'lab2');

    if g_lglobal.pMyGuildInfo ~= nil and g_lglobal.pMyGuildInfo.bGuildWardApplyLevel > 0 then
        levelDescLab:setText(g_lglobal:getClientText('E_GUILDBATTLE_DIFFICULT' .. g_lglobal.pMyGuildInfo.bGuildWardApplyLevel));
    end

    self:lUpdateCurLevelFnt(g_lglobal.pMyGuildInfo.bGuildWardApplyLevel);
end

--设置倒计时
function LSceneGuildWarHall:lSetCountTimeLay(pObj, time)
    if pObj == nil then
        return;
    end

    local countDownFnt = clscast(pObj, 'LabelBMFont');

    local minute = math.floor(time / 60);
    local second = math.floor(math.fmod(time, 60));
    local hour = math.floor(minute / 60);

    if hour > 0 then
        minute = math.floor(math.fmod(minute, 60));
    end

    local timelate = "";
    local minuteStr = minute;
    local secondStr = second;
    local hourStr = hour;

    if minute < 10 then
        minuteStr = "0" .. minute;
    end

    if second < 10 then
        secondStr = "0" .. second;
    end

    if hour < 10 then
        hourStr = "0" .. hour;
    end

    timelate = hourStr .. ":" .. minuteStr .. ":" .. secondStr;

    countDownFnt:setText(timelate);

end

-- 获取开启时间
function LSceneGuildWarHall:getOpenDays(dayStr)
    local retDay = "";
    local temp2 = string.split(dayStr, ',');

    for i = 1, table.getn(temp2) do
        if i == 1 then
            retDay = retDay .. g_lglobal:getClientText(string.format("E_ATTENDANCE_WEEK%d", temp2[i]));
        else
            retDay = retDay .. "、" .. g_lglobal:getClientText(string.format("E_ATTENDANCE_WEEK%d", temp2[i]));
        end
    end

    return retDay;
end

-- 判断是否在时间段内
function LSceneGuildWarHall:lIsInOpenTime(dayStr, timeStr)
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

--获取倒计时
function LSceneGuildWarHall:lGetCountDownTime(dayStr, timeStr)
    local openTime = 0;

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

    if isOpenDay == false then
        return -1;
    end

    local tTimes = LHintClass:countTime(timeStr);

    for i = 1, table.getn(tTimes) do
        if iNowDayTime < tTimes[i].front then
            openTime = tTimes[i].front - iNowDayTime;
            break
        end
    end

    return openTime;
end

--获取报名截止时间
function LSceneGuildWarHall:lGetApplyTime(dayStr, timeStr)
    local openTime = 0;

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

    if isOpenDay == false then
        return -1;
    end

    local tTimes = LHintClass:countTime(timeStr);

    for i = 1, table.getn(tTimes) do
        if iNowDayTime < tTimes[i].last then
            openTime = tTimes[i].last - iNowDayTime;
            break
        end
    end

    return openTime;
end

function LSceneGuildWarHall:lAddEffect()
    local pGoddessImage = self.pUILayer:getWidgetByName('imgGHdi03');
    pGoddessImage = clscast(pGoddessImage, 'ImageView')
    pGoddessImage:removeAllNodes();
    local effectNv = DNDUiHelper:createCCBEffect("ui_gh_mijing_zhizuo.ccbi");
    pGoddessImage:addNode(clscast(effectNv, 'CCNode'));
--    clscast(effectNv, 'CCNode'):setScale(0.5);
    clscast(effectNv, 'CCNode'):setPosition(CCPoint(464,-209));
end

LSceneList[g_lglobal.tSceneId.SCENEID_LUA_GUILDWAR_HALL] = LSceneGuildWarHall;
-- endregion
