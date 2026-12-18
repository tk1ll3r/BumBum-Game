-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/1
-- 此文件由[BabeLua]插件自动生成

-- 兑换码

LLayerConvert = class("LLayerConvert", function()
    return DNDScene:create();
end );

m = LLayerConvert;
m.pUILayer = nil;
m.iGroup = 0;
m.pParent = nil;
m.msg = "";
m.pBtn = nil;

function LLayerConvert:lOnEnter()
    self:AddNetEventListener(MAIN_EXCHANGECODE, EXCHANGECODE_SendExchangeCodeOk);
    if (self.pUILayer ~= nil) then
        self.msg = '';
        local pTxt = self.pUILayer:getWidgetByName('TextField_22');
        clscast(pTxt, 'TextField'):setText("");
        if (self.pBtn ~= nil) then
            self.pBtn:setTouchEnabled(true);
            self.pBtn:setBright(true);
        end
        return;
    end;
    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();
    ----+1-----

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Huodong_DuiHuan.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    local pTxt = self.pUILayer:getWidgetByName('TextField_22');
    clscast(pTxt, 'TextField'):setMaxLengthEnabled(true);
    clscast(pTxt, 'TextField'):setMaxLength(15);

    -- 按钮
    local onBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local cold =(clscast(pTxt, 'TextField'):getStringValue());
        local sdkMode = g_lglobal.tSDKConfig.SDK_MODE;
        -- 如果是越南SDK则不屏蔽领取按钮的点击事件
        if (sdkMode ~= "VN_NOT") then
            pSend:setTouchEnabled(false);
            pSend:setBright(false);
        end
        self:lSendTask(cold);
    end

    -- 领取
    self.pBtn = self.pUILayer:getWidgetByName('Button_24');
    if (self.pBtn ~= nil) then
        self.pBtn:setTouchEnabled(true);
        self.pBtn:addTouchEventListener(onBtn);
    end

    --    local str = "";
    --    local pTitle = self.pUILayer:getWidgetByName('fntZi');
    --    if (pTitle ~= nil) then
    --        for k, v in pairs(g_lglobal.tViewActivity) do
    --            if (v.group == self.iGroup) then
    --                str = v.content;
    --                break;
    --            end
    --        end
    --    end
    --    local time1, time2 = self:lGetStartTiemAndEndTime(self.iGroup);
    --    local sTime1 = os.date(g_lglobal:getClientText("E_TIME_Y_M_D"), time1);
    --    local sTime2 = os.date(g_lglobal:getClientText("E_TIME_Y_M_D"), time2);
    --    local sTime = sTime1 .. ' - ' .. sTime2;
    --    str = str .. ' ';
    --    local richText = RichText:create();
    --    richText:ignoreContentAdaptWithSize(false);
    --    richText:setSize(CCSizeMake(485, 72));
    --    local re1 = RichElementText:create(1, ccc3(255, 0, 15), 255, sTime, "Helvetica", 20);
    --    local re2 = RichElementText:create(1, ccc3(255, 255, 255), 255, str, "Helvetica", 20);

    --    local pPane = self.pUILayer:getWidgetByName('Panel_2');
    --    richText:pushBackElement(re1);
    --    richText:pushBackElement(re2);
    --    richText:setAnchorPoint(CCPoint(0, 1));
    --    richText:setPosition(CCPoint(75, 136));
    --    pPane:addChild(clscast(richText, 'CCNode'));


end

function LLayerConvert:lGetStartTiemAndEndTime(group)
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


function LLayerConvert:lSendTask(msg)
    if (msg == "") then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_INPUT_FAIL"));
        if (self.pBtn ~= nil) then
            self.pBtn:setTouchEnabled(true);
            self.pBtn:setBright(true);
        end
        return;
    end

    if (self.msg == msg) then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_DEIHUANG_FAIL_B"));
        if (self.pBtn ~= nil) then
            self.pBtn:setTouchEnabled(true);
            self.pBtn:setBright(true);
        end
        return;
    end

    local sdkMode = g_lglobal.tSDKConfig.SDK_MODE;
    if (sdkMode == "VN_NOT") then
        -- 调用越南SDKGiftCode接口
        g_lglobal:lOnSdkGiftCode(msg);

    else
        local pData = LNetSendExchangeCode.new();
        pData.msg = msg;
        self.msg = msg;
        lSend(pData, self, true);
    end


end

function LLayerConvert:lShowDraw(buf)
    local pData = LLayerSignInDraw.new();
    pData:lDrawOKShow(self.pParent, 0, false, buf.tCount, buf.tShopId)
end

function LLayerConvert:lOnExit()

end

function LLayerConvert:lOnNetRecv(buf)
    if buf.iMainType == MAIN_EXCHANGECODE then
        if buf.iSubType == EXCHANGECODE_SendExchangeCodeOk then
            if (buf.iStatus == 1) then
                self:lShowDraw(buf);
            elseif (buf.iStatus == 2) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_DEIHUANG_FAIL_B"));
            else
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_DEIHUANG_FAIL_B"));
            end
            if (self.pBtn ~= nil) then
                self.pBtn:setTouchEnabled(true);
                self.pBtn:setBright(true);
            end
        end
    end

end

-- endregion
