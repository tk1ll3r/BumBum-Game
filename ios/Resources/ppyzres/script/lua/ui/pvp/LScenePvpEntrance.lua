-- region LScenePvpEntrance.lua
-- Author : CZD
-- Date   : 2015/11/23
-- 竞技场入口
LScenePvpEntrance = class('LScenePvpEntrance', function()
    return clscast(clscast(DNDScene:scene(g_lglobal.tSceneId.SCENEID_LUA_PVPENTRANCE), "CCNode"):getChildByTag(g_lglobal.tSceneId.SCENEID_LUA_PVPENTRANCE), "DNDScene");
end )

local m = LScenePvpEntrance
m.tMsgUuid = { }
m.pUILayer = nil;

function LScenePvpEntrance:lOnExit()
--    -- 释放监听
--    for k, v in pairs(self.tMsgUuid) do
--        g_lglobal.pSysMessge:unsubscribe(v)
--    end

    --g_lglobal:lCallBackFrame();
end 

LSceneList[g_lglobal.tSceneId.SCENEID_LUA_PVPENTRANCE] = LScenePvpEntrance

function LScenePvpEntrance:lInit()
    self:AddNetEventListener(MAIN_ROOM, ROOM_GetRoomListOk);

    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_pvp_17xuanchang.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

end

function LScenePvpEntrance:lOnEnter()

    --返回按钮
    local pOkBtn = self.pUILayer:getWidgetByName("btnBack")
    local onOkBtnTouch = self:lOnOkBtnTouch()
    clscast(pOkBtn, 'Button'):addTouchEventListener(onOkBtnTouch)

    --初始化UI
    self:lInitRoomUi();
    


--    if g_lglobal.tPvpEntranceCache ~= nil then
--        -- 初始化
--        self:lInitRoomItems();
--    else
        --获取入口列表
        local pGetRoomList = LNetGetRoomList.new();
        pGetRoomList.sCacheVer = 0;--g_lglobal.sPvpEntranceVer;
        pGetRoomList.bListType = 4;
        lSend(pGetRoomList, self, false);
--    end
end

function LScenePvpEntrance:lOnNetRecv(buf)
    if buf.iMainType == MAIN_ROOM then
        if buf.iSubType == ROOM_GetRoomListOk then
            -- 保存房间列表缓存版本
            g_lglobal.sPvpEntranceVer = buf.sCacheVer;
            -- 缓存列表
            CC_SAFE_RELEASE(g_lglobal.tPvpEntranceCache);
            g_lglobal.tPvpEntranceCache = buf;
            clscast(g_lglobal.tPvpEntranceCache, 'CCObject'):retain();

            -- 初始化
            self:lInitRoomItems();
        end
    end
end

--初始化积分竞技场
function LScenePvpEntrance:lInitRoomUi()
    --积分
    local pvpScorePanel = clscast(self.pUILayer:getWidgetByName("imgJJC_01"), 'Layout');
    --赛事
    local pvpMatchPanel = clscast(self.pUILayer:getWidgetByName("imgJJC_02"), 'Layout');
    --天梯
    local pvpKingPanel = clscast(self.pUILayer:getWidgetByName("imgJJC_03"), 'Layout');
    --公会争霸
    local pvpGuildPanel = clscast(self.pUILayer:getWidgetByName("imgJJC_04"), 'Layout');

    --进入按钮
    local enterBtn = _.getPanelByName(pvpScorePanel, 'btnJoin');
    local onEnterBtnClick = self:lOnPvpScoreEnterBtnClick();
    enterBtn:addTouchEventListener(onEnterBtnClick);


--    enterBtn:setBright(false);
--    enterBtn:setTouchEnabled(false);

    --进入按钮
    local matchEnterBtn = _.getPanelByName(pvpMatchPanel, 'btnJoin');
    local onMatchEnterBtnClick = self:lOnPvpMatchEnterBtnClick();
    matchEnterBtn:addTouchEventListener(onMatchEnterBtnClick);
