-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LSceneHall = class('LSceneHall', function()
    return clscast(clscast(DNDSceneHall:scene(g_lglobal.SCENEID_PVP), "CCNode"):getChildByTag(g_lglobal.SCENEID_PVP), "DNDSceneHall");
end )

-- 这个值要搬到LGlobal去定义（临时）
g_lglobal.bIsOpenRobot = false;   -- 是否开启机器人

local m = LSceneHall;
m.iRankLevel = 0;
m.pPanelPageTmp = nil;
m.pItem1V1Tmp = nil; -- 竞技1v1模板
m.pItem2V2Tmp = nil;
m.pItem3PTmp = nil; -- 混战3人
m.pItem4PTmp = nil;
m.pItemWindTmp = nil; -- 风力场
m.bDoubleGame = false; -- 是否是双倍积分场
m.pScrollLeftBtn = nil; -- 左滑动按钮
m.pScrollRightBtn = nil; -- 右滑动按钮
m.pPagetViewMode = nil;
-- 购买挑战次数
m.pBuyPowerBtn = nil;
m.bIsQuickStart = false; -- 是否快速开始


local PVP_MOD_1V1 = 0;
local PVP_MOD_2V2 = 1;
local PVP_MOD_3P = 2;
local PVP_MOD_4P = 3;

m.iSsceneId = 0
m.isNotUs = false

-- 初始化函数
function LSceneHall:lInit()
    self.iSsceneId = g_lglobal:getNowSceneTag()
    if self.isNotUs == false then return end

    self:AddNetEventListener(MAIN_QUALIFYING, QUALIFYING_MyRankInfoOk);
    self:AddNetEventListener(MAIN_ROOM, ROOM_GetRoomListOk);
    -- 设置系统刷新时间
    local timeDispose = LLoginDispose.new();
    timeDispose:lSetSysRefTime(self);

    --    local params = g_lglobal:getGotoSceneParams();
    --    if (params ~= nil) then
    --        g_lglobal.iPvPRoomType = params.paramA;
    --    end

end

--- modify：dzb 我已经把接收 我的排行榜信息的协议写好了，不用从新写这个的协议，但是没有把c++的转lua 这里只是做了一下监听 用来做红点提示的 还需要转lua，转好了可以把这个注释去了，谢谢
--- modify: dzb 把领奖协议转了lua
function LSceneHall:lOnNetRecv(buf)

    if buf.iMainType == MAIN_ROOM then
        if buf.iSubType == ROOM_EnterRoomOk then
            g_lglobal.iPvpRoomMapId = buf.mapId
        end
    end

    if self.isNotUs == false then return end

    if buf.iMainType == MAIN_QUALIFYING then
        if buf.iSubType == QUALIFYING_MyRankInfoOk then
            -- 有关红点提示设置 试炼的次数
            self:lSetPvpRedDotData(buf);
            -- 获取排行榜等级
            self.iRankLevel = buf.bRankLevel;
            cclog("iRankLevel::" .. self.iRankLevel);

            -- 更新勋章等级
            g_lglobal:getAccount():getPlayer():setMedalLevel(self.iRankLevel);
            -- 请求房间列表
            --            if g_lglobal.tHallListCache ~= nil then
            --                self:initMatchItem();
            --            else
            local pGetRoomList = LNetGetRoomList.new();
            pGetRoomList.sCacheVer = 0;
            -- g_lglobal.sHallListVer;
            -- pGetRoomList.bListType = g_lglobal.iPvPRoomType;
            -- 请求全部类型的房间列表信息
            pGetRoomList.bListType = 0;
            lSend(pGetRoomList, self, false);
            --            end


        end
    elseif buf.iMainType == MAIN_ROOM then
        if buf.iSubType == ROOM_GetRoomListOk then
            -- 保存房间列表缓存版本
            g_lglobal.sHallListVer = buf.sCacheVer;
            -- 缓存列表
            CC_SAFE_RELEASE(g_lglobal.tHallListCache);
            g_lglobal.tHallListCache = buf;
            clscast(g_lglobal.tHallListCache, 'CCObject'):retain();

            -- 获取房间列表
            cclog("ROOM_GetRoomListOk");
            -- 初始化赛事item
            self:initMatchItem();
        end
    end
end

-- 有关红点提示设置 试炼的次数
function LSceneHall:lSetPvpRedDotData(buf)
    if (buf.bHaaReward == true) then
        g_lglobal.tRedDotHintFunctionState['iPvpDraw'] = 2;
    else
        if (buf.iMyScore > 0) then
            g_lglobal.tRedDotHintFunctionState['iPvpDraw'] = 1;
        else
            g_lglobal.tRedDotHintFunctionState['iPvpDraw'] = 0;
        end
    end
    -- 排行榜数据更新
    if (buf.iMyScore > 0) then
        if (g_lglobal.tRedDotHintFunctionState['iRankingDraw'] ~= 2) then
            g_lglobal.tRedDotHintFunctionState['iRankingDraw'] = 1;
        end
    end
