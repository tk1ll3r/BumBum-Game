-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/1
-- 此文件由[BabeLua]插件自动生成

--

LLayerJJ = class("LLayerJJ", function()
    return DNDScene:create();
end );

m = LLayerJJ;
m.pUILayer = nil;
m.iGroup = -1;
m.tActivity = nil;
m.pParent = nil;
m.pLayout = nil;
m.taksId = 0;
m.tMsgUuid = { };
m.tDataItemInfo = { };

function LLayerJJ:lOnEnter()
    if (self.pUILayer ~= nil) then
        self:lRefUI();
        self:lAddEvent();
        return;
    end

    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Huodong_Touzi.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
        self.pLayout = pLayout;
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    self:AddNetEventListener(MAIN_REWARD, REWARD_GetRewardOk);

    local buyDaim = 0;
    local maxDaim = 0;
    local buyVipLevel = 3;

    local tData = { };
    local tData1 = { };
    local tData2 = { };
    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == self.iGroup) then
                if (data.actionType ~= 75) then
                    local state = self:isOk(data.id);
                    if state == 3 then
                        table.insert(tData2, data);
                    else
                        table.insert(tData1, data);
                    end
                    maxDaim = maxDaim + data.diamond;
                else
                    buyDaim = data.finishNum;
                    self.taksId = data.id;
                end
            end
        end
    end

    for k, v in pairs(tData1) do
        table.insert(tData, v);
    end

    for k, v in pairs(tData2) do
        table.insert(tData, v);
    end

    local str = "";
    local pTitle = self.pUILayer:getWidgetByName('fntJijin');
    if (pTitle ~= nil) then
        for k, v in pairs(g_lglobal.tViewActivity) do
            if (v.group == self.iGroup) then
                clscast(pTitle, 'LabelBMFont'):setText(v.title);
                str = v.content;
                break;
            end
        end
    end

    local len = table.getn(tData);
    if (len > 0) then
        local t = { };
        for k, v in pairs(tData) do
            table.insert(t, v.boxId);
        end
        self.tDataItemInfo = self:lGetboxInfo(t);
        self:lLoadList(tData, len);
    end


    local pWath = self.pUILayer:getWidgetByName('btnShuoming');
    pWath:setTouchEnabled(true);
    local pWathG = self.pUILayer:getWidgetByName('btnShuoming_g');
    pWathG:setVisible(false);
    local txt = _.getLabelByName(pWathG, 'Label_3');
    txt:setText(str);

    local OnWath = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) or(iType == TOUCH_EVENT_CANCELED) then
            pWathG:setVisible(false);
        else
            if (pWathG:isVisible() == false) then
                pWathG:setVisible(true);
            end
        end
    end
    pWath:addTouchEventListener(OnWath);

    local vip = _.getLabelByName(pLayout, 'txtKegou1');
    vip:setText(string.format(g_lglobal:getClientText("E_HUODONG_JJVIP"), buyVipLevel));

    local maxDiam = _.getLabelByName(pLayout, 'txtKegou2');
    maxDiam:setText(string.format(g_lglobal:getClientText("E_HUODONG_MACDIAM"), maxDaim));

    local pDiam = _.getLabelAtlasByName(pLayout, 'nlbZuanshi');
    pDiam:setStringValue(buyDaim);

    local buyBtn = _.getButtonByName(pLayout, 'btnGoumai');
    if buyBtn then
        buyBtn:addTouchEventListener(self:onBuyJJ(buyDaim, buyVipLevel));
    end

    if (self:isOpenOk(self.taksId) ~= 1) then
        buyBtn:setEnabled(false);
        vip:setVisible(false);
        pDiam:setVisible(false);
        local zsImage = _.getImageViewByName(pLayout, 'imgZuanshi');
        zsImage:setVisible(false);
    end

    self:lAddEvent();
end

function LLayerJJ:onBuyJJ(buyDaim, buyVipLevel)
    return function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            if (buyVipLevel > g_lglobal:getAccount():getPlayer():getVipLevel()) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_VIP_NOTBUY"));
                return;
            end
            if (buyDaim > g_lglobal:getAccount():getPlayer():getTickets()) then
                g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
                -- DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_BUYPOWER"));
                return;
            end

            pSend:setEnabled(false);

            local pData = LNetGetReward.new();
            pData.iRewardType = 7;
            pData.iTaskId = self.taksId;
            lSend(pData, self, false);

            return;
        end
    end
end

function LLayerJJ:lAddEvent()
    --    local callback = function()
    --        local pData = LCountRedDot.new();
    --        pData:refCZJJ();

    --        self:lRefUI();
    --    end
    --    self.tMsgUuid = { };
    --    -- 监听消息
    --    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_AXRIVITYREF, callback));
