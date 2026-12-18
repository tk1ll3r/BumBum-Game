-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/1
-- 此文件由[BabeLua]插件自动生成


-- 公告

LLayerNotice = class("LLayerNotice", function()
    return DNDScene:create();
end );

m = LLayerNotice;
m.iActivityType = 0;
m.pUILayer = nil;
m.pList = nil;

function LLayerNotice:lOnEnter()
    if (self.pUILayer ~= nil) then
        self:lAddEffect();
        return;
    end;
    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Huodong_Yuchong.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    local btn = self.pUILayer:getWidgetByName('btnChongzhi');
    if btn then
        btn:addTouchEventListener(self:lOnBtn());
        btn:setVisible(true);
        btn:setTouchEnabled(true);
    end
    self:lAddEffect();
end

function LLayerNotice:lOnBtn()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        g_lglobal:lGotoScene(g_lglobal.SCENEID_RECHARGE, nil);
    end
end

function LLayerNotice:lAddEffect()
    local pIcon = self.pUILayer:getWidgetByName('imgYueka');
    if (pIcon) then
        pIcon = clscast(pIcon, 'ImageView');
        local effect = DNDUiHelper:createCCBEffect('ui_hd_nuzhu.ccbi');
        pIcon:removeAllNodes();
        clscast(effect, 'CCNode'):setScale(0.6);
        pIcon:addNode(clscast(effect, 'CCNode'));
    end
end

function LLayerNotice:lOnExit()

end

function LLayerNotice:lOnNetRecv(buf)

end

-- endregion
