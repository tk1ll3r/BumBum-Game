-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/27
-- 此文件由[BabeLua]插件自动生成

LSceneRankKing = class("LSceneRankKing", function()
    return DNDScene:create(999)
end )

m = LSceneRankKing;
m.pUILayer = nil;
m.pLayout = nil;
m.iSelectItype = 0;
m.lastTiem = 0;
m.iMyCq = 0;


function LSceneRankKing:lGotoRevenge(var, iMyCq)
    local node = LSceneRankKing.new();
    node.lastTiem = var;
    node.iMyCq = iMyCq;
    local pLNode = clscast(node, "CCNode")
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
end

function LSceneRankKing:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_MainRankList_TT.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
        self.pLayout = pLayout;
    end

    ----------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    self.pTitleMode = _.getImageViewByName(self.pLayout, 'skill_yanwu');
    self.pTitleMode:setVisible(false)
    self:AddNetEventListener(MAIN_QUALIFYING, QUALIFYING_GetGlobalTTRankList);
end

function LSceneRankKing:lAnimotion()
    local item = self.pUILayer:getWidgetByName('img9Wj');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

function LSceneRankKing:lAddMoney()
    local pMoney = self.pUILayer:getWidgetByName('panelPlayerMoney');
    if (pMoney ~= nil) then
        local node = DNDPlayerMoney:create();
        pMoney:addNode(clscast(node, 'CCNode'));
    end
end

function LSceneRankKing:lOnEnter()
    self:lInit();
    self:lAnimotion();
    self:lAddMoney();

    local isShow = g_lglobal.tSDKConfig.SDK_SHOWSPANPVP;

    if isShow == false then
        for i = 1, 4 do
            local str = 'chbTabBtn0' .. i
            local node = _.getCheckBoxByName(self.pLayout, str)
            if node then
                node:setVisible(false);
            end
        end
    end

    local run = function()
        self:lInitControl();
        local tabIndex = 1;
        if isShow == false then
            for k, v in pairs(self.tTab) do
                if v:getTag() ~= 2 then
                    v:setTouchEnabled(false);
                    v:setVisible(false);
                else
                    v:setPosition(ccp(self.tTab[1]:getPositionX(), self.tTab[1]:getPositionY()));
                    tabIndex = 2;
                    v:setVisible(true);
                end
            end
        end
        self:lOnTabTouch()(self.tTab[tabIndex], CHECKBOX_STATE_EVENT_SELECTED);
    end

    local pDelayTime = CCDelayTime:create(0.2);
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end



function LSceneRankKing:lOnNetRecv(buf)
    if buf.iMainType == MAIN_QUALIFYING then
        if buf.iSubType == QUALIFYING_GetGlobalTTRankList then
            g_lglobal.tRankKingData[buf.iType][buf.iPageIndex] = buf;
            -- +1 --
            clscast(g_lglobal.tRankKingData[buf.iType][buf.iPageIndex], 'CCObject'):retain();
            self:lLoadList(buf);
        end
    end
end

function LSceneRankKing:lOnNetRecv2(buf)
    if buf.iMainType == MAIN_QUALIFYING then
        if buf.iSubType == QUALIFYING_GetGlobalTTRankList then
            self:lLoadList(buf);
        end
    end
end

-- 初始化控件 
function LSceneRankKing:lInitControl()
    self.tTab = { };
    for i = 1, 4 do
        local str = 'chbTabBtn0' .. i
        local node = _.getCheckBoxByName(self.pLayout, str)
        if node then
            node:setSelectedState(false);
            node:setTag(i);
            node:addEventListenerCheckBox(self:lOnTabTouch())
            table.insert(self.tTab, node)
        end
    end

    self.pTemplatePanlenA = _.getImageViewByName(self.pLayout, 'imgRankItem')
    self.pTemplatePanlenB = _.getImageViewByName(self.pLayout, 'imgRankItem_self')
    self.pTemplatePanlenC = _.getImageViewByName(self.pLayout, 'imgShangji')
    self.pTemplatePanlenD = _.getImageViewByName(self.pLayout, 'imgShangji_old')
    self.pTemplatePanlenE = _.getImageViewByName(self.pLayout, 'imgChuanqi')

    self.pList = { };
    self.bIsLoad = { };
    self.tPageIndex = { };
    self.tTotalPage = { };
    for i = 1, 4 do
        local str = 'ListView_' .. i
        local node = _.getListViewByName(self.pLayout, str)
        node:setTag(i)
        node:setScale(0)
        node:setVisible(true)
        node:addEventListenerScrollView(self:lScroListView())
        table.insert(self.pList, node)
        table.insert(self.bIsLoad, false)
        table.insert(self.tPageIndex, 0)
        table.insert(self.tTotalPage, 0)
    end

    local pBtnClose = _.getButtonByName(self.pLayout, 'btnBack')
    pBtnClose:addTouchEventListener(self:lOnClose())
