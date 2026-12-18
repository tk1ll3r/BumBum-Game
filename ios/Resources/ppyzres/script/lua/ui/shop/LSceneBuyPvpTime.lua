-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/21
-- 此文件由[BabeLua]插件自动生成
LSceneBuyPvpTime = class("LSceneBuyPvpTime", function()
    return DNDScene:create();
end );

local m = LSceneBuyPvpTime;
m.pUILayer = nil;
m.pVipinfo = nil;
m.isLoad = false;

function LSceneBuyPvpTime:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_tishilan_pvpcishu.json");
    self.pUILayer:retain();
    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);

    self:lAnimotion();

    return false;
end


function LSceneBuyPvpTime:lOnEnter()

    if (self.isLoad == true) then
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        return;
    end
    self.isLoad = true;

    -- 回调
    local onBtnClose = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end

    local pDNDAccount = g_lglobal:getAccount();

    local that = self;

    local onBuy = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            pSend:setTouchEnabled(false);
            pSend:setBright(false);
            local iDiam = 0;
            local iMyDiam = pDNDAccount:getPlayer():getTickets();
            local iNextTiem = g_lglobal.iPvpWidth + 1;
            local len = table.getn(g_lglobal.tViewPvp);
            if (iNextTiem > len) or(iNextTiem > self.pVipinfo.pvpFreeTimes) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_BUY_POWER"));
                return;
            end
            for k, v in pairs(g_lglobal.tViewPvp) do
                if (g_lglobal.tViewPvp[k].times == iNextTiem) and(v.type == 1) then
                    iDiam = g_lglobal.tViewPvp[k].need_diamond;
                end
            end
            if (iDiam > iMyDiam) then
                g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
                --                DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_BUYPOWER"));
                clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
                return;
            end

            self:lSendData();

            iMyDiam = iMyDiam - iDiam;
            pDNDAccount:getPlayer():setTickets(iMyDiam);
            g_lglobal.iPvpWidth = iNextTiem;

            if (g_lglobal.pPvpHall ~= nil) then
                g_lglobal.pPvpHall:lRerfPvpTime();
            end

            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);

            -- 消耗钻石增加道具的数据采集 lzy
            g_lglobal:lLogItemNumChange(-1, 1, iDiam, "", g_lglobal:getNowSceneTag());
        end
    end

    -- 关闭按钮
    local pBtnClose = self.pUILayer:getWidgetByName("btnClose");
    pBtnClose:setTouchEnabled(true);
    pBtnClose:addTouchEventListener(onBtnClose);

    -- 购买按钮
    local pBtnBuy = self.pUILayer:getWidgetByName("btnQue");
    pBtnBuy:setTouchEnabled(true);
    pBtnBuy:addTouchEventListener(onBuy);

    self.pVipinfo = g_lglobal:getVipInfo(pDNDAccount:getPlayer():getVipLevel());
    self:refShowData(g_lglobal.iPvpWidth);
end

function LSceneBuyPvpTime:refShowData(iTime)
    -- 钻石数
    local iDiam = 0;
    local iPvpTime = 5;
    local iNextTiem = iTime + 1;
    for k, v in pairs(g_lglobal.tViewPvp) do
        if (g_lglobal.tViewPvp[k].times == iNextTiem) and(v.type == 1) then
            iDiam = g_lglobal.tViewPvp[k].need_diamond;
        end
    end
    local pTxtDiamNum = self.pUILayer:getWidgetByName("diam");
    local pTxtPvp = self.pUILayer:getWidgetByName("times");
    clscast(pTxtDiamNum, 'LabelAtlas'):setStringValue(iDiam);
    clscast(pTxtPvp, 'LabelAtlas'):setStringValue(iPvpTime);

    -- 使用次数
    local pTxtTimes = self.pUILayer:getWidgetByName("tiem_t");
    str = string.format("%d/%d", self.pVipinfo.pvpFreeTimes - iTime, self.pVipinfo.pvpFreeTimes);
    clscast(pTxtTimes, "Label"):setText(str);
end

function LSceneBuyPvpTime:lAnimotion()
    local item = self.pUILayer:getWidgetByName('img9tishi_0_0');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end


function LSceneBuyPvpTime:lSendData()
    local pData = LNetTimeLimitMallBuyItems.new();
    pData.iTemId = 0;
    pData.bShopType = 7;
    pData.iCount = 0;
    pData.bTimes = 0;
    lSend(pData, self, false);
end


function LSceneBuyPvpTime:lOnExit()
    CC_SAFE_RELEASE(self.pUILayer);
    self.pUILayer = nil;
    g_lglobal.pPvpHall = nil;
end

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_BUYPVPTIME] = LSceneBuyPvpTime;

-- endregion
