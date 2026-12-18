-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成
LSkillPropSetting = class("DNDSkillPropSetting", function()
    return clscast(clscast(DNDSkillPropSetting:scene(g_lglobal.SCENEID_SKILL), "CCNode"):getChildByTag(g_lglobal.SCENEID_SKILL), "DNDSkillPropSetting");
end );

m = LSkillPropSetting;
m.tUpdtaSkill = { };
m.tUpdtaSkillTF = { };

m.m_LUIlayer = nil; -- UI
m.m_LPlayerMoney = nil;  -- 玩家金币

m.tNowId = { };
m.tNowTFId = { };

m.isUpdatePT = false;
m.isUpdateTF = false;
m.tMsgUuid = { };

-- 初始化函数
function LSkillPropSetting:lInit()
    self:AddNetEventListener(MAIN_BATTLEPVE, BATTLEPVE_GetBuyPowerOk);
    self:AddNetEventListener(MAIN_BATTLEPVE, BATTLEPVE_BuyPowerOk);
    self:AddNetEventListener(MAIN_PLAYER, PLAYER_GetPlayerSkillOk);
    self:AddNetEventListener(MAIN_PLAYER, PLAYER_GetSkillListOk);
    self:AddNetEventListener(MAIN_STRENGTHEN, STRENGTHEN_UpdateSkillOk);
    self:AddNetEventListener(MAIN_STRENGTHEN, STRENGTHEN_UpdateWeaponSkillOk);
    self.tMsgUuid = { };
end

function LSkillPropSetting:LGetSkillList(buf)
    local skillList = self:getSkillList();
    skillList.vId = table:toShorts(buf.tId);
    skillList.vGiftId = table:toShorts(buf.tGiftId);

    self.tNowId = { };
    for k, v in pairs(buf.tId) do
        table.insert(self.tNowId, v);
    end
    self.tNowTFId = { };

    for k, v in pairs(buf.tGiftId) do
        table.insert(self.tNowTFId, v);
    end

    return skillList;
end

function LSkillPropSetting:LGetUpdateSkillLIst(buf)
    -- 获取升级的技能 升级前id 和 升级后id
    local updateSkillList = self:getUpdateSkillList();
    updateSkillList.iFromSkillId = buf.iFromId;
    updateSkillList.iToSkillId = buf.iToSkillId;
    return updateSkillList;
end

function LSkillPropSetting:lOnNetRecv(buf)
    if buf.iMainType == MAIN_PLAYER then
        if buf.iSubType == PLAYER_GetSkillListOk then
            cclog("保存数据");
            if (g_lglobal.iSkillList ~= nil) then
                CC_SAFE_RELEASE(clscast(g_lglobal.iSkillList, 'CCObject'));
                g_lglobal.iSkillList = nil;
            end
            g_lglobal.iSkillList = buf;
            clscast(g_lglobal.iSkillList, 'CCObject'):retain();
            DNDNotifyManager:shareNotify():EndShowLoading();
            -- 先创建 再 加载
            self:BuildSkillPropList(self:LGetSkillList(buf));
            -- 天赋红点
            self:lRefRedDot();
        end
    elseif buf.iMainType == MAIN_STRENGTHEN then
        if buf.iSubType == STRENGTHEN_UpdateSkillOk then
            self:lUpdateSkillList(buf);
        elseif buf.iSubType == STRENGTHEN_UpdateWeaponSkillOk then
            self:lUpdateWeaponSkillList(buf);
            cclog("天赋技能升级ok");
        end
    end
end                                                                                 

function LSkillPropSetting:lInitGiftListEvent()
    -- 获取滑动层
    local listviewGift = clscast(self.m_LUIlayer:getWidgetByName("listviewGift"), "ListView");
    for i = 0, listviewGift:getItems():count() -1 do
        -- 获取每个item
        local pListItem = clscast(listviewGift:getItem(i), "ImageView");
        -- 升级按钮
        local pUpgradeBtn = clscast(UIHelper:seekWidgetByName(pListItem, "btnAngerUpgrade"), "Button");
        pUpgradeBtn:addTouchEventListener(self:lGiftUpgradeBtnClick());
    end
