-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/10/7
-- 此文件由[BabeLua]插件自动生成



-- endregion
-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/10
-- 此文件由[BabeLua]插件自动生成
LLayerBoxDraw = class("LLayerBoxDraw", function()
    return DNDScene:create(999);
end );


local m = LLayerBoxDraw;
m.pUILayer = nil;
m.tTab = { };
m.tListView = { };
m.pLayout = nil;
m.pMyTeamItemTmp = nil;
m.tIsLoadList = { };
m.BOX_TYPE_WIN2 = 100;
m.BOX_TYPE_WIN3 = 108;
m.BOX_TYPE_WIN = 85;
m.BOX_TYPE_CONTINUE = 86;
m.BOX_TYPE_SEASON = 63;
m.iMyIntegral = 0;
m.iTeachStep = 0
m.pTitleTank = nil;

function LLayerBoxDraw:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_pvp_15tianti_jiangli.json");
    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pLayout = pLayout;
    end

    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    return false;
end

function LLayerBoxDraw:lOnEnter()
    self:lGetboxInfo();
    self:lAnima();

    local onBtnGoto = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_REFKINGPVPREDDOT);
            clscast(self, "CCNode"):removeFromParentAndCleanup(true);
        end
    end

    -- 退出
    local pBtnCloseShop = self.pUILayer:getWidgetByName('btnBack');
    pBtnCloseShop:setTouchEnabled(true);
    pBtnCloseShop:setTag(-1);
    pBtnCloseShop:addTouchEventListener(onBtnGoto);

    self:lInitUI();

    local run = function()
        self:lOnCheckBox(1);
        self:lRefRedDot();
    end

    local pDelayTime = CCDelayTime:create(0.2);
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);

    self:nextGuide();
end


function LLayerBoxDraw:lRefRedDot()

    if (g_lglobal.tKingPvpTaskData == nil) then return; end

    for k, v in pairs(self.tTab) do
        local pDot = _.getImageViewByName(v, 'imgRed');
        pDot:setVisible(false);
    end

    for k, v in pairs(g_lglobal.tKingPvpTaskData.tIds) do
        local info = g_lglobal:getTaskInfoById(v);
        if (info.group == self.BOX_TYPE_WIN) or(info.group == self.BOX_TYPE_WIN2) or(info.group == self.BOX_TYPE_WIN3) then
            if (g_lglobal.tKingPvpTaskData.tStatus[k] == 2) then
                local pDot = _.getImageViewByName(self.tTab[1], 'imgRed');
                pDot:setVisible(true);
                break;
            end
        end
    end

    for k, v in pairs(g_lglobal.tKingPvpTaskData.tIds) do
        local info = g_lglobal:getTaskInfoById(v);
        if (info.group == self.BOX_TYPE_CONTINUE) then
            if (g_lglobal.tKingPvpTaskData.tStatus[k] == 2) then
                local pDot = _.getImageViewByName(self.tTab[2], 'imgRed');
                pDot:setVisible(true);
                break;
            end
        end
    end
end

function LLayerBoxDraw:lInitUI()
    self.tIsLoadList = { };
    self.tTab = { };
    self.tListView = { };
    self.pTitleTank = _.getLabelByName(self.pLayout, 'Label_PMtips');
    if self.pTitleTank then
        local str = self.pTitleTank:getStringValue();
        str = string.format(str, g_lglobal.lGetPrizeVal('need_integral'));
        self.pTitleTank:setText(str);
    end
    self.pTitleTank:setVisible(true);
    self.pTitleTank:setScale(0);

    for i = 0, 2 do
        local s1 = 'CheckBox' .. i;
        local s2 = 'listview' .. i;
        local node1 = _.getCheckBoxByName(self.pLayout, s1);
        local node2 = _.getListViewByName(self.pLayout, s2);
        node1:addEventListenerCheckBox(self:lOnCheck());
        node1:setTag(i + 1);
        node2:setTag(i + 1);
        node2:setZOrder(1);
        table.insert(self.tTab, node1);
        table.insert(self.tListView, node2);
        table.insert(self.tIsLoadList, false);
    end

    self.pIsTaksFinish = _.getImageViewByName(self.pLayout, 'imgFinish');
    self.pIsTaksFinish:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png");
    self.pIsTaksFinish:setTag(0);
    self.pIsTaksFinish:setVisible(false);
    self.pIsTaksFinish:setZOrder(0);
