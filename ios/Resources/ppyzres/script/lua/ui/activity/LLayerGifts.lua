-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/1
-- 此文件由[BabeLua]插件自动生成

--

LLayerGifts = class("LLayerGifts", function()
    return DNDScene:create();
end );

m = LLayerGifts;
m.pUILayer = nil;
m.iGroup = -1;
m.tActivity = nil;
m.pParent = nil;
m.iMyPre = 0;
m.tMsgUuid = { };
m.iMaxDiamTaksId = 0;
m.tDataItemInfo = { };


function LLayerGifts:lOnEnter()
    if (self.pUILayer ~= nil) then
        if (self.iGroup == 80) or(self.iGroup == 109) or(self.iGroup == 110) then
            self.iMyPre = self:lGetMaxTaksPro();
        elseif (self.iGroup == 81) then
            self.iMyPre = g_lglobal.iMySubDaim;
        end
        self:lRefUI();
        self:lAddEvent();
        return;
    end

    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Huodong_SongLi.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);


    local pImgeIcon = self.pUILayer:getWidgetByName('imgHDbanner');
    local gotoCz = _.getButtonByName(pLayout, 'Button_cz');
    gotoCz:setEnabled(false);

    if (self.iGroup == 63) then
        clscast(pImgeIcon, 'ImageView'):loadTexture('imgHd_banner01.png', UI_TEX_TYPE_PLIST);
        self.iMyPre = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();
    elseif (self.iGroup == 80) or(self.iGroup == 109) or(self.iGroup == 110) then
        clscast(pImgeIcon, 'ImageView'):loadTexture('imgHd_banner02.png', UI_TEX_TYPE_PLIST);
        self.iMyPre = self:lGetMaxTaksPro();
        if (self.iMyPre <= 0) then
            self.iMyPre = 0;
            gotoCz:setEnabled(true);
            gotoCz:setVisible(true);
            gotoCz:setTouchEnabled(true);
            gotoCz:addTouchEventListener(self:lOnGoto());
        end
    elseif (self.iGroup == 81) then
        clscast(pImgeIcon, 'ImageView'):loadTexture('imgHd_banner03.png', UI_TEX_TYPE_PLIST);
        self.iMyPre = g_lglobal.iMySubDaim;
    end

    local tData = { };
    local tData1 = { };
    local tData2 = { };
    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == self.iGroup) and(data.showLevel ~= 99) then
                local state = self:isOk(data.id);
                if state == 3 then
                    table.insert(tData2, data);
                else
                    table.insert(tData1, data);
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
    local pTitle = self.pUILayer:getWidgetByName('Title');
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

    local time1 = 0;
    local time2 = 0;
    local t = string.split(g_lglobal.tActivityTaskData.tActivityTime[self.iGroup], ',');
    if (#t > 0) then
        time1 = tonumber(t[1]);
        time2 = tonumber(t[2]);
    end

    local d1 = os.date("%m", time1);
    local d2 = os.date("%d", time1);
    local d3 = os.date("%m", time2);
    local d4 = os.date("%d", time2);

    local str2 = string.format(g_lglobal:getClientText("E_HUODONG_TIME_M_D"), tonumber(d1), tonumber(d2), tonumber(d3), tonumber(d4));

    local pTime = self.pUILayer:getWidgetByName('txtTime');
    clscast(pTime, 'Label'):setText(str2);

    local pWath = self.pUILayer:getWidgetByName('btnShuoming');
    pWath:setTouchEnabled(true);
    local pWathG = self.pUILayer:getWidgetByName('btnShuoming_g');
    pWathG:setVisible(false);
    local txt = _.getLabelByName(pWathG, 'Label_3');
    txt:setText(str);

    local bIsShow = true
    for k, v in pairs(g_lglobal.tViewActivity) do
        if v.group == self.iGroup then
            if v.time_limit ~= 1 then
                bIsShow = false
            end
            break
        end
    end

    if (self.iGroup == 63) or bIsShow == false then
        pTime:setVisible(false);
    else
        pTime:setVisible(true);
    end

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

    self:lAddEvent();
end

function LLayerGifts:lOnGoto()
    return function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_RECHARGE, nil);
        end
    end
end

function LLayerGifts:couUtf8(str)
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

function LLayerGifts:lAddEvent()
    local that = self;
    local callback = function()
        local pData = LCountRedDot.new();
        pData:refAddDiam();
        pData:refSubDiam();

        if (that.iGroup == 80) or(self.iGroup == 109) or(self.iGroup == 110) then
            that.iMyPre = self:lGetMaxTaksPro();
        elseif (that.iGroup == 81) then
            that.iMyPre = g_lglobal.iMySubDaim;
        end
        that:lRefUI();
    end
    self.tMsgUuid = { };
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_AXRIVITYREF, callback));
end

function LLayerGifts:lGetStartTiemAndEndTime(group)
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