end

-- 天赋升级按钮回调
function LSkillPropSetting:lGiftUpgradeBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local curSelect = clscast(pSender, "Button");

            local curSkillId = curSelect:getTag();

            -- 新手引导，点击的不是第一个直接返回
            if (g_lglobal:getOptionsTeachStep() == 2 and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_TALENT_SKILL) then
                local listviewGift = clscast(self.m_LUIlayer:getWidgetByName("listviewGift"), "ListView")
                local pListItem = clscast(listviewGift:getItem(0), "ImageView")
                if (curSkillId ~= pListItem:getTag()) then
                    return
                end
                -- 该方法在C++中
                self:updateTeachVectorPos();
            end


            -- 当前技能信息
            local curSkillInfo = g_lglobal:getWeaponSkillById(curSkillId);
            if curSkillInfo == nil then
                return;
            end

            -- 判断玩家等级是否足够
            local curPlayerLevel = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();
            if curPlayerLevel < curSkillInfo.need_level then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_SKILL_GIFT_LEVEL_TIP"));
                return;
            end


            -- 下一级技能信息
            local nextSkillInfo = g_lglobal:getWeaponSkillByIdAndLevel(curSkillId, curSkillInfo.level + 1);
            if nextSkillInfo == nil then
                return;
            end


            -- 判断是否够货币
            local itemNumsVal = g_lglobal:getAccount():getBagGoodsNumByShopId(nextSkillInfo.upgrade_item_id);
            if itemNumsVal < nextSkillInfo.upgrade_item_num then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_ROULETTE_NONE_SKILL_BOOK_TIP"));
                return;
            end


            -- 减去背包数据
            g_lglobal:getAccount():refreshBagItemByItemId(curSkillInfo.upgrade_item_id, - nextSkillInfo.upgrade_item_num);

            self:lUpdateGiftListItem(curSkillId, nextSkillInfo.id);
            self:lUpdateGiftSkill(curSkillId, nextSkillInfo.id);

            -- 检测天赋技能战力
            self:checkFightChangeGift();
            cclog(curSelect:getTag());
        end
    end
end

-- 延迟技能数据发送
function LSkillPropSetting:lUpdateGiftSkill(curSkillId, toSkillId)
    self.isUpdateTF = true;
    local skillList = g_lglobal.iSkillList;

    cclog("更改客户端数据");
    local len = table.getn(skillList.tGiftId);
    for i = 1, len do
        if (skillList.tGiftId[i] == curSkillId) then
            skillList.tGiftId[i] = toSkillId;
            self.tUpdtaSkillTF[i] = toSkillId;
            -- 天赋红点
            self:lRefRedDot();
            return;
        end
    end
    cclog("保存新加的技能");
    table.insert(skillList.tGiftId, toSkillId);
    table.insert(self.tNowTFId, curSkillId);
    self.tUpdtaSkillTF[len + 1] = toSkillId;

    -- 天赋红点
    self:lRefRedDot();
end

