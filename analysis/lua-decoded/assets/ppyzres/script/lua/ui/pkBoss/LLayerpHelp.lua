-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/21
-- 此文件由[BabeLua]插件自动生成
LLayerpHelp = class("LLayerpHelp", function()
    return DNDScene:create();
end );

local m = LLayerpHelp;
m.pUILayer = nil;

function LLayerpHelp:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Boss_4.json");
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


function LLayerpHelp:lOnEnter()

    local onBack = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end

    local pBtn = self.pUILayer:getWidgetByName('btnClose');
    pBtn:addTouchEventListener(onBack);
    pBtn:setTouchEnabled(true);

    local iType = 0;
    local params = g_lglobal:getGotoSceneParams();
    if (params ~= nil) then
        if (params.paramA > 0) then
            iType = params.paramA;
        else
            iType = 1;
        end
    end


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

        local listView = self.pUILayer:getWidgetByName('content');
        listView = clscast(listView, 'ListView');
        listView:pushBackCustomItem(panlen);
    end


end

function LLayerpHelp:lAnimotion()
    local item = self.pUILayer:getWidgetByName('imgMingdandi');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end


function LLayerpHelp:lOnExit()

end

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_PKBOOSEXPLAIN] = LLayerpHelp;

-- endregion
