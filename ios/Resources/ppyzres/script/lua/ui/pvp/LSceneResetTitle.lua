-- region LSceneResetTitle.lua
-- Author : mw
-- Date   : 2016/2/24
-- 天梯战阶升级
LSceneResetTitle = class("LSceneResetTitle", function()
    return DNDScene:create();
end )

local m = LSceneResetTitle;
m.pLayout = nil;
m.iIntegral = 0;
m.iCqIntegral = 0;
m.pUILayer = nil;

function LSceneResetTitle:lInit(iIntegral, iCqIntegral)
    self.iIntegral = iIntegral;
    self.iCqIntegral = iCqIntegral;
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_pvp_17newseason.json");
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

function LSceneResetTitle:lOnEnter()
    self:lAnimotion();

    -- button
    local pBtn = _.getButtonByName(self.pLayout, 'btnQueding');
    pBtn:setTouchEnabled(true);
    pBtn:addTouchEventListener(self:lOnCloseBtnTouch());

    local pBtnClose = _.getButtonByName(self.pLayout, 'btnClose');
    pBtnClose:setTouchEnabled(true);
    pBtnClose:addTouchEventListener(self:lOnCloseBtnTouch());

    -- level
    local modeLevel = g_lglobal.lGetKingPhasesLevel(self.iIntegral);
    local pLevel = _.getLabelAtlasByName(self.pLayout, 'nlbZZlevel');
    local level = modeLevel % 3;
    level =(level == 0) and 3 or level;
    pLevel:setStringValue(level);

    -- icon
    local icon = _.getImageViewByName(self.pLayout, 'imgPVPcup_icon');
    icon:setOpacity(0);
    local effInfo = g_lglobal.lGetKingPvpDataByLevel(modeLevel);
    if effInfo then
        local effect = DNDUiHelper:createCCBEffect(effInfo.eff_normal);
        clscast(effect, 'CCNode'):setScale(0.5);
        icon:removeAllNodes();
        icon:addNode(clscast(effect, 'CCNode'));
    end

    -- integral
    local label = _.getLabelByName(self.pLayout, 'txtPVPcup_jifen');
    local str = string.format(label:getStringValue(), self.iIntegral);
    label:setText(str);

    local imgCQ = _.getImageViewByName(self.pLayout, 'imgCQ');
    if self.iCqIntegral <= 0 then
        imgCQ:setVisible(false);
    else
        imgCQ:setVisible(true);
    end
    local cqDot = _.getLabelAtlasByName(imgCQ, 'nlbmyscore');
    cqDot:setStringValue(self.iCqIntegral);
end

function LSceneResetTitle:lAnimotion()
    local item = self.pUILayer:getWidgetByName('img9_0');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

function LSceneResetTitle:lOnNetRecv(buf)
end

-- 关闭按钮回调
function LSceneResetTitle:lOnCloseBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
        end
    end
end

-- endregion
