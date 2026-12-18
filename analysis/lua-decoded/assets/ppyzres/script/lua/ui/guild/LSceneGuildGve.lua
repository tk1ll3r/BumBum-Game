-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/12/28
-- 此文件由[BabeLua]插件自动生成
LSceneGuildGve = class("LSceneGuildGve", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.tSceneId.SCENEID_LUA_GULIDGVE), "CCNode"):getChildByTag(g_lglobal.tSceneId.SCENEID_LUA_GULIDGVE), "DNDScene");
end );

local m = LSceneGuildGve;
m.pUILayer = nil;
m.pLayout = nil;
m.pGuildDataBtn = nil;

m.tMapDate = { };
m.tMapData2 = { };
m.lastTime = 0;

m.leftTime = 0;
m.iUpdateSchedule = 0;
m.iBuyTime = 0;
m.tMsgUuid = { };


function LSceneGuildGve:lInitUI()
    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_GongHuiZhan_7MapPVP.json");
    if (pLayout ~= nil) then
        self.pLayout = pLayout;
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
        self.pLayout = pLayout;
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    cclog("加载界面成功");

    self.tMapInfo = { };
    self.iUpdateSchedule = 0;
    self:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildPveList);
    self:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildBattleRank);

    return true;
end

-- 初始化控件
function LSceneGuildGve:lInitControl()
    ---------- 基本信息
    -- 公会名字
    --    self.pMyGuildName = _.getLabelByName(self.pLayout, 'MyGHname');
    -- My积分
    self.pMyIntegral = _.getLabelAtlasByName(self.pLayout, 'nlbMy');
    -- Guild积分
    self.pMyGuildIntegral = _.getLabelAtlasByName(self.pLayout, 'nlbGuild');
    -- 次数
    self.pMyTime = _.getLabelAtlasByName(_.getImageViewByName(self.pLayout, 'imgCishu'), 'nlbFBcishu');
    -- 抢夺次数
    self.pMyLootTime = _.getLabelAtlasByName(_.getImageViewByName(self.pLayout, 'imgCishu2'), 'nlbFBcishu');

    -- 时间
    self.pLastTiem = _.getLabelByName(self.pLayout, 'Label_time');
    self.pLastTiem:setVisible(false);

    local oPenTime = _.getLabelBMFontByName(self.pLayout, 'open_fntTime');
    oPenTime:setText(g_lglobal.lGetHallRoomInfoById(g_lglobal.tConstant.GUILD_ROOM_ID).double_time);


    -- 排名信息
    -- self.pRankListView = _.getListViewByName(self.pLayout, 'ListView_PM');
    -- self.pRankPanlen = _.getPanelByName(self.pLayout, 'Panel_PM1');
    -- self.pRankPanlen:setVisible(false);

    self.pMyGuildGveRankNum = _.getLabelAtlasByName(self.pLayout, 'nlbRank');

    -- 关卡信息
    self.tBtnMap = { };
    self.tMapName = { };
    for i = 0, 5 do
        local str2 = 'btnFb0' .. i;
        local str3 = 'imgFminglan0' .. i;
        local btn = _.getButtonByName(self.pLayout, str2);
        local name = _.getImageViewByName(self.pLayout, str3);
        name:setVisible(false);
        btn:setTag(0);
        table.insert(self.tBtnMap, btn);
        table.insert(self.tMapName, name);
    end

    ----- 额外
    -- 公会数据按钮
    self.pGuildDataBtn = _.getButtonByName(self.pLayout, 'btnGuildDate');
    -- 奖励按钮
    self.pRewardBtn = _.getButtonByName(self.pLayout, 'btnJiangli');
    -- 公会奖励按钮
    self.pGuildRewardBtn = _.getButtonByName(self.pLayout, 'btnJiangchi');
    -- 抢夺按钮
    self.pLootBtn = _.getButtonByName(self.pLayout, 'btnGongji');
    -- 战报
    self.pFightData = _.getButtonByName(self.pLayout, 'btnMyDate');
    local pFightDataDot = _.getImageViewByName(self.pFightData, 'imgRed')
    if g_lglobal.pMyGuildInfo.iGuildZBDot == true then
        pFightDataDot:setVisible(true);
    else
        pFightDataDot:setVisible(false);
    end

    -- 关闭 -- 特殊处理
    local pCloseBtn = _.getButtonByName(self.pLayout, 'btnClose');
    local onBtnClose = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD, nil);
    end
    pCloseBtn:addTouchEventListener(onBtnClose);
    pCloseBtn:setTouchEnabled(true);

    self.pAddTime = _.getButtonByName(self.pLayout, 'btnJia');
    self.pAddTime:setEnabled(false);

    local pHelp = _.getButtonByName(self.pLayout, 'btnHelp');
    pHelp:setTouchEnabled(true);
    local onHelp = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setParamA(12);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_PKBOOSEXPLAIN, pGotoParams);
        end
    end
    pHelp:addTouchEventListener(onHelp);

