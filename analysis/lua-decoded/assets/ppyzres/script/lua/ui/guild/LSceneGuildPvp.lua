-- region *.lua
-- Date
-- 此文件由[BabeLua]插件自动生成
LSceneGuildPvp = class("LSceneGuildPvp", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_GUILD_PVP), "CCNode"):getChildByTag(g_lglobal.SCENEID_GUILD_PVP), "DNDScene");
end );

local m = LSceneGuildPvp;

m.pUILayer = nil;
m.pMyTeamItemTmp = nil; -- 我的战队模板
m.pStartBtn = nil;      -- 开战按钮
m.pStartCountDown = nil;    -- 开战倒计时
m.tPretendItems = { };   -- 出战外装ITEM 
m.pFightPowerLabel = nil; -- 总战力

m.tMsgUuid = { }; -- 事件监听

m.tSortModeIdTmp = { };


-- 初始化函数
function LSceneGuildPvp:lInit()
    cclog("Init LSceneGuildPvp");
    self:AddNetEventListener(MAIN_ROOM, ROOM_GetRoomListOk);

    return true;
end

function LSceneGuildPvp:lOnNetRecv(buf)
    cclog("lOnNetRecv LSceneGuildPvp");

    if buf.iMainType == MAIN_ROOM then
        if buf.iSubType == ROOM_GetRoomListOk then
            -- 保存房间列表缓存版本
            g_lglobal.sGuildListVer = buf.sCacheVer;
            -- 缓存列表
            CC_SAFE_RELEASE(clscast(g_lglobal.tGuildListCache, 'CCObject'));
            g_lglobal.tGuildListCache = buf;
            clscast(g_lglobal.tGuildListCache, 'CCObject'):retain();

            -- 获取房间列表
            cclog("ROOM_GetRoomListOk");
            -- 初始化战队列表
            self:lInitTeamModeInfo();
        end
    end
end


function LSceneGuildPvp:lOnEnter()

    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Gonghui_zhandou_Dating.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    cclog("LSceneGuildPvp is loaded successfully");

    ----------------按钮回调------------------
    -- 返回按钮
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD, nil);
        end
    end

    -- 战绩按钮
    local onBtnRecordBack = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("onBtnRecordBack click!!!")
        end
    end

    -- 兑奖按钮
    local onBtnExchange = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("onBtnExchange click!!!")
        end
    end

    -- 开战按钮
    local onBtnStartGame = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("onBtnStartGame click!!!");

            -- 判断剩余次数
            if #self.tSortModeIdTmp < 1 or self.tSortModeIdTmp[1].tree_times < 1 then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_PVP_TITLE"));
                return;
            end

            if (g_lglobal.partyTable.partyNum > 0) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_PARTY"), 2);
                return;
            end

            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, nil);

            --            --发送进入房间协议
            --            local pQuickGame = LNetQuickGuildGame.new();
            --            pQuickGame.bIsCreateRoom = false;
            --            pQuickGame.sModelId = self.tSortModeIdTmp[1].id;
            --            --外装
            --            local tTeamIds = g_lglobal:lGetGuildFightTeamIds();
            --            for i = 1, #tTeamIds do
            --                if tTeamIds[i] > 0 then
            --                    table.insert(pQuickGame.tPretendIds, tTeamIds[i]);
            --                end
            --            end
            --            pQuickGame.isAutoUseItem = false;

            --            lSend(pQuickGame, self, true);
        end
    end

    -- 调整按钮
    local onBtnChangeTeam = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, nil);
            cclog("onBtnChangeTeam click!!!");
        end
    end



    --------------UI初始化--------------
    -- 关闭按钮
    local btnBack = self.pUILayer:getWidgetByName("btnBack");
    btnBack:addTouchEventListener(onBtnClose);

    -- 战绩按钮
    local recordBtn = self.pUILayer:getWidgetByName("btnZhanJi");
    recordBtn:addTouchEventListener(onBtnRecordBack);

    -- 兑奖按钮
    local exchangeBtn = self.pUILayer:getWidgetByName("btnJiangli");
    exchangeBtn:addTouchEventListener(onBtnExchange);

    -- 调整按钮
    local changeTeamBtn = self.pUILayer:getWidgetByName("btnTiaozheng");
    --    changeTeamBtn:addTouchEventListener(onBtnChangeTeam);
    if changeTeamBtn then
        changeTeamBtn:setTouchEnabled(false);
    end

    -- 总战力
    self.pFightPowerLabel = clscast(self.pUILayer:getWidgetByName('nlbZhanli'), 'LabelAtlas');


    self.pMyTeamItemTmp = clscast(self.pUILayer:getWidgetByName("panelTouXiangTmp"), "Layout");
    self.pMyTeamItemTmp:setScale(0);
    self.pMyTeamItemTmp:setVisible(false);

    -- 开战按钮
    self.pStartBtn = clscast(self.pUILayer:getWidgetByName("btnKaizhan"), "Button");
    self.pStartBtn:addTouchEventListener(onBtnStartGame);
    self.pStartBtn:setTouchEnabled(false);
    self.pStartBtn:setBright(false);

    -- 开战倒计时
    self.pStartCountDown = clscast(self.pUILayer:getWidgetByName("fntStartCountDown"), "LabelBMFont");
    self.pStartCountDown:setVisible(false);

    -- 获取战队槽
    for i = 1, 3 do
        self.tPretendItems[i] = clscast(self.pUILayer:getWidgetByName(string.format("imgKuang%d", i - 1)), "ImageView");
        self.tPretendItems[i]:setVisible(true);
    end

    cclog("lOnEnter LSceneGuildPvp");

    --   --初始化战队模式
    self:lInitTeamModeInfo();

    --   --刷新我的战队
    --   self:lRefreshMyTeam();


    --    local msgCallback = function()
    --        self:lRefreshMyTeam();
    --    end

    local msgCallback = function()

        -- 没有出战的英雄
        -- 外装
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

        g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILDLOADING, nil);
    end

    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_INTOBATTLE, msgCallback));


    if g_lglobal.tGuildListCache ~= nil then
        -- 初始化战队列表
        self:lInitTeamModeInfo();
    end

    -- 请求房间列表
    local pGetRoomList = LNetGetRoomList.new();
    pGetRoomList.sCacheVer = g_lglobal.sGuildListVer;
    pGetRoomList.bListType = 1;
    -- 请求工会竞技场列表
    lSend(pGetRoomList, self, false);

