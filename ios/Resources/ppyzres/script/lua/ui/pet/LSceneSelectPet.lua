-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LSceneSelectPet = class('LSceneSelectPet', function()
    return clscast(clscast(DNDSceneSelectPet:scene(g_lglobal.SCENEID_PET), "CCNode"):getChildByTag(g_lglobal.SCENEID_PET), "DNDSceneSelectPet");
end )

local m = LSceneSelectPet;
m.iAdoptType = 0;

m.tMsgUuid = { };
-- m.tLeaderPosIndex1 = 0; --(宠物出战)定义队长宠物位置索引(0 - 6),后面两个队长宠物先加到后面
-- m.tLeaderPosIndex2 = 5;
-- m.tLeaderPosIndex3 = 6;

m.iSoltUnlockLevel3 = 15;
m.iSoltUnlockLevel4 = 20;
m.iSoltUnlockLevel5 = 30;
m.iSoltUnlockLevel6 = 40;

-- 初始化函数
function LSceneSelectPet:lInit()
    self:AddNetEventListener(MAIN_PET, PET_GetPetListOk);
    self:AddNetEventListener(MAIN_PET, PET_GetPetAdoptionOk);
    self:AddNetEventListener(MAIN_PET, PET_DetermineCultureOk);
    self:AddNetEventListener(MAIN_PET, PET_GetTaskListOk);

    -- 出战槽开启等级
    self:setFightSlotUnlockLevel0(g_lglobal.tConfig.tPetLimeLevel[1]);
    self:setFightSlotUnlockLevel1(g_lglobal.tConfig.tPetLimeLevel[2]);
    self:setFightSlotUnlockLevel2(g_lglobal.tConfig.tPetLimeLevel[3]);
    self:setFightSlotUnlockLevel3(self.iSoltUnlockLevel3);
    self:setFightSlotUnlockLevel4(self.iSoltUnlockLevel4);
end

----判断是否在队长位置 dataIndex:协议数组对应的索引
-- function LSceneSelectPet:lIsInLeaderSolt(dataIndex)
--    local isInLeaderSolt = false;
--    if dataIndex == self.tLeaderPosIndex1 or dataIndex == self.tLeaderPosIndex2 or dataIndex == self.tLeaderPosIndex3 then
--        isInLeaderSolt = true;
--    end
--    return isInLeaderSolt;
-- end

----根据网络返回的数组索引返回对应的宠物槽位置
-- function LSceneSelectPet:lGetPetSoltIndexByIndex(dataIndex)

-- end

function LSceneSelectPet:lCheckPetData()
    if (g_lglobal.isCheckPet == true) then return; end
    local petInfo = g_lglobal:getAccount():getPetBaseInfo();
    if (petInfo == nil) then return; end

    local petNum = petInfo.vPetUniqId:size();
    local levelNum = 0;
    local lockNum = 0;
    for i = 0, petNum - 1 do
        levelNum = petInfo.vPetLevel[i] + levelNum;
        if petInfo.vIsLock[i] == true then
            lockNum = lockNum + 1;
        end
    end

    local pData = LNetCheckPlayerPet.new()
    pData.totalLevel = levelNum;
    pData.totalNum = petNum;
    pData.totalLock = lockNum;


    lSend(pData, self, false);

    g_lglobal.isCheckPet = true;
end


function LSceneSelectPet:lGetTaskListOkData(buf)
    local taskList = self:getTasklist();
    taskList.vTaskIds = table:toShorts(buf.tTaskIds);
    taskList.vLefttime = table:toInts(buf.tLeftTime);
    taskList.vPetTaskids = table:toInts(buf.tPetTaskIds);
    taskList.vPetNums = table:toBytes(buf.tPetNums);
    taskList.vPetIds = table:toInts(buf.tPetIds);
    taskList.totalTaskCount = buf.bTotalTaskCount;
    taskList.freetimes = buf.bFreetimes;
    taskList.vStatus = table:toBytes(buf.tStatus);
    taskList.vShopItemId = table:toShorts(buf.tShopItemId);
    taskList.vItemNum = table:toInts(buf.tItemNum);
    taskList.vAddShopItemId = table:toShorts(buf.tAddShopItemId);
    taskList.vAddItemNum = table:toInts(buf.tAddItemNum);
    return taskList;
end


--- modify：dzb 我已经把接收宠物的信息和领养成功的信息写在 监听理了，但是没有把c++的转lua 这里只是做了一下监听 用来做红点提示的 还需要转lua，转好了可以把这个注释去了，谢谢
function LSceneSelectPet:lOnNetRecv(buf)
    if buf.iMainType == MAIN_PET then
        if buf.iSubType == PET_GetPetAdoptionOk then
            -- 有关红点提示设置 设置每个领养宠物还有多久刷新的时间 这是进入场景设置的
            self:lSetPetRedDotDataA(buf);
        elseif (buf.iSubType == PET_DetermineCultureOk) then
            -- 有关红点提示设置 设置领养宠物还有多久刷新的时间 这是领养成功设置的
            self:lSetPetRedDotDataB();
        elseif (buf.iSubType == PET_GetTaskListOk) then
            -- 获取派遣任务列表
            self:buildSentTaskItemList(self:lGetTaskListOkData(buf));
        end
    end
end




-- 有关红点提示设置 设置每个领养宠物还有多久刷新的时间
function LSceneSelectPet:lSetPetRedDotDataA(buf)
    for i = 1, table.getn(buf.tLeftTime) do
        if (i == 1) then
            g_lglobal.tRedDotHintFunctionState['iPetFree1RefTime'] = g_lglobal.iSysTime + buf.tLeftTime[i];
            g_lglobal.tRedDotHintFunctionState['iPetFree1Time'] = buf.tLotteryCount[i];
        elseif (i == 2) then
            g_lglobal.tRedDotHintFunctionState['iPetFree2RefTime'] = g_lglobal.iSysTime + buf.tLeftTime[i];
        elseif (i == 3) then
            g_lglobal.tRedDotHintFunctionState['iPetFree3RefTime'] = g_lglobal.iSysTime + buf.tLeftTime[i];
        end

    end