end 

-- 绑定事件
function LSceneGuildGve:lBoundEvent()

    -- 数据按钮
    local onBtnGuildData = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local pLayer = LSceneGuildWarData.new();
        clscast(self, "CCNode"):addChild(clscast(pLayer, "CCNode"), 9999);
    end

    -- 奖励按钮
    local onBtnReward = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lOnJiangli(pSend:getTag());
    end

    -- 公会奖励按钮
    local onBtnGulidReward = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lOnGouildJiangli(pSend:getTag());
    end

    -- 地图按钮
    local onBtnMap = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (pSend:getTag() == 0) then return; end
        self:lOnMapTouch(pSend, pSend:getTag());
    end

    -- 抢夺按钮
    local onLootBtn = function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return; end
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        self:lOnLootBtn(pSend:getTag());
    end

    --    -- 战报按钮
    --    local onFightingBtn = function(pSend, iType)
    --        if iType ~= TOUCH_EVENT_ENDED then return; end
    --        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
    --        self:lOnFightingBtn();
    --    end

    self.pGuildDataBtn:addTouchEventListener(onBtnGuildData);
    self.pRewardBtn:addTouchEventListener(onBtnReward);
    self.pGuildRewardBtn:addTouchEventListener(onBtnGulidReward);
    self.pLootBtn:addTouchEventListener(onLootBtn);
    --    self.pFightData:addTouchEventListener(onFightingBtn);

    --[[for k, v in pairs(self.tBtnMap) do
        v:addTouchEventListener(onBtnMap);
    end]]

    -- 购买次数
    local onBuy = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local pData = LLayerBuyGoulidGveTime.new();
        pData.iBuyTime = self.iBuyTime;
        pData.pParent = self;
        local pLNode = clscast(self, "CCNode");
        pLNode:addChild(clscast(pData, 'CCNode'));
    end

    self.pAddTime:addTouchEventListener(onBuy);
    self.pAddTime:setTouchEnabled(true);


    -- 战报
    local btnNode = _.getButtonByName(self.pLayout, 'btnMyDate')
    _.bindEvent(btnNode, self:lOnBtnMyDataTouch())
end


-- 战报点击回调
function LSceneGuildGve:lOnBtnMyDataTouch()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return end
        local layer = LDNDLayerMyBattlefieldReport.new()
        layer:lInit()
        local Dot = _.getImageViewByName(pSend, 'imgRed');
        Dot:setVisible(false);
        g_lglobal.pMyGuildInfo:lSetGuildZBRedDot(false);
    end
end


function LSceneGuildGve:lOnBtnMapTouch()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (pSend:getTag() == 0) then return; end
        self:lOnMapTouch(pSend, pSend:getTag());
    end
end 
function LSceneGuildGve:lOnBtnMapTouch2()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (pSend:getTag() == 0) then return; end
        local layer = LDNDLayerGuildWarGarrison:new()
        layer:lInit(pSend:getTag(), self.tMapData2)
    end