end

function LLayerBoxDraw:lOnCheck()
    return function(pSend, iType)
        if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
            clscast(pSend, 'CheckBox'):setSelectedState(true);
            return;
        end
        self:lOnCheckBox(pSend:getTag());
    end
end

function LLayerBoxDraw:lOnCheckBox(iType)
    for k, v in pairs(self.tTab) do
        local node = clscast(v, 'CheckBox');
        local fontA = _.getLabelBMFontByName(v, 'fntChb01');
        local fontB = _.getLabelBMFontByName(v, 'fntChb02');
        if (node:getTag() ~= iType) then
            node:setSelectedState(false);
            fontA:setVisible(false);
            fontB:setVisible(true);
        else
            node:setSelectedState(true);
            fontA:setVisible(true);
            fontB:setVisible(false);
        end
    end
    self:lLoadList(iType);
    for k, v in pairs(self.tListView) do
        local node = clscast(v, 'CCNode');
        node:setVisible(false);
        node:setScale(0);
    end
    clscast(self.tListView[iType], 'CCNode'):setVisible(true);
    clscast(self.tListView[iType], 'CCNode'):setScale(1);

    if iType == 3 then
        self.pTitleTank:setScale(1);
    else
        self.pTitleTank:setScale(0);
    end
end

function LLayerBoxDraw:lShowTitle(iType)
    local str = 'E_K_PVP_TASK' .. iType;
    str = g_lglobal:getClientText(str);
    _.getLabelByName(self.pIsTaksFinish, 'Label_finish'):setText(str);

end