end

function LSceneRankKing:lOnClose()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end

function LSceneRankKing:lOnTabTouch()
    return function(pSend, iType)
        if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
            clscast(pSend, 'CheckBox'):setSelectedState(true)
            return
        end

        local tag = pSend:getTag();
        for k, v in pairs(self.tTab) do
            local fntA = _.getLabelBMFontByName(v, 'chbFontHY01')
            local fntB = _.getLabelBMFontByName(v, 'chbFontHY02')
            if tag == v:getTag() then
                fntA:setVisible(true);
                fntB:setVisible(false);
                clscast(v, 'CheckBox'):setSelectedState(true)
            else
                fntA:setVisible(false);
                fntB:setVisible(true);
                clscast(v, 'CheckBox'):setSelectedState(false)
            end
        end

        self:lCheckBox(tag)
    end
end

function LSceneRankKing:lCheckBox(iType)
    self.iSelectItype = iType;
    local listView = nil;
    for k, v in pairs(self.pList) do
        if iType == k then
            v:setScale(1)
            listView = v
        else
            v:setScale(0)
        end
    end

    local count = listView:getItems():count()
    if count <= 0 then
        self:lGetRankData(iType)
    end

    if #g_lglobal.tRankKingData[iType] > 0 then
        local pNotIcon = self.pTitleMode
        pNotIcon:setVisible(false);
        local tag = listView:getTag();

        if tag ~= 2 then
            if listView:getItems():count() > 1 then
                pNotIcon:setVisible(false)

            else
                pNotIcon:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png");
                pNotIcon:setVisible(true)
            end
        else
            if listView:getItems():count() > 0 then
                pNotIcon:setVisible(false)
            else
                pNotIcon:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png");
                pNotIcon:setVisible(true)
            end
        end
    end

end

-- 获取数据
function LSceneRankKing:lGetRankData(iType)

    if iType == 1 then
        if #g_lglobal.tRankKingData[3] <= 0 then
            local pData = LNetKingWinDotRank.new();
            pData.iPageIndex = 1
            pData.iType = 3
            lSend(pData, self, true);
        end
    end

    if ((self.tPageIndex[iType] + 1) <= self.tTotalPage[iType]) or(self.tPageIndex[iType] == 0) then

        self.bIsLoad[iType] = false;

        if #g_lglobal.tRankKingData[iType] > 0 then
            if g_lglobal.tRankKingData[iType][self.tPageIndex[iType] + 1] then
                self:lOnNetRecv2(g_lglobal.tRankKingData[iType][self.tPageIndex[iType] + 1]);
                return;
            end
        end

        local pData = LNetKingWinDotRank.new();
        pData.iPageIndex = self.tPageIndex[iType] + 1
        pData.iType = iType
        lSend(pData, self, true);

        cclog("getdata itype = %d, page = %d .....", iType, self.tPageIndex[iType] + 1)
    end
end

-- 加载列表
function LSceneRankKing:lLoadList(tRankData)
    local listView = self.pList[tRankData.iType]

    if tRankData.iType == 3 and self.iSelectItype == 1 then
        local node = self.pList[1];
        if #g_lglobal.tRankKingData[1] <= 0 then
            return
        elseif node:getItems():count() <= 0 then
            listView = node;
            tRankData = g_lglobal.tRankKingData[1][1];
        end
    end

    local tag = listView:getTag()

    if tag == 1 and #g_lglobal.tRankKingData[3] <= 0 then
        return
    end

    if tRankData.iPageIndex == 1 and listView:getItems():count() <= 0 then
        local item = nil
        if tag == 1 then
            item = self:lCreateTt()
        end

        if (tag == 1 and item == nil) or tag == 3 then
            item = self:lCreatUp(tag)
        end

        if tag == 4 then
            item = self:lCreateCq();
        end

        if item then
            listView:pushBackCustomItem(item)
        end
    end


    for k, v in pairs(tRankData.tRank) do
        local t = { };
        t.rank = tRankData.tRank[k];
        t.upRank = tRankData.tUpRank[k];
        t.headId = tRankData.tHeadId[k];
        t.name = tRankData.tName[k];
        t.GuildName = tRankData.tGuildName[k];
        t.winDot = tRankData.tWinDot[k];
        t.playerId = tRankData.tPlayerId[k];
        t.areaId = tRankData.tAreaId[k];
        t.areaCode = tRankData.tAreaCode[k];
        local item = self:lCreateItme(t, tag);
        listView:pushBackCustomItem(item);
    end

    listView:refreshView()

    self.tPageIndex[tRankData.iType] = tRankData.iPageIndex;
    self.tTotalPage[tRankData.iType] = tRankData.iTotalPage;
    self.bIsLoad[tag] = true

    if (tRankData.iTotalPage == 0) then
        self.tPageIndex[tRankData.iType] = 1;
    end

    local pNotIcon = self.pTitleMode;
    pNotIcon:setVisible(false);

    if tag == self.iSelectItype then
        if tag ~= 2 then
            if listView:getItems():count() > 1 then
                pNotIcon:setVisible(false)

            else
                pNotIcon:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png");
                pNotIcon:setVisible(true)
            end
        else
            if listView:getItems():count() > 0 then
                pNotIcon:setVisible(false)
            else
                pNotIcon:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png");
                pNotIcon:setVisible(true)
            end
        end
    end