end 

-- 记录数据
function LSceneGuildGve:lWriteData(buf)
    local len = #buf.tMapId
    for i = 1, len do
        if (buf.tMapId[i] ~= 0) then
            local t = { };
            t.iMyIntegral = buf.iMyIntegral;
            t.iMyGuildIntegral = buf.iMyGuildIntegral;
            t.iTimes = buf.iTimes;
            t.progress = buf.tMapProgress[i];
            t.garrisonState = buf.tGarrisonState[i];
            t.garrisonNum = buf.tGarrisonNum[i];
            t.difficulty = buf.iDifficulty;
            t.isDrew = buf.tIsReward[i]
            t.isBoosDrew = buf.tIsBoosDrew[i];
            self.tMapDate[buf.tMapId[i]] = t;
            table.insert(self.tMapData2, _.mergeTable( { mapId = buf.tMapId[i] }, t))
        end
    end
end


function LSceneGuildGve:lRefTzTime(time)
    -- 次数
    self.pMyTime:setStringValue(time);
    self.pAddTime:setEnabled(true);
    self.iBuyTime = self.iBuyTime + 1;
    g_lglobal.pMyGuildInfo:lSetBuyGveTime(self.iBuyTime)
end

-- 刷新基础信息
function LSceneGuildGve:lRefBaseInfo(buf)
    -- 公会名字
    --    self.pMyGuildName:setText(g_lglobal.pMyGuildInfo.sGuildName);
    -- My积分
    self.pMyIntegral:setStringValue(buf.iTotalintgral);
    self.pRewardBtn:setTag(buf.iTotalintgral);
    -- Guild积分
    self.pMyGuildIntegral:setStringValue(buf.iMyGuildIntegral);
    self.pGuildRewardBtn:setTag(buf.iMyGuildIntegral);
    -- 次数
    self.pMyTime:setStringValue(buf.iTimes);
    -- 抢夺次数
    self.pMyLootTime:setStringValue(buf.iLootTimes);
    self.pLootBtn:setTag(buf.iLootTimes);

    --    if (g_lglobal.pMyGuildInfo:lGetBuyGveTime() <= 0) then
    self.pAddTime:setEnabled(false);
    --    end

    -----------地图信息
    for k, v in pairs(buf.tMapId) do
        self.tBtnMap[k]:setTag(v);
        self.tMapName[k]:setTag(v);
        if (k == 1) then
            self.tBtnMap[k]:setTouchEnabled(true);
            self.tMapName[k]:setVisible(true);
        else
            if (buf.tMapProgress[k - 1] < 100) then
                self.tBtnMap[k]:setTouchEnabled(false);
                self.tBtnMap[k]:setBright(false);
                self.tMapName[k]:setVisible(false);
            else
                self.tBtnMap[k]:setTouchEnabled(true);
                self.tMapName[k]:setVisible(true);
            end
        end
    end

    for k, v in pairs(self.tMapName) do
        if (v:isVisible() == false) then break; end

        local imageFinish = _.getImageViewByName(v, 'imgFinish');
        imageFinish:setVisible(false);

        local bar = _.getLoadingBarByName(v, 'barJindu');
        bar:setVisible(false);

        local proText = _.getLabelByName(v, 'txtJindu');
        proText:setVisible(false);

        local barBg = _.getImageViewByName(v, 'imgFighting');
        barBg:setVisible(false);

        local btn = _.getButtonByName(v, 'btnLingqu');
        btn:setTouchEnabled(false);
        btn:setVisible(false);

        if (buf.tMapProgress[k] < 100) then
            barBg:setVisible(true);
            bar:setVisible(true);
            proText:setVisible(true);
            proText:setText(buf.tMapProgress[k] .. '%');
            if (buf.tMapProgress[k] < 5) then
                bar:setPercent(5);
            else
                bar:setPercent(buf.tMapProgress[k]);
            end
            self.tBtnMap[k]:addTouchEventListener(self:lOnBtnMapTouch())
        else
            if buf.tIsBoosDrew[k] == true then
                imageFinish:setVisible(false);
                local onBtn = function(pSend, iType)
                    if iType == TOUCH_EVENT_ENDED then
                        local info = g_lglobal:getMapExtraInfoByMapId(pSend:getTag())
                        local layer = LLayerSignInDraw.new();
                        layer:lDrawOKShowByBoxId(self, info.boxId2, -2);
                        local pP = pSend:getParent();
                        local imge = _.getImageViewByName(pP, 'imgFinish');
                        imge:setVisible(true);
                        pSend:setTouchEnabled(false);
                        pSend:setVisible(false);

                        local pData = LNetGetGuildScoreReward.new();
                        pData.iRewardType = 1;
                        pData.iRewardLevel = pSend:getTag();
                        lSend(pData, self, false);

                        for k, v in pairs(self.tMapDate) do
                            if (k == pSend:getTag()) then
                                self.tMapDate[k].isBoosDrew = false;
                                break;
                            end
                        end
                    end
                end
                btn:setTag(buf.tMapId[k]);
                btn:addTouchEventListener(onBtn);
                btn:setTouchEnabled(true);
                btn:setVisible(true);
            else
                imageFinish:setVisible(true);
            end

            self.tBtnMap[k]:addTouchEventListener(self:lOnBtnMapTouch2())
            local yzs = _.getLabelBMFontByName(imageFinish, 'fntYZS');
            yzs:setVisible(false);
            local kzs = _.getLabelBMFontByName(imageFinish, 'fntKZS');
            kzs:setVisible(false);
            local bkzs = _.getLabelBMFontByName(imageFinish, 'fntBKZS');
            bkzs:setVisible(false);

            -- 红点
            local pRed = _.getImageViewByName(imageFinish, 'imgRed');
            pRed:setVisible(false);

            -- 人数/人数上限
            local strStar = _.getLabelAtlasByName(imageFinish, 'nlbRenshu1');
            local strEnd = _.getLabelAtlasByName(imageFinish, 'nlbRenshu2');

            if (buf.tGarrisonState[k] == 0) then
                yzs:setVisible(true);
            elseif (buf.tGarrisonState[k] == 1) then
                kzs:setVisible(true);
            elseif (buf.tGarrisonState[k] == 2) then
                bkzs:setVisible(true);
            end

            if (buf.tIsReward[k] == true) then
                pRed:setVisible(true);
            end

            strStar:setStringValue(buf.tGarrisonNum[k]);
            strEnd:setStringValue(g_lglobal.tConfig.iGarrisonNum);
        end
    end

