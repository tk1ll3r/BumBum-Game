-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LSceneSelectBossmap = class('LSceneSelectBossmap', function()
    return clscast(clscast(LSceneSelectBossmap:scene(g_lglobal.SCENEID_COPY), "CCNode"):getChildByTag(g_lglobal.SCENEID_COPY), "DNDSceneSelectBossmap");
end )

-- 初始化函数
function LSceneSelectBossmap:lInit()
    self:AddNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_SendBossmapItems);
end

function LSceneSelectBossmap:lOnNetRecv(buf)

    if (buf.iMainType == MAIN_BOSSMAPROOM) then
        if (buf.iSubType == BOSSMAPROOM_SendBossmapItems) then
            -- 更新红点状态
            self:lSetRedDot(buf);
        end
    end
end


function LSceneSelectBossmap:lOnEnter()

end

function LSceneSelectBossmap:lSetRedDot(buf)
    local times = 0;
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local lev = player:getPlayerCurLevel();

    g_lglobal.iMiJingTimes = buf.tFreeTimes[1];
end

function LSceneSelectBossmap:lOnExit()
    self:removeNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_SendBossmapItems);
end 

LSceneList[g_lglobal.SCENEID_COPY] = LSceneSelectBossmap;


-- endregion