end

-- 有关红点提示设置  设置领养宠物还有多久刷新的时间 
function LSceneSelectPet:lSetPetRedDotDataB()
    if (self.iAdoptType == 1) then
        if (g_lglobal.iSysTime >= g_lglobal.tRedDotHintFunctionState['iPetFree1RefTime']) and(g_lglobal.tRedDotHintFunctionState['iPetFree1Time'] > 0) then
            g_lglobal.tRedDotHintFunctionState['iPetFree1RefTime'] = g_lglobal.iSysTime + g_lglobal:getAdoptionPetInfo(0).cd;
            g_lglobal.tRedDotHintFunctionState['iPetFree1Time'] = g_lglobal.tRedDotHintFunctionState['iPetFree1Time'] -1;
        end
    elseif (self.iAdoptType == 2) then
        if (g_lglobal.iSysTime >= g_lglobal.tRedDotHintFunctionState['iPetFree2RefTime']) then
            g_lglobal.tRedDotHintFunctionState['iPetFree2RefTime'] = g_lglobal.iSysTime + g_lglobal:getAdoptionPetInfo(1).cd;
        end
    elseif (self.iAdoptType == 3) then
        if (g_lglobal.iSysTime >= g_lglobal.tRedDotHintFunctionState['iPetFree3RefTime']) then
            g_lglobal.tRedDotHintFunctionState['iPetFree3RefTime'] = g_lglobal.iSysTime + g_lglobal:getAdoptionPetInfo(2).cd;
        end
    end
end

function LSceneSelectPet:lOnEnter()

    -- modify dzb 这里占时调用 c++ 的触控监听事件，如果要lua转c++ 记得要修改这里，c++转lua 转完记得删除注释，谢谢

    self.tMsgUuid = { };

    local that = self;
    local adoptCallback = function()
        that:lAdoptCallback();
    end

    local sendGetTaskListCallback = function()
        that:lSendGetTaskList();
    end


    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_ADOPTEVEN, adoptCallback));
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GETPETTASKLIST, sendGetTaskListCallback));

    -- 宠物派遣有领奖跳到派遣界面
    if (g_lglobal.tRedDotHint['iPetSentRefTime'] ~= -1 and g_lglobal.tRedDotHintFunctionState['iPetSentRefTotleTime'] <= g_lglobal.iSysTime) then
        self:setCurSelectTabIndex(3);
    end

end


-- 请求派遣任务列表
function LSceneSelectPet:lSendGetTaskList()
    local lGetTaskList = LNetPetGetTaskList.new();
    lSend(lGetTaskList, self, false);
end

function LSceneSelectPet:lAdoptCallback()

    -- 回调事件
    -- 普通领养回调
    local onAiXingBtnClick = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if (pSender:getTag() == 1) then
                self.iAdoptType = 1;
            elseif (pSender:getTag() == 2) then
                self.iAdoptType = 2;
            elseif (pSender:getTag() == 3) then
                self.iAdoptType = 3;
            end
            -- 调用c++回调事件
            -- 爱心领养按钮回调  临时用的 如果要lua转c++ 这个方法就不要了
            self:onAdoptBtnClick(pSender, eventType);
        end
    end

    -- 获取宠物领养信息的cocoUI
    local pUILayer = self:getPetLayerAdoptUILayer();
    -- 获取普通领养的 触控点
    local pCommonTouch = pUILayer:getWidgetByName('panelPdan_01'):getChildByName('imgPutongDi');
    if (pCommonTouch ~= nil) then
        pCommonTouch:setTag(1);
        pCommonTouch:addTouchEventListener(onAiXingBtnClick);
    end
    -- 获取中级领养的触控点
    local pMiddleTouch = pUILayer:getWidgetByName('panelPdan_02'):getChildByName('imgAixingDi');
    if (pMiddleTouch ~= nil) then
        pMiddleTouch:setTag(2);
        pMiddleTouch:addTouchEventListener(onAiXingBtnClick);
    end
    -- 获取高级领养的触控点
    local pAdvancedTouch = pUILayer:getWidgetByName('panelPdan_03'):getChildByName('imgJingXinDi');
    if (pAdvancedTouch ~= nil) then
        pAdvancedTouch:setTag(3);
        pAdvancedTouch:addTouchEventListener(onAiXingBtnClick);
    end
end

function LSceneSelectPet:lOnExit()
    self:removeNetEventListener(MAIN_PET, PET_GetPetAdoptionOk);
    self:removeNetEventListener(MAIN_PET, PET_DetermineCultureOk);

    -- 重设派遣领奖红点提示倒计时
    local refPetSendTime = self:getRewardMinCountDown();
    g_lglobal.tRedDotHint['iPetSentRefTime'] = refPetSendTime;
    if (g_lglobal.tRedDotHint['iPetSentRefTime'] ~= -1) then
        g_lglobal.tRedDotHintFunctionState['iPetSentRefTotleTime'] = refPetSendTime + g_lglobal.iSysTime;
    end

    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    self.tMsgUuid = { };

end 

-- 宠物槽开启等级
function LSceneSelectPet:lGetFightSlotUnlockLevel5()
    return self.iSoltUnlockLevel5;
end

function LSceneSelectPet:lGetFightSlotUnlockLevel6()
    return self.iSoltUnlockLevel6;
end

LSceneList[g_lglobal.SCENEID_PET] = LSceneSelectPet;


-- endregion
