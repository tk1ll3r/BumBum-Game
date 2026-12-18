-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LSceneRankList = class('LSceneRankList', function()
    return clscast(clscast(DNDSceneRanklist:scene(g_lglobal.SCENEID_RANKINGS), "CCNode"):getChildByTag(g_lglobal.SCENEID_RANKINGS), "DNDSceneRanklist");
end )

-- 初始化函数
function LSceneRankList:lInit()
    self.iUpdateScheduleTime = 0
    self:AddNetEventListener(MAIN_QUALIFYING, QUALIFYING_MyRankInfoOk);
    self:AddNetEventListener(MAIN_QUALIFYING, QUALIFYING_GetTTRankList);
    self:AddNetEventListener(MAIN_QUALIFYING, QUALIFYING_GetFightingRankList);
    -- 战力网络监听
    self:AddNetEventListener(MAIN_QUALIFYING, QUALIFYING_GetGoldRankList);
    -- 财富网络监听
    self:AddNetEventListener(MAIN_QUALIFYING, QUALIFYING_GetGlobalFightingRankList);
    self:AddNetEventListener(MAIN_QUALIFYING, QUALIFYING_GetKillerRankList);
    -- 设置系统刷新时间
    local timeDispose = LLoginDispose.new();
    timeDispose:lSetSysRefTime(self);

    -- 清除排行榜数据缓存
    local key = "SYS_RefTime_Rank";
    local time = DNDUiHelper:getIntegerForKey(key);
    if (timeDispose:lCountRefTimes() > time) then
        g_lglobal:lClearRankListCache();
    end

    local params = g_lglobal:getGotoSceneParams()
    if params.paramC == -1001 then
        -- 杀人榜
        self.iRankMode = 1
        g_lglobal.tZLRankListCache = g_lglobal.tZLRankListCacheDay;
        g_lglobal.tCFRankListCache = g_lglobal.tZLRankListCacheWeek;
        g_lglobal.tZLRankListCacheDay = { }
        g_lglobal.tZLRankListCacheWeek = { }
    else
        -- 排行榜
        self.iRankMode = 0
        g_lglobal.tZLRankListCache = g_lglobal.tZLRankListCacheMain;
        g_lglobal.tCFRankListCache = g_lglobal.tCFRankListCacheMain;
        g_lglobal.tZLRankListCacheMain = { }
        g_lglobal.tCFRankListCacheMain = { }
    end
end

local m = LSceneRankList;
m.iRankNum = 0;
m.tTabPanel = nil; -- 切换面板
m.tTabSubPanel = nil; -- 切换子面板
m.tTTListView = nil; -- 天梯listView
m.tZLListView = nil; -- 战力listView
m.tCFListView = nil; -- 财富listView
m.iTTCurPageNo = 0; -- 天梯当前页
m.iTTTotlePageNo = 1;   -- 天梯总页数
m.iZLCurPageNo = 0; -- 战力当前页
m.iZLTotlePageNo = 1;
m.iCFCurPageNo = 0; -- 财富当前页
m.iCFTotlePageNo = 1;
m.pListItemTmp = nil; -- 列表item
m.bIsTTFirst = true;  -- 天梯是否第一次加载
m.bIsZLFirst = true;  -- 战力是否第一次加载
m.bIsCFFirst = true;  -- 财富是否第一次加载
m.bIsLoading = false; -- 天梯网络加载中
m.bIsLoadingZL = false;  -- 战力网络加载中
m.bIsLoadingCF = false;  -- 财富网络加载中
m.tRankListCache = { };  -- 天梯排行榜列表缓存
m.tRankListCacheZL = { }; -- 战力排行榜列表缓存
m.tRankListCacheCF = { }; -- 财富排行榜列表缓存
m.iUpdateSchedule = 0;
m.iUpdateScheduleZL = 0;
m.iUpdateScheduleCF = 0;
m.iCurLoadedItemIndex = 0; -- 天梯当前页载入的item索引
m.iCurLoadedItemIndexZL = 0; -- 战力当前页载入的item索引
m.iCurLoadedItemIndexCF = 0; -- 财富当前页载入的item索引
m.iUpdateScheduleTime = 0; -- 刷新时间

m.iUpdataPvp = 0

-- 全球战力 相关参数
m.pConFrightList = nil;
m.iWFPageIndex = 0;
m.iWfTotalPage = 0;
m.bIsLoad = false;

-- 排行榜模式
m.iRankMode = 0

m.tMsgUuid = { };

