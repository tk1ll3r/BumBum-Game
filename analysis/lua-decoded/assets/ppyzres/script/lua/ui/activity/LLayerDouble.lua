-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/1
-- 此文件由[BabeLua]插件自动生成


--  双倍活动
LLayerDouble = class("LLayerDouble", function()
    return DNDScene:create();
end );

m = LLayerDouble;

m.pUILayer = nil;
m.iGroup = 0;
m.pLayout = nil;

function LLayerDouble:lOnEnter()
    if (self.pUILayer ~= nil) then
        self:lAddEffect();
        return;
    end;
    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_huodong_Guankadouble.json");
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

    local tData = { };
    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == self.iGroup) and(data.showLevel ~= 99) then
                if self:lGetTaksIsHave(data.id) then
                    table.insert(tData, data);
                end
            end
        end
    end
    btn:setTag(tData[1].gotoScene);

    local t = string.split(tData[1].taskName, '#');
    local name = t[1];
    local content = t[2];

    local pTitle = _.getLabelBMFontByName(self.pLayout, 'BitmapLabel_17');
    local pContent = _.getLabelByName(self.pLayout, 'ykDec');
    pTitle:setText(name);
    pContent:setText(content);

    local time1, time2 = self:lGetStartTiemAndEndTime(self.iGroup);
    local sTime1 = os.date(g_lglobal:getClientText("E_TIME_Y_M_D"), time1);
    local sTime2 = os.date(g_lglobal:getClientText("E_TIME_Y_M_D"), time2);
    local sTime = sTime1 .. ' - ' .. sTime2;

    local pTime = _.getLabelByName(self.pLayout, 'Label_2');
    pTime:setText(sTime);

    self:lAddEffect();
end

function LLayerDouble:lGetStartTiemAndEndTime(group)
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
-- 获取任务状态
function LLayerDouble:lGetTaksIsHave(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            return true
        end
    end
    return false;
end

function LLayerDouble:lAddEffect()
    local node = _.getImageViewByName(self.pLayout, 'Image_1');
    node:removeAllNodes();
    node:setOpacity(0);
    local gtxEffect = DNDUiHelper:createCCBEffect("UI_hd_nuzhu.ccbi");
    clscast(gtxEffect, 'CCNode'):setScale(1);
    clscast(gtxEffect, 'DNDSprite'):setRotationY(180);
    node:addNode(clscast(gtxEffect, 'CCNode'));
end

function LLayerDouble:lOnBtn()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        g_lglobal:lGotoScene(pSend:getTag(), nil);
    end
end

function LLayerDouble:lOnExit()

end

function LLayerDouble:lOnNetRecv(buf)

end

-- endregion
