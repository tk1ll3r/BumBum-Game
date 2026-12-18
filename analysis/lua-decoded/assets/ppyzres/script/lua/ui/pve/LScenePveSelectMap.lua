-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LScenePveSelectMap = class('LScenePveSelectMap', function()
    return clscast(clscast(DNDScenePVESelectMap:scene(g_lglobal.SCENEID_PVE), "CCNode"):getChildByTag(g_lglobal.SCENEID_PVE), "DNDScenePVESelectMap");
end )

local m = LScenePveSelectMap;

m.tMsgUuid = { };

-- 初始化函数
function LScenePveSelectMap:lInit()
    cclog("Init LScenePveSelectMap");
end



function LScenePveSelectMap:lOnNetRecv(buf)

end


function LScenePveSelectMap:lOnEnter()
    self.tMsgUuid = { };


    local that = self;

    local getRewardCallback = function()
        that:lGetRewardCallback();
    end


    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_PVEMAPGETREWARD, getRewardCallback));



end

function LScenePveSelectMap:lOnExit()
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    self.tMsgUuid = { };
end 

function LScenePveSelectMap:lGetRewardCallback()
    local curRewardData = self:getCurRewardData();

    local pData = LLayerSignInDraw.new();
    pData:lDrawOKShow(self, 0, false, {curRewardData.goodsNum}, {curRewardData.id});

end

LSceneList[g_lglobal.SCENEID_PVE] = LScenePveSelectMap;


-- endregion