--    matchEnterBtn:setBright(false);
--    matchEnterBtn:setTouchEnabled(false);

    --进入按钮
    local kingEnterBtn = _.getPanelByName(pvpKingPanel, 'btnJoin');
    local onKingEnterBtnClick = self:lOnPvpKingEnterBtnClick();
    kingEnterBtn:addTouchEventListener(onKingEnterBtnClick);

    --进入按钮
    local guildEnterBtn = _.getPanelByName(pvpGuildPanel, 'btnJoin');
    local onGuildEnterBtnClick = self:lOnPvpGuildEnterBtnClick();
    guildEnterBtn:addTouchEventListener(onGuildEnterBtnClick);
    guildEnterBtn:setTouchEnabled(false);
    guildEnterBtn:setVisible(false);

    --竞技场新手
    if (g_lglobal:getIsNewMustTeach() and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP) then
        
        local pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
        pTeachVector = clscast(pTeachVector, 'DNDSprite')
        pTeachVector:playRepeat()
        pTeachVector:setTag(9999)
        enterBtn:addNode(pTeachVector, 9999)

        matchEnterBtn:setTouchEnabled(false);
        kingEnterBtn:setTouchEnabled(false);
        guildEnterBtn:setTouchEnabled(false);
    end
    
end

--网络返回后更新UI
function LScenePvpEntrance:lInitRoomItems()

    --积分
    local pvpScorePanel = clscast(self.pUILayer:getWidgetByName("imgJJC_01"), 'Layout');
    --赛事
    local pvpMatchPanel = clscast(self.pUILayer:getWidgetByName("imgJJC_02"), 'Layout');
    --天梯
    local pvpKingPanel = clscast(self.pUILayer:getWidgetByName("imgJJC_03"), 'Layout');
    --公会争霸
    local pvpGuildPanel = clscast(self.pUILayer:getWidgetByName("imgJJC_04"), 'Layout');

    --积分场
    local sourceIndex = self:lGetRoomIndexByType(0);
    if sourceIndex ~= -1 then
        local scoreNumsLab = _.getLabelByName(pvpScorePanel, 'txtCishu');
        local scoreNumVal = g_lglobal.tPvpEntranceCache.tTreetimes[sourceIndex];
        scoreNumsLab:setText(string.format(g_lglobal:getClientText("E_SHOP_NOT7"),scoreNumVal));
        scoreNumsLab:setVisible(true);
    end

    --奖杯赛
    local matchIndex = self:lGetRoomIndexByType(1);
    if matchIndex ~= -1 then
        --次数
        local matchNumsLab = _.getLabelByName(pvpMatchPanel, 'txtCishu');
        local matchNumVal = g_lglobal.tPvpEntranceCache.tTreetimes[matchIndex];
        matchNumsLab:setText(string.format(g_lglobal:getClientText("E_SHOP_NOT7"),matchNumVal));
        matchNumsLab:setVisible(true);
    end

    --天梯
    local kingIndex = self:lGetRoomIndexByType(2);
    if kingIndex ~= -1 then
        --次数
        local kingNumsLab = _.getLabelByName(pvpKingPanel, 'txtCishu');
        local kingNumVal = g_lglobal.tPvpEntranceCache.tTreetimes[kingIndex];
        kingNumsLab:setText(string.format(g_lglobal:getClientText("E_SHOP_NOT7"),kingNumVal));
        --天梯不限制次数
--        kingNumsLab:setVisible(true);

        --进入按钮
        local enterBtn = _.getButtonByName(pvpKingPanel, 'btnJoin');

        --开启时间
        local openTimeLab = _.getLabelByName(pvpKingPanel, 'txtTime');

        --判断是否开启
        local openDayStr = g_lglobal.tPvpEntranceCache.tOpenDay[kingIndex];
        local openTimeStr = g_lglobal.tPvpEntranceCache.tOpenTime[kingIndex];

        if self:lIsInOpenTime(openDayStr, openTimeStr) == false then
            local strTiem = self:lGetOpenDays(openDayStr) .. ' ' .. openTimeStr .. ' ';
            strTiem = string.format(g_lglobal:getClientText('E_HALL_MATCH_OPENDAY_TIP'), strTiem);
            openTimeLab:setText(strTiem);
            openTimeLab:setVisible(true);


            enterBtn:setTouchEnabled(false);
            enterBtn:setVisible(false);
            kingNumsLab:setVisible(false);
        else
            enterBtn:setTouchEnabled(true);
            enterBtn:setVisible(true);
        end

    end

    --公会争霸
    local guildIndex = self:lGetRoomIndexByType(3);
    if guildIndex ~= -1 then
        --次数
        local guildNumsLab = _.getLabelByName(pvpGuildPanel, 'txtCishu');
        local guildNumVal = g_lglobal.tPvpEntranceCache.tTreetimes[guildIndex];
        guildNumsLab:setText(string.format(g_lglobal:getClientText("E_SHOP_NOT7"),guildNumVal));
        --进入按钮
        local enterBtn = _.getButtonByName(pvpGuildPanel, 'btnJoin');

        --开启时间
        local openTimeLab = _.getLabelByName(pvpGuildPanel, 'txtTime');

        --判断是否开启
        local openDayStr = g_lglobal.tPvpEntranceCache.tOpenDay[guildIndex];
        local openTimeStr = g_lglobal.tPvpEntranceCache.tOpenTime[guildIndex];

        if self:lIsInOpenTime(openDayStr, openTimeStr) == false then
            local strTiem = self:lGetOpenDays(openDayStr) .. ' ' .. openTimeStr .. ' ';
            strTiem = string.format(g_lglobal:getClientText('E_HALL_MATCH_OPENDAY_TIP'), strTiem);
            openTimeLab:setText(strTiem);
            openTimeLab:setVisible(true);


            enterBtn:setTouchEnabled(false);
            enterBtn:setVisible(false);
            guildNumsLab:setVisible(false);
        else
            enterBtn:setTouchEnabled(true);
            enterBtn:setVisible(true);
        end
    end