end

-- pvp商店
function LSceneHall:lOnPvpShotBtnClick()
    g_lglobal:lGotoScene(g_lglobal.SCENEID_PVPMALL, nil);
end

function LSceneHall:lOnEnter()

    if self.isNotUs == false then
        local pGotoParams = DNDGotoSceneParams:create()
        local params = g_lglobal:getGotoSceneParams()
        if (params ~= nil) then
            pGotoParams:setTaskId(params.taskId)
        end
        if self.iSsceneId == g_lglobal.SCENEID_PVP_ROOM then
            pGotoParams:setTaskId(-101)
        end
        pGotoParams:setParamB(g_lglobal.lGotobattleMode)
        g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_NEW_PVP, pGotoParams);
        return
    end

    -- clone对象没有图片问题
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgPVPicon.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgPVP1.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgWaiting.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgPet1.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/btn/imgBtnTY1.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgPVPJBicon.plist");

    -- 获取 pvp 的cocoui
    local pUILayer = self:getPUILayer();
    -- 购买次数按钮
    self.pBuyPowerBtn = clscast(pUILayer:getWidgetByName("btnGouMai"), "Button");
    -- 领奖按钮
    local pRewardBtn = pUILayer:getWidgetByName('btnLingJiang');
    if (pRewardBtn ~= nil) then
        pRewardBtn:addTouchEventListener(self:onRewardBtnClick());
    end
    -- 返回按钮
    local pCloseBtn = pUILayer:getWidgetByName('btnClose');
    pCloseBtn:addTouchEventListener(self:lCloseButtonClick());
    -- 竞技模式说明按钮
    local pModeHelpBtn = pUILayer:getWidgetByName('btnGamemode');
    _.bindEvent(pModeHelpBtn, self:lOnModeHelpClick());

    -- 获取列表item
    --[[
    self.pItem1V1Tmp = pUILayer:getWidgetByName('btnMode_1V1');
    self.pItem1V1Tmp:setTag(PVP_MOD_1V1);
    self.pItem1V1Tmp:setVisible(false);
    self.pItem1V1Tmp:setScale(0);
    -- self.pItem1V1Tmp:addTouchEventListener(self:onEnterRoomClick());
    --]]

    self.pItem2V2Tmp = pUILayer:getWidgetByName('imgMode_2V2');
    self.pItem2V2Tmp:setTag(PVP_MOD_2V2);
    self.pItem2V2Tmp:setVisible(false);
    self.pItem2V2Tmp:setScale(0);
    -- self.pItem2V2Tmp:addTouchEventListener(self:onEnterRoomClick());

    --[[
    self.pItem3PTmp = pUILayer:getWidgetByName('btnMode_3P');
    self.pItem3PTmp:setTag(PVP_MOD_3P);
    self.pItem3PTmp:setVisible(false);
    self.pItem3PTmp:setScale(0);
    -- self.pItem3PTmp:addTouchEventListener(self:onEnterRoomClick());
    --]]

    self.pItem4PTmp = pUILayer:getWidgetByName('imgMode_4P+');
    self.pItem4PTmp:setTag(PVP_MOD_4P);
    self.pItem4PTmp:setVisible(false);
    self.pItem4PTmp:setScale(0);
    -- self.pItem4PTmp:addTouchEventListener(self:onEnterRoomClick());

    self.pItemWindTmp = pUILayer:getWidgetByName('imgMode_Item');
    self.pItemWindTmp:setVisible(false);
    self.pItemWindTmp:setScale(0);

    -- 滑动列表
    self.pPagetViewMode = clscast(pUILayer:getWidgetByName("pagetViewMode"), "PageView");
    self.pPagetViewMode:setIsSpringBack(true);
    self.pPanelPageTmp = clscast(pUILayer:getWidgetByName("panelPage"), "Layout");


    -- 左右滑动按钮
    self.pScrollLeftBtn = clscast(pUILayer:getWidgetByName('btnScrollLeft'), 'Button');
    self.pScrollLeftBtn:setVisible(false);
    self.pScrollLeftBtn:setTouchEnabled(false);
    self.pScrollLeftBtn:setTag(0);
    self.pScrollLeftBtn:addTouchEventListener(self:lOnScrollBtnClick());
    self.pScrollRightBtn = clscast(pUILayer:getWidgetByName('btnScrollRight'), 'Button');
    self.pScrollRightBtn:setVisible(false);
    self.pScrollRightBtn:setTouchEnabled(false);
    self.pScrollRightBtn:setTag(1);
    self.pScrollRightBtn:addTouchEventListener(self:lOnScrollBtnClick());

    -- 滑动触发事件
    local onPageChange = function(pSend, iType)
        if iType ~= PAGEVIEW_EVENT_TURNING then return; end;

        local isShowLeft, isShowRight = false
        local iTotalPage = self.pPagetViewMode:getPages():count()
        local iCurrPageIndex = self.pPagetViewMode:getCurPageIndex()

        if iCurrPageIndex > 0 then
            isShowLeft = true
        end

        if iCurrPageIndex < iTotalPage - 1 then
            isShowRight = true
        end

        self.pScrollLeftBtn:setVisible(isShowLeft);
        self.pScrollLeftBtn:setTouchEnabled(isShowLeft);
        self.pScrollRightBtn:setVisible(isShowRight);
        self.pScrollRightBtn:setTouchEnabled(isShowRight);
    end

    self.pPagetViewMode:addEventListenerPageView(onPageChange);

    -- 人工智能按钮
    local pIsCpuBtn = clscast(pUILayer:getWidgetByName('chbNoCPU'), 'CheckBox');
    pIsCpuBtn:setSelectedState(g_lglobal.bIsOpenRobot);
    pIsCpuBtn:addEventListenerCheckBox(self:lOnCheckBoxCpu());

    -- 赛事奖励
    local rewardsBtn = clscast(pUILayer:getWidgetByName("btnMainJiangli"), "Button")
    if (rewardsBtn ~= nil) then
        local onBtn = function(pSend, eventType)
            if (eventType ~= TOUCH_EVENT_ENDED) then return; end
            g_lglobal:lGotoScene(g_lglobal.SCENEID_EVENTREWARDS, nil);
        end
        --        rewardsBtn:setTouchEnabled(true);
        --        rewardsBtn:addTouchEventListener(onBtn);
    end

    -- 快速开始
    local quickStartBtn = clscast(pUILayer:getWidgetByName('btnZhan'), 'Button');
    quickStartBtn:addTouchEventListener(self:lOnQuickGameBtnClick());

