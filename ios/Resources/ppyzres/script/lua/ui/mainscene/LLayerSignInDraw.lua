-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/12
-- 此文件由[BabeLua]插件自动生成

LLayerSignInDraw = class('LLayerSignInDraw', function() return { }; end);

local m = LLayerSignInDraw;
m.TITLE_TYPE_1 = 1; -- 标题类型：获得奖励
m.TITLE_TYPE_2 = 2; -- 标题类型：宝箱获得

m.isDouble = 0;
m.tData = { };
m.iIndex = 1;
m.iTitleType = 1;



-- 显示奖励 -- 标题获得物品
function LLayerSignInDraw:lDrawOKShowByBoxId(object, boxId, iType)
    local l = g_lglobal:getBoxInfoNum();
    local tCount = { };
    local tShopId = { };
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();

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

    if iType == nil then
        self:lDrawOKShow(object, -1, false, tCount, tShopId);
    else
        self:lDrawOKShow(object, iType, false, tCount, tShopId);
    end
end

-- 显示奖励
function LLayerSignInDraw:lDrawOKShowByTaskId(object, taskId)
    local taskInfo = g_lglobal:getTaskInfoById(taskId);
    if (taskInfo == nil) then return; end
    local boxId = taskInfo.boxId;
    local l = g_lglobal:getBoxInfoNum();
    local tCount = { };
    local tShopId = { };
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();

    if (taskInfo.diamond > 0) then
        table.insert(tCount, taskInfo.diamond);
        table.insert(tShopId, 27);
    end

    if (taskInfo.gold > 0) then
        table.insert(tCount, taskInfo.gold);
        table.insert(tShopId, taskInfo, 26);
    end

    if (taskInfo.exp > 0) then
        table.insert(tCount, taskInfo.exp);
        table.insert(tShopId, taskInfo, 28);
    end

    if (taskInfo.shopItemId1 > 0) then
        local goods = g_lglobal:getOriginalGoodsById(taskInfo.shopItemId1);
        if (goods ~= nil) then
            table.insert(tCount, taskInfo.shopItemNum1);
            table.insert(tShopId, taskInfo.shopItemId1);
        end
    end

    if (taskInfo.shopItemId2 > 0) then
        local goods = g_lglobal:getOriginalGoodsById(taskInfo.shopItemId2);
        if (goods ~= nil) then
            table.insert(tCount, taskInfo.shopItemNum2);
            table.insert(tShopId, taskInfo.shopItemId2);
        end
    end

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

    self:lDrawOKShow(object, taskId, false, tCount, tShopId);
end

function LLayerSignInDraw:lLogAddItem(taksId, tCount, tShopId)
    -- if table.getn(tCount)
    local sName = "";
    local taskData = g_lglobal:getTaskInfoById(taksId);
    if (taskData ~= nil) then
        sName = taskData.taskName;
    end
    local len = table.getn(tShopId);
    for i = 1, len do
        g_lglobal:lLogItemNumChange(tShopId[i], tCount[i], 0, sName, -1);
    end
end

-- 开启背包宝箱
function LLayerSignInDraw:LDrawBagBox(object, tCount, tBoxUId)
    self.iTitleType = self.TITLE_TYPE_2;
    self:lDrawOKShow(object, 0, false, tCount, tBoxUId);
end

-- 判断是否公会混石并更新缓存
function LLayerSignInDraw:lUpdateGuildCoinCache(tCount, tShopId)

    for k, v in pairs(tShopId) do
        if v == 29000 then
            if g_lglobal.pMyGuildInfo ~= nil and tCount[k] ~= nil then
                g_lglobal.pMyGuildInfo:lSetSoulStone(tCount[k])
                -- 修改公会币数量
            end
        end

    end
end


