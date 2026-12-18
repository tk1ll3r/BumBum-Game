-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/10/13
-- 此文件由[BabeLua]插件自动生成
LLayerGotoPvp = class("LLayerGotoPvp", function()
    return DNDScene:create(999);
end );

local m = LLayerGotoPvp;
m.pUILayer = nil;

function LLayerGotoPvp:lOnEnter()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_pvp_13moshi.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end
    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    local playerLevel = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();

    local pTT = _.getButtonByName(pLayout, 'btnMode_Tianti');
    local pJJ = _.getButtonByName(pLayout, 'btnMode_jingji');

    local onJJ = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        if (playerLevel < g_lglobal.tConfig['limitPvpLevel_oneVSone']) then
            local str = string.format(g_lglobal:getClientText("E_PVP_NEED_LEVEL"), g_lglobal.tConfig['limitPvpLevel_oneVSone']);
            DNDUiHelper:showMessage(str);
            return;
        end
        g_lglobal:lGotoScene(g_lglobal.SCENEID_PVP, nil);

    end

    local onTT = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        if (playerLevel < g_lglobal.tConfig.limitKingPvpLevel) then
            local str = string.format(g_lglobal:getClientText("E_KING_PVP"), g_lglobal.tConfig.limitKingPvpLevel);
            DNDUiHelper:showMessage(str)
            return;
        end
        g_lglobal:lGotoScene(g_lglobal.SCENEID_KINGPVP, nil);
    end

    pTT:addTouchEventListener(onTT);
    pJJ:addTouchEventListener(onJJ);

    local pLockTT = _.getImageViewByName(pTT, 'imgSuo');
    local pLockJJ = _.getImageViewByName(pJJ, 'imgSuo');

    if (playerLevel < g_lglobal.tConfig['limitPvpLevel_oneVSone']) then
        pLockJJ:setVisible(true);
    else
        pLockJJ:setVisible(false);
    end

    if (playerLevel < g_lglobal.tConfig.limitKingPvpLevel) then
        pLockTT:setVisible(true);
    else
        pLockTT:setVisible(false);
    end


    local onBack = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end

    local pBack = _.getButtonByName(pLayout, 'btnBack');
    pBack:addTouchEventListener(onBack);

    self:lAnimotion();
end

function LLayerGotoPvp:lAnimotion()
    local item = self.pUILayer:getWidgetByName('img9Wj');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end


function LLayerGotoPvp:lOnExit()

end


-- endregion