end

function LLayerJJ:couUtf8(str)
    local len = #str;
    local left = len;
    local cnt = 0;
    local arr = { 0, 0xc0, 0xe0, 0xf0, 0xf8, 0xfc };
    while left ~= 0 do
        local tmp = string.byte(str, - left);
        local i = #arr;
        local n = 0;
        while arr[i] do
            if tmp >= arr[i] then left = left - i; break; end
            i = i - 1;
            n = n + 1;
            if (n > 100) then return 0; end
        end
        cnt = cnt + 1;

        if (cnt > 100) then return 0; end
    end
    return cnt;
end


function LLayerJJ:lGetStartTiemAndEndTime(group)
    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == group) then
                return data.startTime, data.endTime;
            end
        end
    end
    return 0, 0;
end

function LLayerJJ:lLoadList(tData, len)
    local pList = self.pUILayer:getWidgetByName('panelZilan');
    local pImage = self.pUILayer:getWidgetByName('imgVIPBuy');
    pImage = clscast(pImage, 'CCNode');
    clscast(pList, 'ListView'):removeAllItems();
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();

    for i = 1, len do
        local pItem = pImage:clone();
        local name = pItem:getChildByName('Label_name');
        clscast(name, 'Label'):setText(tData[i].taskName);
        local pBtn = pItem:getChildByName('btnGm');
        local pYL = pItem:getChildByName('PanelYL');
        local pWDC = pItem:getChildByName('PanelWDC');
        local pJD = pItem:getChildByName('Label_01');

        local onBtn = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return; end
            cclog("%d", pSend:getTag());
            pBtn:setEnabled(false);
            pYL:setVisible(true);
            self:lSendTask(pSend:getTag());
        end

        pBtn:setTag(tData[i].id);

        if (self:isOk(tData[i].id) == 3) then
            pBtn:setEnabled(false);
            pWDC:setVisible(false);
            pJD:setVisible(false);
            pYL:setVisible(true);
        elseif (self:isOk(tData[i].id) == 2) then
            pBtn:setTouchEnabled(true);
            pBtn:setVisible(true);
            pWDC:setVisible(false);
            pJD:setVisible(false);
            pBtn:addTouchEventListener(onBtn);
        elseif (self:isOk(tData[i].id) == 1) then
            pBtn:setEnabled(false);
            pWDC:setVisible(true);
            pJD:setVisible(true);
            pYL:setVisible(false);
            local pPre = clscast(pJD, 'Label');
            local sp = string.format(g_lglobal:getClientText("E_HUODONG_JJ"), tData[i].finishNum);
            pPre:setText(sp);

            if (tData[i].finishNum <= g_lglobal:getAccount():getPlayer():getPlayerCurLevel()) then
                local pGM = _.getLabelBMFontByName(pWDC, 'fntWDC');
                local st = g_lglobal:getClientText("E_VIP_NOTBUY2");
                pGM:setText(st);
            end

        end

        local list = pItem:getChildByName('list');
        local pNode = pItem:getChildByName('panelItme');

        local boxId = tData[i].boxId;

        local l = g_lglobal:getBoxInfoNum();

        local tShopItemId = { };
        local tCount = { };


        if (tData[i].diamond > 0) then
            table.insert(tShopItemId, 27);
            table.insert(tCount, tData[i].diamond);
        end

        if (tData[i].gold > 0) then
            table.insert(tShopItemId, 26);
            table.insert(tCount, tData[i].gold);
        end

        if (tData[i].shopItemId1 > 0) and(tData[i].shopItemNum1 > 0) then
            table.insert(tShopItemId, tData[i].shopItemId1);
            table.insert(tCount, tData[i].shopItemNum1);
        end
        if (tData[i].shopItemId2 > 0) and(tData[i].shopItemNum2 > 0) then
            table.insert(tShopItemId, tData[i].shopItemId2);
            table.insert(tCount, tData[i].shopItemNum2);
        end

        local boxShopItem = self.tDataItemInfo[tData[i].boxId].tId;
        local boxCount = self.tDataItemInfo[tData[i].boxId].tNum;

        if boxShopItem == nil then boxShopItem = { } end

        for k, v in pairs(boxShopItem) do
            local goods = g_lglobal:getOriginalGoodsById(v);
            if (goods ~= nil) then
                if (goods.role == 0) or(goods.role == job) then
                    table.insert(tShopItemId, v);
                    table.insert(tCount, boxCount[k]);
                end
            end
        end

        for k, v in pairs(tShopItemId) do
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
        pItem:setTag(tData[i].id);
        clscast(pList, 'ListView'):pushBackCustomItem(pItem);
    end
