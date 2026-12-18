--region LDNDPVPGameScene.lua
--Author : sheng
--Date   : 2015/12/17

LDNDPVPGameScene = class("LDNDPVPGameScene", function()
    return clscast(DNDPVPGameScene:scene(), "DNDPVPGameScene");
end );

local m = LDNDPVPGameScene;


function LDNDPVPGameScene:lInitHudLayer()
    collectgarbage("collect");
    local pBattleGlobal = g_lglobal:lGetBattleGlobal();
	local pvpScene = clscast(self, 'DNDPVPGameScene')
    local selfNode = clscast(self, 'CCNode')
	
	pBattleGlobal:lStartBattle();
	
    pBattleGlobal:lGetGameLayer():setGravityFly(b2Vec2(0, g_lglobal:lGetConfig("gravityFly")))

    local pScale = LDNDNotScaleLayer.new()
    local pscaleNode = clscast(pScale, 'CCNode')
    self:setNotScaleLayer(pScale)
    pScale:setGameScene(pvpScene)
    pscaleNode:setContentSize(clscast(self:getGameLayer(), 'CCNode'):getContentSize())
    pscaleNode:setAnchorPoint(ccp(0.5, 0.5))
    selfNode:addChild(pScale, 9)

    CC_SAFE_RELEASE(self:getHudLayer());
    local hud = LDNDHud.new();
    self:setHudLayer(hud);
    hud:setGameScene(pvpScene);
    hud:setGameFrontLayer(pBattleGlobal:lGetGameLayer());
    selfNode:addChild(hud, 10);

    if CC_TARGET_PLATFORM == CC_PLATFORM_WIN32 then
        if (g_lglobal.tConstant.ISRESETBTN == true) then
            local nextScene = CCDirector:sharedDirector():getNextScene();
            lResetBtn(hud);
        end
    end
end

LSceneList[g_lglobal.SCENEID_PVPGAMESCENE] = LDNDPVPGameScene;

-- endregion