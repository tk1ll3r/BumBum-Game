-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/2
-- 此文件由[BabeLua]插件自动生成
LSceneTask = class("LSceneTask", function()
    return clscast(clscast(DNDSceneTask:scene(g_lglobal.SCENEID_TASK), "CCNode"):getChildByTag(g_lglobal.SCENEID_TASK), "DNDSceneTask");
end );

local m = LSceneTask;

m.iDressNum = 0;
m.iStarNum = 0;
m.iMaxStar = 0;
m.iMaxLevel = 0;
m.iMaxZh = 0;
m.iMaxZZ = 0;
m.isLoadDress = false;

-- 初始化函数
function LSceneTask:lInit()
    --    设置系统刷新时间
    --    local timeDispose = LLoginDispose.new();
    --    timeDispose:lSetSysRefTime(self);
    self:setSysRefTime(0);
end

function LSceneTask:lSetLayout(pLayout)
    self.pLayout = clscast(pLayout, 'Layout');
end

function LSceneTask:lUpdateTaskList(tag)
    if tag == 0 and self.pLayout and g_lglobal:getAccount():getPlayer():getPlayerCurLevel() == 1 then
        local list = _.getListViewByName(self.pLayout, 'ListViewMainA');
        local items = list:getItems();
        local count = items:count() -1;
        for i = 0, count do
            local node = clscast(items:objectAtIndex(i), 'Layout');
            if node:getTag() == 1000 then
                local btn = _.getButtonByName(node, 'btnGo');
                local pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi");
                pTeachVector = clscast(pTeachVector, 'DNDSprite');
                pTeachVector:playRepeat();
                pTeachVector:setTag(9999);
                pTeachVector:setRotation(-90);
                btn:addNode(pTeachVector);
                g_lglobal.pveyd = true;
                break;
            end
        end
    end
    self:lReplaceTaskLabe();
end

function LSceneTask:lReplaceTaskLabe()
    local list = _.getListViewByName(self.pLayout, 'ListViewMainA');
    local items = list:getItems();
    local count = items:count() -1;
    for i = 0, count do
        local node = clscast(items:objectAtIndex(i), 'Layout');
        local label = _.getLabelByName(node, 'txtName');
        local str = label:getStringValue();
        local len = DNDUiHelper:getCountByte(str);
        -- 长度大于20个中文字
        if len >(20 * 2) then
            label:setVisible(false);
            local params = { };
            params.text = str;
            params.fontSize = 18;
            params.fontColor = ccc3(101, 44, 0);
            params.dimensions = CCSize(370, 48);
            local panlen = RichLabel:create(params);
            panlen:setPositionX(label:getPositionX());
            panlen:setPositionY(label:getPositionY() + 24);
            node:addChild(panlen);
        end
    end
end

function LSceneTask:lOnNetRecv(buf)

end

function LSceneTask:lOnExit()
    g_lglobal.bIsShowHint = false;
    g_lglobal:removeGetPetNetEvent();
    g_lglobal:removeGetPretendNetEvent();
end 

function LSceneTask:lOnEnter()

    g_lglobal:addGetPetNetEvent();
    g_lglobal:addGetPretendNetEvent();
    self.iDressNum = 0;
    self.iStarNum = 0;
    self.iMaxStar = 0;
    self.iMaxLevel = 0;
    self.isLoadDress = false;
    self:lEquiRoceShow();
    g_lglobal:getMyDressData();
    local pAcccont = g_lglobal:getAccount();
    pAcccont:getBagData();
end