function LLayerBoxDraw:lLoadList(iType)
    if (self.tIsLoadList[iType] == true) then
        if iType == 1 and(self.pIsTaksFinish:getTag() == 1 or self.pIsTaksFinish:getTag() == 3) then
            self.pIsTaksFinish:setVisible(true);
            self:lShowTitle(iType);
        elseif iType == 2 and(self.pIsTaksFinish:getTag() == 2 or self.pIsTaksFinish:getTag() == 3) then
            self.pIsTaksFinish:setVisible(true);
            self:lShowTitle(iType);
        else
            self.pIsTaksFinish:setVisible(false);
        end
        return;
    else
        self.pIsTaksFinish:setVisible(false);
        self.tIsLoadList[iType] = true;
    end

    local iGroup = 0;
    if (iType == 1) then
        iGroup = self.BOX_TYPE_WIN;
    elseif (iType == 2) then
        iGroup = self.BOX_TYPE_CONTINUE;
    elseif (iType == 3) then
        iGroup = self.BOX_TYPE_SEASON;
    end

    local tData = { };

    if (iGroup ~= self.BOX_TYPE_SEASON) then
        local len = g_lglobal:getTaskInofNum();
        local modeLevel = g_lglobal.lGetKingPhasesLevel(g_lglobal:lGetPvpWinDot());
        for i = 0, len - 1 do
            local data = g_lglobal:getTaskInfoByIndex(i);
            if (data ~= nil) then
                if (data.group == self.BOX_TYPE_WIN) or(data.group == self.BOX_TYPE_WIN2) or(data.group == self.BOX_TYPE_WIN3) then
                    if (iType == 1) then
                        local state = self:isOk(data.id);
                        if (state ~= 3) then
                            table.insert(tData, data)
                        end
                    end
                elseif (data.group == self.BOX_TYPE_CONTINUE) and data.showLevel ~= 99 then
                    if (iType == 2) then
                        local state = self:isOk(data.id);
                        if (state == 2 or data.finishNum >= modeLevel) and #tData < 4 and state ~= 3 then
                            table.insert(tData, data);
                        end
                    end
                end

            end
        end
    else
        local day = g_lglobal.iGameDay;
        local len = g_lglobal:getRankAwardInfoNum();
        for k, data in pairs(g_lglobal.TotalTRankData) do
            if (data.rank_type == 1) and day == data.game_day then
                local t = { };
                t.id = 0;
                t.taskName = data.box_name;
                t.boxId = data.box_id;
                t.finishNum = 0;
                table.insert(tData, t);
            end
        end
    end

    local len = table.getn(tData);

    pList = self.tListView[iType];
    clscast(pList, 'ListView'):removeAllItems();
    local pImage = self.pUILayer:getWidgetByName('imgLeitiao');

    if iType == 1 then

        local pImage2 = self.pUILayer:getWidgetByName('imgLeitiaoBox');
        local pItem = pImage2:clone();
        local txt = _.getLabelByName(pItem, 'Label_shuoming');
        local str = txt:getStringValue();
        str = string.format(str, g_lglobal.tConfig.pvp_ladderWinTimes);
        txt:setText(str);
        local shoNum =(g_lglobal.tConfig.pvp_ladderWinTimes - g_lglobal.iPvpLadderWinTimes);
        shoNum =(shoNum >= 0) and shoNum or 0;
        _.getLabelAtlasByName(pItem, 'AtlasLabel_77'):setStringValue(shoNum);
        local pIcon = _.getImageViewByName(pItem, 'effBaoxiang');
        pIcon:setOpacity(0);
        local effect = DNDUiHelper:createCCBEffect("ui_baobox_4.ccbi");
        clscast(effect, 'DNDSprite'):runAnimationsForSequenceNamed(STATIC_CCBI_BOX_SEQ);
        clscast(effect, 'CCNode'):setScale(0.8);
        pIcon:addNode(clscast(effect, 'CCNode'));
        local pTaksTitle = _.getImageViewByName(pItem, 'imgShuaxin');
        if (g_lglobal.tConfig.pvp_ladderWinTimes - g_lglobal.iPvpLadderWinTimes) > 0 then
            pTaksTitle:setVisible(false);
        else
            pTaksTitle:setVisible(true);
        end

        clscast(pList, 'ListView'):pushBackCustomItem(pItem);
    end

    for i = 1, len do
        local pItem = pImage:clone();
        self:lRefItem(tData[i], pItem, iType);
        clscast(pList, 'ListView'):pushBackCustomItem(pItem);
    end

    if iType == 1 and len <= 0 then
        self.pIsTaksFinish:setTag(1);
        self.pIsTaksFinish:setVisible(true);
        self:lShowTitle(iType);
    elseif iType == 2 and len <= 0 then
        if self.pIsTaksFinish:getTag() == 1 then
            self.pIsTaksFinish:setTag(3);
        else
            self.pIsTaksFinish:setTag(2);
        end
        self.pIsTaksFinish:setVisible(true);
        self:lShowTitle(iType);
    end
end

function LLayerBoxDraw:lGetboxInfo()
    self.tBoxItemId = { };
    self.tBoxCount = { };
    local l = g_lglobal:getBoxInfoNum();
    for j = 0, l - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if self.tBoxItemId[box.iBoxId] == nil then self.tBoxItemId[box.iBoxId] = { }; self.tBoxCount[box.iBoxId] = { } end
            table.insert(self.tBoxItemId[box.iBoxId], box.iItemId);
            table.insert(self.tBoxCount[box.iBoxId], box.iCount);
        end
    end
end