end

-- 人工智能按钮回调
function LSceneHall:lOnCheckBoxCpu()
    return function(pSend, iType)
        --        if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
        local curSelect = clscast(pSend, 'CheckBox');
        local isOpen = curSelect:getSelectedState();
        g_lglobal.bIsOpenRobot = isOpen;
        cclog("lOnCheckBoxCpu::" .. tostring(isOpen));

        if g_lglobal.bIsOpenRobot == true then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_PVP_OPEN_ROBOT_TIP"));
        end
        --        end
    end
end

-- 初始化赛事场
function LSceneHall:initMatchItem()
    self.bDoubleGame = false;
    -- 获取 pvp 的cocoui
    local pUILayer = self:getPUILayer();
    -- 滑动列表
    self.pPagetViewMode:removeAllPages();

    -- 新手
    if (g_lglobal:getIsNewMustTeach() and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP) then
        -- 默认选中人工智能
        g_lglobal.bIsOpenRobot = true;
        local pIsCpuBtn = clscast(pUILayer:getWidgetByName('chbNoCPU'), 'CheckBox');
        pIsCpuBtn:setSelectedState(g_lglobal.bIsOpenRobot);
    end

    -- 排序
    local sortModeIdTmp = { };
    local closeRoomList = { };
    -- 未开启的房间放后面
    -- 是否修改次数
    local isRefTime = false;
    local totalTime = 0;

    for i = 1, table.getn(g_lglobal.tHallListCache.tModelId) do
        -- 房间Id
        local battleModeId = g_lglobal.tHallListCache.tModelId[i];
        -- 房间信息(本地)
        local roomInfo = self:getHallRoomInfoById(battleModeId);
        if roomInfo ~= nil then
            roomInfo.double_day = g_lglobal.tHallListCache.tDoubleDay[i];
            roomInfo.double_time = g_lglobal.tHallListCache.tDoubleTime[i];
            roomInfo.reward_item_id = g_lglobal.tHallListCache.tRewardItemId[i];
            roomInfo.tree_times = g_lglobal.tHallListCache.tTreetimes[i];
            roomInfo.open_day = g_lglobal.tHallListCache.tOpenDay[i];
            roomInfo.open_time = g_lglobal.tHallListCache.tOpenTime[i];

            -- 判断是否开启
            local isOpen = self:isInOpenTime(roomInfo.open_day, roomInfo.open_time);
            local isLock = false;
            if roomInfo.is_match == 0 then
                if g_lglobal:getAccount():getPlayer():getMedalLevel() < roomInfo.need_level then
                    isLock = true;
                end
            else
                -- 赛事用关卡进度限制
                if g_lglobal:getAccount():getPveProgress(1) < roomInfo.need_level + 1 then
                    isLock = true;
                end
            end
            if isOpen == true and isLock == false then
                table.insert(sortModeIdTmp, roomInfo);
            else
                -- 未开启的房间
                table.insert(closeRoomList, roomInfo);
            end

            if isOpen == true and isLock == false and roomInfo.is_match ~= 0 then
                isRefTime = true
                totalTime = totalTime + roomInfo.tree_times;
            end
        end
    end

    if isRefTime == true then
        self:lRefPvpTimeSaiShi(totalTime);
    end

    table.sort(sortModeIdTmp, function(a, b) return a.sort < b.sort end);
    table.sort(closeRoomList, function(a, b) return a.sort < b.sort end);
    -- 将未开启的房间放到后面
    for k, v in pairs(closeRoomList) do
        table.insert(sortModeIdTmp, v);
    end

    local items = { };

    -- 读取pvp列表信息
    for i = 1, table.getn(sortModeIdTmp) do
        local pWindItem = nil;
        -- 房间Id
        local battleModeId = sortModeIdTmp[i].id;
        -- 房间信息(本地)
        local roomInfo = self:getHallRoomInfoById(battleModeId);
        -- 模式
        local battleMode = roomInfo.battle_model;
        -- 是否赛事
        local isMatch = roomInfo.is_match;
        -- 热点提示
        local hotTipLab = nil;

        if isMatch == 0 then
            -- 不是赛事
            -- 是否开启热点
            local isHot = self:isInOpenTime(sortModeIdTmp[i].double_day, sortModeIdTmp[i].double_time);

            if battleMode == 1 then

                if roomInfo.player_num == 1 then
                    -- 1v1
                    --                    pWindItem = self.pItem1V1Tmp:clone();
                    pWindItem = self.pItem2V2Tmp:clone();
                else
                    -- 2v2
                    pWindItem = self.pItem2V2Tmp:clone();
                end

            elseif battleMode == 3 then
                if roomInfo.player_num == 1 then
                    -- 3p
                    pWindItem = self.pItem4PTmp:clone();
                else
                    -- 4p
                    --                    pWindItem = self.pItem4PTmp:clone();
                    pWindItem = self.pItem2V2Tmp:clone();
                end
            end

            -- 热点开启时间（天）提示
            hotTipLab = clscast(UIHelper:seekWidgetByName(pWindItem, "txtLockTip"), "Label");
            hotTipLab:setText(string.format(g_lglobal:getClientText("E_HALL_OPENDAY_TIP"), self:getOpenDays(sortModeIdTmp[i].double_day)));

            -- 热点开启时间（时）

            local hotTimeTipLab = clscast(UIHelper:seekWidgetByName(pWindItem, "txtLockTimeTip"), "Label");
            hotTimeTipLab:setText(sortModeIdTmp[i].double_time);


            -- 双倍积分标头
            local hotTitle = clscast(UIHelper:seekWidgetByName(pWindItem, "imgQizi1"), "ImageView");
            -- 掉落物品文本
            local dropItemLab = clscast(UIHelper:seekWidgetByName(pWindItem, "txtHotDropItem"), "Label");
            dropItemLab:setScale(0);
            -- 图标
            local pvpIcon = clscast(UIHelper:seekWidgetByName(pWindItem, "imgModeButton"), "ImageView");
            if roomInfo.icon1 ~= "-1" then
                pvpIcon:loadTexture(roomInfo.icon1 .. ".png", UI_TEX_TYPE_PLIST);
            end

            -- 热点物品
            local hotIcon = clscast(UIHelper:seekWidgetByName(pWindItem, "imgHotItem"), "ImageView");
            local pIconItem = clscast(DNDGoods:create(sortModeIdTmp[i].reward_item_id, false), "CCNode");
            hotIcon:setOpacity(0);
            if pIconItem ~= nil then
                pIconItem:setScale(0.8);
                hotIcon:addNode(pIconItem);
            end

            -- 竞技名称
            local pvpName = clscast(UIHelper:seekWidgetByName(pWindItem, "fntDuizhan"), "LabelBMFont");
            pvpName:setText(roomInfo.icon2);

            -- 是否已经开启热点
            if isHot then
                dropItemLab:setVisible(true);
                dropItemLab:setScale(1);
                hotTipLab:setVisible(false);
                hotTitle:setVisible(true);
                hotTimeTipLab:setVisible(false);
            else
                -- 未开启
                dropItemLab:setVisible(false);
                hotTipLab:setVisible(true);
                hotTitle:setVisible(false);
                hotTimeTipLab:setVisible(true);
            end

        else
            -- 是赛事
            pWindItem = self.pItemWindTmp:clone();
            -- 剩余次数
            local hasTimes = clscast(UIHelper:seekWidgetByName(pWindItem, "txtnlb1"), "Label");
            hasTimes:setText(sortModeIdTmp[i].tree_times);
            -- 赛事图标
            local matchIcon = clscast(UIHelper:seekWidgetByName(pWindItem, "imgPVPFeng"), "ImageView");
            matchIcon:loadTexture(UI_PATH_ICON .. roomInfo.icon1 .. ".png");
            -- 赛事名称
            local matchName = clscast(UIHelper:seekWidgetByName(pWindItem, "fntFengli"), "LabelBMFont");
            matchName:setText(roomInfo.icon2);
            -- 奖杯数量
            local rewardNumLab = clscast(pUILayer:getWidgetByName("nlbMainHDscore"), "LabelAtlas");
            local itemNumsVal = g_lglobal:getAccount():getBagGoodsNumByShopId(roomInfo.match_item_id);
            rewardNumLab:setStringValue(itemNumsVal);
            -- 热点提示
            hotTipLab = clscast(UIHelper:seekWidgetByName(pWindItem, "txtLockTip"), "Label");
            hotTipLab:setVisible(false);
            -- 对战模式：混战or对战
            local pMode0 = clscast(UIHelper:seekWidgetByName(pWindItem, "fntVS"), "LabelBMFont")
            local pMode1 = clscast(UIHelper:seekWidgetByName(pWindItem, "fntFengli_0"), "LabelBMFont")
            -- 对战
            pMode0:setVisible(battleMode == 1)
            -- 混战
            pMode1:setVisible(battleMode ~= 1)
        end

        pWindItem:setTag(battleModeId);
        pWindItem:setVisible(true);
        pWindItem:setScale(1);
        pWindItem:setTouchEnabled(true)
        local btnStart = clscast(UIHelper:seekWidgetByName(pWindItem, "btnFight"), "Button");
        btnStart:setTag(battleModeId)
        btnStart:setTouchEnabled(true)

        -- 判断是否开启
        local isOpen = self:isInOpenTime(sortModeIdTmp[i].open_day, sortModeIdTmp[i].open_time);
        -- 锁图片
        local lockIcon = clscast(UIHelper:seekWidgetByName(pWindItem, "imgSuo"), "ImageView");
        if isOpen then
            pWindItem:addTouchEventListener(self:onEnterRoomClick());
            btnStart:addTouchEventListener(self:onEnterRoomClick());
            lockIcon:setVisible(false);
        else
            if isMatch == 0 then
                -- 不是赛事
                pWindItem:addTouchEventListener(self:onRoomIsLockTip());
                btnStart:addTouchEventListener(self:onRoomIsLockTip());
                lockIcon:setVisible(true);
            else
                pWindItem:addTouchEventListener(self:onRoomIsLockTip());
                btnStart:addTouchEventListener(self:onRoomIsLockTip());
                if nil ~= hotTipLab then
                    hotTipLab:setText(string.format(g_lglobal:getClientText("E_HALL_MATCH_OPENDAY_TIP"), self:getOpenDays(sortModeIdTmp[i].open_day)));
                    hotTipLab:setVisible(true);
                end

                -- 未开启不显示剩余次数
                local hasTimesPanel = clscast(UIHelper:seekWidgetByName(pWindItem, "PanelCYCS"), "Layout");
                hasTimesPanel:setVisible(false);
            end
        end


        if isMatch == 0 then
            if g_lglobal:getAccount():getPlayer():getMedalLevel() < roomInfo.need_level then
                lockIcon:setVisible(true);
            end
        else
            -- 赛事用关卡开启限制
            if g_lglobal:getAccount():getPveProgress(1) < roomInfo.need_level + 1 then
                -- 为了先调用关卡未达到提示
                pWindItem:addTouchEventListener(self:onEnterRoomClick());
                btnStart:addTouchEventListener(self:onEnterRoomClick());
                lockIcon:setVisible(true);

                -- 未开启不显示剩余次数
                local hasTimesPanel = clscast(UIHelper:seekWidgetByName(pWindItem, "PanelCYCS"), "Layout");
                hasTimesPanel:setVisible(false);
            end
        end

        local pPage = self.pPanelPageTmp:clone()
        local size = pWindItem:getSize()
        _.setPosition(pWindItem, ccp(size.width * 0.5 + 1, size.height * 0.5 - 1))
        _.addChild(pPage, pWindItem)
        self.pPagetViewMode:addPage(clscast(pPage, 'Layout'))
        table.insert(items, pWindItem);
    end

    -- 新手引导
    if (g_lglobal:getIsNewMustTeach() and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP and g_lglobal:getOptionsTeachStep() == 1) then

        if #items <= 0 then
            return;
        end

        local node = items[1];
        local pBtn = _.getButtonByName(node, 'btnFight');
        local m_teachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
        m_teachVector = clscast(m_teachVector, 'DNDSprite')
        m_teachVector:playRepeat()
        m_teachVector:setTag(9999)
        local pLayer = self:getPUILayer();
        self.pPagetViewMode:setTouchEnabled(false);
        pBtn:addNode(m_teachVector);
    end

    -- 购买次数按钮
    self.pBuyPowerBtn:addTouchEventListener(self:lOnBuyPowerBtnClick());

    if self.pPagetViewMode:getPages():count() > 1 then
        self.pPagetViewMode:moveToPage(0)
        self.pScrollRightBtn:setVisible(true);
        self.pScrollRightBtn:setTouchEnabled(true);
    end

