-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/1
-- 此文件由[BabeLua]插件自动生成

-- 赛事

LLayerOpenServeGifts = class("LLayerOpenServeGifts", function()
    return DNDScene:create();
end );

m = LLayerOpenServeGifts;
m.pUILayer = nil;
m.iGroup = -1;
m.tActivity = nil;
m.pParent = nil;
m.iUpdateSchedule = 0;
m.tData = { };
m.iDay = 0;
m.iMyPre = 0;

function LLayerOpenServeGifts:lOnEnter()
    if (self.pUILayer ~= nil) then
        -- 刷新按钮
        self:lRrfBtn();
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

    -- 记录进入时间
    self.iDay = g_lglobal.iRegisterDay;


    local pJF = self.pUILayer:getWidgetByName('panelJiangbei');
    if (pJF ~= nil) then
        pJF:setVisible(true);
        local pCount = pJF:getChildByName('nlbyellow');
        if (pCount ~= nil) then
            local pDNDAccount = g_lglobal:getAccount();
            local count = pDNDAccount:getBagGoodsNumByShopId(20002);
            self.iMyPre = count;
            clscast(pCount, 'LabelAtlas'):setStringValue(count);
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

        --        local unlockProgress=0;
        --        local pveProgress = g_lglobal:getAccount():getPveProgress(1);
        --        if(pveProgress <(unlockProgress+1)) then
        --            local mapChapter = (unlockProgress - 1) / 10 + 1;
        --            local mapLevel = unlockProgress % 10;
        --            if(mapLevel == 0) then
        --                mapLevel = 10;
        --            end
        --            local str = string.format(g_global->getClientText("E_PRETEND_NEED_LEVEL"), mapChapter, mapLevel);
        --            DNDUiHelper::showMessage(str);
        --            return;
        --        end

        local level = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();
        if (level < g_lglobal.tConfig['limitPvpLevel_oneVSone']) then
            local str = string.format(g_lglobal:getClientText("E_PVP_NEED_LEVEL"), g_lglobal.tConfig['limitPvpLevel_oneVSone']);
            DNDUiHelper:showMessage(str);
            return;
        end



        g_lglobal:lGotoScene(g_lglobal.SCENEID_PVP, nil);
    end

    local pBtnGoto = self.pUILayer:getWidgetByName('btnJoinNow');
    if (pBtnGoto ~= nil) then
        pBtnGoto:setTouchEnabled(true);
        pBtnGoto:addTouchEventListener(onGoto);
    end


    -- 刷新按钮
    self:lRrfBtn();

end


function LLayerOpenServeGifts:lRrfBtn()

    --    local that = self;
    --    local ref = function()

    --        if (g_lglobal.iRegisterDay ~= that.iDay) then
    --            local pList = that.pUILayer:getWidgetByName('panelZilan');
    --            clscast(pList, 'ListView'):removeAllItems();
    --            local len = #that.tData;
    --            if (len > 0) then
    --                that:lLoadList(that.tData, len);
    --            end
    --        end

    --    end

    --    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(ref, 2, false);
end

function LLayerOpenServeGifts:couUtf8(str)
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


function LLayerOpenServeGifts:lGetStartTiemAndEndTime(group)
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

function LLayerOpenServeGifts:lLoadList(tData, len)
    local pList = self.pUILayer:getWidgetByName('panelZilan');
    local pImage = self.pUILayer:getWidgetByName('imgLeitiao');
    clscast(pList, 'ListView'):removeAllItems();
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();

    for i = 1, len do
        local pItem = pImage:clone();
        local name = pItem:getChildByName('Label_shuoming');
        clscast(name, 'Label'):setText(tData[i].taskName);
        local pBtn = pItem:getChildByName('btnLq');
        local pYL = pItem:getChildByName('PanelYL');
        local pWDC = pItem:getChildByName('PanelWDC');
        local pJD = pItem:getChildByName('Label_ts');

        local onBtn = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return; end
            cclog("%d", pSend:getTag());
            pBtn:setEnabled(false);
            pYL:setVisible(true);
            self:lSendTask(pSend:getTag());
        end

        pBtn:setTag(tData[i].id);

        local day = tData[i].overTime / 1440;
        local state = self:isOk(tData[i].id, day);

        if (state == 3) then
            pBtn:setEnabled(false);
            pWDC:setVisible(false);
            pJD:setVisible(false);
            pYL:setVisible(true);
        elseif (state == 2) then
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
            local pPre = _.getLabelByName(pJD, 'nlbA');
            local sp = self.iMyPre .. '/' .. tData[i].finishNum;
            pPre:setText(sp);
        end

        local list = pItem:getChildByName('list');
        local pNode = pItem:getChildByName('panelItme');

        local boxId = tData[i].boxId;

        local l = g_lglobal:getBoxInfoNum();

        for j = 0, l - 1 do
            local box = g_lglobal:getBoxInfo(j);
            if (box ~= nil) then
                if (box.iBoxId == boxId) then
                    local goods = g_lglobal:getOriginalGoodsById(box.iItemId);
                    if (goods ~= nil) then
                        if (goods.role == 0) or(goods.role == job) then
                            local node = pNode:clone();
                            local image = node:getChildByName('wp');
                            local label = node:getChildByName('num');
                            local goodsIcon = DNDGoods:create(box.iItemId);
                            clscast(goodsIcon, 'CCNode'):setScale(1);
                            image:setOpacity(0);
                            clscast(image, 'CCNode'):addNode(clscast(goodsIcon, 'CCNode'));
                            clscast(list, 'ListView'):pushBackCustomItem(node);
                            clscast(label, 'LabelAtlas'):setStringValue(box.iCount);
                            if (box.iCount > 1000) then
                                clscast(label, 'LabelAtlas'):setScale(0.75);
                            end
                        end
                    end
                end
            end
        end

        pNode:setEnabled(false);
        clscast(pList, 'ListView'):pushBackCustomItem(pItem);
    end
end

function LLayerOpenServeGifts:isOk(id, day)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            return g_lglobal.tActivityTaskData.tStatus[k];
        end;

    end
    return 3;
end

function LLayerOpenServeGifts:setTask(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            g_lglobal.tActivityTaskData.tStatus[k] = 3;
            break;
        end
    end
end

function LLayerOpenServeGifts:lSendTask(id)
    self:lShowDraw(id);
    local pData = LNetCommitActivityTask.new();
    pData.iTaskId = id;
    lSend(pData, self, false);
    self:setTask(id);
end 

function LLayerOpenServeGifts:lShowDraw(id)
    if (self.pParent ~= nil) then
        local pData = LLayerSignInDraw.new();
        pData:lDrawOKShowByTaskId(self.pParent, id);
    end
end

function LLayerOpenServeGifts:lOnExit()
    -- 停止刷新
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
    end
end

function LLayerOpenServeGifts:lOnNetRecv(buf)

end

-- endregion
