-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LSceneBossmapCreateTeam = class('LSceneBossmapCreateTeam', function()
    return clscast(clscast(DNDSceneBossmapCreateTeam:scene(g_lglobal.SCENEID_BOSSMAP_CREATETEAM), "CCNode"):getChildByTag(g_lglobal.SCENEID_BOSSMAP_CREATETEAM), "DNDSceneBossmapCreateTeam");
end )

local m = LSceneBossmapCreateTeam;
m.lUiLayer = nil;
m.mLevelTabBtn = { };
m.mListItemTmp = nil;

m.iDifficulty = 0; -- 难度
m.iCurFreeTime = 0; -- 免费次数

m.iDiffTabNum = 3; -- 难度个数
m.pPanlenLock = nil;
m.isSpanSever = false;

-- 初始化函数
function LSceneBossmapCreateTeam:lInit()
    self:AddNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_GetRoomListOk);
    self:AddNetEventListener(MAIN_ACCOUNT, ACCOUNT_KuafuSynOk);
    ----------------初始化参数-----------------
    local params = g_lglobal:getGotoSceneParams()
    self.iCurFreeTime = params.paramB;
end

-- 获取当前难度
function LSceneBossmapCreateTeam:lGetCurDifficulty()
    return self.iDifficulty;
end

function LSceneBossmapCreateTeam:lOnNetRecv(buf)

    if (buf.iMainType == MAIN_BOSSMAPROOM) then
        if (buf.iSubType == BOSSMAPROOM_GetRoomListOk) then
            -- 队伍列表
            self:lInitTeamList(buf);
        end
    elseif (buf.iMainType == MAIN_ACCOUNT) then
        if (buf.iSubType == ACCOUNT_KuafuSynOk) then
            -- 调用c++的sendProtocol()
            self:initMapInfo();
            self.pPanlenLock:setTouchEnabled(false);
        end
    end
end

function LSceneBossmapCreateTeam:lInitTeamList(buf)
    -- 滑动列表
    local teamListView = clscast(self.lUiLayer:getWidgetByName("listviewTeam"), "ListView");
    teamListView:removeAllItems();

    local onJoinBtnClick = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local curBtn = clscast(pSender, "Button");
            -- curBtn:setTouchEnabled(false);
            local roomId = curBtn:getTag();
            -- 发送进入房间协议
            local pData = LNetEnterBossRoom.new();
            if (pData ~= nil) then
                pData.roomId = roomId;
                pData.roomSeatId = -1;
                pData.iType = 0;
                lSend(pData, self, false);
            end
        end
    end

    local len = table.getn(buf.tRoomId);
    for i = 1, len do
        local pItem = clscast(self.mListItemTmp:clone(), "ImageView");
        pItem:setVisible(true);
        pItem:setScale(1);

        -- 地区
        local pAreaIcon = _.getImageViewByName(pItem, 'imgFlag');
        local pAreaTitle = _.getLabelByName(pItem, 'txtFwq');
        local tAreaStr = string.split(buf.tAreaId[i], '_')
        pAreaTitle:setText("(S" .. tAreaStr[2] .. ")")
        pAreaIcon:loadTexture(UI_PATH_FLAG .. buf.tAreaCode[i] .. '.png')


        -- 玩家名
        local playerNameLab = clscast(UIHelper:seekWidgetByName(pItem, "txtPlayerName"), "Label");
        playerNameLab:setText(buf.tPlayerName[i]);

        -- 战力
        local playerFightLab = clscast(UIHelper:seekWidgetByName(pItem, "nlbZhanliValue"), "LabelAtlas");
        playerFightLab:setStringValue(buf.tFighting[i]);

        -- 人数
        local playerNumLab = clscast(UIHelper:seekWidgetByName(pItem, "fntRenshu1"), "LabelBMFont");
        playerNumLab:setText(buf.tPlayerNum[i]);

        -- 难度
        local teamLevelFnt = clscast(UIHelper:seekWidgetByName(pItem, "fntLevel"), "LabelBMFont");
        if buf.tDiffculty[i] == 2 then
            teamLevelFnt:setText(g_lglobal:getClientText("E_ELITE"));
        elseif buf.tDiffculty[i] == 3 then
            teamLevelFnt:setText(g_lglobal:getClientText("E_DIFFICULTY_DIFFICULTY"));
        else
            teamLevelFnt:setText(g_lglobal:getClientText("E_DIFFICULTY_NORMAL"));
        end

        -- 加入按钮
        local joinBtn = clscast(UIHelper:seekWidgetByName(pItem, "btnJoin"), "Button");
        joinBtn:setTag(buf.tRoomId[i]);
        joinBtn:addTouchEventListener(onJoinBtnClick);

        -- 已开战标识
        local isStartImg = clscast(UIHelper:seekWidgetByName(pItem, "imgFighting"), "ImageView");

        -- 是否已开战（等翼峰）
        if buf.bIsStart[i] == true then
            -- 已开战
            joinBtn:setVisible(false);
            joinBtn:setTouchEnabled(false);
            isStartImg:setVisible(true);
        else
            joinBtn:setVisible(true);
            joinBtn:setTouchEnabled(true);
            isStartImg:setVisible(false);
        end

        teamListView:pushBackCustomItem(pItem);
        --        buf.tRoomId[i];
    end

    -- 没有房间提示
    local noneRoomTipLab = clscast(self.lUiLayer:getWidgetByName("txtNoneTeamTip"), "Label");
    noneRoomTipLab:setVisible(false);
    local noneRoomTipLab2 = clscast(self.lUiLayer:getWidgetByName("txtNoneTeamTip2"), "Label");
    noneRoomTipLab2:setVisible(false);
    if len <= 0 then
        if self:lIsHuoDong() then
            noneRoomTipLab2:setVisible(true);
        else
            noneRoomTipLab:setVisible(true);
        end
    end

