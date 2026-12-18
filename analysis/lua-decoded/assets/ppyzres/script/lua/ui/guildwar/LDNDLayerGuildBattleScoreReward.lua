-- region *.lua
-- Date
-- 此文件由[BabeLua]插件自动生成

LDNDLayerGuildBattleScoreReward = class("LDNDLayerGuildBattleScoreReward", function()
    return DNDScene:create(999);
end );

local m = LDNDLayerGuildBattleScoreReward;
m.pUILayer = nil;
m.pBtnClose = nil; -- 关闭按钮
m.pListViewReward = nil; -- 积分奖励列表
m.pImgItemTemp = nil; -- 列表item模板
m.tLocalRewardData = { }; -- 奖励列表
m.RANKTYPE = 3;
m.iMyScore = 0; -- 我的积分
m.iRewardNum = 0; -- 未领取的奖励的数量
m.pLayout = nil;
m.isNoLoad = true;

function LDNDLayerGuildBattleScoreReward:lInit()
    local pLNode = clscast(self, "CCNode");
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    return false;
end

function LDNDLayerGuildBattleScoreReward:lOnNetRecv(buf)
    if buf.iMainType == MAIN_GUILD then
        if buf.iSubType == GUILD_GetGuildPveReward then
            g_lglobal.tGuildScoreRewardCache = { };
            -- 将用逗号隔开的字符串数字转化为数字
            local cache = string.split(buf.sRewardList, ',');
            for k, v in pairs(cache) do
                table.insert(g_lglobal.tGuildScoreRewardCache, tonumber(v));
            end
            self:lCreateScoreRewardList();
            self:lInitCheckBox();
        end
    end
end

function LDNDLayerGuildBattleScoreReward:lOnEnter()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_GongHuiZhan_3JFjiangli.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        self.pUILayer:addWidget(pLayout)
        self.pLayout = pLayout;
    else
        return false;
    end
    local pNode = clscast(self, "CCNode");
    pNode:addChild(self.pUILayer);

    -- 获取我的积分
    self.iMyScore = g_lglobal.pMyGuildInfo:lGetGuildBattleScore();

    self:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildPveReward)
    self:lInitUI();
end
-- 初始化UI
function LDNDLayerGuildBattleScoreReward:lInitUI()
    -- 关闭按钮
    self.pBtnClose = clscast(self.pUILayer:getWidgetByName("btnClose"), "Button");
    if (self.pBtnClose ~= nil) then
        self.pBtnClose:setTouchEnabled(true)
        self.pBtnClose:addTouchEventListener(self:lOnBtnCloseClick());
    end
    -- 积分奖励列表
    self.pListViewReward = clscast(self.pUILayer:getWidgetByName("listviewReward"), "ListView");
    self.pImgItemTemp = clscast(self.pUILayer:getWidgetByName("imgLeitiao1"), "ImageView");
    if (self.pImgItemTemp ~= nil) then
        self.pImgItemTemp:setVisible(false);
    end

    self.checkBox1 = _.getCheckBoxByName(self.pLayout, 'CheckBox1');
    self.checkBox2 = _.getCheckBoxByName(self.pLayout, 'CheckBox2');
    self.checkBox1:setSelectedState(true);
    self.checkBox2:setSelectedState(false);
    self.checkBox1:setTouchEnabled(false);
    self.checkBox2:setTouchEnabled(false);

    self.pPan1 = _.getPanelByName(self.pLayout, 'Panel_Jiangli1');
    self.pPan2 = _.getPanelByName(self.pLayout, 'Panel_Jiangli2');
    self.pPan1:setVisible(true);
    self.pPan2:setVisible(true);
    self.pPan2:setScale(0);

    -- 加载本地奖励数据
    self:lLoadLocalRewardData();
    -- 请求积分奖励数据
    self:lLoadScoreRewardData();
end

function LDNDLayerGuildBattleScoreReward:lInitCheckBox()

    local onCheckBox = function(pSend, iType)
        if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
            clscast(pSend, 'CheckBox'):setSelectedState(true);
            return;
        end

        local fntA1 = _.getLabelBMFontByName(self.checkBox1, 'fntChb01');
        local fntB1 = _.getLabelBMFontByName(self.checkBox1, 'fntChb02');

        local fntA2 = _.getLabelBMFontByName(self.checkBox2, 'fntChb01');
        local fntB2 = _.getLabelBMFontByName(self.checkBox2, 'fntChb02');

        fntA1:setVisible(false);
        fntB1:setVisible(false);
        fntA2:setVisible(false);
        fntB2:setVisible(false);

        local tag = pSend:getTag();

        if tag == 1 then
            fntA1:setVisible(true);
            fntB1:setVisible(false);
            fntB2:setVisible(true);
            self.pPan1:setScale(1);
            self.pPan2:setScale(0);
            self.checkBox2:setSelectedState(false);
        else
            fntA2:setVisible(true);
            fntB2:setVisible(false);
            fntB1:setVisible(true);
            self.pPan1:setScale(0);
            self.pPan2:setScale(1);
            if self.isNoLoad == true then
                self.isNoLoad = false;
                self:lGuildDraw();
            end
            self.checkBox1:setSelectedState(false);
        end

    end

    self.checkBox1:setTouchEnabled(true);
    self.checkBox2:setTouchEnabled(true);
    self.checkBox1:addEventListenerCheckBox(onCheckBox);
    self.checkBox2:addEventListenerCheckBox(onCheckBox);
    self.checkBox1:setTag(1);
    self.checkBox2:setTag(2);
