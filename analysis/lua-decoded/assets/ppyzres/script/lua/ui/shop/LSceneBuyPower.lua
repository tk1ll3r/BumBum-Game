-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/21
-- 此文件由[BabeLua]插件自动生成
LSceneBuyPower = class("LSceneBuyPower", function()
    return DNDScene:create();
end );

local m = LSceneBuyPower;
m.pUILayer = nil;
m.pVipinfo = nil;
m.isLoad = false;

function LSceneBuyPower:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_tishilan_goumaitili.json");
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


function LSceneBuyPower:lOnEnter()

    -- 测试用的
    g_lglobal.pTestLayer = self;

    -- 更新技能
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_INTOCHEGOLD);

    g_lglobal:setTouchLayerIsTouch(false);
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

    local onBuyPower = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            local iDiam = 0;
            local iPower = 0;
            local iMyDiam = pDNDAccount:getPlayer():getTickets();
            local iNextTiem = g_lglobal.iPowerWidth + 1;
            local len = table.getn(g_lglobal.tViewPower);
            if (iNextTiem > len) or(iNextTiem > self.pVipinfo.powerFreeTimes) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_BUY_POWER"));
                return;
            end
            for i = 1, table.getn(g_lglobal.tViewPower) do
                if (g_lglobal.tViewPower[i].times == iNextTiem) then
                    iDiam = g_lglobal.tViewPower[i].need_diamond;
                    iPower = g_lglobal.tViewPower[i].power;
                end
            end
            if (iDiam > iMyDiam) then
                g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
                --                DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_BUYPOWER"));
                clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
                return;
            end

            local pData = LNetBuyPower.new();
            lSend(pData, that, false);
            iMyDiam = iMyDiam - iDiam;
            pDNDAccount:getPlayer():setTickets(iMyDiam);
            g_lglobal.iPowerWidth = iNextTiem;
            g_lglobal:getAccount():getPlayer():setBuyPowerTimes(g_lglobal.iPowerWidth);
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);

            -- 消耗钻石增加道具的数据采集 lzy
            g_lglobal:lLogItemNumChange(-1, 1, iDiam, "", g_lglobal["SCENEID_BUYPOWER"]);
        end
    end

    -- 关闭按钮
    local pBtnClose = self.pUILayer:getWidgetByName("btnClose");
    pBtnClose:setTouchEnabled(true);
    pBtnClose:addTouchEventListener(onBtnClose);

    -- 购买按钮
    local pBtnBuy = self.pUILayer:getWidgetByName("btnQue");
    pBtnBuy:setTouchEnabled(true);
    pBtnBuy:addTouchEventListener(onBuyPower);

    self.pVipinfo = g_lglobal:getVipInfo(pDNDAccount:getPlayer():getVipLevel());
    self:refShowData(g_lglobal.iPowerWidth);

    g_lglobal:lSetIsLandHaveLayout(true);
end

function LSceneBuyPower:refShowData(iTime)
    -- 钻石数
    local iDiam = 0;
    local iPower = 0;
    local iNextTiem = iTime + 1;
    for i = 1, table.getn(g_lglobal.tViewPower) do
        if (g_lglobal.tViewPower[i].times == iNextTiem) then
            iDiam = g_lglobal.tViewPower[i].need_diamond;
            iPower = g_lglobal.tViewPower[i].power;
        end
    end
    local pTxtDiamNum = self.pUILayer:getWidgetByName("AtlasLabel_25");
    local pTxtPower = self.pUILayer:getWidgetByName("AtlasLabel_25_0");
    clscast(pTxtDiamNum, 'LabelAtlas'):setStringValue(iDiam);
    clscast(pTxtPower, 'LabelAtlas'):setStringValue(iPower);

    -- 使用次数
    local pTxtTimes = self.pUILayer:getWidgetByName("txtMsgZi_1_0_1_2");
    str = string.format("%d/%d", self.pVipinfo.powerFreeTimes - iTime, self.pVipinfo.powerFreeTimes);
    clscast(pTxtTimes, "Label"):setText(str);
end

function LSceneBuyPower:lAnimotion()
    local item = self.pUILayer:getWidgetByName('img9tishi_0_0');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end


function LSceneBuyPower:lOnExit()
    g_lglobal:setTouchLayerIsTouch(true);
    CC_SAFE_RELEASE(self.pUILayer);
    self.pUILayer = nil;

    -- 测试用的
    g_lglobal.pTestLayer = nil;
    g_lglobal:lSetIsLandHaveLayout(false);
end

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_BUYPOWER] = LSceneBuyPower;

-- endregion
