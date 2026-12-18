-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/10/28
-- 此文件由[BabeLua]插件自动生成

LSceneHeroDress = class("LSceneHeroDress", function()
    return clscast(clscast(DNDSceneHeroDress:scene(g_lglobal.SCENEID_HERODRESS), "CCNode"):getChildByTag(g_lglobal.SCENEID_HERODRESS), "DNDSceneHeroDress");
end );


function LSceneHeroDress:lInit()

end

function LSceneHeroDress:lOnEnter()

end

function LSceneHeroDress:lOnExit()

end

-- 添加强化层
function LSceneHeroDress:lAddStrengthenLayer()
    local pUILayer = self:getUITouchLayer();
    local pPanLen = pUILayer:getWidgetByName("panel_subWrap");
    pPanLen = clscast(pPanLen, 'Layout');
    local node = LLayerHeroStrengthen.new();
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(clscast(node, 'CCNode'));
end

function LSceneHeroDress:lShowPertendInfo( dressId )
    if(dressId ~= nil) then
        local pretendInfoLayer = LDNDScenePretendInfo.new();
        pretendInfoLayer:lSetPertendId(dressId);
        clscast(self, 'CCNode'):addChild(clscast(pretendInfoLayer, 'CCNode'), 999);
    end
end

function LSceneHeroDress:lShowPertendWarInfo( dressId )
    if(dressId ~= nil) then
        local adamWarLayer = LDNDSceneAdamWar.new();
--        adamWarLayer.pUILayer = nil;
        adamWarLayer:lSetPertendId(dressId);
        clscast(self, 'CCNode'):addChild(clscast(adamWarLayer, 'CCNode'), 999);
    end
end

LSceneList[g_lglobal.SCENEID_HERODRESS] = LSceneHeroDress;

-- endregion