function LSceneTask:lEquiRoceShow()
    local pDNDAccount = g_lglobal:getAccount();
    if (pDNDAccount == nil) then return end;

    if (pDNDAccount:getIsAllBagData() == false) then
        --        local data = pDNDAccount:getSystemEquiInfo();
        --        if (data ~= nil) then
        --            for i = 0, data.vShopId:size()-1 do
        --                table.insert(g_lglobal.tItemId, data.vShopId[i]);
        --                table.insert(g_lglobal.tUnqiId, data.vUnqiId[i]);
        --            end
        --            data.vShopId:clear();
        --            data.vUnqiId:clear();
        --        end

        if (table.getn(g_lglobal.tItemId) ~= 0) and(table.getn(g_lglobal.tUnqiId) ~= 0) then
            local equiHint = function()
                -- self:lLoginEquiHint();
                local equiHint = LEquiHint.new();
                equiHint:lLoginEquiHint(self, 1);
            end
            local pDelayTime = CCDelayTime:create(0.05);
            local pCallFunc = CCCallFunc:create(equiHint);
            local arr = CCArray:create();
            arr:addObject(pDelayTime);
            arr:addObject(pCallFunc);
            local pSequence = CCSequence:create(arr);
            clscast(self, 'CCNode'):runAction(pSequence);
        end
    else
        local equiHint = function()
            -- self:lEquiHint();
            local equiHint = LEquiHint.new();
            equiHint:lEquiHint(self, 1);
        end
        g_lglobal.tItemId = { };
        g_lglobal.tUnqiId = { };
        local pDelayTime = CCDelayTime:create(0.05);
        local pCallFunc = CCCallFunc:create(equiHint);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
    end
end

-- 计算成就任务的完成进度
-- @param {int} 任务类型
-- @param {int} 任务ID
-- @return {int}
function LSceneTask:lcalculateProcess(actionType, iTaskId)
    local taskInfo = g_lglobal:getTaskInfoById(iTaskId);
    if (taskInfo == nil) then return 0; end
    local finishNum = taskInfo.finishNum;

    local result = 0
    cclog("actionType:%d, taskId:%d", actionType, iTaskId)
    -- 收集n颗英雄之星。
    if (actionType == 52) then
        result = self:lGetPretendData(2);

        -- 收集N套英雄变身。
    elseif (actionType == 53) then
        result = self:lGetPretendData(1);

        -- 把一个英雄变身升到N级。
    elseif (actionType == 54) then
        result = self:lGetPretendData(4);

        -- 把一个英雄升到N星。
    elseif (actionType == 55) then
        result = self:lGetPretendData(3);

        -- 给神器镶嵌累计N颗英雄之星。
    elseif (actionType == 56) then
        result = self:lGetPretendData(2) - g_lglobal:getAccount():getBagLastNumByItemId(20008);
        -- 把N个装备升到绿装。
    elseif (actionType == 58) then
        result = self:lGetEquiNum(2);

        -- 把N个装备升到蓝装初阶。
    elseif (actionType == 59) then
        result = self:lGetEquiNum(3);

        -- 把N个装备升到蓝装高阶。
    elseif (actionType == 60) then
        result = self:lGetEquiNum(4);

        -- 把N个装备升到紫装初阶。
    elseif (actionType == 61) then
        result = self:lGetEquiNum(5);

        -- 把N个装备升到紫装高阶。
    elseif (actionType == 62) then
        result = self:lGetEquiNum(6);

        -- 把N个装备升到金装初阶。
    elseif (actionType == 63) then
        result = self:lGetEquiNum(7);

        -- 获得XX勋章
    elseif (actionType == 66) then
        if (g_lglobal:getAccount():getPlayer():getPlayerCurLevel() >= g_lglobal.tConfig.limitPvpLevel_oneVSone) then
            result = g_lglobal:getAccount():getPlayer():getMedalLevel();
        end

        -- 获取外装 max 资质
    elseif (actionType == 90) then
        result = self:lGetPretendData(6);
        -- 战魂突破到几级
    elseif (actionType == 89) then
        result = self:lGetPretendData(5);

    elseif (actionType == 93) then
        result = self:lGetMaxEquiLevel(10);
    elseif (actionType == 94) then
        result = self:lGetMaxEquiLevel(20);
    end

    if (result > finishNum) then
        result = finishNum;
    end

    return result;