end


-- 刷新排行数据
function LSceneGuildGve:lRefRankData(buf)
    --    for k, v in pairs(buf.tGuildName) do
    --        local node = self.pRankPanlen:clone();
    --        node = clscast(node, 'CCNode');
    --        node:setVisible(true);
    --        local name = _.getLabelByName(node, 'Label_GHname');
    --        local jf = _.getLabelByName(node, 'nlbJifen');
    --        local rank = _.getLabelAtlasByName(node, 'nlbRank');
    --        rank:setStringValue(k);
    --        name:setText(buf.tGuildName[k]);
    --        jf:setText(buf.tGuildProgress[k]);
    --        self.pRankListView:pushBackCustomItem(node);
    --    end
    self.pMyGuildGveRankNum:setStringValue(buf.iMyRank);
end

function LSceneGuildGve:lOnEnter()

    if g_lglobal.pMyGuildInfo == nil then
        g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD, nil);
        return;
    end

    self:lInitUI();
    self:lInitControl();

    self:lLoadData();

    self:lAddEvnet();

    self:lRefMyGoodsNum();
end

function LSceneGuildGve:lLoadData()
    local pData2 = lNetGetGuildPveList.new();
    lSend(pData2, self, nil);

    if g_lglobal.tGoulidProgressRank == nil then
        local pData = lNetGetGuildBattleRank.new();
        lSend(pData, self, nil);
    else
        self:lRefRankData(g_lglobal.tGoulidProgressRank)
    end
