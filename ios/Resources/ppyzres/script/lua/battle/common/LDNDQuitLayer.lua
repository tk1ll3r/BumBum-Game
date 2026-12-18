--region LDNDQuitLayer.lua
--Author : sheng
--Date   : 2016/3/7
--战斗退出对话框

LDNDQuitLayer = class("LDNDQuitLayer", function()
    return DNDQuitLayer:create()
end)

local m = LDNDQuitLayer

function LDNDQuitLayer:lOnQuit(pSender)
    local pMapInfo = g_lglobal:getBattleGlobal():lGetRealMapInfo()

    if nil ~= pMapInfo then
        -- 试练模式退出时回到试练场景
        if pMapInfo.mapType == DEF_MAP_TYPE_EXERCISE then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_EXERCISE, nil)
            _.removeFromParentAndCleanup(self)
            return
        end
    end

    local iMode = g_lglobal:getBattleGlobal():getBattleLocalMode()
    if iMode == DEF_BATTLEMODE_NORMAL or iMode == DEF_BATTLEMODE_QULIFYING then
        local pQuit = LNetPVPQuitBattle.new()
        pQuit.iBattleId = g_lglobal:getBattleGlobal():getBattleId()
        pQuit.iPlayerId = g_lglobal:getBattleGlobal():getMyHero():getPlayerId()
        lSend(pQuit, nil, false)

    elseif iMode == DEF_BATTLEMODE_BOSSMAP_1 or iMode == DEF_BATTLEMODE_BOSSMAP_2 then
        local pQuit = LNetPVEQuitBattle.new()
        pQuit.iBattleId = g_lglobal:getBattleGlobal():getBattleId()
        pQuit.iPlayerId = g_lglobal:getBattleGlobal():getMyHero():getPlayerId()
        lSend(pQuit, nil, false)
    end

    local pQuitRoom = LNetRoomQuitRoom.new()
    pQuitRoom.iRoomId = 0
    pQuitRoom.iOldSeat = 0
    lSend(pQuitRoom, nil, false)

    self:lOnRemove()
end

function LDNDQuitLayer:lOnRemove()
    _.removeFromParentAndCleanup(self)
    local pBattleGlobal = g_lglobal:getBattleGlobal()
    local pMapInfo = g_lglobal:getBattleGlobal():lGetRealMapInfo()

    if nil ~= pMapInfo then
        -- 召唤boss地图退出时直接跳到好友BOSS界面
        if pMapInfo.mapType == DEF_MAP_TYPE_CALLBOSS then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_PKBOSS, nil)
            return

--        -- 跳回公会秘境
--        elseif pMapInfo.mapType == DEF_MAP_TYPE_BOSSMAP and pMapInfo.chapterType == DEF_MAP_CHAPRETTYPE_BOSSGOULID then
--            g_lglobal:lGotoGoulidGve()
--            return

        -- 跳回春节活动入口
        elseif pMapInfo.mapType == DEF_MAP_TYPE_BOSSMAP and pMapInfo.chapterType == DEF_CHAPTER_TYPE_CHRISTMAS then
            g_lglobal:lGotoChristmasEntrance()
            return

        elseif pMapInfo.chapterType == DEF_CHAPTER_TYPE_GUILPWAR or pMapInfo.chapterType == DEF_CHAPTER_TYPE_GUILDROB then
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_GULIDGVE, nil)
            return
        end

    end

    local iLocalMode = pBattleGlobal:getBattleLocalMode()
    if iLocalMode == DEF_BATTLEMODE_QULIFYING then
        g_lglobal:lGotoScene(g_lglobal.SCENEID_RANKINGS, nil)

    elseif iLocalMode == DEF_BATTLEMODE_NORMAL then
        if true == pBattleGlobal:isGuildPvp() then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_PVP, nil)
        elseif true == pBattleGlobal:isKingPvp() then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_KINGPVP, nil)
        else
            g_lglobal:lGotoScene(g_lglobal.SCENEID_PVP, nil)
        end

    elseif iLocalMode == DEF_BATTLEMODE_BOSSMAP_1 or iLocalMode == DEF_BATTLEMODE_BOSSMAP_2 then
        if pMapInfo.mapType == DEF_MAP_TYPE_BOSSMAP then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_COPY, nil)
        else
            g_lglobal:lGotoScene(g_lglobal.SCENEID_PVE, nil)
        end

    end
end
--endregion