end


-- 找背包的数据对应的装备数量
function LSceneTask:lGetEquiNum(quality)
    local count = 0;
    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();
    if (bagInfo == nil) then return 0; end

    local vItemId = bagInfo.vItemId;
    local size = vItemId:size();

    for i = 0, size - 1 do
        local itemId = vItemId[i];
        local goods = g_lglobal:getOriginalGoodsById(itemId);
        if (goods ~= nil) then
            if (goods.quality >= quality) and(goods.bag_type == 1) then
                count = count + 1;
            end
        end
    end

    return count;
end

-- 找背包的数据对应的等级数量
function LSceneTask:lGetMaxEquiLevel(level)
    local count = 0;
    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();
    if (bagInfo == nil) then return 0; end

    local vItemId = bagInfo.vItemId;
    local vLevele = bagInfo.vStarLevel;
    local size = vItemId:size();

    for i = 0, size - 1 do
        local itemId = vItemId[i];
        if vLevele[i] >= level then
            local goods = g_lglobal:getOriginalGoodsById(itemId);
            if (goods ~= nil) then
                if (goods.bag_type == 1) then
                    count = count + 1;
                end
            end
        end
    end

    return count;
end



-- 找到外装对应的数据 1 N套英雄变身 2 n颗英雄之星 3 英雄升到N星 4
function LSceneTask:lGetPretendData(param)
    local count, star, maxStar, maxLevel, maxZh, maxZZ = self:lFindBDYData();
    if (param == 1) then
        return count;
    elseif (param == 2) then
        return star;
    elseif (param == 3) then
        return maxStar;
    elseif (param == 4) then
        return maxLevel;
    elseif (param == 5) then
        return maxZh;
    elseif (param == 6) then
        return maxZZ;
    end
    return 0;
end

-- 找到外装的数据
function LSceneTask:lFindBDYData()
    if (self.isLoadDress == false) then
        local pDNDAccount = g_lglobal:getAccount();
        local player = pDNDAccount:getPlayer();
        local sex = player:getPlayerSex();
        local job = player:getJobType();
        local iType = g_lglobal.tConstant['ITEM_TYPE_PRETEND'];

        local tData = { };
        local star = 0;
        local maxStar = 0;
        local maxLevel = 0;
        local maxZh = 0;
        local maxZZ = 0;
        len = g_lglobal:getOriginalNum();
        for i = 0, len - 1 do
            local goods = g_lglobal:getOriginalGoodsIndex(i);
            if (goods ~= nil) then
                if (goods.type == iType) then
                    if (goods.role == job) or(goods.role == 0) then
                        if (goods.sex == sex) or(goods.sex == 2) then

                            local dress = g_lglobal:getMyDressByItemId(goods.id);
                            if (dress ~= nil) then
                                if (dress.leftTime == -1) then
                                    table.insert(tData, goods.id);
                                    star = star + dress.star;
                                    if (dress.star > maxStar) then
                                        maxStar = dress.star;
                                    end

                                    if (dress.level > maxLevel) then
                                        maxLevel = dress.level;
                                    end

                                    if (dress.pretendStrengthenLevel > maxZh) then
                                        maxZh = dress.pretendStrengthenLevel;
                                    end

                                    if (dress.iQuailty > maxZZ) then
                                        maxZZ = dress.iQuailty;
                                    end

                                end
                            end

                        end
                    end
                end
            else
                break;
            end
        end
        self.isLoadDress = true;

        self.iDressNum = #tData;
        self.iStarNum = star;
        self.iMaxStar = maxStar;
        self.iMaxLevel = maxLevel;
        self.iMaxZh = maxZh;
        self.iMaxZZ = maxZZ;
    end

    return self.iDressNum, self.iStarNum, self.iMaxStar, self.iMaxLevel, self.iMaxZh, self.iMaxZZ;

end
-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_TASK] = LSceneTask;


-- endregion
