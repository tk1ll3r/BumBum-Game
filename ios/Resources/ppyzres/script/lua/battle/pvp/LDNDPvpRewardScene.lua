-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/4/22
-- 此文件由[BabeLua]插件自动生成

-- 抽奖

LDNDPvpRewardScene = class("LDNDPvpRewardScene", function()
    return DNDPvpRewardScene:create()
end )

function LDNDPvpRewardScene:lOnEnter()
    self.isRun = false;
    self:AddNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetRoulettHeroChipOk);
end

function LDNDPvpRewardScene:lOnNetRecv(buf)
    if buf.iMainType == MAIN_PLAYER then
        g_lglobal:lOnReceiveInviteCallback(buf);
    end
end

function LDNDPvpRewardScene:lOnExit()
    self:removeNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetRoulettHeroChipOk);
end

function LDNDPvpRewardScene:lErroDisepe()
    if self.isRun == true then return; end
    self.isRun = true;

    local that = self;
    local run = function()
        local pData = LNetBossmapRoomQuitRoom.new();
        lSend(pData, that, true);
        if (that.chapterType == DEF_CHAPTER_TYPE_CHRISTMAS) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil);
        else
            g_lglobal:lGotoScene(g_lglobal.SCENEID_COPY, nil);
        end
    end

    local pDelayTime = CCDelayTime:create(4);
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end

function LDNDPvpRewardScene:lOnGoBackClick()

    local mapInfo = g_lglobal:getBattleGlobal():getCurrMapInfo()
    if mapInfo then
        if mapInfo.type == DEF_MAP_TYPE_BOSSMAP then
            local roomId = 0;
            for k, v in pairs(g_lglobal.tFbArea) do
                roomId = v.iRoomId;
                break;
            end

            if roomId <= 0 then
                return g_lglobal.tConstant.NOT_IMPL
            end

            local info = g_lglobal:getMapInfoById(mapInfo.id);
            if info then
                self.chapterType = info.chapterType;
            end
            self:lErroDisepe();

            local pData = LNetBooseToRoom.new();
            pData.iRoom = roomId;
            lSend(pData, self, false);
            return true;
        end
    end
    return g_lglobal.tConstant.NOT_IMPL
end
-- endregion