function LSceneRankList:lOnNetRecv(buf)
    if buf.iMainType == MAIN_QUALIFYING then
        if buf.iSubType == QUALIFYING_MyRankInfoOk then
            -- 有关红点提示设置 试炼的次数
            self:lSetPvpRedDotData(buf);
            -- 获取排名
            self.iRankNum = buf.iMyRankAll;
        elseif buf.iSubType == QUALIFYING_GetTTRankList then
            --            local pData = clscast(buf, 'CCObject'):retain();
            self:lReceiveRankingList(buf, true);
        elseif buf.iSubType == QUALIFYING_GetFightingRankList then
            self:lReceiveRankingListZL(buf, true);
            if (buf.bPageNo == 1) then
                if (#buf.tNames > 0) then
                    g_lglobal:lSetRanKingFristName(buf.tNames[1]);
                end
            end
        elseif buf.iSubType == QUALIFYING_GetGoldRankList then
            self:lReceiveRankingListCF(buf, true);

        elseif buf.iSubType == QUALIFYING_GetGlobalFightingRankList then
            self:lLoadList(buf);

            -- 杀手榜
        elseif buf.iSubType == QUALIFYING_GetKillerRankList then
            if buf.iType == 1 then
                self:lReceiveRankingListZL(buf, true);
            elseif buf.iType == 2 then
                self:lReceiveRankingListCF(buf, true);
            end

            if (buf.bPageNo == 1) then
                if (#buf.tNames <= 0) then
                    local fun = function(panel, tag, str)
                        local challengeBtn = _.getButtonByName(panel, 'btnLQJL_tz')
                        challengeBtn:setVisible(false)
                        challengeBtn:setTouchEnabled(false)
                    end
                    if buf.itype == 1 then
                        fun(self.tTabSubPanel[3])
                    elseif buf.itype == 2 then
                        fun(self.tTabSubPanel[4])
                    end
                end
            end
        end
    end
end

-- 有关红点提示设置 试炼的次数
function LSceneRankList:lSetPvpRedDotData(buf)
    if (buf.bHasReward == true) then
        g_lglobal.tRedDotHintFunctionState['iRankingDraw'] = 2;
    else
        if (buf.iMyScore > 0) then
            g_lglobal.tRedDotHintFunctionState['iRankingDraw'] = 1;
        end
    end
end

function LSceneRankList:lOnEnter()
    self:removeNetEventListener(MAIN_ROOM, ROOM_MakePairOk)
    -- 回调--
    -- 领奖按钮的回调
    local onRewardBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal.tRedDotHintFunctionState['iRankingDraw'] = 1;
            local pData = LNetGetReward.new();
            pData.iRewardType = 3;
            self:refreshMoneyBar()
            self:lDrawOKShow();
            local getAwardBtn = self:getPUILayer():getWidgetByName('btnLQJL');
            getAwardBtn:setVisible(false);
            getAwardBtn:setTouchEnabled(false)
            local pDarwOkaward = self:getPUILayer():getWidgetByName('txtHasAwardTip');
            pDarwOkaward:setVisible(true);
            lSend(pData, self, false);

            -- local pLab
        end
    end
    -- 获取 排行版的 的cocoui
    local pUILayer = self:getPUILayer();
    -- 领奖按钮
    local pRewardBtn = pUILayer:getWidgetByName('btnLQJL');
    if (pRewardBtn ~= nil) then
        pRewardBtn:addTouchEventListener(onRewardBtn);
    end

    -- 选项卡面板
    self:lGetTabPanelNode();

    self:lInitCon();
    self:lShowRefshTiem();
    self:InitKiller();
end


function LSceneRankList:InitKiller()
    -- 杀手榜
    if self.iRankMode == 1 then
        local onBtn = function(pSend, iType)
            if iType ~= TOUCH_EVENT_ENDED then return end
            self:lOnChallengeBtn(pSend:getTag())
        end

        local fun = function(panel, tag, str)
            local fnt1 = _.getLabelBMFontByName(panel, 'fntWdjf')
            local fnt2 = _.getLabelBMFontByName(panel, 'fntWdpm_0')
            local fntKiller = _.getLabelBMFontByName(panel, 'fntWdjs')
            local varRank = _.getLabelAtlasByName(panel, 'nlb_Myranking' .. str)
            local challengeBtn = _.getButtonByName(panel, 'btnLQJL_tz')
            fnt1:setVisible(false)
            fnt2:setVisible(false)
            fntKiller:setVisible(true)
            varRank:setVisible(false)
            challengeBtn:setVisible(true)
            challengeBtn:setTouchEnabled(true)
            challengeBtn:addTouchEventListener(onBtn)
            challengeBtn:setTag(tag)
        end

        fun(self.tTabSubPanel[3], 1, 'ZL')
        fun(self.tTabSubPanel[4], 2, 'CF')
    end
end

function LSceneRankList:lInitCon()
    local pUILayer = self:getPUILayer();
    self.pTemplatePanlenA = clscast(pUILayer:getWidgetByName('imgQQRankItem'), 'ImageView')
    self.pTemplatePanlenB = clscast(pUILayer:getWidgetByName('imgQQRankItem_self'), 'ImageView')
    local pTimeKiller = pUILayer:getWidgetByName('imgDiziTime')
    pTimeKiller:setVisible(false)


    if self.iRankMode == 0 then
        local pPanCon3 = pUILayer:getWidgetByName('panelCon03');
        self.pConFrightList = _.getListViewByName(pPanCon3, 'ListView_GHpaihang')
        self.pConFrightList:addEventListenerScrollView(self:lScroListView())

        local isShow = g_lglobal.tSDKConfig.SDK_SHOWSPANPVP;
        if isShow == false then
            local tab4 = pUILayer:getWidgetByName('chbTabBtn04');
            tab4:setVisible(false);
            tab4:setTouchEnabled(false);
            local tab2 = pUILayer:getWidgetByName('chbTabBtn02');
            local tab5 = pUILayer:getWidgetByName('chbTabBtn05');
            tab2:setPositionY(tab2:getPositionY() + 87);
            tab5:setPositionY(tab5:getPositionY() + 87);
        end
    else
        -- 杀手榜
        local tab1 = pUILayer:getWidgetByName('chbTabBtn01')
        local tab2 = pUILayer:getWidgetByName('chbTabBtn02')
        local tab4 = pUILayer:getWidgetByName('chbTabBtn04')
        local tab5 = pUILayer:getWidgetByName('chbTabBtn05')
        local imgPHB = pUILayer:getWidgetByName('imgPHBtaitou1')
        local rankName = _.getLabelBMFontByName(imgPHB, 'BitmapLabel_106')
        tab2:setPositionY(tab2:getPositionY() + 87)
        tab4:setTouchEnabled(false)
        tab5:setTouchEnabled(false)
        tab4:setVisible(false)
        tab5:setVisible(false)

        fntA1 = _.getLabelBMFontByName(tab1, 'chbFontHY01')
        fntB1 = _.getLabelBMFontByName(tab1, 'chbFontHY02')
        fntA2 = _.getLabelBMFontByName(tab2, 'chbFontHY01')
        fntB2 = _.getLabelBMFontByName(tab2, 'chbFontHY02')

        local dayStr = g_lglobal:getClientText("E_SS_RANK_DAY")
        local week = g_lglobal:getClientText("E_SS_RANK_WEEK")
        local name = g_lglobal:getClientText("E_SS_RANK_NAME")
        fntA1:setText(dayStr)
        fntB1:setText(dayStr)
        fntA2:setText(week)
        fntB2:setText(week)
        rankName:setText(name)

        -- 时间
        local pPanelZi = pUILayer:getWidgetByName('Panel_Zi')
        local pPanelZiTime = _.getLabelByName(pPanelZi, 'labTips7')
        pPanelZi:setVisible(true)
        pPanelZiTime:setText(g_lglobal.tSDKConfig.SDK_PVP_TIME)

        local pUpdateZi = pUILayer:getWidgetByName('labTips4')
        local pTimeZi = pUILayer:getWidgetByName('labTips5')
        pTimeZi:setScale(0)
        pUpdateZi:setScale(0)

        -- 活动倒计时
        pTimeKiller:setVisible(true)
        self.pSkillPvpTime = _.getLabelBMFontByName(pTimeKiller, 'fntZi_0')
        self:lOpenKillerPvp()
        self:lDisposeMsg()
    end
end

-- 选项卡面板
function LSceneRankList:lGetTabPanelNode()
    local pUILayer = self:getPUILayer();

    if self.tTabPanel == nil then
        self.tTabPanel = { };
        for i = 1, 3 do
            self.tTabPanel[i] = clscast(pUILayer:getWidgetByName("panelCon0" .. i), 'Layout');
        end
    end

    if self.tTabSubPanel == nil then
        self.tTabSubPanel = { };
        -- 1竞技，2天梯，3战力，4财富
        self.tTabSubPanel[1] = clscast(pUILayer:getWidgetByName("img9Phbdi"), 'ImageView');
        self.tTabSubPanel[2] = clscast(pUILayer:getWidgetByName("img9PhTianti"), 'ImageView');
        self.tTabSubPanel[3] = clscast(pUILayer:getWidgetByName("img9Phzhanli"), 'ImageView');
        self.tTabSubPanel[4] = clscast(pUILayer:getWidgetByName("img9Phcaifu"), 'ImageView');
    end

    -- 天梯listview
    if self.tTTListView == nil then
        self.tTTListView = clscast(pUILayer:getWidgetByName("listviewTTRank"), 'ListView');
    end
    -- 战力listview
    if self.tZLListView == nil then
        self.tZLListView = clscast(pUILayer:getWidgetByName("listviewZLRank"), 'ListView');
    end
    -- 财富listview
    if self.tCFListView == nil then
        self.tCFListView = clscast(pUILayer:getWidgetByName("listviewCFRank"), 'ListView');
    end

    -- listview item
    if self.pListItemTmp == nil then
        self.pListItemTmp = clscast(pUILayer:getWidgetByName("imgRankItem_self"), 'ImageView');
    end
end

-- 切换tab
function LSceneRankList:lOnTabChange(index, oldIndex)
    if self.iRankMode == 1 then
        if index == 0 then
            self:lShowRefshTiem()
        elseif index == 1 then
            self:lShowRefshTiemWeek()
        end
    end

    -- 确保获取到节点
    self:lGetTabPanelNode();
    local pUILayer = self:getPUILayer();

    if (index == 0) then
        -- 战力
        self.tTabPanel[1]:setScale(1);
        self.tTabPanel[1]:setVisible(true);
        self.tTabPanel[2]:setScale(0);
        self.tTabPanel[2]:setVisible(false);
        self.tTabPanel[3]:setScale(0);
        self.tTabPanel[3]:setVisible(false);
        self.tTabSubPanel[1]:setScale(0);
        self.tTabSubPanel[1]:setVisible(false);
        self.tTabSubPanel[2]:setScale(0);
        self.tTabSubPanel[2]:setVisible(false);
        self.tTabSubPanel[3]:setScale(1);
        self.tTabSubPanel[3]:setVisible(true);
        self.tTabSubPanel[4]:setScale(0);
        self.tTabSubPanel[4]:setVisible(false);
        if self.bIsZLFirst then
            self.iZLCurPageNo = 1;
            local notListTip = clscast(pUILayer:getWidgetByName("skill_yanwu"), 'ImageView');
            local pShadow = clscast(pUILayer:getWidgetByName("imgjueseying"), 'ImageView');
            local pHero = clscast(pUILayer:getWidgetByName("imgjuese01"), 'ImageView');
            notListTip:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png");
            notListTip:setVisible(true);
            if (pHero:getNodeByTag(7777) == nil) then
                pShadow:setVisible(true);
            end
            self:lGetZLListByPage(self.iZLCurPageNo);
        else
            if (table.maxn(g_lglobal.tZLRankListCache) == 0 or g_lglobal.tZLRankListCache[1].bTotalpage == 0) then
                local notListTip = clscast(pUILayer:getWidgetByName("skill_yanwu"), 'ImageView');
                local pShadow = clscast(pUILayer:getWidgetByName("imgjueseying"), 'ImageView');
                local pHero = clscast(pUILayer:getWidgetByName("imgjuese01"), 'ImageView');
                notListTip:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png");
                notListTip:setVisible(true);
                if (pHero:getNodeByTag(7777) == nil) then
                    pShadow:setVisible(true);
                end
            end
        end

    elseif (index == 1) then
        -- 财富
        self.tTabPanel[1]:setScale(1);
        self.tTabPanel[1]:setVisible(true);
        self.tTabPanel[2]:setScale(0);
        self.tTabPanel[2]:setVisible(false)
        self.tTabPanel[3]:setScale(0);
        self.tTabPanel[3]:setVisible(false);
        self.tTabSubPanel[1]:setScale(0);
        self.tTabSubPanel[1]:setVisible(false);
        self.tTabSubPanel[2]:setScale(0);
        self.tTabSubPanel[2]:setVisible(false);
        self.tTabSubPanel[3]:setScale(0);
        self.tTabSubPanel[3]:setVisible(false);
        self.tTabSubPanel[4]:setScale(1);
        self.tTabSubPanel[4]:setVisible(true);
        if self.bIsCFFirst then
            self.iCFCurPageNo = 1;
            local notListTip = clscast(pUILayer:getWidgetByName("skill_yanwu"), 'ImageView');
            local pShadow = clscast(pUILayer:getWidgetByName("imgjueseying"), 'ImageView');
            local pHero = clscast(pUILayer:getWidgetByName("imgjuese01"), 'ImageView');
            notListTip:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png");
            notListTip:setVisible(true);
            if (pHero:getNodeByTag(7777) == nil) then
                pShadow:setVisible(true);
            end
            self:lGetCFListByPage(self.iCFCurPageNo);
        else
            if (table.maxn(g_lglobal.tCFRankListCache) == 0 or g_lglobal.tCFRankListCache[1].bTotalpage == 0) then
                local notListTip = clscast(pUILayer:getWidgetByName("skill_yanwu"), 'ImageView');
                local pShadow = clscast(pUILayer:getWidgetByName("imgjueseying"), 'ImageView');
                local pHero = clscast(pUILayer:getWidgetByName("imgjuese01"), 'ImageView');
                notListTip:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png");
                notListTip:setVisible(true);
                if (pHero:getNodeByTag(7777) == nil) then
                    pShadow:setVisible(true);
                end
            end
        end

    elseif (index == 2) then
        -- 竞技
        self.tTabPanel[1]:setScale(1);
        self.tTabPanel[1]:setVisible(true);
        self.tTabPanel[2]:setScale(0);
        self.tTabPanel[2]:setVisible(false)
        self.tTabPanel[3]:setScale(0);
        self.tTabPanel[3]:setVisible(false);
        self.tTabSubPanel[1]:setScale(1);
        self.tTabSubPanel[1]:setVisible(true);
        self.tTabSubPanel[2]:setScale(0);
        self.tTabSubPanel[2]:setVisible(false);
        self.tTabSubPanel[3]:setScale(0);
        self.tTabSubPanel[3]:setVisible(false);
        self.tTabSubPanel[4]:setScale(0);
        self.tTabSubPanel[4]:setVisible(false);

    elseif (index == 3) then
        -- 天梯
        self.tTabPanel[1]:setScale(0);
        self.tTabPanel[1]:setVisible(false);
        self.tTabPanel[2]:setScale(0);
        self.tTabPanel[2]:setVisible(false)
        self.tTabPanel[3]:setScale(1);
        self.tTabPanel[3]:setVisible(true);
        self.tTabSubPanel[1]:setScale(0);
        self.tTabSubPanel[1]:setVisible(false);
        self.tTabSubPanel[2]:setScale(1);
        self.tTabSubPanel[2]:setVisible(true);
        self.tTabSubPanel[3]:setScale(0);
        self.tTabSubPanel[3]:setVisible(false);
        self.tTabSubPanel[4]:setScale(0);
        self.tTabSubPanel[4]:setVisible(false);

        self:lGetRankData();

    elseif (index == 4) then
        -- 工会
        self.tTabPanel[1]:setScale(0);
        self.tTabPanel[1]:setVisible(false);
        self.tTabPanel[2]:setScale(1);
        self.tTabPanel[2]:setVisible(true)
        self.tTabPanel[3]:setScale(0);
        self.tTabPanel[3]:setVisible(false);
    end

end

-- 获取天梯列表
function LSceneRankList:lGetTTListByPage(page)
    if self.pListItemTmp == nil or self.tTTListView == nil or self.iTTCurPageNo > self.iTTTotlePageNo or self.bIsLoading == true then
        return;
    end

    -- 第一次加载
    if self.bIsTTFirst == true then
        self.bIsTTFirst = false;

        local lUpdate = function(dt)
            self:lUpdateListItem();
        end

        self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(lUpdate, 0, false);
    end

    self.bIsLoading = true;
    if (page <= #g_lglobal.tTTRankListCache) then
        self.bIsLoading = true;
        self:lReceiveRankingList(g_lglobal.tTTRankListCache[page], false);
    else
        -- 获取排行榜列表
        local pData = LNetGetTTRankList.new();
        pData.iPageNo = page;
        lSend(pData, self, false);
    end
    --    if page == 0 then
    --    else
    --    end
end

-- 更新列表
function LSceneRankList:lUpdateListItem()

    if self.bIsLoading == true and g_lglobal.tTTRankListCache[self.iTTCurPageNo] ~= nil then
        local pListData = g_lglobal.tTTRankListCache[self.iTTCurPageNo];
        local len = #pListData.tPlayerId;
        if self.iCurLoadedItemIndex <= len then
            local pItem = self:lCreateTTListItem(pListData, self.iCurLoadedItemIndex);

            self.tTTListView:pushBackCustomItem(pItem);

            if self.iCurLoadedItemIndex == len then
                self.bIsLoading = false;
                g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_UPDATERANKLISTOK);
            end

            self.iCurLoadedItemIndex = self.iCurLoadedItemIndex + 1;

        end
    end

end

-- 创建天梯列表item
function LSceneRankList:lCreateTTListItem(tData, index)
    local pItem = nil;

    if tData ~= nil then

        pItem = clscast(self.pListItemTmp:clone(), "ImageView");
        pItem:setEnabled(true);
        pItem:setTouchEnabled(true);

        if tData.tPlayerId[index] ~= g_lglobal:getAccount():getPlayer():getPlayerId() then
            -- 不是自己
            pItem:setColor(ccc3(255, 255, 255));
            -- 隐藏我标签
            local myLabImg = _.getImageViewByName(pItem, 'imgME');
            myLabImg:setVisible(false);
        end

        local topFlag = _.getImageViewByName(pItem, 'imgPM1');
        local top4Flag = _.getImageViewByName(pItem, 'imgPM4');
        local top5Flag = _.getImageViewByName(pItem, 'imgPM5');
        local imgSelected = _.getImageViewByName(pItem, 'imgPMDXZ');
        local labName = _.getLabelByName(pItem, 'txtWanjianamw');
        local labOrder = _.getLabelAtlasByName(pItem, 'nlbnumpm');
        local labLevel = _.getLabelAtlasByName(pItem, 'lablevel');
        local labAtk = _.getLabelAtlasByName(pItem, 'nlbnumzhanli1');
        local avatar = _.getImageViewByName(pItem, 'imgNvxiangs');
        -- 胜场文本
        local winsLab = _.getLabelBMFontByName(pItem, 'fntJifen');
        winsLab:setText(g_lglobal:getClientText("E_RANKLIST_WINS"));

        -- 积分
        local labScore = _.getLabelAtlasByName(pItem, 'nlbnumJiFen');

        pItem:setTag(tData.tPlayerId[index]);

        local order = tData.tRankings[index] -1;

        if order < 3 then

            labOrder:setStringValue(order + 1);
            labOrder:setVisible(false);

            if order > 0 then
                topFlag:loadTexture(string.format("imgPM%d.png", order + 1), UI_TEX_TYPE_PLIST);
            end

        elseif order < 5 then

            topFlag:setEnabled(false);
            labOrder:setStringValue(order + 1);
            labOrder:setVisible(false);

            if order == 3 then
                top4Flag:setVisible(true);
            end

            if order == 4 then
                top5Flag:setVisible(true);
            end

        else

            labOrder:setVisible(true);
            labOrder:setStringValue(order + 1);
            topFlag:setEnabled(false);

        end

        local avatarIcon = g_lglobal:getAvatarFileNameById(tData.tFaces[index], tData.tFaces[index]);

        if avatar ~= nil then
            avatar:loadTexture(avatarIcon);
        end

        labName:setText(tData.tNames[index]);
        labScore:setStringValue(tData.tScores[index]);
        imgSelected:setVisible(false);

    end

    return pItem;
end

function LSceneRankList:lOnTTListViewRolling()
    if self.tTTListView == nil then
        return;
    end

    local sonLayer = clscast(self.tTTListView:getInnerContainer(), 'CCNode');
    local sonY = sonLayer:getPositionY();

    if sonY < -380 or self.bIsLoading == true then
        return;
    end

    self.iTTCurPageNo = self.iTTCurPageNo + 1;

    self:lGetTTListByPage(self.iTTCurPageNo);
end

-- 天梯列表点击回调
function LSceneRankList:lOnTtListItemTouch(playerId)
    cclog("lOnTtListItemTouch::::::::::" .. playerId);
    local playerInfo = self:lGetPlayerInfoById(playerId);
    if playerInfo ~= nil then
        local pUILayer = self:getPUILayer();
        --        --玩家名称
        --        local nameTitleBg = clscast(pUILayer:getWidgetByName("img9minglan"), 'ImageView');
        --        local pNode = clscast(nameTitleBg:getParent(), 'Layout');
        --        local playerTitle = clscast(pNode:getNodeByTag(9999), 'DNDPlayerTitle');
        --        playerTitle:setName(playerInfo.tNames);
        -- 排名
        -- ##local rankLab = clscast(pUILayer:getWidgetByName("txtPlayerInfoNum2"), 'LabelAtlas');
        -- ##rankLab:setStringValue(playerInfo.tRankings);
    end
end

-- 接受列表数据
function LSceneRankList:lReceiveRankingList(pData, isBuff)
    if self.bIsLoading == true then
        self.iTTCurPageNo = pData.bPageNo;
        -- 保存缓存
        if (g_lglobal.tTTRankListCache[self.iTTCurPageNo] == nil and isBuff == true) then
            local tmpData = { };
            tmpData.tPlayerId = pData.tPlayerId;
            tmpData.tRankings = pData.tRankings;
            -- 排名
            tmpData.tNames = pData.tNames;
            -- 名称
            tmpData.bPageNo = pData.bPageNo;
            tmpData.bTotalpage = pData.bTotalpage;
            tmpData.tFaces = pData.tFaces;
            -- 头像
            tmpData.tScores = pData.tScores;
            -- 积分
            tmpData.iMyWinCount = pData.iMyWinCount;
            -- 我的胜场
            tmpData.iMyRank = pData.iMyRank;
            -- 我的排名

            g_lglobal.tTTRankListCache[self.iTTCurPageNo] = tmpData;
        end
        self.iCurLoadedItemIndex = 1;
        -- 获取 排行版的 的cocoui
        local pUILayer = self:getPUILayer();
        local myTtWinCount = clscast(pUILayer:getWidgetByName("nlbTTMyWin"), 'LabelAtlas');
        myTtWinCount:setStringValue(pData.iMyWinCount);
        local myTtRank = clscast(pUILayer:getWidgetByName("nlbTTMyranking"), 'LabelAtlas');
        myTtRank:setStringValue(pData.iMyRank);

        if self.iTTCurPageNo == 1 then
            self.iTTTotlePageNo = pData.bTotalpage;

            -- 如果没有排行榜
            local notListTip = clscast(pUILayer:getWidgetByName("skill_yanwu"), 'ImageView');
            local pShadow = clscast(pUILayer:getWidgetByName("imgjueseying"), 'ImageView');
            local pHero = clscast(pUILayer:getWidgetByName("imgjuese01"), 'ImageView');
            if self.iTTTotlePageNo == 0 then
                notListTip:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png");
                notListTip:setVisible(true);
                if (pHero:getNodeByTag(7777) == nil) then
                    pShadow:setVisible(true);
                end
            else
                notListTip:setVisible(false);
                pShadow:setVisible(false);
            end

        end
    end
end

-- 根据playerId获取玩家信息
function LSceneRankList:lGetPlayerInfoById(playerId)

    local playerInfo = nil;

    for k, v in pairs(g_lglobal.tTTRankListCache) do
        local pData = v;
        for k2, v2 in pairs(pData.tPlayerId) do
            if pData.tPlayerId[k2] == playerId then
                playerInfo = { };
                playerInfo.tPlayerId = pData.tPlayerId[k2];
                playerInfo.tRankings = pData.tRankings[k2];
                -- 排名
                playerInfo.tNames = pData.tNames[k2];
                -- 名称
                playerInfo.bPageNo = pData.bPageNo;
                playerInfo.bTotalpage = pData.bTotalpage;
                playerInfo.tFaces = pData.tFaces[k2];
                -- 头像
                playerInfo.tScores = pData.tScores[k2];
                -- 积分

                break;
            end
        end

    end

    return playerInfo;
end

-- 根据玩家id获取天梯列表玩家名称
function LSceneRankList:lGetPlayerNameById(playerId)
    local playerName = "";
    local playerInfo = self:lGetPlayerInfoById(playerId);
    if playerInfo ~= nil then
        playerName = playerInfo.tNames;
    end
    return playerName;
end

function LSceneRankList:lDrawOKShow()
    --[[
    local drawInfo = LLayerDraw.new();
    drawInfo:lDrawOKShow(self, 1);
    --]]
    AwardInfo = g_lglobal:getRankAwardInfo(self.iRankNum);
    if (AwardInfo ~= nil) then
        local pLayer = LLayerSignInDraw.new();
        pLayer:lDrawOKShowByBoxId(self, AwardInfo.iBoxId);
    end
end

function LSceneRankList:lOnExit()

    if self.iRankMode == 1 then
        -- 杀人榜
        g_lglobal.tZLRankListCacheDay = g_lglobal.tZLRankListCache
        g_lglobal.tZLRankListCacheWeek = g_lglobal.tCFRankListCache
    else
        -- 排行榜
        g_lglobal.tZLRankListCacheMain = g_lglobal.tZLRankListCache
        g_lglobal.tCFRankListCacheMain = g_lglobal.tCFRankListCache
    end

    g_lglobal.tZLRankListCache = { }
    g_lglobal.tCFRankListCache = { }

    self:removeNetEventListener(MAIN_QUALIFYING, QUALIFYING_MyRankInfoOk);
    self:removeNetEventListener(MAIN_QUALIFYING, QUALIFYING_GetGlobalFightingRankList);
    self:removeNetEventListener(MAIN_QUALIFYING, QUALIFYING_GetKillerRankList);
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
    end
    if self.iUpdateScheduleZL > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateScheduleZL);
    end
    if self.iUpdateScheduleCF > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateScheduleCF);
    end

    if self.iUpdateScheduleTime > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateScheduleTime);
        self.iUpdateScheduleTime = 0;
    end

    if self.iUpdataPvp > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdataPvp);
        self.iUpdataPvp = 0;
    end

    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = { }
end 

-----------------------------------------------战力部分------------------------------------------------------
function LSceneRankList:lReceiveRankingListZL(pData, isBuff)
    if self.bIsLoadingZL == true then
        self.iZLCurPageNo = pData.bPageNo;
        -- 战力排行保存缓存
        if (g_lglobal.tZLRankListCache[self.iZLCurPageNo] == nil and isBuff == true) then
            local tmpData = { };
            tmpData.tPlayerId = pData.tPlayerId;
            -- 玩家ID
            tmpData.tRankings = pData.tRankings;
            -- 玩家排名
            tmpData.tNames = pData.tNames;
            -- 玩家名称
            tmpData.bPageNo = pData.bPageNo;
            -- 当前页数
            tmpData.bTotalpage = pData.bTotalpage;
            -- 总的页数
            tmpData.tFaces = pData.tFaces;
            -- 玩家头像
            tmpData.tPower = pData.tPower;
            -- 玩家战力
            tmpData.iMyPower = pData.iMyPower;
            -- 我的战力
            tmpData.iMyRank = pData.iMyRank;
            -- 我的排名

            g_lglobal.tZLRankListCache[self.iZLCurPageNo] = tmpData;
        end
        self.iCurLoadedItemIndexZL = 1;

        -- 获取战力排行榜的UI
        local pUILayer = self:getPUILayer();
        local pMyPower = clscast(pUILayer:getWidgetByName("nlb_MyPower"), 'LabelAtlas');
        pMyPower:setStringValue(pData.iMyPower);
        local myZLRank = clscast(pUILayer:getWidgetByName("nlb_MyrankingZL"), 'LabelAtlas');
        myZLRank:setStringValue(pData.iMyRank);

        if self.iZLCurPageNo == 1 then
            self.iZLTotlePageNo = pData.bTotalpage;
            -- 如果没有排行榜
            local notListTip = clscast(pUILayer:getWidgetByName("skill_yanwu"), 'ImageView');
            local pShadow = clscast(pUILayer:getWidgetByName("imgjueseying"), 'ImageView');
            local pHero = clscast(pUILayer:getWidgetByName("imgjuese01"), 'ImageView');
            if self.iZLTotlePageNo == 0 then
                notListTip:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png");
                notListTip:setVisible(true);
                if (pHero:getNodeByTag(7777) == nil) then
                    pShadow:setVisible(true);
                end
            else
                notListTip:setVisible(false);
                pShadow:setVisible(false);
            end

        end
    end