end

-- 进入房间锁定提示
function LSceneHall:onRoomIsLockTip()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local curSelect = clscast(pSender, 'ImageView');
            local battleModeId = curSelect:getTag();
            local cacheIndex = self:getCacheIndexById(battleModeId);
            -- 房间信息
            local roomInfo = self:getHallRoomInfoById(battleModeId);

            if roomInfo.is_match ~= 0 then
                -- 赛事提示
                local openDay = g_lglobal.tHallListCache.tOpenDay[cacheIndex];
                DNDUiHelper:showMessage(string.format(g_lglobal:getClientText("E_HALL_ROOM_LOCK_TIP"), self:getOpenDays(openDay)));
            end
        end
    end
end

-- 获取开启时间
function LSceneHall:getOpenDays(dayStr)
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

-- 滑动按钮点击回调
function LSceneHall:lOnScrollBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local curSelect = clscast(pSender, 'Button');
            local btnType = curSelect:getTag();

            local iTotalPage = self.pPagetViewMode:getPages():count()
            local iCurrPageIndex = self.pPagetViewMode:getCurPageIndex()

            -- 判断是左还是右
            if btnType == 0 and iCurrPageIndex > 0 then
                self.pPagetViewMode:scrollToPage(iCurrPageIndex - 1)
            elseif btnType == 1 and iCurrPageIndex < iTotalPage then
                self.pPagetViewMode:scrollToPage(iCurrPageIndex + 1)
            end
        end
    end
