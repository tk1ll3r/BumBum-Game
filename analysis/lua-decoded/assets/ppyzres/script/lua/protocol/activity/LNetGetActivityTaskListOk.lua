-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/11/30
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetGetActivityTaskListOk = class("LNetGetActivityTaskListOk", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetActivityTaskListOk);


local m = LNetGetActivityTaskListOk;

-- 定义变量
m.tIds = { };
m.tStatus = { };
m.tProgress = { };
m.tMapId = { };
m.tStarTime = { };  -- 私有字段 请不要用
m.tEndtime = { };   -- 私有字段 请不要用
m.tTime = { };      -- 私有字段 请不要用
m.tActivity = { };
m.tActivityTime = { };
m.iType = 0;
m.sTaskOk = "";

-- 定义主协议和子协议
m.iMainType = CMD_MAIN_TASK;
m.iSubType = TASK_GetActivityListOk;    

-- 接受协议处理
function LNetGetActivityTaskListOk:lOnRecvBuf(buf)
    self.tIds = readInts(buf);
    self.tStatus = readBytes(buf);
    self.tProgress = readInts(buf);
    self.tMapId = readInts(buf);
    self.tStarTime = readInts(buf);
    self.tEndtime = readInts(buf);
    self.iType = readByte(buf);
    self.sTaskOk = readString(buf);

    local a = clone(self.tStarTime);
    for k , v in pairs(a) do
        self.tStarTime[k] = v + g_lglobal.iLocalTimeZone;
    end
    
    local b = clone(self.tEndtime);
    for k , v in pairs(b) do
        self.tEndtime[k] = v + g_lglobal.iLocalTimeZone;
    end

    if (self.sTaskOk == nil) then self.sTaskOk = ''; end

    for k, v in pairs(self.tStarTime) do
        local n = self.tEndtime[k];
        local str = v .. ',' .. n;
        table.insert(self.tTime, str);
    end

    self:irefPro();
    self:iDisposeCZ();
    self:iDisposeCZJ();
    self:lDisposeLXCZ();
    self:lDisposeHB();

    -- 最后处理
    self:iDisposeTime();
end

-- 累计消费 钻石
function LNetGetActivityTaskListOk:irefPro()
    for k, v in pairs(self.tIds) do
        local info = g_lglobal:getTaskInfoById(v);
        if (info) and(info.group == 81) then
            if (self.tProgress[k] > g_lglobal.iMySubDaim) then
                g_lglobal.iMySubDaim = self.tProgress[k];
            end
        end
    end
end

-- 充值
function LNetGetActivityTaskListOk:iDisposeCZ()
    local tData = { };
    local time = "";
    for k, v in pairs(self.tIds) do
        local info = g_lglobal:getTaskInfoById(v);
        if (info) and(info.group == 80) then
            table.insert(tData, info.finishNum);
            time = self.tTime[k];
        end
    end

    if (#tData > 1) or(#tData == 0) then return; end

    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == 80) then
                if (data.finishNum > tData[1]) then
                    table.insert(self.tIds, data.id);
                    table.insert(self.tStatus, 1);
                    table.insert(self.tProgress, 0);
                    table.insert(self.tTime, time);
                    table.insert(self.tMapId, 0);
                end
            end
        end
    end

end

-- 成长
function LNetGetActivityTaskListOk:iDisposeCZJ()
    local tData = { };
    local time = "";
    for k, v in pairs(self.tIds) do
        local info = g_lglobal:getTaskInfoById(v);
        if (info) and(info.group == 83) then
            if (info.actionType ~= 75) then
                table.insert(tData, info.finishNum);
                time = self.tTime[k];
            else
                return;
            end
        end
    end

    if (#tData > 1) or(#tData == 0) then return; end

    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == 83) then
                if (data.actionType ~= 75) then
                    if (data.finishNum > tData[1]) then
                        table.insert(self.tIds, data.id);
                        table.insert(self.tStatus, 1);
                        table.insert(self.tProgress, 0);
                        table.insert(self.tTime, time);
                        table.insert(self.tMapId, 0);
                    end
                end
            end
        end
    end
end

-- 连续充值
function LNetGetActivityTaskListOk:lDisposeLXCZ()
    local tData = { };
    local time = "";
    local id = 0;
    for k, v in pairs(self.tIds) do
        local info = g_lglobal:getTaskInfoById(v);
        if (info) and(info.group == 101) then
            table.insert(tData, info.finishNum);
            time = self.tTime[k];
            id = info.id;
        end
    end
    if (#tData > 1) or(#tData == 0) then return; end

    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == 101) and(data.showLevel ~= 99) then
                if (data.id ~= id) then
                    local state = 1;
                    if (data.id < id) then
                        state = 3;
                    end
                    table.insert(self.tIds, data.id);
                    table.insert(self.tStatus, state);
                    table.insert(self.tProgress, 0);
                    table.insert(self.tTime, time);
                    table.insert(self.tMapId, 0);
                end
            end
        end
    end
end


-- 红包
function LNetGetActivityTaskListOk:lDisposeHB()
    local tData = { };
    local time = "";
    for k, v in pairs(self.tIds) do
        local info = g_lglobal:getTaskInfoById(v);
        if (info) and(info.group == 102) then
            table.insert(tData, info.finishNum);
            time = self.tTime[k];
        end
    end
    if (#tData > 1) or(#tData == 0) then return; end

    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == 102) and(data.showLevel ~= 99) then
                -- showLevel=99表示隐藏任务
                if data.finishNum ~= tData[1] then
                    local state = 1;
                    if (data.finishNum < tData[1]) then
                        state = 3;
                    end
                    table.insert(self.tIds, data.id);
                    table.insert(self.tStatus, state);
                    table.insert(self.tProgress, 0);
                    table.insert(self.tTime, time);
                    table.insert(self.tMapId, 0);
                end
            end
        end
    end
end
 
-- 处理时间
function LNetGetActivityTaskListOk:iDisposeTime()
    local tDataStar = { };
    local tDataEnd = { };
    for k, v in pairs(self.tIds) do
        local info = g_lglobal:getTaskInfoById(v);
        if info then
            local t = tDataStar[info.group];
            if t then
                local time2 = string.split(self.tTime[k], ',');
                if (#time2 > 1) then
                    if (time2[1] < tDataStar[info.group]) then
                        tDataStar[info.group] = time2[1];
                    end

                    if (time2[2] > tDataEnd[info.group]) then
                        tDataEnd[info.group] = time2[2];
                    end
                end
            else
                local time2 = string.split(self.tTime[k], ',');
                if (#time2 > 1) then
                    tDataStar[info.group] = time2[1];
                    tDataEnd[info.group] = time2[2];
                end
            end
        end
    end

    for k, v in pairs(tDataStar) do
        local n = tDataEnd[k];
        local a = tonumber(v);
        local b = tonumber(n);
        if (g_lglobal.iSysTime > a) and(g_lglobal.iSysTime < b) then
            self.tActivity[k] = 1;
            local time = v .. ',' .. n;
            self.tActivityTime[k] = time;
        end
    end

    for k, v in pairs(g_lglobal.tViewActivity) do
        if (v.time_limit == 2) then
            self.tActivity[v.group] = 1;
        end
    end

end



-- 发送协议处理
function LNetGetActivityTaskListOk:lOnSendBuf(buf)
end

-- endregion