end

-- 公会奖励
function LDNDLayerGuildBattleScoreReward:lGuildDraw()
    local labelGx = _.getLabelAtlasByName(self.pPan2, 'nlbmyscoreGX');
    local labelPm = _.getLabelAtlasByName(self.pPan2, 'nlbRankPM');
    local pListView = _.getListViewByName(self.pPan2, 'ListView_item');
    local pTemplat = _.getImageViewByName(self.pLayout, 'imgLeitiao2');
    local pLabel = _.getLabelByName(self.pPan2, 'Label_1');
    pLabel:setVisible(false);
    local myRank = g_lglobal.pMyGuildInfo.iGuildTotalRank;
    if myRank <= 0 then
        pLabel:setVisible(true);
        return;
    end

    labelGx:setStringValue(g_lglobal.pMyGuildInfo.iGuildTotalScore);
    labelPm:setStringValue(myRank);

    local tData = { };
    local len = g_lglobal:getRankAwardInfoNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getRankAwardInfoByIndex(i);
        if (data ~= nil) then
            if (data.tRankType == 5) and myRank <= data.iRankNum then
                local t = { };
                tData.boxId = data.iBoxId;
                break;
            end
        end
    end

    local l = g_lglobal:getBoxInfoNum();
    local tCount = { };
    local tShopId = { };
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();

    for j = 0, l - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if (box.iBoxId == tData.boxId) then
                local goods = g_lglobal:getOriginalGoodsById(box.iItemId);
                if (goods ~= nil) then
                    if (goods.role == 0) or(goods.role == job) then
                        table.insert(tCount, box.iCount);
                        table.insert(tShopId, box.iItemId);
                    end
                end
            end
        end
    end

    for k, v in pairs(tShopId) do
        local item = pTemplat:clone();
        _.getLabelAtlasByName(item, 'AtlasLabel_20'):setStringValue(tCount[k]);
        local goodsIcon = DNDGoods:create(v);
        _.getImageViewByName(item, 'item'):addNode(clscast(goodsIcon, 'CCNode'));
        pListView:pushBackCustomItem(item);
    end

end

-- 关闭按钮点击回调
function LDNDLayerGuildBattleScoreReward:lOnBtnCloseClick()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        -- 判断是否还有奖励没领取
        if (self.iRewardNum <= 0) then
            g_lglobal.pMyGuildInfo:lSetGuildWarRewardRedDot(false)
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_REFGOULIDJFAWARD);
        end
        -- 从父节点移除
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        clscast(self, "CCNode"):removeFromParentAndCleanup(true);
    end
end
-- 从本地加载奖励数据
function LDNDLayerGuildBattleScoreReward:lLoadLocalRewardData()
    for i = 1, 1000 do
        local reward = g_lglobal:getPvpAwardInfo(i, self.RANKTYPE);
        if (reward ~= nil) then
            table.insert(self.tLocalRewardData, reward);
        else
            return;
        end
    end
end
-- 加载积分奖励数据
function LDNDLayerGuildBattleScoreReward:lLoadScoreRewardData()
    if (g_lglobal.tGuildScoreRewardCache ~= nil) then
        self:lCreateScoreRewardList();
        self:lInitCheckBox();
    else
        local pData = LNetGetGuildScoreRewardList.new();
        lSend(pData, self, true);
    end
end
function LDNDLayerGuildBattleScoreReward:lCreateScoreRewardList()
    -- 秘境积分
    local pLabelScore = clscast(self.pUILayer:getWidgetByName("nlbmyscore"), "LabelAtlas");
    if (pLabelScore ~= nil) then
        pLabelScore:setStringValue(self.iMyScore);
    end
    -- 创建列表项
    self.tBox = { };

    -- 物品图标,数量
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();

    for k, v in pairs(self.tLocalRewardData) do
        self.tBox[v.box_id] = { };
    end

    local iLen = g_lglobal:getBoxInfoNum();
    for i = 0, iLen - 1 do
        local boxInfo = g_lglobal:getBoxInfo(i);
        if (boxInfo ~= nil) then
            if self.tBox[boxInfo.iBoxId] ~= nil then
                local goods = g_lglobal:getOriginalGoodsById(boxInfo.iItemId);
                if (goods ~= nil and(goods.role == 0 or goods.role == job)) then
                    self.tBox[boxInfo.iBoxId].itemId = goods.id;
                    self.tBox[boxInfo.iBoxId].count = boxInfo.iCount;
                end
            end
        end
    end

    self.pListViewReward:removeAllItems();
    for k, v in pairs(self.tLocalRewardData) do
        local fun = function()
            local pItem = self:lCreateItem(v);
            if (pItem ~= nil) then
                self.pListViewReward:pushBackCustomItem(pItem);
                self.pListViewReward:refreshView();
            end
        end
        local pDelayTime = CCDelayTime:create(0.01 * k);
        local pCallFunc = CCCallFunc:create(fun);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
    end