end
function LSceneRankList:lGetZLListByPage(page)
    if self.pListItemTmp == nil or self.tZLListView == nil or self.iZLCurPageNo > self.iZLTotlePageNo or self.bIsLoadingZL == true then
        return;
    end

    -- 第一次加载
    if self.bIsZLFirst == true then
        self.bIsZLFirst = false;

        local lUpdate = function(dt)
            self:lUpdateListItemZL();
        end

        self.iUpdateScheduleZL = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(lUpdate, 0, false);
    end
    if (page <= #g_lglobal.tZLRankListCache) then
        self.bIsLoadingZL = true;
        self:lReceiveRankingListZL(g_lglobal.tZLRankListCache[page], false);
    else
        -- 获取战力排行榜列表
        self.bIsLoadingZL = true;

        -- 杀手榜
        if self.iRankMode == 1 then
            local pData = LNetGetSSRakList.new()
            pData.iPageNo = page;
            pData.iType = 1
            lSend(pData, self, false);
        else
            local pData = LNetGetZLRankList.new();
            pData.iPageNo = page;
            lSend(pData, self, false);
        end
    end
end
function LSceneRankList:lUpdateListItemZL()

    if self.bIsLoadingZL == true and g_lglobal.tZLRankListCache[self.iZLCurPageNo] ~= nil then
        local pListData = g_lglobal.tZLRankListCache[self.iZLCurPageNo];
        local len = #pListData.tPlayerId;
        if self.iCurLoadedItemIndexZL <= len then
            local pItem = self:lCreateZLListItem(pListData, self.iCurLoadedItemIndexZL);

            self.tZLListView:pushBackCustomItem(pItem);

            if self.iCurLoadedItemIndexZL == len then
                self.bIsLoadingZL = false;
                g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_UPDATEZLRANKLISTOK);
            end

            self.iCurLoadedItemIndexZL = self.iCurLoadedItemIndexZL + 1;

        end
    end

