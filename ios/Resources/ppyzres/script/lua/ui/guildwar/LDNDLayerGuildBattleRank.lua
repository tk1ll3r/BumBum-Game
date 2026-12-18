-- region *.lua
-- Date
-- 此文件由[BabeLua]插件自动生成
LDNDLayerGuildBattleRank = class("LDNDLayerGuildBattleRank", function()
    return DNDScene:create(999);
end );

local m = LDNDLayerGuildBattleRank;
m.pUILayer = nil;
m.pCheckBox = { };
m.pBtnClose = nil;
m.pPanelMystery = nil;
m.pListViewMystery = nil; -- 秘境战绩list
m.pImgMysteryTemp = nil; -- 秘境战绩列表item模板
m.pPanelBattle = nil;
m.pListViewBattle = nil; -- 对战战绩list
m.pImgBattleTemp = nil; -- 对战战绩列表item模板

function LDNDLayerGuildBattleRank:lInit()
    local pLNode = clscast(self, "CCNode");
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    return false;
end
function LDNDLayerGuildBattleRank:lOnNetRecv(buf)
    if buf.iMainType == MAIN_GUILD then
        if buf.iSubType == GUILD_GetGuildPveLogList then
            local temp = { };
            temp.tLogDate = buf.tLogDate;
            -- 日志日期
            temp.tGuildRank = buf.tGuildRank;
            -- 公会排名
            temp.tGuildScore = buf.tGuildScore;
            -- 公会积分
            temp.tPlayerName = buf.tPlayerName;
            -- 玩家名字
            temp.tPlayerScore = buf.tPlayerScore;
            -- 玩家积分
            temp.iTopScore = buf.iTopScore;
            -- 最高积分
            temp.iCurrDifficult = buf.iCurrDifficult;
            -- 当前难度
            g_lglobal.tGuildBattleMysteryCache = temp;
            self:lCreateMysteryList(g_lglobal.tGuildBattleMysteryCache)
        end
    end
end
function LDNDLayerGuildBattleRank:lOnEnter()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_GongHuiZhan_4Zhanji.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        self.pUILayer:addWidget(pLayout)
    else
        return false;
    end
    local pNode = clscast(self, "CCNode");
    pNode:addChild(self.pUILayer);
    self:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildPveLogList)
    self:lInitUI();
end
-- 初始化UI
function LDNDLayerGuildBattleRank:lInitUI()
    -- 关闭按钮
    self.pBtnClose = clscast(self.pUILayer:getWidgetByName("btnClose"), "Button");
    if (self.pBtnClose ~= nil) then
        self.pBtnClose:setTouchEnabled(true)
        self.pBtnClose:addTouchEventListener(self:lOnBtnCloseClick());
    end

    -- 秘境战绩
    self.pPanelMystery = clscast(self.pUILayer:getWidgetByName("Panel_zhanji1"), "Layout");
    self.pListViewMystery = clscast(self.pUILayer:getWidgetByName("listview1"), "ListView");
    self.pImgMysteryTemp = clscast(self.pUILayer:getWidgetByName("imgLeitiao1"), "ImageView");

    local pImge2 = self.pUILayer:getWidgetByName('Panel_zhanji2');
    local name1 = _.getLabelByName(pImge2, 'Label_GHName');
    local name2 = _.getLabelByName(pImge2, 'Label_GHName_di');
    name1:setText(g_lglobal.pMyGuildInfo.sGuildName);
    name2:setText(g_lglobal.pMyGuildInfo.sGuildName);

    -- 请求秘境战绩数据
    self:lLoadMysteryData();
end
-- 关闭按钮点击回调
function LDNDLayerGuildBattleRank:lOnBtnCloseClick()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        clscast(self, "CCNode"):removeFromParentAndCleanup(true);
    end
end