end
function LDNDLayerGuildBattleScoreReward:lCreateItem(buf)
    local pItem = self.pImgItemTemp:clone();
    pItem:setVisible(true);
    -- 积分数
    local pLabelScore = clscast(UIHelper:seekWidgetByName(pItem, "nlbJiFenShu"), "LabelAtlas");
    if (pLabelScore ~= nil) then
        pLabelScore:setStringValue(buf.max_point);
    end

    local pLabelNumber = clscast(UIHelper:seekWidgetByName(pItem, "AtlasLabel_20"), "LabelAtlas");
    local pImgIcon = clscast(UIHelper:seekWidgetByName(pItem, "itemIcon"), "ImageView");
    if (pLabelNumber ~= nil and pImgIcon ~= nil) then
        pLabelNumber:setStringValue(self.tBox[buf.box_id].count);
        local goodsIcon = DNDGoods:create(self.tBox[buf.box_id].itemId);
        pImgIcon:setOpacity(0);
        clscast(pImgIcon, "CCNode"):addNode(clscast(goodsIcon, "CCNode"));
    end

    -- 未达成标签，领取按钮，已领取标签
    local pPanelDontReach = clscast(UIHelper:seekWidgetByName(pItem, "PanelWDC"), "Layout");
    local pBtnDraw = clscast(UIHelper:seekWidgetByName(pItem, "btnLq"), "Button");
    local pPanelHaveDraw = clscast(UIHelper:seekWidgetByName(pItem, "PanelYLQ"), "Layout");
    if (pPanelDontReach ~= nil and pBtnDraw ~= nil and pPanelHaveDraw ~= nil) then
        pPanelDontReach:setVisible(true);
        pPanelDontReach:setScale(0);
        pBtnDraw:setVisible(true);
        pBtnDraw:setScale(0);
        pBtnDraw:setTouchEnabled(true);
        pBtnDraw:setTag(buf.level);
        pBtnDraw:addTouchEventListener(self:lOnBtnDrawClick());
        pPanelHaveDraw:setVisible(true);
        pPanelHaveDraw:setScale(0);
        -- 未达成，达成，已领三种状态中的一种
        local state = false;
        if (state == false) then
            if (self.iMyScore < buf.max_point) then
                pPanelDontReach:setScale(1);
                state = true;
            end
        end
        if (state == false) then
            for k, v in pairs(g_lglobal.tGuildScoreRewardCache) do
                if (v == buf.level) then
                    pPanelHaveDraw:setScale(1);
                    state = true;
                    break;
                end
            end
        end
        if (state == false) then
            pBtnDraw:setScale(1);
            self.iRewardNum = self.iRewardNum + 1;
        end
    end
    return pItem;
end
-- 领取按钮点击回调
function LDNDLayerGuildBattleScoreReward:lOnBtnDrawClick()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        -- 向服务器发送领取协议
        local pBtn = clscast(pSend, "Button");
        local level = pBtn:getTag();
        for k, v in pairs(g_lglobal.tGuildScoreRewardCache) do
            if (v == level) then
                return;
                -- 如果已经领取过了就直接返回
            end
        end
        table.insert(g_lglobal.tGuildScoreRewardCache, level);
        local pData = LNetGetGuildScoreReward.new();
        pData.iRewardType = 2;
        pData.iRewardLevel = level;
        lSend(pData, self, false);
        -- 已领取数量-1
        self.iRewardNum = self.iRewardNum - 1;
        -- 领奖弹窗
        for k, v in pairs(self.tLocalRewardData) do
            if (v.level == level) then
                local pLayer = LLayerSignInDraw.new();
                pLayer:lDrawOKShowByBoxId(self, v.box_id);
                break;
            end
        end

        -- 更改按钮状态
        pSend:setTouchEnabled(false);
        pSend:setVisible(false);
        local parent = pBtn:getParent();
        if (parent ~= nil) then
            local pImgItem = clscast(parent, "ImageView");
            local pPanelHaveDraw = clscast(UIHelper:seekWidgetByName(pImgItem, "PanelYLQ"), "Layout");
            if (pPanelHaveDraw ~= nil) then
                pPanelHaveDraw:setScale(1);
            end
        end

    end
end

LSceneList[g_lglobal.tSceneId.SCENEID_LUA_GUILDWAR_SCOREREWARD] = LDNDLayerGuildBattleScoreReward;
-- endregion
