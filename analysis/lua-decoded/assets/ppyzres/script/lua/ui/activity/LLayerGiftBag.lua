-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/1/9
-- 此文件由[BabeLua]插件自动生成


------------ 折扣宝箱 ---------------

LLayerGiftBag = class("LLayerGiftBag", function()
    return DNDScene:create();
end );

local m = LLayerGiftBag;
m.iActivityId = 0;
m.iDiam = 0;
m.iDiscount = 0;
m.iLeftTime = 0;
m.iUpdateSchedule = 0;
m.iBoxId = 0;
m.iBoxShopId = 0;
m.isLoad = false;
m.preceIcon = '';
m.preceType = 0;

-- function LLayerGiftBag:lInit()
--    local pLNode = clscast(self, "CCNode");
--    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
--    return false;
-- end


function LLayerGiftBag:lInitUI()
    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_huodong_zhujie_hero.json");
    if (pLayout ~= nil) then
        self.pLayout = pLayout;
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
        self.pLayout = pLayout;
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    self:AddNetEventListener(MAIN_TRATE, TRATE_BuyItemsOk)
    self:lAnimotion();
end

function LLayerGiftBag:lOnEnter()

    if self.isLoad == true then
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        return;
    end

    self.isLoad = true;

    self:lInitUI();
    self:lInitControl();
    g_lglobal:setTouchLayerIsTouch(false);
    g_lglobal:lSetIsLandHaveLayout(true);

    local data = nil;
    for k, v in pairs(g_lglobal.tLimitActivityViewData) do
        if (v.shop_item_id == self.iActivityId) then
            data = v;
            break;
        end
    end

    for k, v in pairs(g_lglobal.tLimitActivity.tActivityId) do
        if (v == self.iActivityId) then
            self.iDiscount = g_lglobal.tLimitActivity.tDiscount[k];
            self.iDiam = g_lglobal.tLimitActivity.tPrice[k];
            self.iLeftTime = g_lglobal.tLimitActivity.tLeftTime[k];

            -- 0:金币 1:钻石 2:竞技币 3:工会币
            if g_lglobal.tLimitActivity.tPriceType[k] == 0 then
                self.preceType = 0;
                self.preceIcon = 'imgJinbi.png';
            elseif g_lglobal.tLimitActivity.tPriceType[k] == 1 then
                self.preceType = 1;
                self.preceIcon = 'imgJzuanshi.png';
            else
                self.preceIcon = 'imgJinbi.png';
            end
        end
    end

    local goods = g_lglobal:getOriginalGoodsById(data.shop_item_id);

    self:lRefInfo(goods.id);
    self:lRefDraw(goods.ref_box_id);
    self:lTime(self.iLeftTime);
    self.iBoxId = goods.ref_box_id;
    self.iBoxShopId = data.shop_item_id;
end

-- 初始化控件
function LLayerGiftBag:lInitControl()

    -- 物品
    self.tItme = { };
    for i = 1, 4 do
        local str = 'imgItme' .. i;
        local node = _.getImageViewByName(self.pLayout, str);
        node:setVisible(false);
        table.insert(self.tItme, node);
    end

    -- 说明
    self.pContents = _.getLabelByName(self.pLayout, 'txtContent');

    -- 折扣
    self.pNlbZk = _.getLabelByName(self.pLayout, 'priteDiam');

    -- 价格
    self.pPrice = _.getLabelAtlasByName(self.pLayout, 'nlbDiam');

    -- 购买
    self.pBtnBuy = _.getButtonByName(self.pLayout, 'btnQue');
    self.pBtnBuy:setTouchEnabled(true);
    local onBuy = function(pSend, iType) if (iType ~= TOUCH_EVENT_ENDED) then return; end self:lBuyBox(); self.pBtnBuy:setTouchEnabled(false); self.pBtnBuy:setBright(false) end
    self.pBtnBuy:addTouchEventListener(onBuy);

    -- 货币
    self.pPriceIcon = _.getImageViewByName(self.pBtnBuy, 'Image_57');
    self.pPriceIcon2 = _.getImageViewByName(_.getImageViewByName(self.pLayout, 'imgDi_0'), 'Image_57_0');

    -- image
    self.pImge = _.getImageViewByName(self.pLayout, 'imgHerodi');

    -- name
    self.pName = _.getLabelBMFontByName(self.pLayout, 'fntHero');

    -- time
    self.pTime = _.getLabelBMFontByName(self.pLayout, 'fntTime');

    -- close
    local pClose = _.getButtonByName(self.pLayout, 'btnClose');
    local onClose = function(pSend, iType) if (iType ~= TOUCH_EVENT_ENDED) then return; end clscast(self, 'CCNode'):removeFromParentAndCleanup(true); end
    pClose:addTouchEventListener(onClose);
    pClose:setTouchEnabled(true);


end