end

function LLayerJJ:lGetboxInfo(tData)
    local tBoxItemId = { };
    local tBoxCount = { };
    local returnTbox = { };

    local l = g_lglobal:getBoxInfoNum();
    for j = 0, l - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if tBoxItemId[box.iBoxId] == nil then tBoxItemId[box.iBoxId] = { }; tBoxCount[box.iBoxId] = { } end
            table.insert(tBoxItemId[box.iBoxId], box.iItemId);
            table.insert(tBoxCount[box.iBoxId], box.iCount);
        end
    end

    for k, v in pairs(tData) do
        returnTbox[v] = { };
        returnTbox[v].tId = tBoxItemId[v];
        returnTbox[v].tNum = tBoxCount[v];
    end

    return returnTbox

end

function LLayerJJ:lRefUI()

    local pList = self.pUILayer:getWidgetByName('panelZilan');
    local items = clscast(pList, 'ListView'):getItems();
    local count = items:count();

    for i = 0, count - 1 do
        local pItem = clscast(items:objectAtIndex(i), 'CCNode');
        local pYL = pItem:getChildByName('PanelYL');
        local pWDC = pItem:getChildByName('PanelWDC');
        local pJD = pItem:getChildByName('Label_01');
        local pBtn = pItem:getChildByName('btnGm');

        local onBtn = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return; end
            cclog("%d", pSend:getTag());
            pBtn:setEnabled(false);
            pYL:setVisible(true);
            self:lSendTask(pSend:getTag());
        end

        if (self:isOk(pItem:getTag()) == 3) then
            pBtn:setEnabled(false);
            pWDC:setVisible(false);
            pJD:setVisible(false);
            pYL:setVisible(true);
        elseif (self:isOk(pItem:getTag()) == 2) then
            pBtn:setEnabled(true);
            pBtn:setTouchEnabled(true);
            pBtn:setVisible(true);
            pWDC:setVisible(false);
            pBtn:addTouchEventListener(onBtn);
            pJD:setVisible(false);
        elseif (self:isOk(pItem:getTag()) == 1) then
            pBtn:setEnabled(false);
            pWDC:setVisible(true);
            pJD:setVisible(true);
            pYL:setVisible(false);
            local pPre = clscast(pJD, 'Label');
            local data = g_lglobal:getTaskInfoById(pItem:getTag());
            local sp = string.format(g_lglobal:getClientText("E_HUODONG_JJ"), data.finishNum);
            pPre:setText(sp);

            if (data.finishNum <= g_lglobal:getAccount():getPlayer():getPlayerCurLevel()) then
                local pGM = _.getLabelBMFontByName(pWDC, 'fntWDC');
                local st = g_lglobal:getClientText("E_VIP_NOTBUY2");
                pGM:setText(st);
            end

        end
    end

end

function LLayerJJ:isOk(id)
    if (self:isOpenOk(self.taksId) == 1) then
        return 1;
    end

    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            return g_lglobal.tActivityTaskData.tStatus[k];
        end
    end
    return 3;
end

function LLayerJJ:isOpenOk(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            return g_lglobal.tActivityTaskData.tStatus[k];
        end
    end
    return 3;
end

function LLayerJJ:setTask(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            g_lglobal.tActivityTaskData.tStatus[k] = 3;
            break;
        end
    end
end

function LLayerJJ:lSendTask(id)
    self:lShowDraw(id);
    local pData = LNetCommitActivityTask.new();
    pData.iTaskId = id;
    lSend(pData, self, false);
    self:setTask(id);
end 

function LLayerJJ:lShowDraw(id)
    if (self.pParent ~= nil) then
        local pData = LLayerSignInDraw.new();
        pData:lDrawOKShowByTaskId(self.pParent, id);
    end
end

function LLayerJJ:lOnExit()
    self:removeNetEventListener(MAIN_REWARD, REWARD_GetRewardOk);

    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
end

function LLayerJJ:lOnNetRecv(buf)
    if buf.iMainType == MAIN_REWARD then
        if buf.iSubType == REWARD_GetRewardOk then
            self:lRefUI2();
        end
    end
end

function LLayerJJ:lRefUI2()
    local buyBtn = _.getButtonByName(self.pLayout, 'btnGoumai');
    buyBtn:setEnabled(false);
    self:setTask(self.taksId);
    local pData = LCountRedDot.new()
    pData:lAddJJTaks()
    -- 刷新任务
    self:lRefUI();
end

-- endregion
