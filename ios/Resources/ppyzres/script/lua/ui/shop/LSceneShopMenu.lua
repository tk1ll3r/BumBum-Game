-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/10
-- 此文件由[BabeLua]插件自动生成
LSceneShopMenu = class("LSceneShopMenu", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_SHOPMENU), "CCNode"):getChildByTag(g_lglobal.SCENEID_SHOPMENU), "DNDScene");
end );

local m = LSceneShopMenu;
m.pUILayer = nil;

function LSceneShopMenu:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_shangdian_zong.json");
    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    return true;
end

function LSceneShopMenu:lOnEnter()

    self:lAnima();
    self:lAddMoney();

    local playerLevle = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();
    local guildId = g_lglobal:getAccount():getPlayer():getCommunityId();

    local onBtnGoto = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end

        local SceneId = pSend:getTag();

        if (SceneId == g_lglobal.SCENEID_MALL) then
            if (playerLevle < g_lglobal.tConfig.limitShopLevel) then
                local str = string.format(g_lglobal:getClientText("E_SHOP_NEED_LEVEL"), g_lglobal.tConfig.limitShopLevel)
                DNDUiHelper:showMessage(str)
                return;
            end
        elseif (SceneId == g_lglobal.SCENEID_SPRITEMALL) then

            if (g_lglobal:isGotoSpriteShop() == false) then return; end

        elseif (SceneId == g_lglobal.SCENEID_PVPMALL) then
            if (playerLevle < g_lglobal.tConfig.limitPvpLevel_oneVSone) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_SHOP_NOT1"))
                return;
            end
        elseif (SceneId == g_lglobal.SCENEID_GUILDMALL) then
            if (guildId <= 0) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_SHOP_NOT3"))
                return;
            end
        else
            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil);
            return;
        end

        local pGotoParams = DNDGotoSceneParams:create();
        if SceneId == g_lglobal.SCENEID_PVPMALL then
            SceneId = g_lglobal.tSceneId.SCENEID_LUA_SHOPNEW;
            pGotoParams:setTaskId(2);
        elseif SceneId == g_lglobal.SCENEID_SPRITEMALL then
            SceneId = g_lglobal.tSceneId.SCENEID_LUA_SHOPNEW;
        elseif g_lglobal.SCENEID_GUILDMALL == SceneId then
            SceneId = g_lglobal.tSceneId.SCENEID_LUA_GOUILD;
        end
        pGotoParams:setBackSceneId(g_lglobal.SCENEID_SHOPMENU);
        g_lglobal:lGotoScene(SceneId, pGotoParams);
    end

    -- 普通商店
    local pBtnShop = self.pUILayer:getWidgetByName('btnShangdian01');
    pBtnShop:setTouchEnabled(true);
    pBtnShop:setTag(g_lglobal.SCENEID_MALL);
    pBtnShop:addTouchEventListener(onBtnGoto);

    -- 地精商店
    local pBtnSpriteShop = self.pUILayer:getWidgetByName('btnShangdian02');
    pBtnSpriteShop:setTouchEnabled(true);
    pBtnSpriteShop:setTag(g_lglobal.SCENEID_SPRITEMALL);
    pBtnSpriteShop:addTouchEventListener(onBtnGoto);

    -- 竞技场商店
    local pBtnPvpShop = self.pUILayer:getWidgetByName('btnShangdian03');
    pBtnPvpShop:setTouchEnabled(true);
    pBtnPvpShop:setTag(g_lglobal.SCENEID_PVPMALL);
    pBtnPvpShop:addTouchEventListener(onBtnGoto);

    -- 公会商店
    local pBtnGuildShop = self.pUILayer:getWidgetByName('btnShangdian04');
    pBtnGuildShop:setTouchEnabled(true);
    pBtnGuildShop:setTag(g_lglobal.SCENEID_GUILDMALL);
    pBtnGuildShop:addTouchEventListener(onBtnGoto);

    -- 退出
    local pBtnCloseShop = self.pUILayer:getWidgetByName('btnBack');
    pBtnCloseShop:setTouchEnabled(true);
    pBtnCloseShop:setTag(-1);
    pBtnCloseShop:addTouchEventListener(onBtnGoto);
end

-- 添加货币栏
function LSceneShopMenu:lAddMoney()
    local pMoney = self.pUILayer:getWidgetByName('panelPlayerMoney');
    if (pMoney ~= nil) then
        local node = DNDPlayerMoney:create();
        pMoney:addNode(clscast(node, 'CCNode'));
    end
end

function LSceneShopMenu:lAnima()
    -- 动画---
    local pPanlen = self.pUILayer:getWidgetByName('Panel_di');
    local ainmation = DNDAnimation:create(clscast(pPanlen, 'CCNode'));
    ainmation:easebackout();
end

function LSceneShopMenu:lOnNetRecv(buf)

end

function LSceneShopMenu:lOnExit()

end
-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_SHOPMENU] = LSceneShopMenu;
-- endregion