-- 是否显示vip
function LLayerSignInDraw:lDrawOKShow(object, taksId, isShowVip, tCount, tShopId)
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_tishilan_fajiang.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end
    pUILayer:setTouchPriority(-101);

    -- 判断是否公会混石并更新缓存
    self:lUpdateGuildCoinCache(tCount, tShopId);

    -- 标题的显示
    local pTitle = clscast(pUILayer:getWidgetByName('txtTitle'), 'LabelBMFont');
    local pLabTitle = clscast(pUILayer:getWidgetByName('labTitle'), 'Label');
    if self.iTitleType == self.TITLE_TYPE_2 then
        local txtTitle = g_lglobal:getClientText('E_BOX_TO_GET');
        local pMusic = DNDAudioManager:shareAudio();
        local sMusic = 'normal/ui_huo';
        pMusic:PlaySound(sMusic);
        pTitle:setText(txtTitle);
        pLabTitle:setText(txtTitle);
    end

    -- 标题 <获得物品>
    if taksId == -1 then
        local txtTitle = g_lglobal:getClientText('E_GET_GOODS');
        pTitle:setText(txtTitle);
        pLabTitle:setText(txtTitle .. ':');
    elseif taksId == -2 then
        local txtTitle = g_lglobal:getClientText('E_GOOS_JL');
        pTitle:setText(txtTitle);
        local txtTitle2 = g_lglobal:getClientText('E_TGJL_GOODS');
        pLabTitle:setText(txtTitle2 .. ':');
    end

    local tAwardShopId = tShopId;
    local tAwardNum = tCount;

    -- 奖品列表
    local pListViewA = pUILayer:getWidgetByName('ListView');
    local pListViewB = pUILayer:getWidgetByName('ListViewB');

    local pListViewA2 = pUILayer:getWidgetByName('ListView2');
    local pListViewB2 = pUILayer:getWidgetByName('ListViewB2');

    local pDNDAccount = g_lglobal:getAccount();
    local iPlayerVipLv = pDNDAccount:getPlayer():getVipLevel();

    -- -
    local tCountClone = { };
    if (self.isDouble <= iPlayerVipLv) and(isShowVip == true) then
        for k, v in pairs(tCount) do
            local temp = v * 2;
            table.insert(tCountClone, temp);
        end
    else
        tCountClone = tCount;
    end
    -- 日志监控: 检测是否从此处获取到钻石奖励 lzy
    self:lLogAddItem(taksId, tCountClone, tShopId);

    if (isShowVip == true) then
        if (self.isDouble > iPlayerVipLv) then
            local pTxtVipHint = pUILayer:getWidgetByName('viptxt');
            local str = string.format(g_lglobal:getClientText("E_VIP_GET"), self.isDouble);
            pTxtVipHint:setVisible(true);
            clscast(pTxtVipHint, 'Label'):setText(str);
            local pTitleVip = pUILayer:getWidgetByName('Label_10_0');
            clscast(pTitleVip, 'Label'):setColor(ccc3(150, 150, 150));
        end
        if (self.isDouble > 0) then
            local pPanelVip = pUILayer:getWidgetByName('Panel_VIPestra');
            pPanelVip:setScale(1);
        end
    end

    -- 设置标题
    local sName = '';
    local taskData = g_lglobal:getTaskInfoById(taksId);
    if (taskData ~= nil) then
        sName = taskData.taskName;
        -- 标题
        pLabTitle:setText(sName);
    end

    -- 向左向右箭头
    local pImgLeft = pUILayer:getWidgetByName("btnZuo");
    local pImgright = pUILayer:getWidgetByName("btnYou");
    if (pImgLeft ~= nil and pImgright ~= nil) then
        pImgLeft:setVisible(false);
        pImgright:setVisible(false);
    end

    -- 兑换码
    local pConvert = pUILayer:getWidgetByName('duihuan');

    local n = 0;
    local len = table.getn(tAwardShopId);
    for i = 1, len do
        if (tAwardNum[i] ~= 0) then
            local pListItemTpl = pUILayer:getWidgetByName("panelListItemTpl");
            local pItem = pListItemTpl:clone();
            pItem:setVisible(true);
            local pTxtName = pItem:getChildByName("labName");
            local pImgPrize = pItem:getChildByName("imgGoods");
            local pTxtNum = pItem:getChildByName("labNum");
            local goods = g_lglobal:getOriginalGoodsById(tAwardShopId[i]);

            if (pConvert ~= nil) then
                if (goods.type == 26) then
                    pConvert:setVisible(true);
                end
            end

            clscast(pTxtName, 'Label'):setText(goods.name);
            pTxtName = clscast(pTxtName, 'Label');
            --            if (self:couUtf8(goods.name) > 6) then
            --                pTxtName:setFontSize(pTxtName:getFontSize() -2);
            --            end

            DNDUiHelper:setFontColorByQuality(pTxtName, goods.border);
            clscast(pTxtNum, 'Label'):setText(string.format("x%d", tAwardNum[i]));

            local goodsIcon = DNDGoods:create(tAwardShopId[i]);
            pImgPrize:setOpacity(0);
            clscast(pImgPrize, 'CCNode'):addNode(clscast(goodsIcon, 'CCNode'));

            if (self.isDouble > 0) and(isShowVip == true) then
                local pItem2 = pItem:clone();
                clscast(pListViewA2, 'ListView'):pushBackCustomItem(pItem2);
                local goodsIcon2 = DNDGoods:create(tAwardShopId[i]);
                if (self.isDouble > iPlayerVipLv) then
                    goodsIcon2:setBright();
                    local pTxtName2 = pItem2:getChildByName("labName");
                    local pTxtNum2 = pItem2:getChildByName("labNum");
                    clscast(pTxtName2, 'Label'):setColor(ccc3(150, 150, 150));
                    DNDUiHelper:setFontColorByQuality(pTxtName2, goods.border);
                    clscast(pTxtNum2, 'Label'):setColor(ccc3(150, 150, 150));
                end
                local pImgPrize2 = pItem2:getChildByName("imgGoods");
                clscast(pImgPrize2, 'CCNode'):removeAllNodes();
                clscast(pImgPrize2, 'CCNode'):addNode(clscast(goodsIcon2, 'CCNode'));
            end

            clscast(pListViewA, 'ListView'):pushBackCustomItem(pItem);
            n = n + 1;
        end
    end
    if (n == 1) then
        if (self.isDouble > 0) and(isShowVip == true) then
            pListViewA:setPositionX(pListViewA:getPositionX() + 100);
            pListViewA2:setPositionX(pListViewA2:getPositionX() + 100);
        else
            pListViewA:setPositionX(pListViewA:getPositionX() + 270);
        end
    elseif (n == 2) then
        pListViewA:setPositionX(pListViewA:getPositionX() + 200);
    elseif (n == 3) then
        pListViewA:setPositionX(pListViewA:getPositionX() + 130);
    elseif (n == 4) then
        pListViewA:setPositionX(pListViewA:getPositionX() + 80);
    end

    -- 如果物品大于5个，显示左右箭头
    if (n > 5) then
        pImgLeft:setVisible(true);
        pImgright:setVisible(true);
    end

    local pStart = ActionManager:shareManager():getActionByName('UI_tishilan_fajiang.json', 'onEnter');
    pStart:play();

    local pTitle = pUILayer:getWidgetByName('Image_5');
    pTitle:setZOrder(2);

    -- 特效
    local loadEff = function()
        if (pUILayer ~= nil) then
            local pEffWrap = pUILayer:getWidgetByName('panelEffect');
            if (pEffWrap ~= nil) then
                local effectLevelC = DNDSprite:create();
                DNDUiHelper:createCCBEffect("UI_Shengji_C.ccbi", effectLevelC);
                effectLevelC:playRepeat();
                effectLevelC:setScale(0.85);
                pEffWrap:addNode(effectLevelC);
                pEffWrap:setZOrder(0);
            end
        end

    end

    local pDelayTime = CCDelayTime:create(0.3);
    local pCallFunc = CCCallFunc:create(loadEff);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(pUILayer, 'CCNode'):runAction(pSequence);

    -- 事件
    local onOkBtn = function(pSend, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            pSend:setBright(false);
            pSend:setTouchEnabled(false);
            pUILayer:stopAllActions();
            clscast(pUILayer, "CCNode"):removeFromParentAndCleanup(true);
            self:lNextHint();
        end
    end
    local okBtn = pUILayer:getWidgetByName("btn0");
    okBtn:addTouchEventListener(onOkBtn);


    ---------------------------------------- 导入UI ----------------------------------------
    local pLNode = clscast(object, "CCNode");
    pLNode:addChild(pUILayer, 101, 9990);

end


function LLayerSignInDraw:couUtf8(str)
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

function LLayerSignInDraw:lNextHint()
    if (self.iIndex <= table.getn(self.tData)) then
        local index = self.iIndex;
        self:lDrawOKShow(self.tData[index][1], self.tData[index][2], self.tData[index][3], self.tData[index][4], self.tData[index][5]);
        self.iIndex = index + 1;
    else
        self.iIndex = 1;
        self.isDouble = 0;
        self.tData = { };
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_DRAWOK);
    end
end

-- endregion
