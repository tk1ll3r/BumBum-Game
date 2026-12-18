-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/10/13
-- 此文件由[BabeLua]插件自动生成


LLayerSaShi = class("LLayerSaShi", function()
    return DNDScene:create();
end );


m = LLayerSaShi;
m.pUILayer = nil;
m.iGroup = -1;
m.tActivity = nil;
m.pParent = nil;
m.tItem = { };

function LLayerSaShi:lOnEnter()
    if (self.pUILayer ~= nil) then
        self:refJF();
        return;
    end

    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Huodong_SaiShi.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    local tData = { };
    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == self.iGroup) then
                table.insert(tData, data);
            end
        end
    end

    local str = "";
    local pTitle = self.pUILayer:getWidgetByName('fntZi');
    if (pTitle ~= nil) then
        for k, v in pairs(g_lglobal.tViewActivity) do
            if (v.group == self.iGroup) then
                clscast(pTitle, 'LabelBMFont'):setText(v.title);
                --                if (self:couUtf8(v.title) > 4) then
                --                    clscast(pTitle, 'LabelBMFont'):setScale(0.9);
                --                end
                str = v.content;
                break;
            end
        end
    end

    local len = table.getn(tData);
    if (len > 0) then
        self:lLoadList(tData, len);
        self.tData = tData;
    end

    local time1, time2 = self:lGetStartTiemAndEndTime(self.iGroup);
    local d1 = os.date("%m", time1);
    local d2 = os.date("%d", time1);
    local d3 = os.date("%m", time2);
    local d4 = os.date("%d", time2);

    local str2 = string.format(g_lglobal:getClientText("E_HUODONG_TIME_M_D"), tonumber(d1), tonumber(d2), tonumber(d3), tonumber(d4));
    local pTitem = self.pUILayer:getWidgetByName('Label_HDtime');
    clscast(pTitem, 'Label'):setText(str2);

    local onGoto = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end

        local playerLevel = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();

        if (self.iGroup == 87) or(self.iGroup == 89) then
            if (playerLevel < g_lglobal.tConfig['limitPvpLevel_oneVSone']) then
                local str = string.format(g_lglobal:getClientText("E_PVP_NEED_LEVEL"), g_lglobal.tConfig['limitPvpLevel_oneVSone']);
                DNDUiHelper:showMessage(str);
                return;
            end
            g_lglobal:lGotoScene(g_lglobal.SCENEID_PVP, nil);
        elseif (self.iGroup == 88) then
            if (playerLevel < g_lglobal.tConfig.limitKingPvpLevel) then
                local str = string.format(g_lglobal:getClientText("E_KING_PVP"), g_lglobal.tConfig.limitKingPvpLevel);
                DNDUiHelper:showMessage(str)
                return;
            end
            g_lglobal:lGotoScene(g_lglobal.SCENEID_KINGPVP, nil);
        end
    end

    local pBtnGoto = self.pUILayer:getWidgetByName('btnJoinNow');
    if (pBtnGoto ~= nil) then
        pBtnGoto:setTouchEnabled(true);
        pBtnGoto:addTouchEventListener(onGoto);
    end

    local pImageTitle = _.getImageViewByName(pLayout, 'imgHDbanner');
    if (self.iGroup == 87) then
        pImageTitle:loadTexture(UI_BG_PATH .. 'imgHDbanner01.jpg');
    elseif (self.iGroup == 88) then
        pImageTitle:loadTexture(UI_BG_PATH .. 'imgHDbanner02.jpg');
    elseif (self.iGroup == 89) then
        pImageTitle:loadTexture(UI_BG_PATH .. 'imgHDbanner03.jpg');
    end
    self:refJF();

end


function LLayerSaShi:refJF()
    local pJF = self.pUILayer:getWidgetByName('panelJiangbei');

    pJF:setVisible(true);
    local pCountJB = pJF:getChildByName('nlbyellowJB');
    local pDNDAccount = g_lglobal:getAccount();

    local JB = _.getImageViewByName(pJF, "imgJiangbei");
    local JP = _.getImageViewByName(pJF, "imgJiangbei_0");
    local NG = _.getImageViewByName(pJF, "imgJiangbei_1");
    JB:setVisible(false);
    JP:setVisible(false);
    NG:setVisible(false);

    if (self.iGroup == 87) then
        local count = pDNDAccount:getBagGoodsNumByShopId(20002);
        clscast(pCountJB, 'LabelAtlas'):setStringValue(count);
        JB:setVisible(true);
    elseif (self.iGroup == 88) then
        count = pDNDAccount:getBagGoodsNumByShopId(20019);
        clscast(pCountJB, 'LabelAtlas'):setStringValue(count);
        JP:setVisible(true);
    elseif (self.iGroup == 89) then
        count = pDNDAccount:getBagGoodsNumByShopId(20020);
        clscast(pCountJB, 'LabelAtlas'):setStringValue(count);
        NG:setVisible(true);
    end