end

-- 领奖按huo'qu钮 回调
function LSceneHall:onRewardBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal.tRedDotHintFunctionState['iPvpDraw'] = 1;
            local pData = LNetGetReward.new();
            pData.iRewardType = 2;
            local pvpAwardInfo = g_lglobal:getPvpAwardInfo(self.iRankLevel);
            if (pvpAwardInfo == nil) then return end;
            lSend(pData, self, false);
            self:lDrawOKShow();
            local pUILayer = self:getPUILayer();
            local getAwardBtn = pUILayer:getWidgetByName('btnLingJiang');
            getAwardBtn:setVisible(false);
            getAwardBtn:setTouchEnabled(false);
            -- 显示已领提示
            local getAwardTip = pUILayer:getWidgetByName('txtHasAwardTip');
            getAwardTip:setVisible(true);
        end
    end
end

function LSceneHall:lCloseButtonClick()
    return function(pSender, eventType)
        if eventType ~= TOUCH_EVENT_ENDED then return end

        if g_lglobal:getNewTeachStep() == DNDGlobal.DEF_NEWTEACH_GUIDE_OPEN_PVP then
            g_lglobal:setTeachStep(DNDGlobal.DEF_NEWTEACH_GUIDE_OPEN_PVP);
            g_lglobal:setOptionsTeachStep(1);
            g_lglobal:setNewTeachStep(DNDGlobal.DEF_NEWTEACH_GUIDE_PVP_DRAW);
        end

        g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil, true);
    end