function LLayerGifts:lLoadList(tData, len)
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

        local newTeachCallBack = function()
            self.pParent:lUpdateNewTeachSetp();
        end

        local onBtn = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return; end
            cclog("%d", pSend:getTag());
            -- 新手教学
            if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_ACTIVITY_UPGRADE and g_lglobal:getOptionsTeachStep() == 2) then
                if self.pParent.iTeachSetp == 3 then
                    pBtn:removeNodeByTag(9999);

                    local pDelayTime = CCDelayTime:create(0.3);
                    local pCallFunc = CCCallFunc:create(newTeachCallBack);
                    local arr = CCArray:create();
                    arr:addObject(pDelayTime);
                    arr:addObject(pCallFunc);
                    local pSequence = CCSequence:create(arr);
                    clscast(self, 'CCNode'):runAction(pSequence);

                end
            end

            pBtn:setEnabled(false);
            pYL:setVisible(true);
            self:lSendTask(pSend:getTag());
        end

        pBtn:setTag(tData[i].id);
        -- 新手教学
        if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_ACTIVITY_UPGRADE and g_lglobal:getOptionsTeachStep() == 2) then
            if i == 1 then
                local pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi");
                pTeachVector = clscast(pTeachVector, 'DNDSprite');
                pTeachVector:playRepeat();
                pTeachVector:setTag(9999);
                pTeachVector:setRotation(-90);
                pBtn:addNode(pTeachVector);
            end
        end

        local state = self:isOk(tData[i].id);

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

        local boxShopItem = self.tDataItemInfo[boxId].tId;
        local boxCount = self.tDataItemInfo[boxId].tNum;

        if boxShopItem == nil then boxShopItem = { } end

        for k, v in pairs(boxShopItem) do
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
                    clscast(label, 'LabelAtlas'):setStringValue(boxCount[k]);
                    if (boxCount[k] > 1000) then
                        clscast(label, 'LabelAtlas'):setScale(0.75);
                    end
                end
            end
        end

        pNode:setEnabled(false);
        pItem:setTag(tData[i].id);
        clscast(pList, 'ListView'):pushBackCustomItem(pItem);
    end
end

function LLayerGifts:lGetboxInfo(tData)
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

function LLayerGifts:lRefUI()
    local pList = self.pUILayer:getWidgetByName('panelZilan');
    local items = clscast(pList, 'ListView'):getItems();
    local count = items:count();
    for i = 0, count - 1 do
        local pItem = clscast(items:objectAtIndex(i), 'CCNode');
        local pYL = pItem:getChildByName('PanelYL');
        local pWDC = pItem:getChildByName('PanelWDC');
        local pJD = pItem:getChildByName('Label_ts');
        local pBtn = pItem:getChildByName('btnLq');

        local onBtn = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return; end
            cclog("%d", pSend:getTag());
            pBtn:setEnabled(false);
            pYL:setVisible(true);
            self:lSendTask(pSend:getTag());
        end

        local state = self:isOk(pItem:getTag());

        if (state == 3) then
            pBtn:setEnabled(false);
            pWDC:setVisible(false);
            pJD:setVisible(false);
            pYL:setVisible(true);
        elseif (state == 2) then
            pBtn:setEnabled(true);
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
            local data = g_lglobal:getTaskInfoById(pItem:getTag());
            local sp = self.iMyPre .. '/' .. data.finishNum;
            pPre:setText(sp);
        end
    end
end

function LLayerGifts:isOk(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            return g_lglobal.tActivityTaskData.tStatus[k];
        end
    end
    return 3;
end

function LLayerGifts:setTask(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            g_lglobal.tActivityTaskData.tStatus[k] = 3;
            break;
        end
    end
end

function LLayerGifts:lSendTask(id)
    self:lShowDraw(id);
    local pData = LNetCommitActivityTask.new();
    pData.iTaskId = id;
    lSend(pData, self, false);
    self:setTask(id);
end 

function LLayerGifts:lShowDraw(id)
    if (self.pParent ~= nil) then
        local pData = LLayerSignInDraw.new();
        pData:lDrawOKShowByTaskId(self.pParent, id);
    end
end

function LLayerGifts:lOnExit()
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
end

function LLayerGifts:lGetMaxTaksPro()
    if (self.iMaxDiamTaksId == 0) then
        local len = g_lglobal:getTaskInofNum();
        local id = 0;
        local finishNum = 0;
        for i = 0, len - 1 do
            local data = g_lglobal:getTaskInfoByIndex(i);
            if (data ~= nil) then
                if (data.group == self.iGroup) and(data.showLevel ~= 99) then
                    if (data.finishNum > finishNum) then
                        finishNum = data.finishNum;
                        id = data.id;
                    end
                end
            end
        end
        self.iMaxDiamTaksId = id;
    end

    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == self.iMaxDiamTaksId) then
            return g_lglobal.tActivityTaskData.tProgress[k];
        end
    end

    return 0;
end

function LLayerGifts:lOnNetRecv(buf)

end

-- endregion