end

function LSceneGuildGve:lOnNetRecv(buf)
    if buf.iMainType == MAIN_ERROR then
        if buf.iSubType == ERROR_ProtocolError then
            g_lglobal:lShowErrorMsg(buf);
            return;
        end
    end
    if buf.iMainType == MAIN_GUILD then
        if (buf.iSubType == GUILD_GetGuildPveList) then
            self:lRefBaseInfo(buf);
            self:lWriteData(buf);
            self:lTime(buf.iLastTime);
            self:lBoundEvent();
            self:lRefAward(buf.bIsAward);
            g_lglobal.pMyGuildInfo:lSetGuildWarRewardRedDot(buf.bIsAward)
            g_lglobal.pMyGuildInfo:lSetGuildBattleScore(buf.iTotalintgral);

            self.iBuyTime = g_lglobal.pMyGuildInfo:lGetBuyGveTime();
            g_lglobal.pMyGuildInfo.iGuildTotalScore = buf.iMyGuildIntegral;

            if buf.iLastTime <= 0 then
                g_lglobal.pMyGuildInfo.bGuildWardApplyLevel = 0;
                g_lglobal.pMyGuildInfo.iGuildTotalScore = 0;
                g_lglobal.pMyGuildInfo.iGuildTotalRank = -1;
                g_lglobal.pMyGuildInfo:lSetGuildWarRewardRedDot(false)
                g_lglobal.pMyGuildInfo:lSetGuildBattleScore(0);
                g_lglobal.tGuildScoreRewardCache = nil;
            end

        elseif (buf.iSubType == GUILD_GetGuildBattleRank) then
            self:lRefRankData(buf)
            -- 缓存列表
            CC_SAFE_RELEASE(g_lglobal.tGoulidProgressRank);
            g_lglobal.tGoulidProgressRank = buf;
            clscast(g_lglobal.tGoulidProgressRank, 'CCObject'):retain();
            if (g_lglobal.pMyGuildInfo.iGuildTotalRank ~= -1) then
                g_lglobal.pMyGuildInfo.iGuildTotalRank = buf.iMyRank;
            end
        end
    end
end

-- 时间
function LSceneGuildGve:lTime(time)
    self.lastTime = g_lglobal.iSysTime + time;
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

function LSceneGuildGve:lRefTime()
    self.leftTime = self.leftTime - 1;
    if (self.leftTime < 0) then self.leftTime = 0; end
    local str = string.format("%02d:%02d", math.floor(self.leftTime / 60), self.leftTime % 60);
    self.pLastTiem:setText(str);
    if (self.leftTime == 0) then
        g_lglobal.pMyGuildInfo.bGuildWardApplyLevel = 0;
        g_lglobal.pMyGuildInfo.iGuildTotalScore = 0;
        g_lglobal.pMyGuildInfo.iGuildTotalRank = -1;
        g_lglobal.pMyGuildInfo:lSetGuildWarRewardRedDot(false)
        g_lglobal.pMyGuildInfo:lSetGuildBattleScore(0);
        g_lglobal.tGuildScoreRewardCache = nil;
        if self.iUpdateSchedule > 0 then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
            self.iUpdateSchedule = 0;
        end
    end
end

-- 奖励
function LSceneGuildGve:lOnJiangli(jf)
    local pLayer = LDNDLayerGuildBattleScoreReward.new();
    pLayer.iMyScore = jf;
    clscast(self, "CCNode"):addChild(clscast(pLayer, "CCNode"), 9999);
end

-- 兑换
function LSceneGuildGve:lOnGouildJiangli(jf)
    local pGotoParams = DNDGotoSceneParams:create();
    pGotoParams:setParamA(13);
    pGotoParams:setParamB(g_lglobal.tSceneId.SCENEID_LUA_GULIDGVE);
    g_lglobal:lGotoScene(g_lglobal.SCENEID_ACTIVITY, pGotoParams);