end

function LSceneHall:lOnModeHelpClick()
    return function(pSender, eventType)
        if eventType ~= TOUCH_EVENT_ENDED then return end
        local pHelpPanel = LSceneBattleHelp.new()
        pHelpPanel:lInit()
    end
end

-- 购买次数按钮回调
function LSceneHall:lOnBuyPowerBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_BUYPVPTIME, nil);
            g_lglobal.pPvpHall = self;
        end
    end
end

-- 进入房间按钮回调
function LSceneHall:onEnterRoomClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then

            if (g_lglobal.partyTable.partyNum > 0) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_PARTY"), 2);
                return;
            end

            local curSelect = clscast(pSender, "Layout");
            -- 当前选中房间的ID
            local curRoomId = curSelect:getTag();
            -- 房间信息
            local roomInfo = self:getHallRoomInfoById(curRoomId);

            if roomInfo == nil then
                return;
            end

            -- 是否快速开始
            self.bIsQuickStart = false;

            -- 是否双倍积分场
            self.bDoubleGame = self:isInOpenTime(roomInfo.double_day, roomInfo.double_time);
            -- 房间类型
            g_lglobal.tConfig.sceneModel = roomInfo.scene_model;
            g_lglobal:getPlanConfig().sceneModel = roomInfo.scene_model;

            local medalInfo = g_lglobal:getPvpAwardInfo(roomInfo.need_level);
            -- 判断是否达到开启等级(用勋章等级限制)
            if roomInfo.is_match ~= 0 then
                -- 赛事提示
                if g_lglobal:getAccount():getPveProgress(1) < roomInfo.need_level + 1 then
                    -- 关卡开启进度
                    local unlockProgress = roomInfo.need_level;
                    -- pve关卡进度
                    local pveProgress = g_lglobal:getAccount():getPveProgress(1);

                    local mapChapter = math.floor((unlockProgress - 1) / 10) + 1;
                    local mapLevel = math.fmod(unlockProgress, 10);

                    if mapLevel == 0 then
                        mapLevel = 10;
                    end

                    local tipStr = string.format(g_lglobal:getClientText("E_PVP_NEED_LEVEL_MATCH"), mapChapter, mapLevel);
                    DNDUiHelper:showMessage(tipStr);
                    --                    DNDUiHelper:showMessage(string.format(g_lglobal:getClientText("E_PVP_NEED_LEVEL_MATCH"), roomInfo.need_level));
                    return;

                end
            else
                if g_lglobal:getAccount():getPlayer():getMedalLevel() < roomInfo.need_level then
                    if medalInfo ~= nil then
                        DNDUiHelper:showMessage(string.format(g_lglobal:getClientText("E_PVP_NEED_LEVEL_" .. roomInfo.battle_model .. "_" .. roomInfo.player_num), medalInfo.name));
                    end
                    return;
                end
            end

            self:setWriteSelectRoom(curRoomId);

            -- 是否赛事（赛事跟普通的剩余次数不共用）
            if roomInfo.is_match ~= 0 then
                -- 赛事
                -- 房间列表索引
                local cacheIndex = self:getCacheIndexById(curRoomId);
                if cacheIndex == -1 then
                    return;
                end

                -- 判断剩余次数
                if g_lglobal.tHallListCache.tTreetimes[cacheIndex] <= 0 then
                    DNDUiHelper:showMessage(g_lglobal:getClientText("E_PVP_TITLE"));
                    return;
                end

                -- 次数减一
                -- g_lglobal.tHallListCache.tTreetimes[cacheIndex] = g_lglobal.tHallListCache.tTreetimes[cacheIndex] - 1;

                -- 是否穿外装
                if g_lglobal:getAccount():getPveProgress(1) >= g_lglobal.tConfig.limitPretendLevel then
                    g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, nil);
                else
                    -- 进入房间
                    self:intoRoom();
                end

            else
                -- 不是赛事
                -- 判断pvp免费次数是否用完
                if self:getPvpTime() <= 0 then
                    -- DNDUiHelper:showMessage(g_lglobal:getClientText("E_PVP_TITLE"));
                    g_lglobal:lGotoScene(g_lglobal.SCENEID_BUYPVPTIME, nil);
                    g_lglobal.pPvpHall = self;
                    return;
                end

                -- 是否穿外装
                if g_lglobal:getAccount():getPveProgress(1) >= g_lglobal.tConfig.limitPretendLevel then
                    g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, nil);
                else
                    -- 进入房间
                    self:intoRoom();
                end
            end

        end
    end