end

function LSceneRankKing:lScroListView()
    return function(pSend, iType)
        local item = clscast(pSend, 'ListView'):getInnerContainer();
        local iY = clscast(item, 'CCNode'):getPositionY();
        local tag = pSend:getTag()
        if (iY < -260) or self.bIsLoad[tag] == false then return; end
        self.bIsLoad[tag] = false
        self:lGetRankData(pSend:getTag())
    end
end


-- 创建 item
function LSceneRankKing:lCreateItme(tData, iType)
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
    local upTitle = _.getPanelByName(item, 'Panel_230');
    local pWinDot = _.getLabelAtlasByName(item, 'nlbnumJiFen');
    local pIcon = _.getImageViewByName(item, 'imgTx');
    local pAreaIcon = _.getImageViewByName(item, 'imgFlag');
    local pAreaTitle = _.getLabelByName(item, 'txtS');
    rankA:setVisible(false);
    rankB:setVisible(false);
    pIcon:setOpacity(0);
    upTitle:setVisible(false);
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

    if iType ~= 4 then
        local level = g_lglobal.lGetKingPhasesLevel(tData.winDot);
        local effInfo = g_lglobal.lGetKingPvpDataByLevel(level);
        local effect = DNDUiHelper:createCCBEffect(effInfo.eff_normal);
        clscast(effect, 'CCNode'):setScale(0.25);
        pIcon:removeAllNodes();
        pIcon:addNode(clscast(effect, 'CCNode'));
    else
        pIcon:setOpacity(255);
        pIcon:loadTexture(UI_COIN_PATH .. "imgCQBi.png");
    end

    local tHeadId = string.split(tData.headId, ',');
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

    if iType ~= 3 and iType ~= 2 then
        upTitle:setVisible(true);
        local up = _.getImageViewByName(upTitle, 'imgSs');
        local down = _.getImageViewByName(upTitle, 'imgXj');
        local var = _.getLabelBMFontByName(upTitle, 'fntZi');
        local equal = _.getImageViewByName(upTitle, 'imgXj_2');
        up:setVisible(false);
        down:setVisible(false);
        var:setVisible(false);
        equal:setVisible(false);

        local isUp = 0;
        local count = tData.upRank;
        if count > 0 then
            isUp = 1;
        elseif tData.upRank == 0 then
            isUp = 0;
        else
            count = count * -1;
            isUp = 2;
        end

        if isUp == 0 then
            equal:setVisible(true);
        elseif isUp == 1 then
            up:setVisible(true);
        else
            down:setVisible(true);
        end

        if isUp > 0 then
            local str = '';
            var:setVisible(true);
            if count > 99 then
                var:setText('99+');
            else
                var:setText(count);
            end
        end
    end

    if iType ~= 2 then
        local tAreaStr = string.split(tData.areaId, '_')
        pAreaTitle:setText("(S" .. tAreaStr[2] .. ")")
        pAreaIcon:loadTexture(UI_PATH_FLAG .. tData.areaCode .. '.png')
    else
        pAreaTitle:setVisible(false);
        pAreaIcon:setVisible(false);
    end

    return item;
end

