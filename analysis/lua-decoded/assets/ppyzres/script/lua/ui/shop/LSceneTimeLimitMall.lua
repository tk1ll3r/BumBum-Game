-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成
LSceneTimeLimitMall = class("LSceneTimeLimitMall", function()
    return clscast(clscast(DNDSceneTimeLimitMall:scene(g_lglobal.SCENEID_PVPMALL), "CCNode"):getChildByTag(g_lglobal.SCENEID_PVPMALL), "DNDSceneTimeLimitMall");
end );

local m = LSceneTimeLimitMall;
m.iBuyItemNum = 0;
m.pGetBuyOKEffect = nil;
m.tTab = { };
m.selectGuildLevel = 1;
m.tType = { 7, 7, 7, 7, 7 };
m.tAutoType = { 6, 7, 8, 9, 10 };
m.tGuildType = { 11, 11, 11, 11, 11 };

m.tBuyItemNum = { };

-- 初始化函数
function LSceneTimeLimitMall:lInit()
    self:AddNetEventListener(MAIN_BATTLEPVE, BATTLEPVE_GetBuyPowerOk);
    self:AddNetEventListener(MAIN_BATTLEPVE, BATTLEPVE_BuyPowerOk);
    self:AddNetEventListener(MAIN_TRATE, TRATE_GetShopListOk);
    self:AddNetEventListener(MAIN_TRATE, TRATE_BuyItemsOk)
    self:AddNetEventListener(MAIN_TRATE, TRATE_GetShopList)
end

function LSceneTimeLimitMall:lLoadTab()
    self.tTab = { }
    local pUILayer = self:getUILayer();
    pUILayer = clscast(pUILayer, 'TouchGroup');
    for i = 1, 5 do
        local str = 'chb' .. i;
        local tab = pUILayer:getWidgetByName(str);
        tab = clscast(tab, 'CheckBox');
        tab:setTag(i);
        tab:addEventListenerCheckBox(self:lOnTab());
        table.insert(self.tTab, tab);
        if (i == 1) then
            tab:setSelectedState(true);
        end
    end
end

function LSceneTimeLimitMall:lOnTab()
    return function(pSend, iType)
        if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
            clscast(pSend, 'CheckBox'):setSelectedState(true);
            return;
        end

        self.selectGuildLevel = pSend:getTag();

        local isHave = false;
        local level = 0;
        for k, v in pairs(g_lglobal.tGuildBaseInfo) do
            if (v.shop_box_level == self.selectGuildLevel) then
                isHave = true;
                level = v.level;
                break;
            end
        end

        if isHave == true then
            if (level > g_lglobal.pMyGuildInfo.iGuildLevel) then
                local str = string.format(g_lglobal:getClientText("E_SHOP_NOT4"), level, pSend:getTag());
                DNDUiHelper:showMessage(str)
                clscast(pSend, 'CheckBox'):setSelectedState(false);
                return;
            end
        else
            return;
        end


        for k, v in pairs(self.tTab) do
            clscast(v, 'CheckBox'):setSelectedState(false);
            local title1 = v:getChildByName("Label_00");
            local title2 = v:getChildByName("Label_01");
            title1:setVisible(false);
            title2:setVisible(true);
        end


        clscast(pSend, 'CheckBox'):setSelectedState(true);
        local title1 = pSend:getChildByName("Label_00");
        local title2 = pSend:getChildByName("Label_01");
        title1:setVisible(true);
        title2:setVisible(false);

        if (g_lglobal.tGuildRefTime[self.selectGuildLevel] <= g_lglobal.iSysTime) then
            self:lLoadGuildData(self.tAutoType[self.selectGuildLevel]);
            self:setIsLoading(true);
        else
            cclog('公会数据客户端加载 level = %d', self.selectGuildLevel);
            local mallList = self:lSetMallLIstData(g_lglobal.tGuildShop[self.selectGuildLevel]);
            mallList.iLeftTime =(g_lglobal.tGuildRefTime[self.selectGuildLevel] - g_lglobal.iSysTime) * 1000;
            self:refreshGoodsUI(mallList);
        end

    end