-- 技能升级更新item状态
function LSkillPropSetting:lUpdateGiftListItem(curSkillId, toSkillId)
    -- 获取滑动层
    local listviewGift = clscast(self.m_LUIlayer:getWidgetByName("listviewGift"), "ListView");
    for i = 0, listviewGift:getItems():count() -1 do
        -- 获取每个item
        local pListItem = clscast(listviewGift:getItem(i), "ImageView");
        if pListItem:getTag() == curSkillId then
            -- 下一级技能信息
            local nextSkillInfo = g_lglobal:getWeaponSkillById(toSkillId);
            if nextSkillInfo == nil then
                break;
            end

            pListItem:setTag(nextSkillInfo.id);

            -- 升级按钮
            local pUpgradeBtn = clscast(UIHelper:seekWidgetByName(pListItem, "btnAngerUpgrade"), "Button");
            pUpgradeBtn:setTag(nextSkillInfo.id);
            pUpgradeBtn:setTouchEnabled(true);
            pUpgradeBtn:setVisible(true);
            -- 等级
            local levelLab = clscast(UIHelper:seekWidgetByName(pListItem, "nlbMainAngerLevel"), "LabelAtlas");
            levelLab:setStringValue(nextSkillInfo.level);
            -- 技能描述
            local skillDesc = clscast(UIHelper:seekWidgetByName(pListItem, "txtMainBigSkillDesc"), "Label");
            skillDesc:setText(nextSkillInfo.desc);
            -- 短描述
            local simpleDesc = clscast(UIHelper:seekWidgetByName(pListItem, "txtMainBigSkillDescNext"), "Label");
            simpleDesc:setText(nextSkillInfo.remark_simple);

            -- 技能信息
            local skillInfoBtn = clscast(UIHelper:seekWidgetByName(pListItem, "btnShouming"), "Button");
            skillInfoBtn:setTag(nextSkillInfo.id);


            -- 等级不足提示
            local notLevelTip = clscast(UIHelper:seekWidgetByName(pListItem, "txtBigSkillLevelTip"), "Label");
            notLevelTip:setVisible(false);


            -- 等级不足
            local curMedalLevel = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();
            if curMedalLevel < nextSkillInfo.need_level then
                pUpgradeBtn:setTouchEnabled(false);
                pUpgradeBtn:setVisible(false);

                notLevelTip:setVisible(true);


                notLevelTip:setText(string.format(g_lglobal:getClientText("SKILL_SJ_DJ"), nextSkillInfo.need_level));
                notLevelTip:setFontSize(16);

                --                notLevelTip:setText(string.format(g_lglobal:getClientText("E_SKILL_GIFT_UPGRADE_MEDAL"), nextSkillInfo.need_level));
            end


            -- 更新技能图标
            local skillIcon = clscast(UIHelper:seekWidgetByName(pListItem, "imgTxtNu"), "ImageView");
            skillIcon:removeAllNodes();
            local pSkillIcon = DNDSkillIcon:create(nextSkillInfo.id, nextSkillInfo.level);
            pSkillIcon:hideSkillBorder(true);
            skillIcon:addNode(clscast(pSkillIcon, "CCNode"));

            -- 显示特效
            local effectGiftUpgrade = DNDSprite:create();
            DNDUiHelper:createCCBEffect("UI_qjnkuang.ccbi", effectGiftUpgrade);
            local imgItemBorder = clscast(UIHelper:seekWidgetByName(pListItem, "imgNqtu"), "ImageView");
            imgItemBorder:removeAllNodes();
            imgItemBorder:addNode(effectGiftUpgrade);

            -- 下一级的下一级技能信息
            local nextSkillInfo2 = g_lglobal:getWeaponSkillByIdAndLevel(nextSkillInfo.id, nextSkillInfo.level + 1);
            -- 需要货币
            local needGlob = clscast(UIHelper:seekWidgetByName(pListItem, "nlbNeedGlod"), "LabelAtlas");
            if nextSkillInfo2 ~= nil then
                needGlob:setStringValue(nextSkillInfo2.upgrade_item_num);
            else
                needGlob:setStringValue("0");
                pUpgradeBtn:setTouchEnabled(false);
                pUpgradeBtn:setBright(false);
            end

            -- 更新货币数量
            local allGlobLab = clscast(self.m_LUIlayer:getWidgetByName("nlbBagMoneyVal"), "LabelAtlas");
            local itemNumsVal = g_lglobal:getAccount():getBagGoodsNumByShopId(nextSkillInfo.upgrade_item_id);
            allGlobLab:setStringValue(itemNumsVal);

        end
    end
end

-- 跟新客户端技能列表
function LSkillPropSetting:lUpdateSkillList(buf)
    local skillList = g_lglobal.iSkillList;
    cclog("更改客户端数据");
    local len = table.getn(skillList.tId);
    for i = 1, len do
        if (skillList.tId[i] == buf.iFromId) then
            skillList.tId[i] = buf.iToSkillId;
            return;
        end
    end
    cclog("保存新加的技能");
    skillList.tId[len + 1] = buf.iToSkillId;