end

-- 快速开始
function LSceneHall:lOnQuickGameBtnClick()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        -- 副本后台等待不能进入
        if g_lglobal:lIsGveBackgroundWait() then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_PARTY"), 2);
            return;
        end

        -- 判断剩余次数(赛事和竞技场)
        local hasTimes = false;
        for k, v in pairs(g_lglobal.tHallListCache.tTreetimes) do
            if v > 0 then
                hasTimes = true;
            end
        end

        -- 判断pvp免费次数是否用完
        if self:getPvpTime() > 0 then
            hasTimes = true;
        end

        if hasTimes == false then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_PVP_TITLE"));
            return;
        end

        -- 随机一个有次数的房间id
        -- 可进入的房间列表
        local canEnterRoomList = { };
        for i = 1, table.getn(g_lglobal.tHallListCache.tModelId) do
            -- 房间Id
            local battleModeId = g_lglobal.tHallListCache.tModelId[i];
            -- 房间信息(本地)
            local roomInfo = self:getHallRoomInfoById(battleModeId);
            if roomInfo ~= nil then
                roomInfo.double_day = g_lglobal.tHallListCache.tDoubleDay[i];
                roomInfo.double_time = g_lglobal.tHallListCache.tDoubleTime[i];
                roomInfo.reward_item_id = g_lglobal.tHallListCache.tRewardItemId[i];
                roomInfo.tree_times = g_lglobal.tHallListCache.tTreetimes[i];
                roomInfo.open_day = g_lglobal.tHallListCache.tOpenDay[i];
                roomInfo.open_time = g_lglobal.tHallListCache.tOpenTime[i];

                -- 房间Id
                local battleModeId = roomInfo.id;
                -- 模式
                local battleMode = roomInfo.battle_model;
                -- 是否赛事
                local isMatch = roomInfo.is_match;

                local isCanEnter = false;

                -- 判断是否开启
                local isOpen = self:isInOpenTime(roomInfo.open_day, roomInfo.open_time);

                if isMatch == 0 then
                    -- 不是赛事
                    if g_lglobal:getAccount():getPlayer():getMedalLevel() >= roomInfo.need_level then
                        if self:getPvpTime() > 0 and isOpen then
                            isCanEnter = true;
                        end
                    end
                else
                    -- 赛事用人物等级限制
                    if g_lglobal:getAccount():getPveProgress(1) >= roomInfo.need_level + 1 then
                        -- 房间列表索引
                        local cacheIndex = self:getCacheIndexById(battleModeId);
                        if cacheIndex ~= -1 then
                            -- 判断剩余次数
                            if g_lglobal.tHallListCache.tTreetimes[cacheIndex] > 0 and isOpen then
                                isCanEnter = true;
                            end
                        end
                    end
                end
                if isCanEnter == true then
                    table.insert(canEnterRoomList, roomInfo);
                end

            end
        end

        local canEnterLen = #canEnterRoomList;

        if canEnterLen <= 0 then
            -- 没有可进入的房间
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_PVP_NOROOM"));
            return;
        end

        math.randomseed(os.time());
        -- 设置随机数种子
        local randIndex = math.random(canEnterLen);
        if canEnterRoomList[randIndex] ~= nil then
            self:setWriteSelectRoom(canEnterRoomList[randIndex].id);
        end

        -- 是否快速开始
        self.bIsQuickStart = true;

        -- 是否穿外装
        if g_lglobal:getAccount():getPveProgress(1) >= g_lglobal.tConfig.limitPretendLevel then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, nil);
        else
            -- 进入房间
            self:intoRoom();
        end
    end