end

-- 刷新我的战队
function LSceneGuildPvp:lRefreshMyTeam()
    -- 清空槽
    local soltLen = #self.tPretendItems;
    for i = 1, soltLen do
        self.tPretendItems[i]:removeAllChildrenWithCleanup(true);
    end

    -- 获取战队列表
    -- test code
    local myTeamListData = g_lglobal:lGetGuildFightTeamIds();
    local curSlotIndex = 1;
    for i = 1, #myTeamListData do
        -- 大于槽个数跳出
        if curSlotIndex > #self.tPretendItems then
            break;
        end

        local pretendId = myTeamListData[i];

        local goods = g_lglobal:getOriginalGoodsById(pretendId);
        local dress = g_lglobal:getMyDressByItemId(pretendId);
        if goods ~= nil and dress ~= nil and pretendId ~= -1 then

            -- 头像模板
            local pTeamItem = clscast(self.pMyTeamItemTmp:clone(), "Layout");
            pTeamItem:setScale(1);
            pTeamItem:setVisible(true);

            pTeamItem:setPosition(ccp(0, 0));
            pTeamItem:setAnchorPoint(ccp(0.5, 0.5));


            -- 头像框容器
            local pIconContainer = pTeamItem:getChildByName('imgTouxiang');
            pIconContainer:removeAllChildren();
            -- 外装头像
            local pGoodIcon = DNDGoods:create(pretendId, false);
            pIconContainer:addNode(clscast(pGoodIcon, 'CCNode'));

            -- 外装等级
            local pImgLevel = _.getImageViewByName(pTeamItem, 'imgDengjidi');
            _.getLabelAtlasByName(pImgLevel, 'nlbDengji'):setStringValue(dress.level);

            -- 是否队长
            local pIsCaptain = _.getImageViewByName(pTeamItem, "imgDuizhang");
            -- 第一个是队长
            if curSlotIndex == 1 then
                pIsCaptain:setVisible(true);
            else
                pIsCaptain:setVisible(false);
            end

            -- 星星
            local starNodeBg = _.getPanelByName(pTeamItem, 'pangStarBg');
            for j = 0, 4 do
                local pStarNode = _.getImageViewByName(starNodeBg, "imgStar" .. j);
                if j < dress.star then
                    pStarNode:setVisible(true);
                else
                    pStarNode:setVisible(false);
                end
            end

            -- 星星居中
            starNodeBg:setPositionX(-((dress.star - 1) * 8.5));

            self.tPretendItems[curSlotIndex]:addChild(pTeamItem);

            curSlotIndex = curSlotIndex + 1;

        end
    end

    self:lUpdateFightPower();