end

-- 跟新客户端技能列表(天赋)
function LSkillPropSetting:lUpdateWeaponSkillList(buf)
    local skillList = g_lglobal.iSkillList;
    cclog("更改客户端数据");
    local len = table.getn(skillList.tGiftId);
    for i = 1, len do
        if (skillList.tGiftId[i] == buf.iFromId) then
            skillList.tGiftId[i] = buf.iToSkillId;
            return;
        end
    end
    cclog("保存新加的技能");
    skillList.tGiftId[len + 1] = buf.iToSkillId;
end
  
-- removeNetEventListener                                                                               
function LSkillPropSetting:lOnExit()
    self:lSendData();
    self:removeNetEventListener(MAIN_BATTLEPVE, BATTLEPVE_GetBuyPowerOk);
    self:removeNetEventListener(MAIN_BATTLEPVE, BATTLEPVE_BuyPowerOk);
    self:removeNetEventListener(MAIN_PLAYER, PLAYER_GetPlayerSkillOk);
    self:removeNetEventListener(MAIN_PLAYER, PLAYER_GetSkillListOk);
    self:removeNetEventListener(MAIN_STRENGTHEN, STRENGTHEN_UpdateSkillOk);

    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    self.tMsgUuid = { };
end 

function LSkillPropSetting:lSendData()
    if (self.isUpdatePT == true) then
        local pData = LNetUpdateSkill.new();
        for k, v in pairs(self.tUpdtaSkill) do
            if (self.tNowId[k] ~= nil) then
                table.insert(pData.iSkillId, self.tNowId[k]);
            end
            table.insert(pData.iToSkillId, v);
        end
        lSend(pData, self, false);
        self.isUpdatePT = false;
        self.tUpdtaSkill = { };
        self.tNowId = { };
    end

    if (self.isUpdateTF == true) then
        local pData = LNetUpdateWeaponSkill.new();
        for k, v in pairs(self.tUpdtaSkillTF) do
            if (self.tNowTFId[k] ~= nil) then
                table.insert(pData.iSkillId, self.tNowTFId[k]);
            end
            table.insert(pData.iToSkillId, v);
        end
        lSend(pData, self, false);
        self.isUpdateTF = false;
        self.tUpdtaSkillTF = { };
        self.tNowTFId = { };
    end

    if (table.getn(self.tNowId) == 0) or(table.getn(self.tNowTFId) == 0) then
        local skillList = g_lglobal.iSkillList;
        if (skillList ~= nil) then
            self.tNowId = { };
            for k, v in pairs(skillList.tId) do
                table.insert(self.tNowId, v);
            end
            self.tNowTFId = { };

            for k, v in pairs(skillList.tGiftId) do
                table.insert(self.tNowTFId, v);
            end
        end

        local f = 0;
        for k, v in pairs(g_lglobal.iSkillList.tId) do
            local info = g_lglobal:getSkillById(v);
            if info then
                f = f +(info.level - 1) * 68;
            end
        end
        for k, v in pairs(g_lglobal.iSkillList.tGiftId) do
            local info = g_lglobal:getWeaponSkillById(v);
            if info then
                f = f +(info.level - 1) * 64;
            end
        end
        g_lglobal.iMySkilFighting = f;
    end

end
                                                                                                                                                  