end

-- 抢夺按钮
function LSceneGuildGve:lOnLootBtn(times)
    LLayerLoot:lGotoLoot(times);
end

-- 战报按钮
function LSceneGuildGve:lOnFightingBtn()

end

-- 点击地图
function LSceneGuildGve:lOnMapTouch(btn, mapId)
    -- 地图id
    cclog("mapId = %d", mapId);
    -- 我的积分
    cclog("iMyIntegral = %d", self.tMapDate[mapId].iMyIntegral);
    -- 公会积分
    cclog("iMyGuildIntegral = %d", self.tMapDate[mapId].iMyGuildIntegral);
    -- 剩余次数
    cclog("iTimes = %d", self.tMapDate[mapId].iTimes);
    -- 地图进度
    cclog("progress = %d", self.tMapDate[mapId].progress);
    -- 地图 驻守状态
    cclog("garrisonState = %d", self.tMapDate[mapId].garrisonState);
    -- 地图 驻守人数
    cclog("garrisonNum = %d", self.tMapDate[mapId].garrisonNum);
    -- 地图 难度
    cclog("difficulty = %d", self.tMapDate[mapId].difficulty);

    ------- 进入地图
    if (g_lglobal.iSysTime > self.lastTime) then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_A_END"));
        return;
    end

    if g_lglobal:lIsOpenGuildGve() == false then
        return;
    end

    local layer = LDNDLayerBossView.new();
    layer:lSetMapId(mapId);
    layer:lSetMapDiff(self.tMapDate[mapId].difficulty);
    layer:lInit();
end

function LSceneGuildGve:lOnExit()
    self:removeNetEventListener(MAIN_GUILD, GUILD_GetGuildPveList);
    self:removeNetEventListener(MAIN_GUILD, GUILD_GetGuildBattleRank);
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
    end

    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end

end

function LSceneGuildGve:lRefMapInfo(tData, mapId)
    for k, v in pairs(self.tMapName) do
        if (v:isVisible() == false) then break; end

        if (v:getTag() == mapId) then
            local imageFinish = _.getImageViewByName(v, 'imgFinish');
            imageFinish:setVisible(false);

            local bar = _.getLoadingBarByName(v, 'barJindu');
            bar:setVisible(false);

            local proText = _.getLabelByName(v, 'txtJindu');
            proText:setVisible(false);

            local barBg = _.getImageViewByName(v, 'imgFighting');
            barBg:setVisible(false);

            if (tData.progress < 100) then
                barBg:setVisible(true);
                bar:setVisible(true);
                proText:setVisible(true);
                proText:setText(tData.progress .. '%');

                if (tData.progress < 5) then
                    bar:setPercent(5);
                else
                    bar:setPercent(tData.progress);
                end
                self.tBtnMap[k]:addTouchEventListener(self:lOnBtnMapTouch())
            else
                self.tBtnMap[k]:addTouchEventListener(self:lOnBtnMapTouch2())
                if tData.isBoosDrew == false then
                    imageFinish:setVisible(true);
                end
                local yzs = _.getLabelBMFontByName(imageFinish, 'fntYZS');
                yzs:setVisible(false);
                local kzs = _.getLabelBMFontByName(imageFinish, 'fntKZS');
                kzs:setVisible(false);
                local bkzs = _.getLabelBMFontByName(imageFinish, 'fntBKZS');
                bkzs:setVisible(false);

                -- 红点
                local pRed = _.getImageViewByName(imageFinish, 'imgRed');
                pRed:setVisible(false);

                -- 人数/人数上限
                local strStar = _.getLabelAtlasByName(imageFinish, 'nlbRenshu1');
                local strEnd = _.getLabelAtlasByName(imageFinish, 'nlbRenshu2');

                if (tData.garrisonState == 0) then
                    yzs:setVisible(true);
                elseif (tData.garrisonState == 1) then
                    kzs:setVisible(true);
                elseif (tData.garrisonState == 2) then
                    bkzs:setVisible(true);
                end

                if (tData.isDrew == true) then
                    pRed:setVisible(true);
                end

                strStar:setStringValue(tData.garrisonNum);
                strEnd:setStringValue(g_lglobal.tConfig.iGarrisonNum);
            end
        end
    end
