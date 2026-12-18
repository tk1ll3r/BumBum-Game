-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/27
-- 此文件由[BabeLua]插件自动生成

LLayerTitleRecharge = class("LLayerTitleRecharge", function()
    return DNDScene:create(999)
end )

m = LLayerTitleRecharge;
m.pUILayer = nil;

function LLayerTitleRecharge:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_tishilan_chongzhi.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    return false;
end

function LLayerTitleRecharge:lAnimotion()
    local item = self.pUILayer:getWidgetByName('img9tishi');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

function LLayerTitleRecharge:lOnEnter()

    -- 动画
    self:lAnimotion();

    local params = g_lglobal:getGotoSceneParams();
    if (params == nil) then
        return;
    end
    local taskId = params.taskId;

    if (taskId == 1) then clscast(self, 'CCNode'):setZOrder(1000); end


    local onClose = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end

    local onGotoScene = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setTaskId(taskId);
        g_lglobal:lGotoScene(g_lglobal.SCENEID_RECHARGE, pGotoParams);
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end

    local pBtnClose = self.pUILayer:getWidgetByName('btnClose');
    local pGotoBtn = self.pUILayer:getWidgetByName('btnChongzhi');

    pBtnClose:addTouchEventListener(onClose);
    pBtnClose:setTouchEnabled(true);

    pGotoBtn:addTouchEventListener(onGotoScene);
    pGotoBtn:setTouchEnabled(true);

end

function LLayerTitleRecharge:lOnExit()

end

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_GOTORECHARGE] = LLayerTitleRecharge;