end

function LSceneRankList:lCreateZLListItem(tData, index)
    local pItem = nil;

    if tData ~= nil then

        pItem = clscast(self.pListItemTmp:clone(), "ImageView");
        pItem:setEnabled(true);
        pItem:setTouchEnabled(true);

        -- 如果不是自己，则影藏“我”标签
        if tData.tPlayerId[index] ~= g_lglobal:getAccount():getPlayer():getPlayerId() then
            pItem:setColor(ccc3(255, 255, 255));
            local myLabImg = _.getImageViewByName(pItem, 'imgME');
            -- “我”标签
            myLabImg:setVisible(false);
        end

        local topFlag = _.getImageViewByName(pItem, 'imgPM1');
        -- 第一名名次数值显示
        local top4Flag = _.getImageViewByName(pItem, 'imgPM4');
        -- 第四名名次数值显示
        local top5Flag = _.getImageViewByName(pItem, 'imgPM5');
        -- 第五名名次数值显示
        local imgSelected = _.getImageViewByName(pItem, 'imgPMDXZ');
        -- 是否选中的边框显示
        local labName = _.getLabelByName(pItem, 'txtWanjianamw');
        -- 玩家名字标签
        local labOrder = _.getLabelAtlasByName(pItem, 'nlbnumpm');
        -- 五名以外的名次数值显示
        local avatar = _.getImageViewByName(pItem, 'imgNvxiangs');
        -- 玩家头像显示
        local labZhanli = _.getLabelByName(pItem, 'fntZhanli');
        -- “战力”文字标签
        local labAtkZhanli = _.getLabelAtlasByName(pItem, 'nlbZhanli');
        -- 战力数字标签
        local labJifen = _.getLabelByName(pItem, 'fntJifen');
        -- “竞技积分”文字标签
        local labAtkJifen = _.getLabelAtlasByName(pItem, 'nlbnumJiFen');
        -- 竞技积分数字标签
        local labCaifu = _.getLabelByName(pItem, 'fntCaifu');
        -- “财富”文字标签
        local labAtkCaifu = _.getLabelAtlasByName(pItem, 'nlbCaifu');
        -- 财富数字标签
        local labJs = _.getLabelByName(pItem, 'fntjs');
        -- “竞技积分”文字标签

        labJifen:setVisible(false);
        labAtkJifen:setVisible(false);
        labZhanli:setVisible(true);
        labAtkZhanli:setVisible(true);

        if self.iRankMode == 1 then
            labZhanli:setVisible(false)
            labJs:setVisible(true)
        end

        pItem:setTag(tData.tPlayerId[index]);
        -- 将tag设置为玩家的ID

        local order = tData.tRankings[index] -1;
        -- 将排名减1主要是为了和C++的代码对应，因为在给列表项添加点击事件监听是在C++中执行的

        if order < 3 then
            labOrder:setStringValue(order + 1);
            labOrder:setVisible(false);
            if order > 0 then
                topFlag:loadTexture(string.format("imgPM%d.png", order + 1), UI_TEX_TYPE_PLIST);
            end

        elseif order < 5 then
            topFlag:setEnabled(false);
            labOrder:setStringValue(order + 1);
            labOrder:setVisible(false);
            if order == 3 then
                top4Flag:setVisible(true);
            end
            if order == 4 then
                top5Flag:setVisible(true);
            end

        else

            labOrder:setVisible(true);
            labOrder:setStringValue(order + 1);
            topFlag:setEnabled(false);

        end

        local avatarIcon = g_lglobal:getAvatarFileNameById(tData.tFaces[index], tData.tFaces[index]);

        if avatar ~= nil then
            avatar:loadTexture(avatarIcon);
        end

        labName:setText(tData.tNames[index]);
        labAtkZhanli:setStringValue(tData.tPower[index]);
        imgSelected:setVisible(false);

    end

    return pItem;