end


-- 切换tab (1-3)
function LSceneBossmapCreateTeam:selectTabByIndex(index)
    local curIndex = self:getCurLevel();

    if curIndex == index then
        return;
    end

    -- 精英、困难关卡未配置数据，暂时关闭
    --[[if index > 1 then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_G_NOTIFY_SYS_USELESS"));
        return;
    end
    --]]

    for i = 1, self.iDiffTabNum do
        if self.mLevelTabBtn[i] ~= nil then
            local fontBtn1 = clscast(UIHelper:seekWidgetByName(self.mLevelTabBtn[i], "chbTabFont1"), "Button");
            local fontBtn2 = clscast(UIHelper:seekWidgetByName(self.mLevelTabBtn[i], "chbTabFont2"), "Button");

            if i == index then
                self:setCurLevel(i);
                fontBtn1:setVisible(false);
                fontBtn2:setVisible(true);
            else
                fontBtn1:setVisible(true);
                fontBtn2:setVisible(false);
            end
        end
    end

    -- 刷新地图显示信息
    self:initMapInfo();

    self:lInitMapInfo();
end

-- 进入跨服
function LSceneBossmapCreateTeam:lSendSpanSever()

    local iMapId = self:getCurMapId();
    local mapInfo = g_lglobal:getMapInfoById(iMapId);

    if mapInfo.mapType == DEF_MAP_TYPE_BOSSMAP and(mapInfo.chapterType == DEF_MAP_TYPE_BOSSMAP or mapInfo.chapterType == DEF_CHAPTER_TYPE_CHRISTMAS) then
        local pUILayout = clscast(self:getUilayer(), "TouchGroup");
        self.pPanlenLock = pUILayout:getWidgetByName('Panel_7');
        self.pPanlenLock:setTouchEnabled(true);

        local pData = LNetAccountKuafuSyn.new();
        lSend(pData, self, true);

        self.isSpanSever = true;
    else
        self:initMapInfo();
        self.isSpanSever = false;
    end
end

-- 退出跨服 
function LSceneBossmapCreateTeam:lExitSpanSever()
    if self.isSpanSever == true then
        local pData = LNetBossmapRoomQuitRoom.new();
        lSend(pData, self, true);
    end
end

function LSceneBossmapCreateTeam:lOnEnter()
    ----------------初始化参数-----------------
    local params = g_lglobal:getGotoSceneParams()
    self.iDifficulty = params.paramC;
    if self.iDifficulty > 0 then
        -- 如果传过来有难度则默认选中该难度
        self:setCurLevel(self.iDifficulty);
    end

    ---------------- UI INIT-------------------


    -- 跨服
    self:lSendSpanSever();

    self.lUiLayer = clscast(self:getUilayer(), "TouchGroup");

    self:lInitMapInfo();

    local onTabBtnClick = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local curBtn = clscast(pSender, "Button");
            self:selectTabByIndex(curBtn:getTag());
        end
    end

    if self:lIsHuoDong() then
        self.iDiffTabNum = 4;
    end

    for i = 1, self.iDiffTabNum do
        self.mLevelTabBtn[i] = clscast(self.lUiLayer:getWidgetByName("chbTabBtn" .. i - 1), "CheckBox");

        if self.mLevelTabBtn[i] ~= nil then
            self.mLevelTabBtn[i]:setVisible(true);
            local fontBtn1 = clscast(UIHelper:seekWidgetByName(self.mLevelTabBtn[i], "chbTabFont1"), "Button");
            fontBtn1:setTag(i);
            fontBtn1:setTouchEnabled(true)
            fontBtn1:addTouchEventListener(onTabBtnClick);
        end

        -- 难度大于0隐藏难度选择
        if self.iDifficulty > 0 then
            self.mLevelTabBtn[i]:setScale(0);
        end
    end

    -- 列表模板
    self.mListItemTmp = clscast(self.lUiLayer:getWidgetByName("imgTeamTmp"), "ImageView");
    self.mListItemTmp:setVisible(false);
    self.mListItemTmp:setScale(0);


    if self.iDifficulty <= 0 then
        self:selectTabByIndex(1);
    end
