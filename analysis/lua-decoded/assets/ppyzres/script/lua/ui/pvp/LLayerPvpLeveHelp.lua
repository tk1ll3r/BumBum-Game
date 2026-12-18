-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/21
-- 此文件由[BabeLua]插件自动生成
LLayerPvpLeveHelp = class("LLayerPvpLeveHelp", function()
    return DNDScene:create();
end );

local m = LLayerPvpLeveHelp;
m.pUILayer = nil;

function LLayerPvpLeveHelp:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_pvp_11help_3.json");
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


function LLayerPvpLeveHelp:lOnEnter()

    local onBack = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end

    local pBtn = self.pUILayer:getWidgetByName('btnClose');
    pBtn:addTouchEventListener(onBack);
    pBtn:setTouchEnabled(true);

    local iType = 5;
    local listView = self.pUILayer:getWidgetByName('content');
    local params = { };
    for k, v in pairs(g_lglobal.tExplain) do
        if v.type == iType then
            params.text = v.text;
            if v.content_size then
                local t = string.split(v.content_size, ',');
                params.dimensions = CCSize(t[1], t[2]);
            end
            break;
        end
    end

    if (params.text) then
        local panlen = RichLabel:create(params);
        listView = clscast(listView, 'ListView');
        listView:pushBackCustomItem(panlen);
    end

    local pItem = self.pUILayer:getWidgetByName('Panel_duanwei');
    listView:pushBackCustomItem(clscast(pItem:clone(),'CCNode'));


end

function LLayerPvpLeveHelp:lAnimotion()
    local item = self.pUILayer:getWidgetByName('img9Wj_0_1');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end


function LLayerPvpLeveHelp:lOnExit()

end

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_PVPEXPLAINLEVEL] = LLayerPvpLeveHelp;

-- endregion