end
function LSceneRankList:lOnZLListViewRolling()
    if self.tZLListView == nil then
        return;
    end

    local sonLayer = clscast(self.tZLListView:getInnerContainer(), 'CCNode');
    local sonY = sonLayer:getPositionY();
    if sonY < -380 or self.bIsLoadingZL == true then
        -- sonY<-380表示从第一项处再向下拉380个像素单位的时候就拉不动了，有一个弹性的效果
        return;
    end
    self.iZLCurPageNo = self.iZLCurPageNo + 1;
    self:lGetZLListByPage(self.iZLCurPageNo);
end
function LSceneRankList:lGetPlayerNameByIdZL(playerId)
    local playerName = "";
    for k, v in pairs(g_lglobal.tZLRankListCache) do
        local pData = v;
        for k2, v2 in pairs(pData.tPlayerId) do
            if pData.tPlayerId[k2] == playerId then
                playerName = pData.tNames[k2];
                -- 名称
                break;
            end
        end

    end
    return playerName;
end
-----------------------------------------------财富部分------------------------------------------------------
function LSceneRankList:lReceiveRankingListCF(pData, isBuff)
    if self.bIsLoadingCF == true then
        self.iCFCurPageNo = pData.bPageNo;
        -- 保存缓存
        if (g_lglobal.tCFRankListCache[self.iCFCurPageNo] == nil and isBuff == true) then
            local tmpData = { };
            tmpData.tPlayerId = pData.tPlayerId;
            -- 玩家ID
            tmpData.tRankings = pData.tRankings;
            -- 排名
            tmpData.tNames = pData.tNames;
            -- 玩家名称
            tmpData.bPageNo = pData.bPageNo;
            -- 当前页数
            tmpData.bTotalpage = pData.bTotalpage;
            -- 总的页数
            tmpData.tFaces = pData.tFaces;
            -- 玩家头像
            tmpData.tTreasure = pData.tTreasure;
            -- 玩家财富
            tmpData.iMyTreasure = pData.iMyTreasure;
            -- 我的财富
            tmpData.iMyRank = pData.iMyRank;
            -- 我的排名

            g_lglobal.tCFRankListCache[self.iCFCurPageNo] = tmpData;
        end

        self.iCurLoadedItemIndexCF = 1;
        -- 获取 排行版的 的cocoui
        local pUILayer = self:getPUILayer();
        local pMyTreasure = clscast(pUILayer:getWidgetByName("nlb_MyTreasure"), 'LabelAtlas');
        pMyTreasure:setStringValue(pData.iMyTreasure);
        local myRank = clscast(pUILayer:getWidgetByName("nlb_MyrankingCF"), 'LabelAtlas');
        myRank:setStringValue(pData.iMyRank);

        if self.iCFCurPageNo == 1 then
            self.iCFTotlePageNo = pData.bTotalpage;

            -- 如果没有排行榜
            local notListTip = clscast(pUILayer:getWidgetByName("skill_yanwu"), 'ImageView');
            local pShadow = clscast(pUILayer:getWidgetByName("imgjueseying"), 'ImageView');
            local pHero = clscast(pUILayer:getWidgetByName("imgjuese01"), 'ImageView');
            if self.iCFTotlePageNo == 0 then
                notListTip:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png");
                notListTip:setVisible(true);
                if (pHero:getNodeByTag(7777) == nil) then
                    pShadow:setVisible(true);
                end
            else
                notListTip:setVisible(false);
                pShadow:setVisible(false);
            end

        end
    end
end
function LSceneRankList:lGetCFListByPage(page)
    if self.pListItemTmp == nil or self.tCFListView == nil or self.iCFCurPageNo > self.iCFTotlePageNo or self.bIsLoadingCF == true then
        return;
    end

    -- 第一次加载
    if self.bIsCFFirst == true then
        self.bIsCFFirst = false;

        local lUpdate = function(dt)
            self:lUpdateListItemCF();
        end

        self.iUpdateScheduleCF = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(lUpdate, 0, false);
    end
    if (page <= #g_lglobal.tCFRankListCache) then
        self.bIsLoadingCF = true;
        self:lReceiveRankingListCF(g_lglobal.tCFRankListCache[page], false);
    else
        -- 杀手榜
        if self.iRankMode == 1 then
            self.bIsLoadingCF = true;
            local pData = LNetGetSSRakList.new()
            pData.iPageNo = page;
            pData.iType = 2
            lSend(pData, self, false);
        else
            -- 获取战力排行榜列表
            self.bIsLoadingCF = true;
            local pData = LNetGetCFRankList.new();
            pData.iPageNo = page;
            lSend(pData, self, false);
        end
    end
end
function LSceneRankList:lUpdateListItemCF()

    if self.bIsLoadingCF == true and g_lglobal.tCFRankListCache[self.iCFCurPageNo] ~= nil then
        local pListData = g_lglobal.tCFRankListCache[self.iCFCurPageNo];
        local len = #pListData.tPlayerId;
        if self.iCurLoadedItemIndexCF <= len then
            local pItem = self:lCreateCFListItem(pListData, self.iCurLoadedItemIndexCF);

            self.tCFListView:pushBackCustomItem(pItem);

            if self.iCurLoadedItemIndexCF == len then
                self.bIsLoadingCF = false;
                g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_UPDATECFRANKLISTOK);
            end

            self.iCurLoadedItemIndexCF = self.iCurLoadedItemIndexCF + 1;

        end
    end