end

-- 刷新按钮                            -- 刷新消耗的钻石数
function LSceneTimeLimitMall:lOnRefBtn(num)
    if (g_lglobal:getAccount():getPlayer():getTickets() < num) then
        --        DNDUiHelper:showMessage(g_lglobal:getClientText("E_TIP_DIAMOND_NOT_ENOUGH"), 2);
        g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
        return;
    end

    if (self:getIsPvpShop() == true) then
        self:lLoadData(3);
    elseif (self:getIsSpriteShop() == true) then
        self:lLoadData(5);
    elseif (self:getIsGuild() == true) then
        self:lLoadGuildData2(self.tType[self.selectGuildLevel]);
        g_lglobal.tGuildRefTime = { 0, 0, 0, 0, 0 };
    else
        self:lLoadData(1);
    end

    g_lglobal:getAccount():getPlayer():setTickets(g_lglobal:getAccount():getPlayer():getTickets() - num);
end

-- 自动刷新数据
function LSceneTimeLimitMall:lAoutoRefData()
    if (self:getIsPvpShop() == true) then
        self:lLoadData(2);
    elseif (self:getIsSpriteShop() == true) then
        self:lLoadData(4);
    elseif (self:getIsGuild() == true) then
        g_lglobal.tGuildRefTime = { 0, 0, 0, 0, 0 };
        self:lLoadGuildData(self.tAutoType[self.selectGuildLevel]);
    else
        self:lLoadData(0);
    end
end

-- 购买物品
function LSceneTimeLimitMall:lBuyItems(itemId, num)

    local pData = LNetTimeLimitMallBuyItems.new();
    pData.iTemId = itemId;
    pData.iCount = num;

    if (self:getIsPvpShop() == true) then
        pData.bShopType = 1;
    elseif (self:getIsSpriteShop() == true) then
        pData.bShopType = 2;
    elseif (self:getIsGuild() == true) then
        pData.bShopType = self.tGuildType[self.selectGuildLevel];
        pData.bTimes = self.selectGuildLevel - 1;
    else
        pData.bShopType = 0;
    end

    self:lSetGoodsIsBuy(itemId, pData);
    self.tBuyItemNum[itemId] = num;
    lSend(pData, self, false);

end

