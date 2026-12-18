-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/1
-- 此文件由[BabeLua]插件自动生成


--  双倍活动
LDoubleCz = class("LDoubleCz", function()
    return DNDScene:create();
end );

m = LDoubleCz;

m.pUILayer = nil;
m.iGroup = 0;
m.pLayout = nil;

function LDoubleCz:lOnEnter()
    if (self.pUILayer ~= nil) then
        return;
    end;
    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_huodong_Zuanshidouble.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
        self.pLayout = pLayout;
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------

    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    local btn = self.pUILayer:getWidgetByName('btnChongzhi_0');
    if btn then
        btn:addTouchEventListener(self:lOnBtn());
        btn:setVisible(true);
        btn:setTouchEnabled(true);
    end

    local label = _.getLabelByName(self.pLayout, 'ykDec');
    local str = "";
    for k, v in pairs(g_lglobal.tViewActivity) do
        if (v.group == self.iGroup) then
            str = v.content;
            break;
        end
    end

    local params = { };
    params.fontSize = 16;
    params.fontColor = ccc3(255, 219, 131);
    params.text = str;
    params.dimensions = CCSize(405, 150);
    local panlen = RichLabel:create(params);
    label:addChild(panlen);

    -- 时间
    local pTime = _.getLabelByName(self.pLayout, 'Label_2');
    pTime:setVisible(true);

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
    pTime:setText(str2);
end


function LDoubleCz:lOnBtn()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        g_lglobal:lGotoScene(g_lglobal.SCENEID_RECHARGE, nil);
    end
end

function LDoubleCz:lOnExit()

end

function LDoubleCz:lOnNetRecv(buf)

end

-- endregion