function LSkillPropSetting:lOnEnter()
    self.tUpdtaSkill = { };
    self.tUpdtaSkillTF = { };
    self.isUpdatePT = false;
    self.isUpdateTF = false;
    if (g_lglobal.iSkillList == nil) then
        local pData = LNetPlayerGetSkillList.new();
        lSend(pData, self, true);
    else
        cclog("客户端加载");
        DNDNotifyManager:shareNotify():EndShowLoading();
        -- 先创建 再 加载
        local loading = function()
            self:BuildSkillPropList(self:LGetSkillList(g_lglobal.iSkillList));
            -- 天赋红点
            self:lRefRedDot();
        end
        local pDelayTime = CCDelayTime:create(0.1);
        local pCallFunc = CCCallFunc:create(loading);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
    end
    local that = self;
    local lCallback = function()
        self.isUpdatePT = true;
        that:lUpdataSkill();
    end

    local lCallbackTab = function()
        that:lSendData();
    end

    local lCalllbackUptate = function()
        that:lSendData();
    end

    local initTFSkill = function()
        -- 初始化天赋技能
        that:lInitGiftListEvent();
    end

    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_TFSKILLINIT, initTFSkill));

    -- 注册升级回调
    self:registerEndHandler(lCallback);
    -- 注册tab转换回调
    self:registerTabCallback(lCallbackTab);
    -- 升级数据发送回调
    self:registerUpdateSkill(lCalllbackUptate);

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/btn/imgBtnTY1.plist");

    self.m_LUIlayer = clscast(self:getSceneUIlayer(), "TouchGroup");
    -- self.m_LPlayerMoney = clscast(self:getPlayerMoney(), "DNDPlayerMoney");

    self:lInitTFBtn()
end                                                                                 

function LSkillPropSetting:lInitTFBtn()
    local pTfPanel = self.m_LUIlayer:getWidgetByName('panelTabGiftBodyBg')
    local pTfBtn = _.getButtonByName(pTfPanel, 'ButtonTFAdd')
    pTfBtn:setTag(20000)
    local onBtn = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            local tag = pSend:getTag()
            local pGotoParams = DNDGotoSceneParams:create()
            pGotoParams:setParamA(tag)
            pGotoParams:setTaskId(1)
            g_lglobal:lGotoScene(g_lglobal.SCENEID_MERGE, pGotoParams)
        end
    end
    pTfBtn:addTouchEventListener(onBtn)
end

function LSkillPropSetting:lUpdataSkill()
    local iNowId = self:getUpdataNowId();
    local nowSkill = g_lglobal:getSkillById(iNowId);
    if (nowSkill == nil) then return; end

    local nextLevel = nowSkill.level + 1;
    local updateSkill = g_lglobal:getSkillByIdAndLevel(iNowId, nextLevel);
    if (updateSkill == nil) then return; end

    local gold = updateSkill.gold;

    local pDNDAccount = g_lglobal:getAccount();
    local iMyGold = pDNDAccount:getPlayer():getPlayerGold();
    iMyGold = iMyGold - gold;
    pDNDAccount:getPlayer():setPlayerGold(iMyGold);
    local skillList = g_lglobal.iSkillList;

    cclog("更改客户端数据");
    local len = table.getn(skillList.tId);
    for i = 1, len do
        if (skillList.tId[i] == iNowId) then
            skillList.tId[i] = updateSkill.id;
            self.tUpdtaSkill[i] = updateSkill.id
            return;
        end
    end
    cclog("保存新加的技能");
    table.insert(skillList.tId, updateSkill.id);
    table.insert(self.tNowId, iNowId);
    self.tUpdtaSkill[len + 1] = updateSkill.id;
end          

function LSkillPropSetting:lRefRedDot()

    local pDNDAccount = g_lglobal:getAccount();
    local iPlayerLev = pDNDAccount:getPlayer():getPlayerCurLevel();

    if (g_lglobal.tConfig['limitSkillGift'] > iPlayerLev) then
        return;
    end

    local tab = self.m_LUIlayer:getWidgetByName('chbTabBtn3');
    local pDot;
    if (tab ~= nil) then
        pDot = tab:getChildByName('red_Imge');
    end

    local pData = LLoginDispose.new();
    pData:lTFSkillRedDot();

    if (pDot ~= nil) then pDot:setVisible(g_lglobal.isTFSkillRedDot); end

end
                                                                                                                                                 
-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_SKILL] = LSkillPropSetting;



-- endregion
