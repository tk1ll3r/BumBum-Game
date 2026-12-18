-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/1
-- 此文件由[BabeLua]插件自动生成

--

LLayerVip = class("LLayerVip", function()
    return DNDScene:create(999);
end );

m = LLayerVip;
m.pUILayer = nil;
m.iGroup = -1;
m.tActivity = nil;
m.pParent = nil;
m.pLayout = nil;
m.tGold = { };
m.tMsgUuid = { };
m.iMyVip = 0;

function LLayerVip:lOnEnter()
    if (self.pUILayer ~= nil) then
        self:refListItem(true);
        return;
    end

    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();
    self:lloadVip();
    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    self:refListItem(false);

end

function LLayerVip:lloadVip()
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Huodong_Vip.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:removeWidget(self.pLayout);
        self.pUILayer:addWidget(pLayout);
        self.pLayout = pLayout;
    end

    self.tGold = { };

    local tData = { };
    local vipData = g_lglobal.pRechargeData.tDrawId;

    local viplv = 1;
    local vipLen = g_lglobal:getVipInfoNum();
    local vipDataLen = #vipData;

    local isHave = function(vip)
        for k, v in pairs(vipData) do
            if (vip == v) then return true; end
        end
        return false;
    end

    local n = 0;
    for i = viplv, vipLen do
        if (n > 2) then break; end
        if (isHave(i) == false) then
            local data = g_lglobal:getVipInfo(i);
            if (data ~= nil) then
                local t = { };
                t.level = i;
                t.boxId = data.boxId;
                t.boxName = data.boxName;
                table.insert(tData, t);
            end
            n = n + 1;
        end
    end

    local str = "";
    if (pTitle ~= nil) then
        for k, v in pairs(g_lglobal.tViewActivity) do
            if (v.group == self.iGroup) then
                str = v.content;
                break;
            end
        end
    end

    local len = table.getn(tData);
    self:lLoadList2(tData, len);

    local txt = _.getLabelByName(pLayout, 'txtShuoming');
    txt:setText(str);
end

function LLayerVip:lOnGoto()
    return function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_RECHARGE, nil);
        end
    end
end

function LLayerVip:couUtf8(str)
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

function LLayerVip:lLoadList2(tData, len)
    local pList = self.pUILayer:getWidgetByName('panelZilan');
    local pImage = self.pUILayer:getWidgetByName('imgVIPBuy');
    local pImage2 = self.pUILayer:getWidgetByName('imgLeitiao');
    clscast(pList, 'ListView'):removeAllItems();
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();

    if (player:getVipLevel() > 0) then
        local pItem = pImage2:clone();
        self:lLoadList(pItem);
        clscast(pList, 'ListView'):pushBackCustomItem(pItem);
    end

    for i = 1, len do
        local pItem = pImage:clone();
        pItem = self:lCreateImte(pItem, tData[i]);
        clscast(pList, 'ListView'):pushBackCustomItem(pItem);
    end
end

function LLayerVip:refList(vip)
    local pList = self.pUILayer:getWidgetByName('panelZilan');
    pList = clscast(pList, 'ListView');
    local pImage = self.pUILayer:getWidgetByName('imgVIPBuy');

    local items = pList:getItems();
    local len = items:count();
    local tData = { };
    local iIndex = -1;
    for i = 0, len - 1 do
        local node = items:objectAtIndex(i);
        node = clscast(node, 'CCNode');
        if (node ~= nil) then
            table.insert(tData, node:getTag());
        end
        if (node:getTag() == vip) then
            iIndex = i;
        end
    end

    if (iIndex ~= -1) then
        pList:removeItem(iIndex);
    end

    local vipData = g_lglobal.pRechargeData.tDrawId;
    local vipLen = g_lglobal:getVipInfoNum();
    local vipDataLen = #vipData;

    -- 购买 有 vip
    local isHave = function(vip)
        for k, v in pairs(vipData) do
            if (vip == v) then return true; end
        end
        return false;
    end

    -- list 有 vip
    local isHaveItem = function(vip)
        for k, v in pairs(tData) do
            if (vip == v) then return true; end
        end
        return false
    end

    GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Huodong_Vip.json")

    for i = 1, vipLen do
        if (isHave(i) == false) and(isHaveItem(i) == false) then
            local data = g_lglobal:getVipInfo(i);
            if (data ~= nil) then
                local t = { };
                t.level = i;
                t.boxId = data.boxId;
                t.boxName = data.boxName;

                local pItem = pImage:clone();
                pItem = self:lCreateImte(pItem, t);
                clscast(pList, 'ListView'):pushBackCustomItem(pItem);
                break;
            end
        end
    end