-- 创建 天梯赛季
function LSceneRankKing:lCreateTt()
    local item = self.pTemplatePanlenC:clone();
    local tRankData = g_lglobal.tRankKingData[3][1];
    if #tRankData.tRank <= 0 then return nil; end

    local tRanTxt = { };
    local tNameTxt = { };
    local tNum = { };
    local tLine = { };
    local pIcon = _.getImageViewByName(item, 'imgJiangbei');
    local pTime = _.getLabelByName(item, 'txtTime');
    pIcon:setOpacity(0);

    for i = 1, 3 do
        local s1 = 'txtZi' .. i;
        local s2 = 'txtName' .. i;
        local s3 = 'txtShu' .. i;
        local s4 = 'imgXian_' .. i;
        local node1 = _.getLabelByName(item, s1);
        local node2 = _.getLabelByName(item, s2);
        local node3 = _.getLabelByName(item, s3);
        node1:setVisible(false);
        node2:setVisible(false);
        node3:setVisible(false);
        table.insert(tRanTxt, node1);
        table.insert(tNameTxt, node2);
        table.insert(tNum, node3);
        if i < 3 then
            local node4 = _.getImageViewByName(item, s4);
            node4:setVisible(false);
            table.insert(tLine, node4);
        end
    end

    local dot = 0;

    for k, v in pairs(tRankData.tRank) do
        if k > 3 then break; end
        if v == 1 then dot = tRankData.tWinDot[1]; end
        tRanTxt[k]:setVisible(true);
        tNameTxt[k]:setVisible(true);
        tNum[k]:setVisible(true);
        if tLine[k] then tLine[k]:setVisible(true); end
        tNameTxt[k]:setText(tRankData.tName[k]);
        tNum[k]:setText(tRankData.tWinDot[k]);
    end
    local level = g_lglobal.lGetKingPhasesLevel(dot);
    local effInfo = g_lglobal.lGetKingPvpDataByLevel(level);
    local effect = DNDUiHelper:createCCBEffect(effInfo.eff_normal);
    clscast(effect, 'CCNode'):setScale(0.3);
    pIcon:removeAllNodes();
    pIcon:addNode(clscast(effect, 'CCNode'));

    local str = "";
    local lastTiem = self.lastTiem;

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

    pTime:setText(str);

    local btnChenck = _.getButtonByName(item, 'btnCheck');
    local onChenck = function(pSend, iType) if iType == TOUCH_EVENT_ENDED then self:lCheckBox(3); end end
    btnChenck:addTouchEventListener(onChenck)

    return item;
end

-- 创建 天梯上一季
function LSceneRankKing:lCreatUp(iType)
    local item = self.pTemplatePanlenD:clone();
    local tRankData = g_lglobal.tRankKingData[iType][1];
    if #tRankData.tRank <= 0 then return nil; end

    local dot = g_lglobal.tRankKingData[iType][1].tWinDot[1];
    local level = g_lglobal.lGetKingPhasesLevel(dot);
    local effInfo = g_lglobal.lGetKingPvpDataByLevel(level);
    local effect = DNDUiHelper:createCCBEffect(effInfo.eff_normal);

    local pIcon = _.getImageViewByName(item, 'imgJiangbei');
    pIcon:setOpacity(0);
    clscast(effect, 'CCNode'):setScale(0.23);
    pIcon:removeAllNodes();
    pIcon:addNode(clscast(effect, 'CCNode'));

    local t13 = _.getLabelBMFontByName(item, 'fntZi13');
    local t23 = _.getLabelBMFontByName(item, 'fntZi23');
    local t12 = _.getLabelBMFontByName(item, 'fntZi12');
    local t22 = _.getLabelBMFontByName(item, 'fntZi22');

    t13:setVisible(false);
    t23:setVisible(false);
    t12:setVisible(false);
    t22:setVisible(false);

    if iType == 1 then
        t12:setVisible(true);
        t22:setVisible(true);
    else
        t13:setVisible(true);
        t23:setVisible(true);
    end

    local btnChenck = _.getButtonByName(item, 'btnGoback');
    local onChenck = function(pSend, iType) if iType == TOUCH_EVENT_ENDED then self:lCheckBox(1); end end
    btnChenck:addTouchEventListener(onChenck)

    return item;
end

function LSceneRankKing:lCreateCq()
    local item = self.pTemplatePanlenE:clone();

    local pMyCq = _.getLabelAtlasByName(item, 'nlbnumJiFen');
    pMyCq:setStringValue(self.iMyCq);

    return item;
end

function LSceneRankKing:lOnExit()
    self:removeNetEventListener(MAIN_QUALIFYING, QUALIFYING_GetGlobalTTRankList);
end