function LLayerBoxDraw:lRefItem(taksData, pItem, iType)
    local modeLevel = 0;
    if iType == 2 then
        modeLevel = g_lglobal.lGetKingPhasesLevel(g_lglobal:lGetPvpWinDot());
    end

    local name = pItem:getChildByName('Label_shuoming');
    clscast(name, 'Label'):setText(taksData.taskName);
    local pBtn = pItem:getChildByName('btnLq');
    local pYL = pItem:getChildByName('PanelYL');
    local pWDC = pItem:getChildByName('PanelWDC');
    local pJD = pItem:getChildByName('Label_ts');
    local pYJ = pItem:getChildByName('LabelYJ');

    pItem:setTag(taksData.id);
    pBtn:setTag(taksData.id);

    local iSelectType = iType;

    local onBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        cclog("%d", pSend:getTag());
        pBtn:setEnabled(false);
        pYL:setVisible(true);
        self:lSendTask(pSend:getTag(), iSelectType);
        self:lRefTaksData(pSend:getTag(), iSelectType);
    end

    local state = self:isOk(taksData.id);
    local progress = self:lGetProgress(taksData.id);


    if (state == 2) then
        pBtn:setTouchEnabled(true);
        pBtn:setVisible(true);
        pWDC:setVisible(false);
        pJD:setVisible(false);
        pBtn:addTouchEventListener(onBtn);
    elseif (state == 1) then
        pBtn:setEnabled(false);
        pWDC:setVisible(true);
        pJD:setVisible(true);
        pYL:setVisible(false);
    else
        pBtn:setEnabled(false);
        pWDC:setVisible(false);
        pJD:setVisible(false);
        pYL:setVisible(true);
    end

    if state == 1 then
        local pPre = _.getLabelByName(pJD, 'nlbA');
        local sp = "";
        if (iType == 1) then
            sp = progress .. '/' .. taksData.finishNum;
        else
            sp = modeLevel .. '/' .. taksData.finishNum;
        end
        pPre:setText(sp);
    end

    if (iType == 3) then
        pBtn:setEnabled(false);
        pWDC:setVisible(false);
        pJD:setVisible(false);
        pYL:setVisible(false);
        pYJ:setVisible(true);
    else
        pYJ:setVisible(false);
    end

    local list = pItem:getChildByName('list');
    local pNode = pItem:getChildByName('panelItme');

    local tShopId, tCount = self:lGetBoxData(taksData.boxId);

    for k, v in pairs(tShopId) do
        local node = pNode:clone();
        local image = node:getChildByName('wp');
        local label = node:getChildByName('num');
        local goodsIcon = DNDGoods:create(v);
        clscast(goodsIcon, 'CCNode'):setScale(1);
        image:setOpacity(0);
        clscast(image, 'CCNode'):addNode(clscast(goodsIcon, 'CCNode'));
        clscast(list, 'ListView'):pushBackCustomItem(node);
        clscast(label, 'LabelAtlas'):setStringValue(tCount[k]);
        if (tCount[k] > 1000) then
            clscast(label, 'LabelAtlas'):setScale(0.75);
        end
    end

    pNode:setEnabled(false);
end


function LLayerBoxDraw:lGetBoxData(boxId)
    local tShopId = { };
    local tCount = { };

    tShopId = clone(self.tBoxItemId[boxId]);
    tCount = clone(self.tBoxCount[boxId]);

    return tShopId, tCount;
end

function LLayerBoxDraw:isOk(id)
    if (g_lglobal.tKingPvpTaskData == nil) then return 1; end
    local ids = g_lglobal.tKingPvpTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            return g_lglobal.tKingPvpTaskData.tStatus[k];
        end
    end
    return 3;
end

function LLayerBoxDraw:lGetProgress(id)
    if (g_lglobal.tKingPvpTaskData == nil) then return 1; end
    local ids = g_lglobal.tKingPvpTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            return g_lglobal.tKingPvpTaskData.tProgress[k];
        end
    end
    return 0;
end

function LLayerBoxDraw:setTask(id)
    local ids = g_lglobal.tKingPvpTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            g_lglobal.tKingPvpTaskData.tStatus[k] = 3;
            break;
        end
    end
    self:lRefRedDot();
end

function LLayerBoxDraw:lSendTask(id, iType)
    self:lShowDraw(id);
    local pData = LNetCommitActivityTask.new();
    pData.iTaskId = id;
    if (iType == 2) then
        pData.isShow = 4;
    end
    lSend(pData, self, false);
    self:setTask(id);
end 

