-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/7
-- 此文件由[BabeLua]插件自动生成
LLayerGuildEvent = class("LLayerGuildEvent", function()
    -------------------------------   公会捐献 -----------------------------------
    return DNDScene:create(999);
end );

local m = LLayerGuildEvent;
m.pUILayer = nil;
m.pListView = nil;
m.pItemClone = nil;
m.bIsLoad = false;
m.tData = { };
m.iToTalPage = 1;
m.iNowPage = 0;

function LLayerGuildEvent:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Gonghui_tishi04.json");
    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    -- 动画
    self:lAnimotion();
    return false;
end

function LLayerGuildEvent:lAnimotion()
    local item = self.pUILayer:getWidgetByName('imgTanchuangdi');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

function LLayerGuildEvent:lLoadCloseBtn()
    local pCloseBtn = self.pUILayer:getWidgetByName('btnClose');

    local onCloseBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end

    pCloseBtn:setTouchEnabled(true);
    pCloseBtn:addTouchEventListener(onCloseBtn);
end


function LLayerGuildEvent:lOnEnter()
    self:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildEventList);
    self:lInit();
    self:lLoadCloseBtn();
    self.pListView = self.pUILayer:getWidgetByName('ListView_GHrizhi');
    self.pListView = clscast(self.pListView, 'ListView');
    self.pItemClone = self.pUILayer:getWidgetByName('Panel_Rizhi');

    local scroListView = function(pSend, iType)
        local item = self.pListView:getInnerContainer();
        local iY = clscast(item, 'CCNode'):getPositionY();
        if (iY < -200) or(self.bIsLoad == false) then return; end
        self.bIsLoad = false;
        self:lGetListData();
    end

    self.pListView:addEventListenerScrollView(scroListView);



    self:lGetListData();

end

function LLayerGuildEvent:lOnNetRecv(buf)
    if buf.iMainType == MAIN_GUILD then
        if buf.iSubType == GUILD_GetGuildEventList then
            self:lDisposeData(buf);
        end
    end
end

function LLayerGuildEvent:lOnExit()
    self:removeNetEventListener(MAIN_GUILD, GUILD_GetGuildEventList);
end

function LLayerGuildEvent:lIsHave(id)
    for k, v in pairs(self.tData) do
        if (v == id) then
            return true;
        end
    end

    return false;
end

function LLayerGuildEvent:lDisposeData(buf)

    self.iToTalPage = buf.iTotalPage;

    local tData = { };
    tData.tTxt = { };
    tData.tTime = { };
    for k, v in pairs(buf.tId) do
        if (self:lIsHave(v) == false) then
            local str = self:lDisposeTxt(buf.tType[k], buf.sParam[k]);
            table.insert(tData.tTxt, str);
            table.insert(tData.tTime, buf.tTime[k]);
        end
    end

    if (#tData.tTime == 0) then
        self.bIsLoad = false;
        self:lGetListData();
    else
        self:lRefListView(tData);
    end

end

function LLayerGuildEvent:lDisposeTxt(iType, sParam)

    for k, v in pairs(g_lglobal.tGuildEventInfo) do
        if (v.type == iType) then
            return self:lReplaceStrHold(v.content, sParam);
        end
    end

    return '';

end

function LLayerGuildEvent:lReplaceStrHold(content, spram)
    local td = string.split(content, '%%');
    local t = string.split(spram, ',');
    local len = #t;
    local str = '';

    if (#td ~= len + 1) then
        return '';
    end

    if (len == 1) then
        str = string.format(content, t[1]);
    elseif (len == 2) then
        str = string.format(content, t[1], t[2]);
    elseif (len == 3) then
        str = string.format(content, t[1], t[2], t[3]);
    elseif (len == 4) then
        str = string.format(content, t[1], t[2], t[3], t[4]);
    elseif (len == 5) then
        str = string.format(content, t[1], t[2], t[3], t[4], t[5]);
    end
    return str;

end

function LLayerGuildEvent:lGetListData()
    if (self.iNowPage + 1) > self.iToTalPage then
        return;
    end

    self.iNowPage = self.iNowPage + 1;

    local pData = lNetGetEventList.new();
    pData.iNowPage = self.iNowPage;

    lSend(pData, self, false);
end

function LLayerGuildEvent:lRefListView(buf)

    local n = 0;
    local len = #buf.tTxt;
    for k, v in pairs(buf.tTxt) do
        local run = function()
            local var = { };
            var.sTxt = v;
            var.sTime = buf.tTime[k];
            self.bIsLoad = false;
            local item = self:lCreateItem(var);
            self.pListView:pushBackCustomItem(item);
            if (k == len) then
                self.pListView:refreshView();
                self.bIsLoad = true;
            end
        end

        local pDelayTime = CCDelayTime:create(0.01 * n);
        local pCallFunc = CCCallFunc:create(run);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self.pListView, 'CCNode'):runAction(pSequence);
        n = n + 1;
    end

end

function LLayerGuildEvent:lCreateItem(var)
    local item = self.pItemClone:clone();
    local pTxt = item:getChildByName('Label_Rizhi');
    local pTime = item:getChildByName('Label_Date');
    --    clscast(pTxt, 'Label'):setText(var.sTxt);

    local params = {
        fontName = nil,
        fontSize = 23,
        fontColor = nil,
        dimensions = CCSize(400,40),
        text = var.sTxt;
    }

    local panlen = RichLabel:create(params);
    clscast(item, 'Layout'):addChild(panlen);
    panlen:setPosition(CCPoint(42, 76));

    local str = var.sTime;
    clscast(pTime, 'Label'):setText(str);
    return item;
end



-- endregion