-- 刷新奖励
function LLayerGiftBag:lRefDraw(boxId)

    local tShowId, tCount = self:lGetBoxData(boxId);

    for k, v in pairs(self.tItme) do
        local node = clscast(v, 'ImageView');
        local count = _.getLabelAtlasByName(node, 'atlasLabel');
        local name = _.getLabelByName(node, 'Label_3');

        if tShowId[k] then
            local goodsIcon = DNDGoods:create(tShowId[k]);
            local goods = g_lglobal:getOriginalGoodsById(tShowId[k]);
            node:addNode(clscast(goodsIcon, 'CCNode'));
            count:setStringValue(tCount[k]);
            name:setText(goods.name);
            DNDUiHelper:setFontColorByQuality(name, goods.border);
            node:setVisible(true);
        end
    end

end


-- 获取宝箱数据
function LLayerGiftBag:lGetBoxData(boxId)
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();
    local tShopId = { };
    local tCount = { };
    local diam = 0;

    local l = g_lglobal:getBoxInfoNum();
    for j = 0, l - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if (box.iBoxId == boxId) then
                local goods = g_lglobal:getOriginalGoodsById(box.iItemId);
                if (goods ~= nil) then
                    if (goods.role == 0) or(goods.role == job) then
                        table.insert(tShopId, goods.id);
                        table.insert(tCount, box.iCount);
                        diam = box.iBoxOpenDiamond;
                    end
                end
            end
        end
    end

    return tShopId, tCount, diam;
end

-- 时间
function LLayerGiftBag:lTime(endTime)

    local lastTime = endTime - g_lglobal.iSysTime;

    self.leftTime = lastTime + 1;

    local that = self;
    local run = function()
        that:lRefTime();
    end
    that:lRefTime();
    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(run, 1, false);

end

-- 刷新时间
function LLayerGiftBag:lRefTime()
    self.leftTime = self.leftTime - 1;
    if (self.leftTime < 0) then self.leftTime = 0; end

    local h = math.floor(self.leftTime / 3600);
    local m = math.floor((self.leftTime - h * 3600) / 60);
    local s = math.floor((self.leftTime - h * 3600) % 60);

    local str = string.format("%02d:%02d:%02d", h, m, s);
    self.pTime:setText(str);

    if (self.leftTime < 3600) then
        self.pTime:setColor(ccc3(255, 0, 15));
    end

    if (self.leftTime == 0) then
        if self.iUpdateSchedule > 0 then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
            self.iUpdateSchedule = 0;
        end
    end
end

-- 信息
function LLayerGiftBag:lRefInfo(shopId)
    local goods = g_lglobal:getOriginalGoodsById(shopId);

    self.pImge:loadTexture(UI_PATH_ICON .. goods.icon);
    self.pName:setText(goods.name);
    self.pContents:setText(goods.item_desc);
    self.pPrice:setStringValue(self.iDiscount);
    self.pNlbZk:setText(self.iDiam);

    local phat = UI_COIN_PATH .. self.preceIcon;

    self.pPriceIcon:loadTexture(phat);
    self.pPriceIcon2:loadTexture(phat);

    if self.preceType == 0 then
        self.pPrice:setScale(0.8);
    end
    if self.preceType == 1 then
        if self.iDiscount > g_lglobal:getAccount():getPlayer():getTickets() then
            self.pPrice:setColor(g_lglobal.tConstant.COLOR_RED);
        end
    else
        if self.iDiscount > g_lglobal:getAccount():getPlayer():getPlayerGold() then
            self.pPrice:setColor(g_lglobal.tConstant.COLOR_RED);
        end
    end

end

function LLayerGiftBag:lAnimotion()
    local item = self.pUILayer:getWidgetByName('imgDi');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

function LLayerGiftBag:lOnNetRecv(buf)
    if buf.iMainType == MAIN_TRATE then
        if buf.iSubType == TRATE_BuyItemsOk then
            self:lBuyOk(buf);
        end
    end
end

function LLayerGiftBag:lBuyOk(buf)
    local pData = LLayerSignInDraw.new();
    pData:lDrawOKShowByBoxId(self, self.iBoxId);
    for k, v in pairs(g_lglobal.tLimitActivity.tActivityId) do
        if (v == buf.shopItemId) then
            g_lglobal.tLimitActivity.tLeftTime[k] = 0;
        end
    end
end

function LLayerGiftBag:lBuyBox()
    if (self.iLeftTime <= g_lglobal.iSysTime) then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_A_END"));
        return;
    end

    if self.preceType == 1 then
        if self.iDiscount > g_lglobal:getAccount():getPlayer():getTickets() then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
            return;
        end
    else
        if self.iDiscount > g_lglobal:getAccount():getPlayer():getPlayerGold() then
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_NOGOLD);
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
            return;
        end
    end

    local pData = LNetTimeLimitMallBuyItems.new();
    pData.iTemId = self.iBoxShopId;
    pData.bShopType = 23;
    pData.iCount = 1;
    pData.bTimes = 0;
    lSend(pData, self, false);
end

function LLayerGiftBag:lOnExit()
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
        self.iUpdateSchedule = 0;
    end
    g_lglobal:setTouchLayerIsTouch(true);
    g_lglobal:lSetIsLandHaveLayout(false);
    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyItemsOk)
end

-- endregion