function LSceneTimeLimitMall:lSetMallLIstData(buf)
    local mallList = self:getMallList()
    if (#buf.tItemId == 0) then return mallList; end
    mallList.vItemId = table:toShorts(buf.tItemId);
    mallList.iLeftTime = buf.iLeftTime;
    mallList.bLeftTimes = buf.ileftTimes;
    mallList.sRefreshDiamond = buf.iRefreshDiamond;
    mallList.bRefreshCount = buf.iRefreshCount;
    mallList.vHasBuy = table:toBools(buf.tHasBuy);
    mallList.vItemNum = table:toShorts(buf.tItemNum);

    mallList.vPvpCoin = table:toInts( { 0, 0, 0, 0, 0, 0 });
    mallList.vDiamond = table:toInts( { 0, 0, 0, 0, 0, 0 });
    mallList.vGold = table:toInts( { 0, 0, 0, 0, 0, 0 });
    mallList.vContribution = table:toInts( { 0, 0, 0, 0, 0, 0 });

    for k, v in pairs(buf.tGoldType) do
        if (v == 0) then
            mallList.vGold[k - 1] = buf.tGold[k];
        elseif (v == 1) then
            mallList.vDiamond[k - 1] = buf.tGold[k];
        elseif (v == 2) then
            mallList.vPvpCoin[k - 1] = buf.tGold[k];
        elseif (v == 3) then
            mallList.vContribution[k - 1] = buf.tGold[k];
        end
    end

    for i = 0, mallList.vItemNum:size() -1 do
        mallList.vDiamond[i] = mallList.vDiamond[i] * mallList.vItemNum[i];
        mallList.vGold[i] = mallList.vGold[i] * mallList.vItemNum[i];
        mallList.vPvpCoin[i] = mallList.vPvpCoin[i] * mallList.vItemNum[i];
        mallList.vContribution[i] = mallList.vContribution[i] * mallList.vItemNum[i];
    end

    return mallList;
end


function LSceneTimeLimitMall:lGetGuilPrice(itemId)
    -- 价格
    local price = 0;
    for k, v in pairs(g_lglobal.tViewPrice) do
        if (v.shopItemId == itemId) and(v.shop_type == 5) then
            price = v.guild_prestige;
            break;
        end
    end
    return price;
end

-- getIsPvpShop() getIsSpriteShop()
function LSceneTimeLimitMall:lOnNetRecv(buf)
    if buf.iMainType == MAIN_TRATE then
        if buf.iSubType == TRATE_GetShopListOk then
            self:refreshGoodsUI(self:lSetMallLIstData(buf));
            self:setIsLoading(false);
            if (self:getIsPvpShop() == true) then
                cclog("保存数据pvp");
                CC_SAFE_RELEASE(g_lglobal.tPvpShop);
                g_lglobal.tPvpShop = buf;
                --- +1 ---
                clscast(g_lglobal.tPvpShop, 'CCObject'):retain();
                g_lglobal.iPvpShopRefTime = buf.iLeftTime * 0.001 + g_lglobal.iSysTime;
            elseif (self:getIsSpriteShop() == true) then
                cclog("保存数据sprite");
                CC_SAFE_RELEASE(g_lglobal.tSpriteShopInfo);
                g_lglobal.tSpriteShopInfo = buf;
                --- +1 ---
                clscast(g_lglobal.tSpriteShopInfo, 'CCObject'):retain();
                g_lglobal.iSpriteShopRefTime = buf.iLeftTime * 0.001 + g_lglobal.iSysTime;
            elseif (self:getIsGuild() == true) then
                cclog('公会数据保存 level = %d', buf.iGuildLevel);
                CC_SAFE_RELEASE(g_lglobal.tGuildShop[buf.iGuildLevel]);
                g_lglobal.tGuildShop[buf.iGuildLevel] = buf;
                --- +1 ---
                clscast(g_lglobal.tGuildShop[buf.iGuildLevel], 'CCObject'):retain();
                local time = buf.iLeftTime * 0.001 + g_lglobal.iSysTime;

                for k, v in pairs(g_lglobal.tGuildRefTime) do
                    if (g_lglobal.tGuildRefTime[k] ~= 0) then
                        g_lglobal.tGuildRefTime[k] = time;
                    end
                end

            else
                --                cclog("保存数据normal");
                --                CC_SAFE_RELEASE(g_lglobal.tShopInfo);
                --                g_lglobal.tShopInfo = buf;
                --                --- +1 ---
                --                clscast(g_lglobal.tShopInfo, 'CCObject'):retain();
                --                g_lglobal.iShopRefTime = buf.iLeftTime * 0.001 + g_lglobal.iSysTime;

            end

        elseif buf.iSubType == TRATE_BuyItemsOk then
            self:lBuyOkEffect(buf);
        end
    elseif buf.iMainType == MAIN_GUILD then
        if (buf.iSubType == GUILD_GetGuildInfo) then
            if (g_lglobal.pMyGuildInfo ~= nil) then
                CC_SAFE_RELEASE(clscast(g_lglobal.pMyGuildInfo, 'CCObject'));
                g_lglobal.pMyGuildInfo = nil;
            end
            g_lglobal.pMyGuildInfo = buf;
            clscast(g_lglobal.pMyGuildInfo, 'CCObject'):retain();

            -- 同步数据
            g_lglobal:getAccount():getPlayer():setCommunityId(g_lglobal.pMyGuildInfo.iGuildId);
            g_lglobal:getAccount():getPlayer():setGuildName(g_lglobal.pMyGuildInfo.sGuildName);
            self:lLoadTab();
        end
    end
end

function LSceneTimeLimitMall:lLoadData(bShopType)
    local pData = LNetMallListGet.new();
    pData.bType = bShopType;
    lSend(pData, self, true);
end

function LSceneTimeLimitMall:lLoadGuildData2(bShopType)
    local pData = LNetMallListGet.new();
    pData.bType = bShopType;
    pData.iPageNum = self.selectGuildLevel - 1;
    lSend(pData, self, true);
end

function LSceneTimeLimitMall:lLoadGuildData(bShopType)
    local pData = LNetMallListGet.new();
    pData.bType = 6;
    pData.iPageNum = bShopType - 6;
    lSend(pData, self, true);
end

function LSceneTimeLimitMall:lOnEnter()
    self.tBuyItemNum = { };
    if (self:getIsPvpShop() == true) then
        if (g_lglobal.iPvpShopRefTime <= g_lglobal.iSysTime) then
            self:lLoadData(2);
            self:setIsLoading(true);
        else
            cclog("客户端加载商店pvp");
            local mallList = self:lSetMallLIstData(g_lglobal.tPvpShop);
            mallList.iLeftTime =(g_lglobal.iPvpShopRefTime - g_lglobal.iSysTime) * 1000;
            self:refreshGoodsUI(mallList);
        end
    elseif (self:getIsSpriteShop() == true) then
        if (g_lglobal.iSpriteShopRefTime <= g_lglobal.iSysTime) then
            self:lLoadData(4);
            self:setIsLoading(true);
        else
            cclog("客户端加载商店sprite");
            local mallList = self:lSetMallLIstData(g_lglobal.tSpriteShopInfo);
            mallList.iLeftTime =(g_lglobal.iSpriteShopRefTime - g_lglobal.iSysTime) * 1000;
            self:refreshGoodsUI(mallList);
        end
    elseif (self:getIsGuild() == true) then
        if (g_lglobal.tGuildRefTime[self.selectGuildLevel] <= g_lglobal.iSysTime) then
            self:lLoadGuildData(self.tAutoType[self.selectGuildLevel]);
            self:setIsLoading(true);
        else
            cclog('公会数据客户端加载 level = %d', self.selectGuildLevel);
            local mallList = self:lSetMallLIstData(g_lglobal.tGuildShop[self.selectGuildLevel]);
            mallList.iLeftTime =(g_lglobal.tGuildRefTime[self.selectGuildLevel] - g_lglobal.iSysTime) * 1000;
            self:refreshGoodsUI(mallList);
        end

        if (g_lglobal.pMyGuildInfo == nil) then
            -- 加载公会信息
            local pData = LNetGetGuildInfo.new();
            lSend(pData, self, true);
        else
            self:lLoadTab();
        end

    else
        if (g_lglobal.iShopRefTime <= g_lglobal.iSysTime) then
            self:lLoadData(0);
            self:setIsLoading(true);
        else
            cclog("客户端加载商店normal");
            local mallList = self:lSetMallLIstData(g_lglobal.tShopInfo);
            mallList.iLeftTime =(g_lglobal.iShopRefTime - g_lglobal.iSysTime) * 1000;
            self:refreshGoodsUI(mallList);
        end
    end
end

-- 设置物品是否购买
function LSceneTimeLimitMall:lSetGoodsIsBuy(iItemId, buyBuf)
    self.iBuyItemNum = 0;

    if (self:getIsPvpShop() == true) then
        local buf = g_lglobal.tPvpShop;
        for i = 1, table.getn(buf.tItemId) do
            if (buf.tItemId[i] == iItemId) then
                buf.tHasBuy[i] = true;
                g_lglobal.tPvpShop = buf;
                if (i <= table.getn(buf.tItemNum)) then
                    self.iBuyItemNum = buf.tItemNum[i];
                end
                break;
            end
        end
        self:refreshGoodsUI(self:lSetMallLIstData(buf));
    elseif (self:getIsSpriteShop() == true) then
        local buf = g_lglobal.tSpriteShopInfo;
        for i = 1, table.getn(buf.tItemId) do
            if (buf.tItemId[i] == iItemId) then
                buf.tHasBuy[i] = true;
                g_lglobal.tSpriteShopInfo = buf;
                if (i <= table.getn(buf.tItemNum)) then
                    self.iBuyItemNum = buf.tItemNum[i];
                end
                break;
            end
        end
        self:refreshGoodsUI(self:lSetMallLIstData(buf));
    elseif (self:getIsGuild() == true) then
        local buf = g_lglobal.tGuildShop[buyBuf.bTimes + 1];
        for i = 1, table.getn(buf.tItemId) do
            if (buf.tItemId[i] == iItemId) then
                buf.tHasBuy[i] = true;
                g_lglobal.tSpriteShopInfo = buf;
                if (i <= table.getn(buf.tItemNum)) then
                    self.iBuyItemNum = buf.tItemNum[i];
                end
                break;
            end
        end
        self:refreshGoodsUI(self:lSetMallLIstData(buf));
    else
        local buf = g_lglobal.tShopInfo;
        for i = 1, table.getn(buf.tItemId) do
            if (buf.tItemId[i] == iItemId) then
                buf.tHasBuy[i] = true;
                g_lglobal.tShopInfo = buf;
                if (i <= table.getn(buf.tItemNum)) then
                    self.iBuyItemNum = buf.tItemNum[i];
                end
                break;
            end
        end
        self:refreshGoodsUI(self:lSetMallLIstData(buf));
    end
end


function LSceneTimeLimitMall:lBuyOkEffect(buf)
    local itemId = buf.shopItemId;

    local num = self.tBuyItemNum[itemId];

    if num == nil or num == 0 then return; end

    local tTempTable = { };
    for k, v in pairs(self.tBuyItemNum) do
        if k ~= itemId then
            tTempTable[k] = v;
        end
    end
    self.tBuyItemNum = tTempTable;

    -- 特效播放完的特效
    local that = self;
    local lEndRoundCallback = function()
        clscast(that, 'CCNode'):removeChildByTag(193, true);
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
        local goodsIcon = DNDGoods:create(itemId, false);
        local fade = function()
            clscast(goodsIcon, 'DNDGoods'):fadeOut(0.4);
        end
        local pDelayTime = CCDelayTime:create(0.85);
        local pCallFunc = CCCallFunc:create(fade);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
        clscast(pIconNode, 'CCNode'):addChild(clscast(goodsIcon, 'CCNode'));
    end
    -- 设置数量
    local pGoodsNumNode = pGoodsNum:getUserObject();
    if (pGoodsNumNode ~= nil) then
        local str = string.format("x%d", num);
        clscast(pGoodsNumNode, 'CCLabelBMFont'):setString(str);
    end
    -- 注册特效播放完的操作
    self.pGetBuyOKEffect:registerEndHandler(lEndRoundCallback);

    clscast(self, 'CCNode'):addChild(self.pGetBuyOKEffect, 193, 193);
    self.pGetBuyOKEffect:setPosition(CCPoint(DNDUtil:GetWindowSizeInPixels().width * 0.5, DNDUtil:GetWindowSizeInPixels().height * 0.5));
end


-- removeNetEventListener

function LSceneTimeLimitMall:lOnExit()
    self:removeNetEventListener(MAIN_BATTLEPVE, BATTLEPVE_GetBuyPowerOk);
    self:removeNetEventListener(MAIN_BATTLEPVE, BATTLEPVE_BuyPowerOk);
    self:removeNetEventListener(MAIN_TRATE, TRATE_GetShopListOk);
    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyItemsOk)
    self:removeNetEventListener(MAIN_TRATE, TRATE_GetShopList)
end


-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_PVPMALL] = LSceneTimeLimitMall;



-- endregion
