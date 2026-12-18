-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/1
-- 此文件由[BabeLua]插件自动生成

--

LLayerConvertGoods = class("LLayerConvertGoods", function()
    return DNDScene:create();
end );

local m = LLayerConvertGoods;
m.pUILayer = nil;
m.iGroup = -1;
m.tActivity = nil;
m.pParent = nil;
m.tItem = { };



function LLayerConvertGoods:lOnEnter()
    if (self.pUILayer ~= nil) then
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

    local gotoCz = _.getButtonByName(pLayout, 'Button_cz');
    gotoCz:setEnabled(false);

    local pImgeIcon = self.pUILayer:getWidgetByName('imgHDbanner');

    if (self.iGroup == 84) then
        clscast(pImgeIcon, 'ImageView'):loadTexture('imgHd_banner04.png', UI_TEX_TYPE_PLIST);
    end

    local tData = { };
    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == self.iGroup) then
                local t1, t2 = self:lGetStartTiemAndEndTime(data.id);
                if (g_lglobal.iSysTime > t1) and(g_lglobal.iSysTime < t2) then
                    table.insert(tData, data);
                end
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

    if (len > 0) then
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
        pTime:setVisible(false);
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

end



function LLayerConvertGoods:couUtf8(str)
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


function LLayerConvertGoods:lGetStartTiemAndEndTime(id)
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

function LLayerConvertGoods:lLoadList(tData, len)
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

        local state = self:isOk(tData[i].id);

        if (state == 3) or(state == 2) then
            pBtn:setEnabled(false);
            pJD:setVisible(false);
            pYL:setVisible(true);
        elseif (state == 1) then
            pBtn:setVisible(true);
            pJD:setVisible(true);
            pYL:setVisible(false);

            local progree = self:lGetProgree(tData[i].id);
            local n = tData[i].finishNum - progree;

            if (n == 0) then
                pBtn:setEnabled(false);
                pJD:setVisible(false);
                pYL:setVisible(true);
            else
                local pPre = _.getLabelByName(pJD, 'nlbA');
                local sp = n .. '/' .. tData[i].finishNum;
                pPre:setText(sp);
            end
        end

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

function LLayerConvertGoods:lGetBoxData(iType)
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

function LLayerConvertGoods:isOk(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            return g_lglobal.tActivityTaskData.tStatus[k];
        end
    end
    return 1;
end

function LLayerConvertGoods:refItem(id)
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

function LLayerConvertGoods:lGetProgree(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            return g_lglobal.tActivityTaskData.tProgress[k];
        end
    end
    return 0;
end

function LLayerConvertGoods:setTask(id)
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

function LLayerConvertGoods:lSendTask(id)
    self:lShowDraw(id);
    self:setTask(id);
    self:refItem(id);
end 

function LLayerConvertGoods:lShowDraw(id)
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
        local n = 0;
        for k, v in pairs(tItemId2) do
            n = n + 1;
        end
        if n > 1 then
            local pData = LLayerSignInDraw.new();
            pData:lDrawOKShow(self.pParent, 0, false, tCount2, tItemId2)
        else
            self:lBuyOkEffect(tItemId2[1], tCount2[1]);
        end
    end
end

function LLayerConvertGoods:lBuyOkEffect(shopItemId, iBuyItemNum)
    -- 特效播放完的特效
    local that = self.pParent;
    local tag = self.pParent.iEffectCount;
    cclog('Create tag = %d', tag);
    local lEndRoundCallback = function()
        cclog('Remove Tag = %d', tag);
        clscast(that, 'CCNode'):removeChildByTag(tag, true);
    end
    -- 特效对象
    self.pGetBuyOKEffect = DNDSprite:create();
    -- 注册 购买物品图标对象
    local pGoodsIcon = CCNode:create();
    self.pGetBuyOKEffect:registerCCBNodeObject('imgIcon', pGoodsIcon);
    -- 注册获得数量文本数量
    local pGoodsNum = CCLabelTTF:create();
    self.pGetBuyOKEffect:registerCCBNodeObject('txtShu', pGoodsNum);
    -- 获取播放特效
    DNDUiHelper:createCCBEffect("UI_itme.ccbi", self.pGetBuyOKEffect);
    -- 设置图标对象
    local pIconNode = pGoodsIcon:getUserObject();
    if (pIconNode ~= nil) then
        local goodsIcon = DNDGoods:create(shopItemId, false);
        local fade = function()
            clscast(goodsIcon, 'DNDGoods'):fadeOut(0.4);
        end
        local pDelayTime = CCDelayTime:create(0.85);
        local pCallFunc = CCCallFunc:create(fade);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self.pParent, 'CCNode'):runAction(pSequence);
        clscast(pIconNode, 'CCNode'):addChild(clscast(goodsIcon, 'CCNode'));
    end
    -- 设置数量
    local pGoodsNumNode = pGoodsNum:getUserObject();
    if (pGoodsNumNode ~= nil) then
        local str = string.format("x%d", iBuyItemNum);
        clscast(pGoodsNumNode, 'CCLabelBMFont'):setString(str);
    end
    -- 注册特效播放完的操作
    self.pGetBuyOKEffect:registerEndHandler(lEndRoundCallback);

    clscast(self.pParent, 'CCNode'):addChild(self.pGetBuyOKEffect, 193, self.pParent.iEffectCount);
    self.pGetBuyOKEffect:setPosition(CCPoint(DNDUtil:GetWindowSizeInPixels().width * 0.5, DNDUtil:GetWindowSizeInPixels().height * 0.5));
    self.pParent.iEffectCount = self.pParent.iEffectCount + 1;
end

function LLayerConvertGoods:lOnExit()
end

function LLayerConvertGoods:lOnNetRecv(buf)

end

-- endregion
