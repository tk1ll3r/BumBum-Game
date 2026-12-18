-- region LDNDGuildBattleLoading.lua
-- Author : sheng
-- Date   : 2016/2/24
-- 进入战斗时的Loading界面

LDNDGuildBattleLoading = class("LDNDGuildBattleLoading", function()
    return DNDGuildBattleLoading:create()
end )

local m = LDNDGuildBattleLoading
m.pLayout = nil

function LDNDGuildBattleLoading:lOnEnter()
    self:AddNetEventListener(MAIN_ROOM, ROOM_QuitRoomOK)    
end

function LDNDGuildBattleLoading:lOnExit()
    self:removeNetEventListener(MAIN_ROOM, ROOM_QuitRoomOK);
end

function LDNDGuildBattleLoading:lOnNetRecv(buf)
    if buf.iMainType == MAIN_ROOM then
        if buf.iSubType == ROOM_QuitRoomOK then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_KINGPVP, nil);
        end
    end
end

function LDNDGuildBattleLoading:lGoBack()
    local pData = LNetRoomQuitRoom.new()
    pData.iRoomId = 0;
    pData.iOldSeat = 0;
    lSend(pData, self, false);
end
-- endregion