end


function LLayerVip:lUpdateImte(pItem)
    local myVip = g_lglobal:getAccount():getPlayer():getVipLevel();
    local pGotoBtn = pItem:getChildByName('btnQianwang');
    local pBuyBtn = pItem:getChildByName('btnGm');
    local pJD = pItem:getChildByName('Label_01');
    local state = 1;
    if (pItem:getTag() > myVip) then state = 2; end

    if (state == 2) then
        pGotoBtn:setTouchEnabled(true);
        pGotoBtn:setVisible(true);
        pBuyBtn:setTouchEnabled(false);
        pBuyBtn:setVisible(false);
        local str = string.format(g_lglobal:getClientText("E_HUODONG_JJVIP"), pItem:getTag());
        clscast(pJD, 'Label'):setText(str);
        pJD:setVisible(true);
    elseif (state == 1) then
        pGotoBtn:setTouchEnabled(false);
        pGotoBtn:setVisible(false);
        pBuyBtn:setTouchEnabled(true);
        pBuyBtn:setVisible(true);
        pJD:setVisible(false);
    end
end

function LLayerVip:lCreateImte(pItem, tData)
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();
    local myVip = g_lglobal:getAccount():getPlayer():getVipLevel();
    local name = pItem:getChildByName('Label_shuoming_0');
    clscast(name, 'Label'):setText(tData.boxName);
    local pGotoBtn = pItem:getChildByName('btnQianwang');
    local pBuyBtn = pItem:getChildByName('btnGm');
    local pYL = pItem:getChildByName('PanelYL');
    local pWDC = pItem:getChildByName('PanelWDC');
    local pJD = pItem:getChildByName('Label_01');
    local pVipNowImage = _.getImageViewByName(pItem, 'imgVip1');
    local pDiamYJ = _.getLabelAtlasByName(pItem, 'nlbjinbi2_1');
    local pDiam = _.getLabelAtlasByName(pItem, 'nlbjinbi2');
    local iOpenDiam = 0;

    local onBtnGoto = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        cclog("%d", pSend:getTag());
        g_lglobal:lGotoScene(g_lglobal.SCENEID_RECHARGE, nil);
    end

    local onBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        cclog("%d", pSend:getTag());

        local diam = tonumber(pDiam:getStringValue());
        local iMyDiam = g_lglobal:getAccount():getPlayer():getTickets();
        if (diam > iMyDiam) then
            -- DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_BUYPOWER"));
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
            return;
        end
        pBuyBtn:setTouchEnabled(false);
        pBuyBtn:setBright(false);
        g_lglobal:getAccount():getPlayer():setTickets(iMyDiam - diam)

        self:lonDraw(diam, pSend:getTag());
    end

    pGotoBtn:addTouchEventListener(onBtnGoto);
    pBuyBtn:addTouchEventListener(onBtn);

    pGotoBtn:setTag(tData.level);
    pBuyBtn:setTag(tData.level);
    local state = 1;
    if (tData.level > myVip) then state = 2; end

    if (state == 2) then
        pGotoBtn:setTouchEnabled(true);
        pGotoBtn:setVisible(true);
        pBuyBtn:setTouchEnabled(false);
        pBuyBtn:setVisible(false);
        local str = string.format(g_lglobal:getClientText("E_HUODONG_JJVIP"), tData.level);
        clscast(pJD, 'Label'):setText(str);
        pJD:setVisible(true);
    elseif (state == 1) then
        pGotoBtn:setTouchEnabled(false);
        pGotoBtn:setVisible(false);
        pBuyBtn:setTouchEnabled(true);
        pBuyBtn:setVisible(true);
        pJD:setVisible(false);
    end

    -- vip
    local pth = string.format("imgVip%02d.png", tData.level)
    clscast(pVipNowImage, 'ImageView'):loadTexture(pth, UI_TEX_TYPE_PLIST);

    local list = pItem:getChildByName('list');
    clscast(list, 'ListView'):removeAllItems();
    local pNode = pItem:getChildByName('panelItme');

    local boxId = tData.boxId;

    local l = g_lglobal:getBoxInfoNum();

    for j = 0, l - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if (box.iBoxId == boxId) then
                local goods = g_lglobal:getOriginalGoodsById(box.iItemId);
                if (goods ~= nil) then
                    if (goods.role == 0) or(goods.role == job) then
                        if (box.iBoxOpenDiamond > 0) and(iOpenDiam <= 0) then
                            iOpenDiam = box.iBoxOpenDiamond;
                        end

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

    pDiamYJ:setStringValue(iOpenDiam * 2);
    pDiam:setStringValue(iOpenDiam);
    local iMyDiam = g_lglobal:getAccount():getPlayer():getTickets();
    if (iMyDiam < iOpenDiam) then
        pDiam:setColor(ccc3(255, 0, 15));
    end
    table.insert(self.tGold, pDiam);

    pNode:setEnabled(false);
    pItem:setTag(tData.level);
    return pItem;
