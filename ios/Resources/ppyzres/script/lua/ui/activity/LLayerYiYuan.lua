-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/1
-- 此文件由[BabeLua]插件自动生成

--

LLayerYiYuan = class("LLayerYiYuan", function()
    return DNDScene:create();
end );

m = LLayerYiYuan;
m.pUILayer = nil;
m.iGroup = -1;
m.tActivity = nil;
m.pParent = nil;
m.iMyPre = 0;
m.tMsgUuid = { };

function LLayerYiYuan:lOnEnter()
    if (self.pUILayer ~= nil) then
        self:lRefUI();
        self:lAddEvent();
        return;
    end

    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Huodong_YiYuan.json");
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
    clscast(pImgeIcon, 'ImageView'):loadTexture('imgHd_banner02.png', UI_TEX_TYPE_PLIST);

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

function LLayerYiYuan:lOnGoto()
    return function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_RECHARGE, nil);
        end
    end
end

function LLayerYiYuan:couUtf8(str)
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


function LLayerYiYuan:lAddEvent()
    local that = self;
    local callback = function()
        local ids = g_lglobal.tActivityTaskData.tIds;
        local id = 0;
        local isHave = false;
        for k, v in pairs(ids) do
            local taskInfo = g_lglobal:getTaskInfoById(v);
            if (taskInfo.group == 90) then
                if (g_lglobal.tActivityTaskData.tStatus[k] ~= 3) then
                    g_lglobal.tActivityTaskData.tStatus[k] = 2;
                    isHave = true;
                    id = v;
                end
                break;
            end
        end

        if (isHave == true) then
            that:lSendTask(id);
            that:lRefUI();
        end
    end
    self.tMsgUuid = { };
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_RRFYIYUAN, callback));
end

function LLayerYiYuan:lBuy()
    local id = self:lGetDiscountData();
    local pData = DNDPayManager:shareInstance();
    if (pData ~= nil) then
        local pay = DNDPayInfo:create();
        local info = g_lglobal:getRechargeInfoById(id);
        if (info ~= nil) then
            pay:setMoney(info.needRmb);
            -- 多少钱
            cclog('Recharge >> %d rmb', info.needRmb);

            -- 获得多少钻石
            local diamond = info.diamond;

            pay:setItemId(id);
            pay:setTicket(diamond);
            pData:pay(pay);
        end
    end
end

function LLayerYiYuan:lGetDiscountData()
    local len = g_lglobal:getRechargeInfoNum();

    for i = 0, len - 1 do
        local info = g_lglobal:getRechargeInfo(i);
        if (info ~= nil) then
            if (info.code == 'D1009') then
                return info.id
            end
        end
    end
    return 0
end

function LLayerYiYuan:lGetStartTiemAndEndTime(group)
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

function LLayerYiYuan:lLoadList(tData, len)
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
        local pGm = pItem:getChildByName('btnQianwang');
        local pYL = pItem:getChildByName('PanelYL');
        pBtn:setVisible(true);

        local newTeachCallBack = function()
            self.pParent:lUpdateNewTeachSetp();
        end

        local onBtn = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return; end
            cclog("%d", pSend:getTag());
            pBtn:setEnabled(false);
            pYL:setVisible(true);
            self:lSendTask(pSend:getTag());
        end

        local onGm = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return; end
            self:lBuy();
        end

        pBtn:setTag(tData[i].id);
        local state = self:isOk(tData[i].id);
        pBtn:addTouchEventListener(onBtn);
        pGm:addTouchEventListener(onGm);

        if (state == 3) then
            pBtn:setEnabled(false);
            pGm:setVisible(false);
            pYL:setVisible(true);
        elseif (state == 2) then
            pBtn:setTouchEnabled(true);
            pBtn:setVisible(true);
            pGm:setEnabled(false);
            pYL:setVisible(false);
        elseif (state == 1) then
            pBtn:setEnabled(false);
            pYL:setVisible(false);
            pGm:setTouchEnabled(true);
            pGm:setVisible(true);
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
        pItem:setTag(tData[i].id);
        clscast(pList, 'ListView'):pushBackCustomItem(pItem);
    end
end

function LLayerYiYuan:lRefUI()
    local pList = self.pUILayer:getWidgetByName('panelZilan');
    local items = clscast(pList, 'ListView'):getItems();
    local count = items:count();
    for i = 0, count - 1 do
        local pItem = clscast(items:objectAtIndex(i), 'CCNode');
        local pYL = pItem:getChildByName('PanelYL');
        local pGm = pItem:getChildByName('btnQianwang');
        local pBtn = pItem:getChildByName('btnLq');
        local state = self:isOk(pItem:getTag());
        if (state == 3) then
            pBtn:setEnabled(false);
            pGm:setEnabled(false);
            pYL:setVisible(true);
        elseif (state == 2) then
            pBtn:setEnabled(true);
            pBtn:setTouchEnabled(true);
            pBtn:setVisible(true);
            pGm:setEnabled(false);
            pYL:setVisible(false);
        end
    end
end

function LLayerYiYuan:isOk(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            return g_lglobal.tActivityTaskData.tStatus[k];
        end
    end
    return 3;
end

function LLayerYiYuan:setTask(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            g_lglobal.tActivityTaskData.tStatus[k] = 3;
            g_lglobal.tActivityTaskData.tActivity[self.iGroup] = nil;
            break;
        end
    end
end

function LLayerYiYuan:lSendTask(id)
    self:lShowDraw(id);
    local pData = LNetCommitActivityTask.new();
    pData.iTaskId = id;
    lSend(pData, self, false);
    self:setTask(id);
end 

function LLayerYiYuan:lShowDraw(id)
    if (self.pParent ~= nil) then
        local pData = LLayerSignInDraw.new();
        pData:lDrawOKShowByTaskId(self.pParent, id);
    end
end

function LLayerYiYuan:lOnExit()
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
end

function LLayerYiYuan:lOnNetRecv(buf)

end

-- endregion