-- 加载秘境战绩数据
function LDNDLayerGuildBattleRank:lLoadMysteryData()
    if (#g_lglobal.tGuildBattleMysteryCache > 0) then
        self:lCreateMysteryList(g_lglobal.tGuildBattleMysteryCache);
    else
        local pData = LNetGetGuildPveLogListOk.new();
        lSend(pData, self, true);
    end
end
-- 创建秘境战绩ListView
function LDNDLayerGuildBattleRank:lCreateMysteryList(buf)
    -- 当前秘境难度
    local level = g_lglobal.tGuildBattleMysteryCache.iCurrDifficult;
    local pLabelCurDifficulty = _.getLabelBMFontByName(self.pPanelMystery, "fnt_Lv_now");
    if (pLabelCurDifficulty ~= nil) then
        if (level <= 0) then
            pLabelCurDifficulty:setText(g_lglobal:getClientText("E_FRIENDINFO_NEW_NOTITLE"));
        else
            local str = g_lglobal:getClientText("E_GUILDBATTLE_DIFFICULT" .. level);
            pLabelCurDifficulty:setText(str);
        end
    end
    -- 下级秘境难度
    local pLabelNextDifficulty = clscast(UIHelper:seekWidgetByName(self.pPanelMystery, "Label_lv_next"), "Label");
    if (pLabelNextDifficulty ~= nil) then
        local nextLevel = level + 1;
        if (nextLevel > LSceneGuildWarHall.MAX_DIFFICULT_LEVEL) then
            nextLevel = LSceneGuildWarHall.MAX_DIFFICULT_LEVEL;
        end
        local str = g_lglobal:getClientText("E_GUILDBATTLE_DIFFICULT" .. nextLevel);
        pLabelNextDifficulty:setText(str);
    end
    -- 最高积分
    local pLabelTopScore = clscast(UIHelper:seekWidgetByName(self.pPanelMystery, "nlbValTopScore"), "LabelAtlas");
    if (pLabelTopScore ~= nil) then
        pLabelTopScore:setStringValue(buf.iTopScore);
    end
    -- 创建列表item
    self.pListViewMystery:removeAllItems();
    for k, v in pairs(g_lglobal.tGuildBattleMysteryCache.tLogDate) do
        local pItem = self:lCreateItem(buf, k);
        if (pItem ~= nil) then
            self.pListViewMystery:pushBackCustomItem(pItem);
        end
    end
    local items = self.pListViewMystery:getItems();
    local count = items:count();
    local pNotIcon = self.pUILayer:getWidgetByName('skill_yanwu');
    if count <= 0 then
        pNotIcon:setVisible(true);
        clscast(pNotIcon, 'ImageView'):loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png");
    else
        pNotIcon:setVisible(false);
    end
end
function LDNDLayerGuildBattleRank:lCreateItem(buf, k)
    local pItem = self.pImgMysteryTemp:clone();
    pItem:setVisible(true);
    -- 时间
    local pLabelTime = clscast(UIHelper:seekWidgetByName(pItem, "Label_time"), "Label");
    if (pLabelTime ~= nil) then
        local iSeverTime = g_lglobal.iSysTime;
        local iDayAgo = iSeverTime - buf.tLogDate[k];
        local str = string.format(g_lglobal:getClientText("E_GUILDBATTLE_DAYAGO"), math.ceil(iDayAgo / 86400))
        pLabelTime:setText(str);
    end
    -- 排名
    local pFntRank = clscast(UIHelper:seekWidgetByName(pItem, "fntMJ_Rank"), "LabelBMFont");
    if (pFntRank ~= nil) then
        local str = string.format(g_lglobal:getClientText("E_GUILDBATTLE_RANK"), buf.tGuildRank[k]);
        pFntRank:setText(str);
    end
    -- 总积分
    local pLabelScore = clscast(UIHelper:seekWidgetByName(pItem, "nlbMJ_Score"), "LabelAtlas");
    if (pLabelScore ~= nil) then
        pLabelScore:setStringValue(buf.tGuildScore[k]);
    end
    -- 会员排名
    for i = 1, 3 do
        local pLabelName = clscast(UIHelper:seekWidgetByName(pItem, "Label_HYName" .. i), "Label");
        local pLabelScore = clscast(UIHelper:seekWidgetByName(pItem, "Val_HYJifen" .. i), "Label");
        if (pLabelName ~= nil and pLabelScore ~= nil) then
            local name = "";
            local score = 0;
            name = buf.tPlayerName[(k - 1) * 3 + i];
            score = buf.tPlayerScore[(k - 1) * 3 + i];
            if (name ~= "") then
                pLabelName:setText(name);
                pLabelScore:setText(score);
            else
                pLabelName:setText("");
                pLabelScore:setText("");
            end
        end
    end
    return pItem;
end

LSceneList[g_lglobal.tSceneId.SCENEID_LUA_GUILDWAR_RANKLOG] = LDNDLayerGuildBattleRank;
-- endregion
