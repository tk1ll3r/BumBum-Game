--region LDNDLayerDress.lua
--Author : WM
--Date   : 2015/1/24
--时装
LDNDLayerDress = class("LDNDLayerDress", function() 
    return DNDLayerDress:create()
end);

--初始化函数
function LDNDLayerDress:lInit() 
    self:AddNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetPlayerPretendListOk);
end

function LDNDLayerDress:lOnNetRecv(buf)
end

function LDNDLayerDress:lOnExit()
end 

function LDNDLayerDress:lOnEnter()
end

--绑定c++对象
--LSceneList[g_lglobal.SCENEID_MAIL] = LDNDLayerDress;
--endregion
