-- region LDNDSceneMail.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 邮件模块
LDNDSceneMail = class("LDNDSceneMail", function()
    return clscast(clscast(Scene_Mail:scene(g_lglobal.SCENEID_MAIL), "CCNode"):getChildByTag(g_lglobal.SCENEID_MAIL), "DNDSceneMail");
end );

-- 初始化函数
function LDNDSceneMail:lInit()

end

function LDNDSceneMail:lOnNetRecv(buf)

end

function LDNDSceneMail:lOnExit()
    g_lglobal:removeGetPetNetEvent();
    g_lglobal:removeGetPretendNetEvent();
end 

function LDNDSceneMail:lOnEnter()
    cclog('mail ....');
    g_lglobal:addGetPetNetEvent();
    g_lglobal:addGetPretendNetEvent();
end

function LDNDSceneMail:lGetGuildInfo()
    g_lglobal:addGetGuildInfoNetEvent();
    -- 加载公会信息
    local pData = LNetGetGuildInfo.new();
    lSend(pData, nil, false);
end


function LDNDSceneMail:lGetMailInto(id)
    if id == 101 or id == 102 or id == 103 or id == 110 or id == 117 then
        return false;
    end

    return true;
end

function LDNDSceneMail:lGetTitle(id, str)
    if id == 0 then return str; end

    local info = g_lglobal:getMailConTplById(id);

    if info then return info.title; end

    return '';
end

function LDNDSceneMail:lGetContent(id, spram, name)
    if id == 0 then return spram; end

    local info = g_lglobal:getMailConTplById(id);
    local str = '';
    if info then
        str = info.content;
        local isHave = false;
        if id == 5 or id == 7 or id == 25 or id == 26 or id == 100 then
            str = string.format(str, name);
            isHave = true;
        end

        if id == 102 then
            local t = string.split(spram, ',');
            str = string.format(str, t[1]);
            isHave = true;
        end

        if isHave == false then
            str = self:lDisposeStr(str, spram);
        end
    end

    return str;
end

function LDNDSceneMail:lDisposeStr(content, spram)
    local sContent = string.gsub(content, "%%s", "#");
    local td = string.split(sContent, '#');
    local t = string.split(spram, ',');
    local len = #t;
    local str = '';

    if (#td ~= len + 1) then
        return content;
    end

    if (len == 1) then
        str = string.format(content, t[1]);
    elseif (len == 2) then
        str = string.format(content, t[1], t[2]);
    elseif (len == 3) then
        str = string.format(content, t[1], t[2], t[3]);
    elseif (len == 4) then
        str = string.format(content, t[1], t[2], t[3], t[4]);
    elseif (len == 5) then
        str = string.format(content, t[1], t[2], t[3], t[4], t[5]);
    end
    return str;
end


-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_MAIL] = LDNDSceneMail;
-- endregion
