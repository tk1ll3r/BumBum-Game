-- region LSceneExercise.lua
-- Author : wm
-- Date   : 2014/12/3
-- 试练

LSceneExercise = class('LSceneExercise', function()
    return clscast(clscast(DNDSceneExercise:scene(g_lglobal.SCENEID_EXERCISE), "CCNode"):getChildByTag(g_lglobal.SCENEID_EXERCISE), "DNDSceneExercise");
end )

local m = LSceneExercise;
m.pUILayer = nil;

-- 初始化函数
function LSceneExercise:lInit()
    self:AddNetEventListener(MAIN_TRIAL, TRIAL_GetTrialListOk);
end


--- modify：dzb 我已经把接收试炼关卡的数据协议写好了，不用从新写这个的协议，但是没有把c++的转lua 这里只是做了一下监听 用来做红点提示的 还需要转lua，转好了可以把这个注释去了，谢谢
function LSceneExercise:lOnNetRecv(buf)
    if buf.iMainType == MAIN_TRIAL then
        if buf.iSubType == TRIAL_GetTrialListOk then
            -- 有关红点提示设置 试炼的次数
            self:lSetExerciseRedDotData(buf);
        end
    end
end

function LSceneExercise:lInitLuaUILayer(layre)
    self.pUILayer = clscast(layre, 'TouchGroup');
end

function LSceneExercise:lRefPretendIcon()
    --    for k, v in pairs(tData) do
    --        local str = "imgFreeHero" .. k;
    --        local node1 = self.pUILayer:getWidgetByName(str);
    --        node1 = clscast(node1, 'ImageView');
    --        node1:setOpacity(0);
    --        local goods = DNDGoods:create(v, true);
    --        if (goods ~= nil) then
    --            node1:addNode(clscast(goods, 'CCNode'));
    --            clscast(goods, 'CCNode'):setScale(0.5);
    --            node1:setVisible(true);
    --        end
    --    end
    local heroes = g_lglobal:getCfgExerciseFreehero()
    local tData = string.split(heroes, ',')
    for k, v in pairs(tData) do
        if (v ~= nil) then
            if (v ~= "") then
                local str = "imgFreeHero" .. k;
                local node1 = self.pUILayer:getWidgetByName(str);
                v = tonumber(v);
                node1 = clscast(node1, 'ImageView');
                node1:setOpacity(0);
                local goods = DNDGoods:create(v, true);
                if (goods ~= nil) then
                    node1:addNode(clscast(goods, 'CCNode'));
                    clscast(goods, 'CCNode'):setScale(0.5);
                    node1:setVisible(true);
                end
            end
        end
    end
end

-- 有关红点提示设置 试炼的次数
function LSceneExercise:lSetExerciseRedDotData(buf)

    --    local tData = { };
    --    if (#buf.sMapId > 0) then
    --        local info = g_lglobal:getMapInfoById(buf.sMapId[1]);
    --        if (info ~= nil) then
    --            local len = info.vTrialPretend:size();
    --            for i = 0, len - 1 do
    --                table.insert(tData, info.vTrialPretend[i]);
    --            end
    --        end
    --    end
    --    self:lRefPretendIcon(tData);

    local times = -1;
    for i = 1, table.getn(buf.sMapId) do
        if (buf.bIsOpen[i] == true) then
            local leftTime = buf.bLeftTime[i];
            if (leftTime > 0) then
                if (buf.iCDTime[i] <= 0) then
                    g_lglobal.tRedDotHintFunctionState['iExeriseTime'] = 0;
                    return;
                else
                    if (times <= 0) then
                        times = buf.iCDTime[i];
                    else
                        if (times > buf.iCDTime[i]) then times = buf.iCDTime[i]; end
                    end
                end
            end
        end
    end
    if (times > 0) then
        g_lglobal.tRedDotHintFunctionState['iExeriseTime'] = times + g_lglobal.iSysTime;
    else
        g_lglobal.tRedDotHintFunctionState['iExeriseTime'] = -1;
    end


end

function LSceneExercise:lOnEnter()
    -- lSend
    self:lRefPretendIcon();
end

function LSceneExercise:lOnExit()
    self:removeNetEventListener(MAIN_TRIAL, TRIAL_GetTrialListOk);
end 


LSceneList[g_lglobal.SCENEID_EXERCISE] = LSceneExercise;
-- endregion