end
function LSceneRankList:lCreateCFListItem(tData, index)
    local pItem = nil;

    if tData ~= nil then

        pItem = clscast(self.pListItemTmp:clone(), "ImageView");
        pItem:setEnabled(true);
        pItem:setTouchEnabled(true);

        -- 如果不是自己，则影藏“我”标签
        if tData.tPlayerId[index] ~= g_lglobal:getAccount():getPlayer():getPlayerId() then
            pItem:setColor(ccc3(255, 255, 255));
            local myLabImg = _.getImageViewByName(pItem, 'imgME');
            -- “我”标签
            myLabImg:setVisible(false);
        end

        local topFlag = _.getImageViewByName(pItem, 'imgPM1');
        -- 第一名名次数值显示
        local top4Flag = _.getImageViewByName(pItem, 'imgPM4');
        -- 第四名名次数值显示
        local top5Flag = _.getImageViewByName(pItem, 'imgPM5');
        -- 第五名名次数值显示
        local imgSelected = _.getImageViewByName(pItem, 'imgPMDXZ');
        -- 是否选中的边界框显示
        local labName = _.getLabelByName(pItem, 'txtWanjianamw');
        -- 玩家名字标签
        local labOrder = _.getLabelAtlasByName(pItem, 'nlbnumpm');
        -- 五名以外的名次数值显示
        local avatar = _.getImageViewByName(pItem, 'imgNvxiangs');
        -- 玩家头像显示
        local labZhanli = _.getLabelByName(pItem, 'fntZhanli');
        -- “战力”文字标签
        local labAtkZhanli = _.getLabelAtlasByName(pItem, 'nlbZhanli');
        -- 战力数字标签
        local labJifen = _.getLabelByName(pItem, 'fntJifen');
        -- “竞技积分”文字标签
        local labAtkJifen = _.getLabelAtlasByName(pItem, 'nlbnumJiFen');
        -- 竞技积分数字标签
        local labCaifu = _.getLabelByName(pItem, 'fntCaifu');
        -- “财富”文字标签
        local labAtkCaifu = _.getLabelAtlasByName(pItem, 'nlbCaifu');
        -- 财富数字标签
        local labJs = _.getLabelByName(pItem, 'fntjs');
        -- “竞技积分”文字标签

        labJifen:setVisible(false);
        labAtkJifen:setVisible(false);
        labCaifu:setVisible(true);
        labAtkCaifu:setVisible(true);

        if self.iRankMode == 1 then
            labCaifu:setVisible(false)
            labJs:setVisible(true)
        end

        pItem:setTag(tData.tPlayerId[index]);

        local order = tData.tRankings[index] -1;

        if order < 3 then
            labOrder:setStringValue(order + 1);
            labOrder:setVisible(false);
            if order > 0 then
                topFlag:loadTexture(string.format("imgPM%d.png", order + 1), UI_TEX_TYPE_PLIST);
            end

        elseif order < 5 then
            topFlag:setEnabled(false);
            labOrder:setStringValue(order + 1);
            labOrder:setVisible(false);
            if order == 3 then
                top4Flag:setVisible(true);
            end
            if order == 4 then
                top5Flag:setVisible(true);
            end

        else

            labOrder:setVisible(true);
            labOrder:setStringValue(order + 1);
            topFlag:setEnabled(false);

        end

        local avatarIcon = g_lglobal:getAvatarFileNameById(tData.tFaces[index], tData.tFaces[index]);

        if avatar ~= nil then
            avatar:loadTexture(avatarIcon);
        end

        labName:setText(tData.tNames[index]);
        labAtkCaifu:setStringValue(tData.tTreasure[index]);
        imgSelected:setVisible(false);

    end

    return pItem;
end
function LSceneRankList:lOnCFListViewRolling()
    if self.tCFListView == nil then
        return;
    end

    local sonLayer = clscast(self.tCFListView:getInnerContainer(), 'CCNode');
    local sonY = sonLayer:getPositionY();
    if sonY < -380 or self.bIsLoadingCF == true then
        return;
    end
    self.iCFCurPageNo = self.iCFCurPageNo + 1;
    self:lGetCFListByPage(self.iCFCurPageNo);
end
function LSceneRankList:lGetPlayerNameByIdCF(playerId)
    local playerName = "";
    for k, v in pairs(g_lglobal.tCFRankListCache) do
        local pData = v;
        for k2, v2 in pairs(pData.tPlayerId) do
            if pData.tPlayerId[k2] == playerId then
                playerName = pData.tNames[k2];
                -- 名称
                break;
            end
        end

    end
    return playerName;
end



-- 获取数据
function LSceneRankList:lGetRankData()
    if ((self.iWFPageIndex + 1) <= self.iWfTotalPage) or(self.iWFPageIndex == 0) then

        self.bIsLoad = false;

        local pData = LNetWorldFrightRank.new();
        pData.iPageIndex = self.iWFPageIndex + 1
        pData.iType = 1
        lSend(pData, self, true);

        cclog("getdata page = %d .....", self.iWFPageIndex + 1)
    end
end

-- 加载列表
function LSceneRankList:lLoadList(tRankData)
    local listView = self.pConFrightList;

    for k, v in pairs(tRankData.tRank) do
        local t = { };
        t.rank = tRankData.tRank[k];
        t.headId = tRankData.tHeadId[k];
        t.name = tRankData.tName[k];
        t.GuildName = tRankData.tGuildName[k];
        t.winDot = tRankData.tWinDot[k];
        t.playerId = tRankData.tPlayerId[k];
        t.areaId = tRankData.tAreaId[k];
        t.areaCode = tRankData.tAreaCode[k];
        local item = self:lWFrightCreateItme(t, tag);
        listView:pushBackCustomItem(item);
    end

    listView:refreshView()

    self.iWFPageIndex = tRankData.iPageIndex;
    self.iWfTotalPage = tRankData.iTotalPage;
    self.bIsLoad = true

end

function LSceneRankList:lScroListView()
    return function(pSend, iType)
        local item = clscast(pSend, 'ListView'):getInnerContainer();
        local iY = clscast(item, 'CCNode'):getPositionY();
        local tag = pSend:getTag()
        if (iY < -260) or self.bIsLoad == false then return; end
        self.bIsLoad = false
        self:lGetRankData()
    end
end

-- 创建 item
function LSceneRankList:lWFrightCreateItme(tData)
    local item = nil;
    local areaId = DNDUtil:getAreaId();

    if areaId == tData.areaId and tData.playerId == g_lglobal:getAccount():getPlayer():getPlayerId() then
        item = self.pTemplatePanlenB:clone();
    else
        item = self.pTemplatePanlenA:clone();
    end

    local rankA = _.getImageViewByName(item, 'imgPM1');
    local rankB = _.getLabelAtlasByName(item, 'Rank');
    local name = _.getLabelByName(item, 'txtWanjianamw');
    local guildName = _.getLabelByName(item, 'txtWanjianamw_gh');
    local pWinDot = _.getLabelAtlasByName(item, 'nlbZhanli');

    local pAreaIcon = _.getImageViewByName(item, 'imgFlag');
    local pAreaTitle = _.getLabelByName(item, 'txtS');
    rankA:setVisible(false);
    rankB:setVisible(false);

    local tHead = { };
    for i = 1, 3 do
        local str = 'PanelWjtx' .. i;
        local node = _.getPanelByName(item, str);
        table.insert(tHead, node);
        node:setVisible(true);
    end

    if tData.rank > 3 then
        rankB:setVisible(true);
        rankB:setStringValue(tData.rank);
    else
        rankA:setVisible(true);
        local str = 'imgPM' .. tData.rank .. '.png';
        rankA:loadTexture(str, UI_TEX_TYPE_PLIST);
    end
    name:setText(tData.name);
    guildName:setText(tData.GuildName);
    pWinDot:setStringValue(tData.winDot);

    local tHeadId = string.split(tData.headId, ',');
    if tData.headId == "" then
        tHeadId = { };
    end
    for k, v in pairs(tHeadId) do
        local pGoodsInfo = g_lglobal:getOriginalGoodsById(v);
        local pGoodIcon = nil;
        if pGoodsInfo ~= nil and pGoodsInfo.type == g_lglobal.tConstant['ITEM_TYPE_PRETEND'] then
            pGoodIcon = DNDGoods:create(v, false);
        else
            pGoodIcon = DNDUiHelper:CreateHeroHeadImage(v, 4);
        end
        _.getImageViewByName(tHead[k], 'imgWJdi'):addNode(clscast(pGoodIcon, "CCNode"));
    end

    local tAreaStr = string.split(tData.areaId, '_')
    pAreaTitle:setText("(S" .. tAreaStr[2] .. ")")
    pAreaIcon:loadTexture(UI_PATH_FLAG .. tData.areaCode .. '.png')

    return item;
