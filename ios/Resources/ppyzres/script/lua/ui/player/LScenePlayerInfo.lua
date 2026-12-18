-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/29
-- 此文件由[BabeLua]插件自动生成
----如果要加方法的话 记得改名 加DND
LScenePlayerInfo = class('LScenePlayerInfo', function()
    return clscast(clscast(DNDScenePlayerPanel:scene(g_lglobal.SCENEID_PLAYERINFO), "CCNode"):getChildByTag(g_g_lglobal.SCENEID_PLAYERINFO), "DNDScenePlayerPanel");
end )

local m = LScenePlayerInfo;
m.pPlayerInfo = nil; 

-- 初始化函数
function LScenePlayerInfo:lInit()
    --    local pDNDAccount = g_lglobal:getAccount();
    --    local bagInfo = pDNDAccount:getBagBaseInfo();
    --    if (pDNDAccount:getIsAllBagData() == false) then return; end

    --    local len = bagInfo.vItemId:size();
    --    local ilen = bagInfo.vItemId:size();
    --    for i = 0, ilen - 1 do
    --        if (bagInfo.vLastNum[i] <= 0) then
    --            len = len - 1;
    --        end
    --    end
    --    local pData = lNetPlayerCheckPlayerItem.new();
    --    pData.iItemNum = len;
    --    lSend(pData, self, true);
    self.pPlayerInfo = nil;

end

function LScenePlayerInfo:lOnNetRecv(buf)

end

-- 检测是否有翅膀红点
function LScenePlayerInfo:lCheckHasWingRedDot()
    local hasRedDot = false;
    if table.length(g_lglobal.sNewWingRedDotStr) > 0 then
        hasRedDot = true;
    end

    return hasRedDot;
end

-- 判断对应id的翅膀是否显示红点
function LScenePlayerInfo:lCheckWingRedDotByItemId(itemId)
    local hasRedDot = false;
    for i = 1, #(g_lglobal.sNewWingRedDotStr) do
        if g_lglobal.sNewWingRedDotStr[i] == itemId then
            hasRedDot = true;
        end
    end
    return hasRedDot;
end

-- 移除对应id的翅膀红点提示
function LScenePlayerInfo:lRemoveWingRedDotByItemId(itemId)
    for i = #(g_lglobal.sNewWingRedDotStr), 1, -1 do
        if g_lglobal.sNewWingRedDotStr[i] == itemId then
            table.remove(g_lglobal.sNewWingRedDotStr, i)
        end
    end
end
-- 创建角色装备子面板
function LScenePlayerInfo:lCreateSubPanel(parent)
    local pLayer = LDNDLayerMyInfo.new();
    pLayer.pParent = parent;
    pLayer.isLoad = false;
    self.pPlayerInfo = pLayer;
    return pLayer;
end

function LScenePlayerInfo:lRefSubPanel()
    if self.pPlayerInfo then
        self.pPlayerInfo:lRefModeAndWing();
    end
end

LSceneList[g_lglobal.SCENEID_PLAYERINFO] = LScenePlayerInfo;


-- endregion