end

function LLayerVip:refListItem(isRef)
    local that = self;
    local callback = function()
        local iMyDiam = g_lglobal:getAccount():getPlayer():getTickets();
        for k, v in pairs(that.tGold) do
            local node = clscast(v, 'LabelAtlas');
            if (node) then
                local dima = tonumber(node:getStringValue());
                if (dima > iMyDiam) then
                    node:setColor(ccc3(255, 0, 15));
                else
                    node:setColor(ccc3(255, 255, 255));
                end
            end
        end
    end

    local callback1 = function()
        local vipLv = g_lglobal:getAccount():getPlayer():getVipLevel();
        if (vipLv == that.iMyVip) then return; end

        if (that.iMyVip == 0) and(vipLv > 0) then
            that.iMyVip = vipLv;
            self:lloadVip();
            return;
        end

        that.iMyVip = vipLv;
        local pList = that.pUILayer:getWidgetByName('panelZilan');
        local items = pList:getItems();
        local len = items:count();
        local tData = { };
        local iIndex = -1;
        for i = 0, len - 1 do
            local node = items:objectAtIndex(i);
            node = clscast(node, 'CCNode');
            if (node ~= nil) and(node:getTag() > 0) then
                self:lUpdateImte(node);
            else
                self:lRefVipBoxItem(node);
            end
        end
    end

    local callback2 = function()
        local pList = that.pUILayer:getWidgetByName('panelZilan');
        local items = pList:getItems();
        local len = items:count();
        for i = 0, len - 1 do
            local node = items:objectAtIndex(i);
            node = clscast(node, 'CCNode');
            if (node ~= nil) and(node:getTag() == -1) then
                self:lRefVipBoxItem(node);
                break;
            end
        end
    end

    local callback3 = function()
        local vipLv = g_lglobal:getAccount():getPlayer():getVipLevel();
        local pList = that.pUILayer:getWidgetByName('panelZilan');
        pList = clscast(pList, 'ListView');
        local items = pList:getItems();
        local len = items:count();
        local tData = { };
        local iIndex = -1;
        local isHave = false;
        for i = 0, len - 1 do
            local node = items:objectAtIndex(i);
            node = clscast(node, 'CCNode');
            if (node ~= nil) and(node:getTag() > 0) then
                self:lUpdateImte(node);
            else
                self:lRefVipBoxItem(node);
                isHave = true;
            end
        end
        if (vipLv > 0) and(isHave == false) then
            self:lloadVip();
        end
    end

    self.tMsgUuid = { };

    self.iMyVip = g_lglobal:getAccount():getPlayer():getVipLevel();
    if (isRef == true) then
        callback();
        callback3();
    end

    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_CURRENCYCHANGE, callback));
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_REFVIPBOX, callback1));
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_RRFVIPBOXDAY, callback2));

end


function LLayerVip:lRefVipBoxItem(pItem)
    local vipLv = g_lglobal:getAccount():getPlayer():getVipLevel();
    local vipInfo = g_lglobal:getVipInfo(vipLv);
    if (vipInfo == nil) then return; end

    local name = pItem:getChildByName('Label_shuoming');
    local nameStr = string.format(g_lglobal:getClientText("E_VIP_EVERYDAY_BOX"), vipLv);
    clscast(name, 'Label'):setText(nameStr);

    local pBtn = pItem:getChildByName('btnLq');
    local pYL = pItem:getChildByName('PanelYL');

    local state = 1;
    if (g_lglobal.pRechargeData.isVipDraw == true) then state = 2; end

    if (state == 2) then
        pBtn:setTouchEnabled(true);
        pBtn:setVisible(true);
        pYL:setVisible(false);
    elseif (state == 1) then
        pBtn:setTouchEnabled(false);
        pBtn:setVisible(false);
        pYL:setVisible(true);
    end


    if (pBtn:getTag() == vipInfo.everydayBoxId) then
        return;
    end

    pBtn:setTag(vipInfo.everydayBoxId);

    local list = pItem:getChildByName('list');
    clscast(list, 'ListView'):removeAllItems();
    local pNode = pItem:getChildByName('panelItme');
    pNode:setEnabled(true);

    local boxId = vipInfo.everydayBoxId;
    local job = g_lglobal:getAccount():getPlayer():getJobType();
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
end