end

function LSceneRankList:lShowRefshTiem()
    if self.iUpdateScheduleTime > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateScheduleTime);
        self.iUpdateScheduleTime = 0;
    end

    local pUILayer = self:getPUILayer();
    self.pLastTiem = pUILayer:getWidgetByName('labTips5');
    self.pLastTiem = clscast(self.pLastTiem, 'Label');
    local time = LLoginDispose:lCountRefTimes();
    self:lTime(time - g_lglobal.iSysTime);
end

function LSceneRankList:lShowRefshTiemWeek()
    if self.iUpdateScheduleTime > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateScheduleTime);
        self.iUpdateScheduleTime = 0;
    end

    local pUILayer = self:getPUILayer();
    self.pLastTiem = pUILayer:getWidgetByName('labTips5');
    self.pLastTiem = clscast(self.pLastTiem, 'Label');

    local time = g_lglobal.iSysTime;
    local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);

    local w = os.date("%w", time)
    if w == '0' then w = '7' end
    w = tonumber(w)
    iNowDayTime = iNowDayTime +(w - 1) * 24 * 3600
    self:lTime(7 * 24 * 3600 - iNowDayTime);
end

-- 时间
function LSceneRankList:lTime(time)
    self.pLastTiem:setVisible(true);
    local t = 24 * 3600;

    if (time / t) >= 1 then
        local n = math.floor(time / t);
        local str = string.format(g_lglobal:getClientText("E_REF_DAY"), n);
        self.pLastTiem:setText(str);
    elseif (time / 3600) >= 1 then
        local n = math.floor(time / 3600);
        local str = string.format(g_lglobal:getClientText("E_REF_HOUR"), n);
        self.pLastTiem:setText(str);
    else
        self.leftTime = time + 1;
        local that = self;
        local run = function()
            that:lRefTime();
        end
        that:lRefTime();
        self.iUpdateScheduleTime = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(run, 1, false);
        self.pLastTiem:setColor(ccc3(255, 0, 15));
    end
end

function LSceneRankList:lRefTime()
    self.leftTime = self.leftTime - 1;
    if (self.leftTime < 0) then self.leftTime = 0; end
    local str = string.format("%02d:%02d", math.floor(self.leftTime / 60), self.leftTime % 60);
    self.pLastTiem:setText(str);
    if (self.leftTime == 0) then
        if self.iUpdateScheduleTime > 0 then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateScheduleTime);
            self.iUpdateScheduleTime = 0;
        end
    end
end


-- 开启杀手榜
function LSceneRankList:lOpenKillerPvp()

    local time = g_lglobal.iSysTime
    local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
    local isOpen = false
    local minStartTime = -1
    local MaxStartTime = 0
    local pvpStartTime = -1

    local tTimeTabl = string.split(g_lglobal.tSDKConfig.SDK_PVP_TIME, ';')
    for k, v in pairs(tTimeTabl) do
        local timeStr = string.split(v, '-')
        if #timeStr > 0 then
            local tStart = timeStr[1]
            local tEnd = timeStr[2]
            local tS = string.split(tStart, ':')
            local tE = string.split(tEnd, ':')
            local iTimeS = tonumber(tS[1]) * 3600 + tonumber(tS[2]) * 60
            local iTimeE = tonumber(tE[1]) * 3600 + tonumber(tE[2]) * 60

            if minStartTime == -1 then
                minStartTime = iTimeS
            else
                if minStartTime > iTimeS then
                    minStartTime = iTimeS
                end
            end

            if iTimeS > MaxStartTime then
                MaxStartTime = iTimeS
            end

            if pvpStartTime == -1 and iNowDayTime < iTimeS then
                pvpStartTime = iTimeS
            elseif iNowDayTime < iTimeS then
                if iTimeS < pvpStartTime then
                    pvpStartTime = iTimeS
                end
            end

            if iNowDayTime >= iTimeS and iNowDayTime <= iTimeE then
                isOpen = true
                break
            end
        end
    end

    if isOpen == true then
        self:lTimePvp(0)
    else
        if iNowDayTime > MaxStartTime then
            self:lTimePvp(24 * 3600 + minStartTime - iNowDayTime)
        else
            self:lTimePvp(pvpStartTime - iNowDayTime)
        end
    end
end

function LSceneRankList:lTimePvp(time)
    self.pvpLeftTime = time + 1;
    local that = self;
    local run = function()
        that:lRefTimePvp();
    end
    that:lRefTimePvp();
    self.iUpdataPvp = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(run, 1, false);
    self.pSkillPvpTime:setColor(ccc3(255, 0, 15));
end

function LSceneRankList:lRefTimePvp()
    self.pvpLeftTime = self.pvpLeftTime - 1;
    if (self.pvpLeftTime < 0) then self.pvpLeftTime = 0; end
    local str = string.format("%02d:%02d:%02d", math.floor(self.pvpLeftTime / 3600), math.floor(self.pvpLeftTime / 60) % 60, self.pvpLeftTime % 60);
    self.pSkillPvpTime:setText(str);
    if (self.pvpLeftTime == 0) then
        if self.iUpdataPvp > 0 then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdataPvp);
            self.iUpdataPvp = 0;
        end
        g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_SKILL_PVP, nil)
    end
end

function LSceneRankList:lOnChallengeBtn(tag)
    local items = nil
    if tag == 1 then
        items = self.tZLListView:getItems()
    else
        items = self.tCFListView:getItems()
    end

    local playerId = 0
    local count = items:count() -1
    for i = 0, count do
        local node = items:objectAtIndex(i)
        node = clscast(node, 'ImageView')
        local isSelect = _.getImageViewByName(node, 'imgPMDXZ'):isVisible()
        if isSelect == true then
            playerId = node:getTag()
            break
        end
    end

    if playerId == g_lglobal:getAccount():getPlayer():getPlayerId() then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_UNDIF_PVP_SELF"))
        return
    end

    if playerId == 0 then return end
    -- cclog('..............' .. playerId)
    local pGotoParams = DNDGotoSceneParams:create()
    pGotoParams:setParamA(playerId)
    pGotoParams:setParamC(-102)
    g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, pGotoParams)

end

function LSceneRankList:lDisposeMsg()
    local that = self
    local callback = function()
        local pSysMsg = g_lglobal:getSysMsg()
        pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
        local params = pSysMsg:getParams()
        local playerId = params.iParamA

        local pData = LNetChallenge.new()
        pData.iPlayerId = playerId
        lSend(pData, that, true)
        g_lglobal.iPvpRoomMapId = 0
        g_lglobal.lGotobattleMode = g_lglobal.tConstant.PVP_MODE_TYPE_KILLER_TZ
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SELECT_HERO, callback))
end

LSceneList[g_lglobal.SCENEID_RANKINGS] = LSceneRankList;


-- endregion