-- region LDNDLayerDress.lua
-- Author : WM
-- Date   : 2015/1/24
-- 时装
LSceneFridenFrame = class("DNDSceneFriendFrame", function()
    return clscast(clscast(DNDSceneFriendFrame:scene(g_lglobal.SCENEID_FRIENDFRAME), "CCNode"):getChildByTag(g_lglobal.SCENEID_FRIENDFRAME), "DNDSceneFriendFrame");
end );
-- 初始化函数
function LSceneFridenFrame:lInit()
    local pDNDAccount = g_lglobal:getAccount();
    local iPlayerId = pDNDAccount:getPlayer():getPlayerId();
    local keyTime = 'FRIEND' .. iPlayerId;
    local iFriendRefTime = DNDUiHelper:getIntegerForKey(keyTime);
    local pData = LLoginDispose.new();
    local refTime = pData:lCountRefTimes();
    if (refTime > iFriendRefTime) then
        pDNDAccount:updateFriendAllStarGift();
        DNDUiHelper:setIntegerForKey(keyTime, refTime);
    end
end

function LSceneFridenFrame:lOnNetRecv(buf)
end

function LSceneFridenFrame:lOnExit()
end 

function LSceneFridenFrame:lOnEnter()

end

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_FRIENDFRAME] = LSceneFridenFrame;
-- endregion
