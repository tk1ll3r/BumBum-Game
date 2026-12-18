--region LDNDLayerCoinPool.lua
--Author : 控制台输出
--Date   : 2015/4/28
LDNDLayerCoinPool = class('LDNDLayerCoinPool', function()
    return DNDScene:create(999)
end )

local m = LDNDLayerCoinPool;

m.lpUILayer = nil;


function LDNDLayerCoinPool:lInit()
    if self.pUILayer ~= nil then
        clscast(self, "CCNode"):removeFromParentAndCleanup(true);
        return;
    end

    self.tMsgUuid = {};
    local lpUILayer = TouchGroup:create();
    self.lpUILayer = lpUILayer;
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. 'UI_GongHuiZhan_11help2.json')
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else 
        return false
    end

    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)

    self.lpUILayer = lpUILayer

     ----------------按钮回调------------------
    -- 返回按钮
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end
 

     --------------UI初始化--------------
    -- 关闭按钮
    local btnBack = clscast(self.lpUILayer:getWidgetByName("btnClose"), 'Button');
    btnBack:addTouchEventListener(onBtnClose);


--    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)

    return false
end

function LDNDLayerCoinPool:lOnExit()

--    clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
end

function LDNDLayerCoinPool:lOnEnter()

    self:lInit();

end

function LDNDLayerCoinPool:lOnNetRecv(buf)

end

----------------------------UI回调--------------------------------

--endregion