end

-- 初始化战队模式
function LSceneGuildPvp:lInitTeamModeInfo()

    if g_lglobal.tGuildListCache == nil then
        return;
    end

    -- 排序
    self.tSortModeIdTmp = { };
    for i = 1, table.getn(g_lglobal.tGuildListCache.tModelId) do
        -- 房间Id
        local battleModeId = g_lglobal.tGuildListCache.tModelId[i];
        -- 房间信息(本地)
        local roomInfo = g_lglobal.lGetHallRoomInfoById(battleModeId);
        if roomInfo ~= nil then
            roomInfo.double_day = g_lglobal.tGuildListCache.tDoubleDay[i];
            roomInfo.double_time = g_lglobal.tGuildListCache.tDoubleTime[i];
            roomInfo.reward_item_id = g_lglobal.tGuildListCache.tRewardItemId[i];
            roomInfo.tree_times = g_lglobal.tGuildListCache.tTreetimes[i];
            roomInfo.open_day = g_lglobal.tGuildListCache.tOpenDay[i];
            roomInfo.open_time = g_lglobal.tGuildListCache.tOpenTime[i];
            table.insert(self.tSortModeIdTmp, roomInfo);
        end
    end

    -- 没有房间列表返回
    if #self.tSortModeIdTmp < 1 then
        return;
    end

    -- 只读取第一个数据
    --    local roomId = sortModeIdTmp[1].id;
    --    local roomInfo = g_lglobal.lGetHallRoomInfoById(roomId);
    --    if roomInfo == nil then
    --        return;
    --    end

    -- 战队模式字
    local teamModeFnt = clscast(self.pUILayer:getWidgetByName("fntTeamMode"), "LabelBMFont");
    teamModeFnt:setText(self.tSortModeIdTmp[1].icon2);

    -- 开战时间
    local openTimeFnt = clscast(self.pUILayer:getWidgetByName("labelTime"), "Label");
    local strTiem = self:getOpenDays(self.tSortModeIdTmp[1].open_day) .. ' ' .. self.tSortModeIdTmp[1].open_time .. ' ';
    strTiem = string.format(g_lglobal:getClientText('E_HALL_MATCH_OPENDAY_TIP'), strTiem);
    openTimeFnt:setText(strTiem);

    if self:lIsInOpenTime(self.tSortModeIdTmp[1].open_day, self.tSortModeIdTmp[1].open_time) then
        self.pStartBtn:setTouchEnabled(true);
        self.pStartBtn:setBright(true);
    else
        self.pStartBtn:setTouchEnabled(false);
        self.pStartBtn:setBright(false);
    end

    -- 剩余次数
    local pHasCount = clscast(self.pUILayer:getWidgetByName('nlbShengyucishu'), 'LabelAtlas');
    pHasCount:setStringValue(self.tSortModeIdTmp[1].tree_times);

end

-- 获取开启时间
function LSceneGuildPvp:getOpenDays(dayStr)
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
function LSceneGuildPvp:lIsInOpenTime(dayStr, timeStr)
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

-- 更新显示战斗力
function LSceneGuildPvp:lUpdateFightPower()
    local tTeamIds = g_lglobal:lGetGuildFightTeamIds();
    local fightPower = g_lglobal:lGetGuildPvpFightPower(tTeamIds);

    --    for i = 1, #tTeamIds do
    --        if tTeamIds[i] > 0 then
    --            fightPower = fightPower + g_lglobal:getAccount():getMyPretendFight(tTeamIds[i]);
    --        end
    --    end

    self.pFightPowerLabel:setStringValue(tostring(fightPower));
end

function LSceneGuildPvp:lOnExit()
    cclog("lOnExit LSceneGuildPvp");
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
end 


LSceneList[g_lglobal.SCENEID_GUILD_PVP] = LSceneGuildPvp;
-- endregion
