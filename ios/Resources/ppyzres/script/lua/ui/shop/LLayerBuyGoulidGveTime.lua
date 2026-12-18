-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/21
-- 此文件由[BabeLua]插件自动生成
LLayerBuyGoulidGveTime = class("LLayerBuyGoulidGveTime", function()
    return DNDScene:create();
end );

local m = LLayerBuyGoulidGveTime;
m.pUILayer = nil;
m.pVipinfo = nil;
m.isLoad = false;
m.pParent = nil;
m.iBuyTime = 0;

function LLayerBuyGoulidGveTime:lInitUI()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_tishilan_pvpcishu.json");

    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    self:lAnimotion();
end


function LLayerBuyGoulidGveTime:lOnEnter()

    self:lInitUI();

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
            local iNextTiem = self.iBuyTime + 1;
            local len = table.getn(g_lglobal.tViewPvp);
            if (iNextTiem > len) or(iNextTiem > self.pVipinfo.iBuyGoulidMapTime) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_BUY_POWER"));
                return;
            end
            for k, v in pairs(g_lglobal.tViewPvp) do
                if (g_lglobal.tViewPvp[k].times == iNextTiem) and(v.type == 2) then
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
            self.iBuyTime = iNextTiem;

            self.pParent:lRefTzTime(3);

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
    self:refShowData(self.iBuyTime);
end

function LLayerBuyGoulidGveTime:refShowData(iTime)
    -- 钻石数
    local iDiam = 0;
    local iPvpTime = 3;
    local iNextTiem = iTime + 1;
    for k, v in pairs(g_lglobal.tViewPvp) do
        if (g_lglobal.tViewPvp[k].times == iNextTiem) and(v.type == 2) then
            iDiam = g_lglobal.tViewPvp[k].need_diamond;
        end
    end
    local pTxtDiamNum = self.pUILayer:getWidgetByName("diam");
    local pTxtPvp = self.pUILayer:getWidgetByName("times");
    clscast(pTxtDiamNum, 'LabelAtlas'):setStringValue(iDiam);
    clscast(pTxtPvp, 'LabelAtlas'):setStringValue(iPvpTime);

    -- 使用次数
    local pTxtTimes = self.pUILayer:getWidgetByName("tiem_t");
    str = string.format("%d/%d", self.pVipinfo.iBuyGoulidMapTime - iTime, self.pVipinfo.iBuyGoulidMapTime);
    clscast(pTxtTimes, "Label"):setText(str);
end

function LLayerBuyGoulidGveTime:lAnimotion()
    local item = self.pUILayer:getWidgetByName('img9tishi_0_0');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end


function LLayerBuyGoulidGveTime:lSendData()
    local pData = LNetTimeLimitMallBuyItems.new();
    pData.iTemId = 0;
    pData.bShopType = 22;
    pData.iCount = 0;
    pData.bTimes = 0;
    lSend(pData, self, false);
end


function LLayerBuyGoulidGveTime:lOnExit()

end


-- endregion