end

--进入pvp积分场
function LScenePvpEntrance:lOnPvpScoreEnterBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
--            local pGotoParams = DNDGotoSceneParams:create();
--            pGotoParams:getGotoSceneParams().taskId = -1;
--            pGotoParams:setBackSceneId(g_lglobal.tSceneId.SCENEID_LUA_PVPENTRANCE);
--            pGotoParams:setParamA(5);
            g_lglobal.iPvPRoomType = 5;
            g_lglobal:lGotoScene(g_lglobal.SCENEID_PVP, pGotoParams);

        end
    end
end

--进入赛事场
function LScenePvpEntrance:lOnPvpMatchEnterBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
--            local pGotoParams = DNDGotoSceneParams:create();
--            pGotoParams:getGotoSceneParams().taskId = -1;
--            pGotoParams:setBackSceneId(g_lglobal.tSceneId.SCENEID_LUA_PVPENTRANCE);
--            pGotoParams:setParamA(3);
            g_lglobal.iPvPRoomType = 3;
            g_lglobal:lGotoScene(g_lglobal.SCENEID_PVP, pGotoParams);

        end
    end
end

--进入天梯
function LScenePvpEntrance:lOnPvpKingEnterBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:getGotoSceneParams().taskId = -1;
            pGotoParams:setBackSceneId(g_lglobal.tSceneId.SCENEID_LUA_PVPENTRANCE);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_KINGPVP, pGotoParams);

        end
    end
end

--进入公会争霸
function LScenePvpEntrance:lOnPvpGuildEnterBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:getGotoSceneParams().taskId = -1;
            pGotoParams:setBackSceneId(g_lglobal.tSceneId.SCENEID_LUA_PVPENTRANCE);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_PVP, pGotoParams);

        end
    end
end

--根据房间类型获取相应的索引
function LScenePvpEntrance:lGetRoomIndexByType(roomType)
    --roomType 0:积分场 1:奖杯赛 2:天梯 3:公会争霸
    local index = -1;

    if g_lglobal.tPvpEntranceCache == nil then
        return index;
    end

    for i = 1, table.getn(g_lglobal.tPvpEntranceCache.tModelId) do
        local modelId = g_lglobal.tPvpEntranceCache.tModelId[i];
        local roomInfo = self:getRoomInfoById(modelId);
        if roomInfo ~= nil then
            if roomType == 0 then
                --积分场
                if roomInfo.is_match == 0 and modelId ~= 7 and modelId ~= 6 then
                    index = i;
                    break;
                end
            elseif roomType == 1 then
                --奖杯赛
                if roomInfo.is_match ~= 0 and modelId ~= 7 and modelId ~= 6 then
                    index = i;
                    break;
                end
            elseif roomType == 2 then
                --天梯
                if modelId == 7 then
                    index = i;
                    break;
                end
            elseif roomType == 3 then
                --公会争霸
                if modelId == 6 then
                    index = i;
                    break;
                end
            end
        end
    end

    return index;
end


-- 判断是否在时间段内
function LScenePvpEntrance:lIsInOpenTime(dayStr, timeStr)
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

-- 获取开启时间
function LScenePvpEntrance:lGetOpenDays(dayStr)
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

-- 根据id获取房间信息
function LScenePvpEntrance:getRoomInfoById(id)

    for k, v in pairs(g_lglobal.tViewPVPModel) do
        if g_lglobal.tViewPVPModel[k].id == id then
            return g_lglobal.tViewPVPModel[k];
        end
    end
    return nil;
end

function LScenePvpEntrance:lOnOkBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil, true);
        end
    end
end


-- endregion