end

function LLayerSaShi:couUtf8(str)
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


function LLayerSaShi:lGetStartTiemAndEndTime(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            local time = g_lglobal.tActivityTaskData.tTime[k];
            local t = string.split(time, ',');
            if (#t > 1) then
                return tonumber(t[1]), tonumber(t[2]);
            end
            break;
        end
    end
    return 0, 0;
end


function LLayerSaShi:lGetStartTiemAndEndTime(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            local time = g_lglobal.tActivityTaskData.tTime[k];
            local t = string.split(time, ',');
            if (#t > 1) then
                return tonumber(t[1]), tonumber(t[2]);
            end
            break;
        end
    end
    return 0, 0;
end

function LLayerSaShi:lLoadList(tData, len)
    local pList = self.pUILayer:getWidgetByName('panelZilan');
    local pImage = self.pUILayer:getWidgetByName('imgGoumai');
    clscast(pList, 'ListView'):removeAllItems();
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();
    self.tItem = { };

    for i = 1, len do
        local pItem = pImage:clone();
        local name = pItem:getChildByName('Label_shuoming');
        clscast(name, 'Label'):setText(tData[i].taskName);
        local pBtn = pItem:getChildByName('btnDuihuan');
        local pYL = pItem:getChildByName('PanelYDW');
        local pJD = pItem:getChildByName('Label_ts');

        local tItemId, tCount, tItemId2, tCount2 = self:lGetBoxData(tData[i].mapId);


        local onBtn = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return; end
            cclog("%d", pSend:getTag());

            for k, v in pairs(tItemId) do
                local num = 0;
                if (v == 26) then
                    num = g_lglobal:getAccount():getPlayer():getPlayerGold();
                elseif (v == 27) then
                    num = g_lglobal:getAccount():getPlayer():getTickets();
                else
                    num = g_lglobal:getAccount():getBagLastNumByItemId(v);
                end
                if (num < tCount[k]) then
                    DNDUiHelper:showMessage(g_lglobal:getClientText("E_HUODONG_NOTDH"), 2);
                    return;
                end
            end

            self:lSendTask(pSend:getTag());

        end

        pBtn:setTag(tData[i].id);
        pBtn:addTouchEventListener(onBtn);
        pBtn:setVisible(true);

        local list = pItem:getChildByName('list');
        local pNode = pItem:getChildByName('panelItme');

        for k, v in pairs(tItemId) do
            local goods = g_lglobal:getOriginalGoodsById(v);
            if (goods ~= nil) then
                if (goods.role == 0) or(goods.role == job) then
                    local node = pNode:clone();
                    local image = node:getChildByName('wp');
                    local label = node:getChildByName('num');
                    local goodsIcon = DNDGoods:create(v);
                    clscast(goodsIcon, 'CCNode'):setScale(1);
                    image:setOpacity(0);
                    clscast(image, 'CCNode'):addNode(clscast(goodsIcon, 'CCNode'));
                    clscast(list, 'ListView'):insertCustomItem(node, 0);
                    clscast(label, 'LabelAtlas'):setStringValue(tCount[k]);
                    if (tCount[k] >= 1000) then
                        clscast(label, 'LabelAtlas'):setScale(0.75);
                    end
                end
            end
        end

        for k, v in pairs(tItemId2) do
            local goods = g_lglobal:getOriginalGoodsById(v);
            if (goods ~= nil) then
                if (goods.role == 0) or(goods.role == job) then
                    local node = pNode:clone();
                    local image = node:getChildByName('wp');
                    local label = node:getChildByName('num');
                    local goodsIcon = DNDGoods:create(v);
                    clscast(goodsIcon, 'CCNode'):setScale(1);
                    image:setOpacity(0);
                    clscast(image, 'CCNode'):addNode(clscast(goodsIcon, 'CCNode'));
                    clscast(list, 'ListView'):pushBackCustomItem(node);
                    clscast(label, 'LabelAtlas'):setStringValue(tCount2[k]);
                    if (tCount2[k] >= 1000) then
                        clscast(label, 'LabelAtlas'):setScale(0.75);
                    end
                end
            end
        end

        pNode:setEnabled(false);
        pItem:setTag(tData[i].id);
        table.insert(self.tItem, pItem);

        clscast(pList, 'ListView'):pushBackCustomItem(pItem);
    end
end

function LLayerSaShi:lGetBoxData(iType)
    local tItemId = { };
    local tCount = { };
    local tItemId2 = { };
    local tCount2 = { };

    local tData1 = { };
    local tData2 = { };

    local len = g_lglobal:getMergeDataNum(1) -1;
    for i = 0, len do
        local info = g_lglobal:getMergeGoodsByIndex(i);
        if info then
            if info.type == iType then
                if (info.need_num > 0) then
                    tData1[info.source_id] = info.need_num;
                end

                if (info.target_num > 0) then
                    tData2[info.target_id] = info.target_num;
                end
            end
        end
    end

    for k, v in pairs(tData1) do
        table.insert(tItemId, k);
        table.insert(tCount, v);
    end

    for k, v in pairs(tData2) do
        table.insert(tItemId2, k);
        table.insert(tCount2, v);
    end

    return tItemId, tCount, tItemId2, tCount2;

end

function LLayerSaShi:isOk(id)
    --    local ids = g_lglobal.tActivityTaskData.tIds;
    --    for k, v in pairs(ids) do
    --        if (v == id) then
    --            return g_lglobal.tActivityTaskData.tStatus[k];
    --        end
    --    end
    return 1;
end

function LLayerSaShi:refItem(id)
    for k, v in pairs(self.tItem) do
        local node = clscast(v, 'CCNode');
        if node then
            if node:getTag() == id then
                local pBtn = node:getChildByName('btnDuihuan');
                local pYL = node:getChildByName('PanelYDW');
                local pJD = node:getChildByName('Label_ts');

                local state = self:isOk(id)

                if (state == 3) or(state == 2) then
                    pBtn:setEnabled(false);
                    pJD:setVisible(false);
                    pYL:setVisible(true);
                elseif (state == 1) then
                    pBtn:setVisible(true);
                    pJD:setVisible(true);
                    pYL:setVisible(false);

                    local progree = self:lGetProgree(id);
                    local data = g_lglobal:getTaskInfoById(id);
                    local n = data.finishNum - progree;

                    if (n == 0) then
                        pBtn:setEnabled(false);
                        pJD:setVisible(false);
                        pYL:setVisible(true);
                    else
                        local pPre = _.getLabelByName(pJD, 'nlbA');
                        local sp = n .. '/' .. data.finishNum;
                        pPre:setText(sp);
                    end
                end
            end
        end
    end
end

function LLayerSaShi:lGetProgree(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            return g_lglobal.tActivityTaskData.tProgress[k];
        end
    end
    return 0;
end

function LLayerSaShi:setTask(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            g_lglobal.tActivityTaskData.tProgress[k] = g_lglobal.tActivityTaskData.tProgress[k] + 1;
            local data = g_lglobal:getTaskInfoById(id);
            if (data.finishNum <= g_lglobal.tActivityTaskData.tProgress[k]) then
                g_lglobal.tActivityTaskData.tStatus[k] = 3;
            end
            break;
        end
    end
end

function LLayerSaShi:lSendTask(id)
    self:lShowDraw(id);
    --    self:setTask(id);
    --    self:refItem(id);
end 

function LLayerSaShi:lShowDraw(id)
    local data = g_lglobal:getTaskInfoById(id);
    if (data == nil) then return; end
    local tItemId, tCount, tItemId2, tCount2 = self:lGetBoxData(data.mapId);
    local num = 0;
    local tuuId = { };
    local goodsId = { };
    for k, v in pairs(tItemId) do
        if (v == 26) then
            num = g_lglobal:getAccount():getPlayer():getPlayerGold();
            g_lglobal:getAccount():getPlayer():setPlayerGold(num - tCount[k]);
            table.insert(goodsId, v);
        elseif (v == 27) then
            num = g_lglobal:getAccount():getPlayer():getTickets();
            g_lglobal:getAccount():getPlayer():setTickets(num - tCount[k]);
            table.insert(goodsId, v);
        else
            table.insert(tuuId, g_lglobal:getBagGoodsUniqIdByItemId(v));
            g_lglobal:getAccount():refreshBagItemByItemId(v, tCount[k] * -1);
        end
    end

    local pData = LNetMerge.new();
    pData.iSourceUniqId = tuuId;
    pData.iTargetId = tItemId2;
    pData.iGoodsId = goodsId;
    pData.itype = data.mapId;
    lSend(pData, self, false);

    if (self.pParent ~= nil) then
        local pData = LLayerSignInDraw.new();
        pData:lDrawOKShow(self.pParent, 0, false, tCount2, tItemId2)
    end

    self:refJF();
end

function LLayerSaShi:lOnExit()
end

function LLayerSaShi:lOnNetRecv(buf)

end

-- endregion