function LLayerVip:lLoadList(pItem)
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();
    local vipLv = g_lglobal:getAccount():getPlayer():getVipLevel();
    local vipInfo = g_lglobal:getVipInfo(vipLv);
    if (vipInfo == nil) then return; end

    local name = pItem:getChildByName('Label_shuoming');
    local nameStr = string.format(g_lglobal:getClientText("E_VIP_EVERYDAY_BOX"), vipLv);
    clscast(name, 'Label'):setText(nameStr);
    cclog('');
    cclog(nameStr);

    local pBtn = pItem:getChildByName('btnLq');
    local pYL = pItem:getChildByName('PanelYL');

    local onBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        cclog("%d", pSend:getTag());
        pBtn:setTouchEnabled(false);
        pBtn:setVisible(false);
        pYL:setVisible(true);
        self:lonVipDraw(pSend:getTag());
    end

    local state = 1;
    if (g_lglobal.pRechargeData.isVipDraw == true) then state = 2; end
    pBtn:addTouchEventListener(onBtn);
    pBtn:setTag(vipInfo.everydayBoxId);
    if (state == 2) then
        pBtn:setTouchEnabled(true);
        pBtn:setVisible(true);
        pYL:setVisible(false);
    elseif (state == 1) then
        pBtn:setTouchEnabled(false);
        pBtn:setVisible(false);
        pYL:setVisible(true);
    end

    local list = pItem:getChildByName('list');
    clscast(list, 'ListView'):removeAllItems();
    local pNode = pItem:getChildByName('panelItme');

    local boxId = vipInfo.everydayBoxId;
    cclog('BoxId == %d', boxId);

    local l = g_lglobal:getBoxInfoNum();
    for j = 0, l - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if (box.iBoxId == boxId) then
                local goods = g_lglobal:getOriginalGoodsById(box.iItemId);
                if (goods ~= nil) then
                    if (goods.role == 0) or(goods.role == job) then
                        cclog('Box add');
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
    pItem:setTag(-1);
end


-- 领取奖励 
function LLayerVip:lonVipDraw(boxId)
    local pData = LNetGetReward.new();
    pData.iRewardType = 8;
    lSend(pData, self, false);


    local tCount = { };
    local tShopId = { };
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();
    local l = g_lglobal:getBoxInfoNum();
    for j = 0, l - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if (box.iBoxId == boxId) then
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

    g_lglobal.pRechargeData.isVipDraw = false;

    local pData = LLayerSignInDraw.new();
    pData:lDrawOKShow(self.pParent, 0, false, tCount, tShopId);
end

-- 领取奖励
function LLayerVip:lonDraw(diam, vipLv)

    local pData = LNetGetReward.new();
    pData.iRewardType = 4;
    pData.iVipLevel = vipLv;
    lSend(pData, self, false);

    table.insert(g_lglobal.pRechargeData.tDrawId, vipLv);
    local pVipinfo = g_lglobal:getVipInfo(vipLv);
    if (pVipinfo ~= nil) then
        local boxId = pVipinfo.boxId

        local tCount = { };
        local tShopId = { };
        local pDNDAccount = g_lglobal:getAccount();
        local player = pDNDAccount:getPlayer();
        local job = player:getJobType();
        local l = g_lglobal:getBoxInfoNum();
        local n = 0;
        for j = 0, l - 1 do
            local box = g_lglobal:getBoxInfo(j);
            if (box ~= nil) then
                if (box.iBoxId == boxId) then
                    local goods = g_lglobal:getOriginalGoodsById(box.iItemId);
                    if (goods ~= nil) then
                        if (goods.role == 0) or(goods.role == job) then
                            table.insert(tCount, box.iCount);
                            table.insert(tShopId, box.iItemId);
                            n = n + 1;
                            if (n == 6) then break; end
                        end
                    end
                end
            end
        end

        local pData = LLayerSignInDraw.new();
        pData:lDrawOKShow(self.pParent, 0, false, tCount, tShopId);
    end
    -- self:refList(vipLv);
    self:lloadVip();
end



function LLayerVip:lOnExit()
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
end

function LLayerVip:lOnNetRecv(buf)

end

-- endregion
