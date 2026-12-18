-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/22
-- 此文件由[BabeLua]插件自动生成

LEventClass = class('LEventClass', function() return { }; end);


function LEventClass:notLoginTime()

    local countClass = LHintClass.new();
    local tT = { };

    for k, v in pairs(g_lglobal.tViewNP) do
        if (v.type == LOGING_NOTIFY) then
            local time = v.delay;
            local tTime = LHintClass:countTime(v.push_time);
            local toTime = LHintClass:getToTime(tTime, time);
            local t = { };
            t.id = v.id;
            t.time = toTime;
            t.contents = v.content;
            t.sort = v.sort;
            t.contents2 = v.content2;
            table.insert(tT, t);
        end
    end

    if (table.getn(tT) == 0) then return nil; end

    return tT;
end

-- endregion
