-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成

LSceneChat = class("LSceneChat", function()
    return clscast(clscast(DNDSceneChat:scene(g_lglobal.SCENEID_CHATNOMAL), "CCNode"):getChildByTag(112), "DNDSceneChat");
end );

local m = LSceneChat;


-- 初始化函数
function LSceneChat:lInit()
    -- 邀请
    self:AddNetEventListener(MAIN_ROOM, ROOM_BeInvite);
    self:AddNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_BeInvite);
    self:AddNetEventListener(MAIN_CHAT, CHAT_ReceiveMessage);
    return false;
end


function LSceneChat:initEventListener()

end

function LSceneChat:lCheckHornNum()

    if (g_lglobal.isCheckHorn == true) then
        return;
    end

    local num = g_lglobal:getAccount():getBagLastNumByItemId(20006);
    if (num <= 0) and(g_lglobal.isCheckHorn == false) then
        local pData = LNetGetPartBagData.new();
        lSend(pData, self, false);
    end
    g_lglobal.isCheckHorn = true;
end

function LSceneChat:lOnNetRecv(buf)
    if buf.iMainType == MAIN_ERROR then
        if buf.iSubType == ERROR_ProtocolError then
            g_lglobal:lShowErrorMsg(buf);
            return;
        end
    end

    if buf.iMainType == MAIN_ROOM or buf.iMainType == MAIN_BOSSMAPROOM then
        if buf.iSubType == ROOM_BeInvite or buf.iSubType == BOSSMAPROOM_BeInvite then

            if (self:getIsOpenChat() == 0) then
                return;
            end

            local str = "";
            if (buf.iBattleMode == 1) then

                local data = { };

                for k, v in pairs(g_lglobal.tViewPVPModel) do
                    if (v.id == buf.iMainId) then
                        data = v;
                        break;
                    end
                end

                if (data.id == nil) then return; end

                str = g_lglobal:getClientText("E_PVP_NAME") .. '[' .. data.desc .. ']';

            elseif (buf.iBattleMode == 6) then

                local mapInfo = g_lglobal:getMapInfoById(buf.iMainId);
                if (mapInfo ~= nil) then
                    str = mapInfo.name .. g_lglobal:getClientText("E_BOSSMAP_INSTACE_MODE");
                end

            end
            local dataString = buf.iRoomId .. ',' .. buf.iBattleMode .. ',' .. buf.iSeatNum .. ',' .. buf.iMainId .. ',';

            self:refInviteShow(buf.sPlayerName, str, dataString);
        end
    end
end

function LSceneChat:lGetCLabel(msg, width, higth, fonsize, r, g, b)

    local params = {
        fontName = "Arial",
        fontSize = fonsize,
        fontColor = ccc3(r,g,b),
        dimensions = CCSize(width,higth),
        text = msg,
    }

    local params2 = {
        fontName = "Arial",
        fontSize = 23,
        fontColor = ccc3(255,255,255),
        dimensions = CCSize(1,1),
        text = "",
    }
    local panlen = nil;
    panlen = RichLabel:create(params2);
    local run = function()
        panlen = RichLabel:create(params);
    end
    pcall(run);
    return panlen;
end

function LSceneChat:lOnExit()
    self:removeNetEventListener(MAIN_ROOM, ROOM_BeInvite);
    self:removeNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_BeInvite);
end 

function LSceneChat:lOnEnter()
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/btn/imgBtnTY1.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/btn/imgBtnTY2.plist");
end

-- 返回表情数量
function LSceneChat:lGetFaceNum()
    return 8;
end

function LSceneChat:lIsInto(iMainId)
    local roomInfo = nil;
    local isLock = false;
    for k, v in pairs(g_lglobal.tViewPVPModel) do
        if (v.id == iMainId) then
            roomInfo = v;
            break;
        end
    end

    if roomInfo == nil then return end

    local needLevel = roomInfo.need_level;
    local currLevel = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();
    if currLevel < needLevel then
        isLock = true;
    end

    if isLock == true then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_PVP_NOT_IN"));
        return false;
    end
    g_lglobal.lGotobattleMode = roomInfo.type
    return true;
end



LSceneList[g_lglobal.SCENEID_CHATNOMAL] = LSceneChat;