end

function LSceneHall:lGetIsQuickStartGame()
    return self.bIsQuickStart;
end

-- 根据id获取房间信息
function LSceneHall:getHallRoomInfoById(id)

    for k, v in pairs(g_lglobal.tViewPVPModel) do
        if g_lglobal.tViewPVPModel[k].id == id then
            return g_lglobal.tViewPVPModel[k];
        end
    end
    return nil;
end

-- 根据id获取房间列表缓存索引
function LSceneHall:getCacheIndexById(id)
    local index = -1;
    if g_lglobal.tHallListCache == nil then
        return index;
    end

    for i = 1, table.getn(g_lglobal.tHallListCache.tModelId) do
        if g_lglobal.tHallListCache.tModelId[i] == id then
            index = i;
            break;
        end
    end
    return index;
end

-- 判断是否在时间段内
function LSceneHall:isInOpenTime(dayStr, timeStr)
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
    -- 4 * 3600
    local iTime4 = 14400
    -- 先判断该星期是否开启（第二天凌晨4点刷新）
    local isOpenDay = false;
    local tWeek = string.split(dayStr, ',');

    for i = 1, table.getn(tWeek) do
        local iNextDay = tonumber(tWeek[i]) + 1
        if iNextDay > 7 then iNextDay = 1 end

        if weekDay == tWeek[i] and iNowDayTime > iTime4 then
            isOpenDay = true
            break
        elseif tonumber(weekDay) == iNextDay and iNowDayTime <= iTime4 then
            isOpenDay = true
            break
        end
    end

    -- 判断时间段(当天和第二天凌晨4点前是开启的)
    if true == isOpenDay then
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

function LSceneHall:lDrawOKShow()
    --[[
    local drawInfo = LLayerDraw.new();
    drawInfo:lDrawOKShow(self, 0);
    --]]
    AwardInfo = g_lglobal:getPvpAwardInfo(self.iRankLevel);
    if (AwardInfo ~= nil) then
        local pLayer = LLayerSignInDraw.new();
        pLayer:lDrawOKShowByBoxId(self, AwardInfo.box_id);
    end
end

function LSceneHall:lOnExit()
    self:removeNetEventListener(MAIN_QUALIFYING, QUALIFYING_MyRankInfoOk);
    g_lglobal.pPvpHall = nil;
end 

function LSceneHall:lRefPvpTimeSaiShi(time)
    local pUILayer = self:getPUILayer();
    local freeTimesLab = pUILayer:getWidgetByName("nlbMyFreeCountA");
    clscast(freeTimesLab, 'LabelAtlas'):setStringValue(time);
    self:setPvpTime(0);

    -- 购买次数按钮
    local isShowBtn = time <= 0
    self.pBuyPowerBtn:setTouchEnabled(isShowBtn);
    self.pBuyPowerBtn:setVisible(isShowBtn);
end

function LSceneHall:lRerfPvpTime()
    local pUILayer = self:getPUILayer();
    local freeTimesLab = pUILayer:getWidgetByName("nlbMyFreeCountA");
    clscast(freeTimesLab, 'LabelAtlas'):setStringValue(5);
    self:setPvpTime(5);
    g_lglobal.tHallListCache.tTreetimes[1] = 5

    -- 购买次数按钮
    local isShowBtn = self:getPvpTime() <= 0
    self.pBuyPowerBtn:setVisible(isShowBtn);
    self.pBuyPowerBtn:setTouchEnabled(isShowBtn);
end

function LSceneHall:lGetIsDoubleGame()
    return self.bDoubleGame;
end

-- 是否开启机器人
function LSceneHall:lGetIsOpenRobot()
    return g_lglobal.bIsOpenRobot;
end

LSceneList[g_lglobal.SCENEID_PVP] = LSceneHall;


-- endregion
