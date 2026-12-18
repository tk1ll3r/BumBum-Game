-- region LSceneAreaCode.lua
-- Author : mw
-- Date   : 2016/2/24
-- 天梯战阶升级
LSceneAreaCode = class("LSceneAreaCode", function()
    return DNDScene:create();
end )

local m = LSceneAreaCode;
m.pLayout = nil;
m.pUILayer = nil;
m.pTemplaImag = nil;
m.selectItme = nil;
m.pBtnFlg = nil;

function LSceneAreaCode:lInit(node)
    self.pBtnFlg = node;
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_pvp_22tianti6_country.json");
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
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    return false;
end


function LSceneAreaCode:lOnEnter()
    self.strCode = "";
    if self.strCode == "" then
        local sArea = g_lglobal:lGetLoaclAreaCode();
        local isHave = g_lglobal.lGetAreaIsExist(sArea);
        if isHave == false then
            sArea = 'DEF';
        end
        self.strCode = sArea;
    end

    self.selectItme = nil;
    self:lInitBtn();
    self:linitList();
end

function LSceneAreaCode:lInitBtn()
    local pClose = _.getButtonByName(self.pLayout, 'btnClose');
    local pOk = _.getButtonByName(self.pLayout, 'btnChuangjian');

    pClose:setTouchEnabled(true);
    pOk:setTouchEnabled(true);

    pClose:addTouchEventListener(self:lOnCloseBtnTouch());
    pOk:addTouchEventListener(self:lOnOkBtnTouch());

end

function LSceneAreaCode:lOnNetRecv(buf)

end


function LSceneAreaCode:linitList()
    self.pTemplaImag = _.getImageViewByName(self.pLayout, 'imgCountry');
    local listView = _.getListViewByName(self.pLayout, 'ListView_logo');
    listView:removeAllNodes();
    local index = 0;
    local n = 0;
    for k, v in pairs(g_lglobal.tAreaCode) do
        local item = self:lCreateItem(v);
        item:setTag(v.id);
        listView:pushBackCustomItem(item);
        n = n + 1;
        if self.strCode == v.country then
            index = n;
        end
    end
    listView:refreshView();
    if index > 3 and n > 6 then
        local per = index / n * 100;
        per = math.floor(per);
        clscast(listView, 'ListView'):scrollToPercentVertical(per, 0.2, false);
    end
    listView:refreshView();
    self.pTemplaImag:setVisible(false);
end

function LSceneAreaCode:lCreateItem(tData)
    local item = self.pTemplaImag:clone();
    local icon = _.getImageViewByName(item, 'imgGHlogo');
    local name = _.getLabelByName(item, 'Label_country');
    local selectItme = _.getImageViewByName(item, 'imgGou');

    icon:loadTexture(UI_PATH_FLAG .. tData.country .. '.png');
    name:setText(tData.name)

    if self.strCode == tData.country then
        selectItme:setVisible(true);
        self.selectItme = selectItme;
    else
        selectItme:setVisible(false);
    end

    item:addTouchEventListener(self:lOnItemBtnTouch());
    item:setTouchEnabled(true);
    return item;
end

-- 关闭按钮回调
function LSceneAreaCode:lOnCloseBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local strCode = CCUserDefault:sharedUserDefault():getStringForKey('DEF_AREA_CODE');
            if strCode == nil or strCode == '' then
                CCUserDefault:sharedUserDefault():setStringForKey('DEF_AREA_CODE', g_lglobal:lGetLoaclAreaCode());
            end
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
        end
    end
end

function LSceneAreaCode:lOnOkBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then

            local pNet = LNetArea.new();
            pNet.sArea = self.strCode;
            lSend(pNet, self, false);

            CCUserDefault:sharedUserDefault():setStringForKey('DEF_AREA_CODE', self.strCode);

            local pIconFlag = _.getImageViewByName(self.pBtnFlg, 'imgFlag');
            pIconFlag:loadTexture(UI_PATH_FLAG .. g_lglobal:lGetLoaclAreaCode() .. '.png');

            clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
        end
    end
end

function LSceneAreaCode:lOnItemBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self.selectItme:setVisible(false);
            self.selectItme = _.getImageViewByName(pSender, 'imgGou');
            self.selectItme:setVisible(true);
            self.strCode = self:lGetAreaCodeById(pSender:getTag());

        end
    end
end

function LSceneAreaCode:lGetAreaCodeById(id)
    for k, v in pairs(g_lglobal.tAreaCode) do
        if v.id == id then
            return v.country;
        end
    end
    return "DEF"
end
-- endregion