end


function LSceneGuildGve:lRefAward(isShow)
    local dot = _.getImageViewByName(self.pRewardBtn, 'imgRed');
    if (isShow == true) then
        dot:setVisible(true);
    else
        dot:setVisible(false);
    end
end

function LSceneGuildGve:lAddEvnet()

    self.tMsgUuid = { };
    local that = self;
    local callback1 = function()
        local pSysMsg = g_lglobal:getSysMsg()
        pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
        local params = pSysMsg:getParams()
        local mapId = params.iParamA
        local pro = 100 - params.iParamB

        if (pro >= 100) then
            that:lLoadData();
            return;
        end

        for k, v in pairs(that.tMapDate) do
            if (k == mapId) then
                that.tMapDate[k].progress = pro;
                that:lRefMapInfo(that.tMapDate[k], mapId);
                break;
            end
        end
    end

    local callback2 = function()
        local pSysMsg = g_lglobal:getSysMsg()
        pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
        local params = pSysMsg:getParams()
        local mapId = params.iParamA
        local myNum = params.iParamB
        local tNum = params.iParamC

        local state = 1;
        if (myNum < g_lglobal.tConfig.iMyGarrisonNum) then
            state = 1;
        else
            state = 0;
        end

        for k, v in pairs(that.tMapDate) do
            if (k == mapId) then
                that.tMapDate[k].garrisonNum = tNum;
                that.tMapDate[k].garrisonState = state;
                that:lRefMapInfo(that.tMapDate[k], mapId);
                break;
            end
        end
    end

    local callback3 = function()
        that:lRefAward(false);
    end

    local callback4 = function()
        that:lRefMyGoodsNum();
    end

    local refHD = function()
        local pSysMsg = g_lglobal:getSysMsg()
        pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
        local params = pSysMsg:getParams()
        local mapId = params.iParamA

        for k, v in pairs(that.tMapDate) do
            if (k == mapId) then
                that.tMapDate[k].isDrew = false;
                that:lRefMapInfo(that.tMapDate[k], mapId);
                break;
            end
        end
    end

    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_REFGOULIDMAPINFO, callback1));
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GUILDWARCHANGEHERO, callback2));
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_REFGOULIDJFAWARD, callback3));
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_UPDATEBAGCACHE, callback4));
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GARRISON_GET_REWARD, refHD));
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_CURRENCYCHANGE, callback4));

end

function LSceneGuildGve:lRefMyGoodsNum()

    local count = { };
    table.insert(count, g_lglobal.tConstant.ITME_ID_MT);
    table.insert(count, g_lglobal.tConstant.ITME_ID_HS);
    table.insert(count, g_lglobal.tConstant.ITME_ID_ZS);
    table.insert(count, g_lglobal.tConstant.ITME_ID_LJ);
    table.insert(count, g_lglobal.tConstant.ITME_ID_LL);

    for i = 0, 5 do
        local str = "imgZiyuan" .. i;
        local item = _.getImageViewByName(self.pLayout, str);
        local var = _.getLabelAtlasByName(item, 'nlbZiyuan');
        if i ~= 0 then
            local num = g_lglobal:getAccount():getBagLastNumByItemId(count[i]);
            var:setStringValue(num);
        else
            var:setStringValue(g_lglobal:getAccount():getPlayer():getPlayerGold());
        end
    end
end

LSceneList[g_lglobal.tSceneId.SCENEID_LUA_GULIDGVE] = LSceneGuildGve;
-- endregion
