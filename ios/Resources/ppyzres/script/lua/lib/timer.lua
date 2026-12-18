--region NewFile_1.lua
--Author : sevenstarsok
--Date   : 2016/7/24
--此文件由[BabeLua]插件自动生成

LVectorList = { };
LTimeCheckList = { };
LFrameCheckList = { };

local __iFrameIncrementKey = 0;
function LGlobal:lScheduleScriptFunc(func)
   __iFrameIncrementKey = __iFrameIncrementKey + 1;
   LFrameCheckList[__iFrameIncrementKey] = func;
   return __iFrameIncrementKey;
end

function LGlobal:lUnscheduleScriptEntry(iKey)
    LFrameCheckList[iKey] = nil;
end

--每帧触发
function lOnCheckFrame(dt)
    -- 把过期的vector删除
    for k, v in pairs(LFrameCheckList) do
        if (v ~= nil) then
            v(dt);
        end
    end
end

-- 每秒触发
function lOnCheckTime()
    -- 把过期的vector删除
    local nowTime = os.time();
    local iLen = #LVectorList;
    local bIsDelete = false;
    local v;
    local j = 1;
    local iEnd = iLen - 1;
    for i = 0, iEnd do
        j = iLen - i;
        v = LVectorList[j];
        if (v ~= nil and(true == bIsDelete or nowTime - v._iInitTime > 5)) then
            bIsDelete = true;
            v:delete();
            table.remove(LVectorList, j);
        end
    end

    for k, v in pairs(LTimeCheckList) do
        if (v ~= nil) then
            v();
        end
    end
end
--endregion