end

function LSceneBossmapCreateTeam:lOnBackBtnClick()
    self:lExitSpanSever();

    local iMapId = self:getCurMapId();
    local mapInfo = g_lglobal:getMapInfoById(iMapId);
    if (mapInfo ~= nil) then
        if (mapInfo.chapterType == DEF_CHAPTER_TYPE_CHRISTMAS) then
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASENTRANCE, nil, true);
            return true;
        elseif (mapInfo.chapterType == DEF_CHAPTER_TYPE_GUILPWAR) then
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_GULIDGVE, nil, true);
            return true;
        end
    end
    return false;
end 

function LSceneBossmapCreateTeam:lInitMapInfo()
    local iMapId = self:getCurMapId();
    local mapInfo = g_lglobal:getMapInfoById(iMapId);

    if self.lUiLayer == nil then
        return;
    end

    if mapInfo ~= nil then
        -- 活动图panel
        local huoDongPanel = clscast(self.lUiLayer:getWidgetByName("panelHuodong"), "Layout");
        huoDongPanel:setVisible(false);
        -- 副本图panel
        local fubenPanel = clscast(self.lUiLayer:getWidgetByName("panelFuBeng"), "Layout");
        fubenPanel:setVisible(false);

        -- 标题
        local mapTitle1 = clscast(self.lUiLayer:getWidgetByName("fntFbTitle"), "LabelBMFont");
        mapTitle1:setText(mapInfo.name);
        -- 描述
        local mapDescLab = clscast(self.lUiLayer:getWidgetByName("txtDtMiaShu"), "Label");
        if self:lIsHuoDong() then
            local imageIcon = _.getImageViewByName(huoDongPanel, 'imgWanted');
            local iconPh = string.gsub(mapInfo.icon, '.jpg', '.png');
            local mapPath = UI_PATH_COCOUINEW .. 'huodong/Christ/' .. iconPh;
            imageIcon:loadTexture(mapPath);

            local txtDesc = mapInfo.desc;
            local tText = string.split(txtDesc, '#');

            local name = _.getTextFieldByName(huoDongPanel, 'txtWantedName');
            name:setTouchEnabled(false);
            name:setText(tText[1]);

            local noneRoomTipLab2 = clscast(self.lUiLayer:getWidgetByName("txtNoneTeamTip2"), "Label");
            noneRoomTipLab2:setText(tText[3]);

            mapDescLab:setText(tText[2]);
            huoDongPanel:setVisible(true);
        else
            -- 小地图
            local smallMapImg = clscast(self.lUiLayer:getWidgetByName("imgDituPic"), "ImageView");
            local mapPath = UI_PATH_MAPICONNEW .. mapInfo.icon;
            smallMapImg:loadTexture(mapPath);
            fubenPanel:setVisible(true);
            mapDescLab:setText(mapInfo.desc);
        end
        -- 等级
        local mapLevelLab = clscast(self.lUiLayer:getWidgetByName("txtLevelValue"), "Label");
        mapLevelLab:setText(mapInfo.level);
        -- 剩余次数
        local freeTimes = clscast(self.lUiLayer:getWidgetByName("txtFBcishu"), "Label");
        freeTimes:setText(self.iCurFreeTime);
        -- 推荐战力
        local recomFightingLab = clscast(self.lUiLayer:getWidgetByName("txtTJZhanliValue"), "Label");
        -- 获取地图额外信息
        local curMapExtInfo = g_lglobal.lGetMapExtraInfo(mapInfo.id, self:getCurLevel());
        if curMapExtInfo ~= nil then
            recomFightingLab:setText(curMapExtInfo.recom_combat);
        end
    end

    -- 队伍战力
    local myTeamFight = clscast(self.lUiLayer:getWidgetByName("txtTeamZhanliValue"), "Label");
    local teamFightVal = g_lglobal:getAccount():getPlayer():getFighting();
    myTeamFight:setText(teamFightVal);
end

-- 判断是否是活动
function LSceneBossmapCreateTeam:lIsHuoDong()
    local iMapId = self:getCurMapId();
    local mapInfo = g_lglobal:getMapInfoById(iMapId);
    if mapInfo ~= nil then
        if mapInfo.mapType == DEF_MAP_TYPE_BOSSMAP and mapInfo.chapterType == DEF_CHAPTER_TYPE_CHRISTMAS then
            return true;
        end
    end
    return false;
end

function LSceneBossmapCreateTeam:lOnExit()
    self:removeNetEventListener(MAIN_ACCOUNT, ACCOUNT_KuafuSynOk);
end 

LSceneList[g_lglobal.SCENEID_BOSSMAP_CREATETEAM] = LSceneBossmapCreateTeam;


-- endregion