function LLayerBoxDraw:lRefTaksData(id, iType)
    local isHave = false;
    local taskId = 0;
    if iType == 1 then
        local len = g_lglobal:getTaskInofNum();
        for i = 0, len - 1 do
            local data = g_lglobal:getTaskInfoByIndex(i);
            if data and data.preTaskId == id and data.showLevel ~= 99 then
                taskId = data.id;
                table.insert(g_lglobal.tKingPvpTaskData.tIds, data.id);
                table.insert(g_lglobal.tKingPvpTaskData.tStatus, 1);
                table.insert(g_lglobal.tKingPvpTaskData.tProgress, 0);
                table.insert(g_lglobal.tKingPvpTaskData.tTime, "");
                table.insert(g_lglobal.tKingPvpTaskData.tMapId, 0);
                isHave = true;
                break;
            end
        end
        if iType == 1 then
            local index = 0;
            local pList = self.tListView[iType];
            pList = clscast(pList, 'ListView');
            local items = pList:getItems();
            local len = items:count();
            for i = 0, len - 1 do
                local node = items:objectAtIndex(i);
                if clscast(node, 'CCNode'):getTag() == id then
                    index = i;
                    break;
                end
            end
            clscast(pList, 'ListView'):removeItem(index);

            if isHave == true then
                local pImage = self.pUILayer:getWidgetByName('imgLeitiao');
                local pItem = pImage:clone();
                local data = g_lglobal:getTaskInfoById(taskId);
                self:lRefItem(data, pItem, iType);
                clscast(pList, 'ListView'):pushBackCustomItem(pItem);
            end
        end
    elseif iType == 2 then
        self.tIsLoadList[iType] = false;
        self:lLoadList(iType);
    end

    if iType == 1 then
        local pList = self.tListView[iType];
        if clscast(pList, 'ListView'):getItems():count() <= 1 then
            if self.pIsTaksFinish:getTag() == 0 then
                self.pIsTaksFinish:setTag(1);
            else
                self.pIsTaksFinish:setTag(3);
            end
            self.pIsTaksFinish:setVisible(true);
            self:lShowTitle(iType);
        end
    end
end

function LLayerBoxDraw:lShowDraw(id)
    local pData = LLayerSignInDraw.new();
    pData:lDrawOKShowByTaskId(self, id);
end

function LLayerBoxDraw:lAnima()
    -- 动画---
    local pPanlen = self.pUILayer:getWidgetByName('imgFangjiandi');
    local ainmation = DNDAnimation:create(clscast(pPanlen, 'CCNode'));
    ainmation:easebackout();
end

function LLayerBoxDraw:lOnNetRecv(buf)

end

function LLayerBoxDraw:lOnExit()

end


function LLayerBoxDraw:needGuide()
    local result = false
    if (g_lglobal:getIsNewMustTeach() and g_lglobal:getOptionsTeachStep() == 2 and g_lglobal:getNewTeachStep() == DEF_NEWTEACH_LADDER_PRIZES) then
        result = true
    end

    return result
end

function LLayerBoxDraw:nextGuide()
    if (self:needGuide() ~= true) then return end
    if (self.m_teachVector == nil) then
        local m_teachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
        m_teachVector = clscast(m_teachVector, 'DNDSprite')
        m_teachVector:playRepeat()
        m_teachVector:setTag(9999)
        self.m_teachVector = m_teachVector
        self.pUILayer:addChild(m_teachVector, 9999)
        self.m_teachVector:setScale(0.8)
        _.setVisible(self.m_teachVector, false)
    end

    if (g_lglobal:getNewTeachStep() == DEF_NEWTEACH_LADDER_PRIZES) then
        if (self.iTeachStep == 0) then
            local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer")
            local lTeachCallBack = function()
                cclog("lTeachCallBack")
            end
            local pCallFunc = CCCallFunc:create(lTeachCallBack);
            local isShow = teachLayer:showTeachConversation(DEF_NEWTEACH_LADDER_PRIZES, self.iTeachStep, pCallFunc)
            if (isShow) then
                clscast(self, "CCNode"):addChild(teachLayer)
            end
            g_lglobal:setTeachOver(DEF_NEWTEACH_LADDER_PRIZES)
        end
    end
end
-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_KINGPVPBOX] = LLayerBoxDraw;
-- endregion
