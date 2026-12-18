-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/12/1
-- 此文件由[BabeLua]插件自动生成
LSceneIsLand = class("LSceneIsLand", function()
    -- return DNDSceneIsLand:create();
    return clscast(clscast(DNDSceneIsLand:scene(g_lglobal.SCENEID_ISLAND), "CCNode"):getChildByTag(g_lglobal.SCENEID_ISLAND), "DNDSceneIsLand");
end );

local m = LSceneIsLand;

m.pUILayer = nil;
m.iUpdateSchedule = 0;
m.pPetDot = nil;
m.pActivityDot = nil;
m.pExeDot = nil;
m.pPlayerDot = nil; -- 角色红点
m.pArtifactDot = nil;   -- 神器红点
m.pLimitActivity = nil; -- 限时宝箱红点
m.tMsgUuid = { };
m.msgUuId = 0;
m.isPushTeach = true; -- 是否弹出新手教程
m.pOptenBtn = nil; -- 活动开启按钮
m.tOpenData = { }; -- 这个活动提示了多久的时间
-- 主界面图标
m.pIconLayer = nil;
-- 下载资源包界面
m.pDownloadPanel = nil; 
-- 下载资源包按钮进度条
m.pBtnProgress = nil;

-- 充值大礼
m.DLimagePath = 'imgZBTNparty.png';
m.ZPImagePath = 'imgHDqiqiu.png';

m.mUuId = 0

-- 初始化函数（lInit比C++onEnter早）
function LSceneIsLand:lInit()
    cclog("lua------------------------LSceneIsLand:lInit");
    -- 监听英雄转碎片
    self:AddNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetRoulettHeroChipOk);

    self:lSetLowDev();
end


function LSceneIsLand:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_BATTLEPVE) then
        if (buf.iSubType == BATTLEPVE_GetBuyPowerOk) then
            -- 设置邮件有附件的数量
            g_lglobal:setMailAccessoryNum(buf.iMialNum);
            g_lglobal.iPowerWidth = buf.iBuyPowerTimes;
            g_lglobal:getAccount():getPlayer():setBuyPowerTimes(g_lglobal.iPowerWidth);

            local loginDiapose = LLoginDispose.new();
            -- 红点提示初始化(新方法)
            loginDiapose:LeftRedShotShowDataNew(buf);
            -- 红点提示初始化
            loginDiapose:LSetRedDotShowData(buf);
            -- 鸡腿提示
            loginDiapose:lCountTiLiRedDot();
            -- 点石成金用来几次
            g_lglobal.iWithTiem = buf.iWithGoldTimes
            -- 购买pvp次数
            g_lglobal.iPvpWidth = buf.iWithPvpTimes;

            -- 这个 一定要在 最后面调用不要再它后面放操作---------------------------------------------------------------
            g_lglobal.isGetBaseData = true;
            self:lRefreshRedDotShow(true);
            g_lglobal.iSqStarNum = buf.iStarNum;
            self:lIsShowSQBtn(buf.iStarNum);

        end
    elseif (buf.iMainType == MAIN_TASK) then
        if (buf.iSubType == TASK_Send7DayLoginTask) then
            g_lglobal.iLoginTaskId = buf.iTaskId;
            if (buf.iTaskId > 0) then
                self:refCDlistBtn(true);
            end
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_REFCDUI);
        end
    elseif buf.iMainType == MAIN_PURCHASE then
        if buf.iSubType == PURCHASE_GetVipInfoOk then
            if (g_lglobal.pRechargeData ~= nil) then
                CC_SAFE_RELEASE(clscast(g_lglobal.pRechargeData, 'CCObject'));
                g_lglobal.pRechargeData = nil;
            end
            g_lglobal.pRechargeData = buf;
            clscast(g_lglobal.pRechargeData, 'CCObject'):retain();
        end
    elseif buf.iMainType == MAIN_PLAYER then
        if buf.iSubType == PLAYER_GetTeamInfo then
            -- 获取战队数据
            self:lWriteTeamInfo(buf);
        else
            g_lglobal:lOnReceiveInviteCallback(buf);
        end
    end
end


-- 发送获取战队信息协议
function LSceneIsLand:lSendGetTeamInfo()
    local strKey = 'GUILD_BATTLE_TEAMIDS_' .. g_lglobal:getAccount():getPlayer():getPlayerId();
    local strData = DNDUiHelper:getStringForKey(strKey);
    if strData == nil or "" == strData then
        local pData = LNetGetTeamInfoOk.new();
        lSend(pData, self, false);
    end
end

-- 将战队信息写入缓存
function LSceneIsLand:lWriteTeamInfo(buf)
    if buf.tPretendIds ~= nil then
        g_lglobal:lSetGuildFightTeamIds(buf.tPretendIds);

        --        -- 重新初始化战队战力
        --        g_lglobal:setCurFightTeam(-1);
        --        g_lglobal:initHeroFight();

        --        -- 重新初始化宠物战力
        --        g_lglobal:setCurFightPet(-1);
        --        g_lglobal:initPetFighting();
    end

    if buf.tPetIds ~= nil then
        g_lglobal:lSetTeamPetIds(buf.tPetIds);
    end

    if buf.tPetLevel ~= nil then
        g_lglobal:lSetTeamPetLevels(buf.tPetIds);
    end
end

function LSceneIsLand:lRefreshRedDotShow(isRunPet)

    -- 判断是否显示红点
    self:lIsRedDotHint();

    -- 获取cocoui层
    local pUILayer = self:getPUILayer();
    self.pUILayer = pUILayer;
    local pDNDAccount = g_lglobal:getAccount();
    local iPlayerLev = pDNDAccount:getPlayer():getPlayerCurLevel();
    -- 获取排行榜的 红点
    local pRankingDot = pUILayer:getWidgetByName('btnPaihang'):getChildByName('txtPaihang'):getChildByName('btnPaihang_red');
    if (g_lglobal.tRedDotHint['iRanking'] == 2) then
        if (pRankingDot ~= nil) then
            pRankingDot:setVisible(true);
        end
    else
        if (pRankingDot ~= nil) then
            pRankingDot:setVisible(false);
        end
    end
    -- 获取竞技场的红点
    local pPvpDot = pUILayer:getWidgetByName('btnJingJi'):getChildByName('txtJingji'):getChildByName('btnJingji_red');
    if (g_lglobal.tRedDotHint['iPvp'] == 2) then
        if (pPvpDot ~= nil) then
            pPvpDot:setVisible(true);
        end
    else
        if (pPvpDot ~= nil) then
            pPvpDot:setVisible(false);
        end
    end

    -- 获取试炼的红点
    local pExeDot = pUILayer:getWidgetByName('btnHuodong'):getChildByName('txtHuodong'):getChildByName('btnHuodong_red');
    self.pExeDot = pExeDot;
    if g_lglobal.tConfig['limitExeLevel'] <= iPlayerLev then
        if (pExeDot ~= nil) then
            pExeDot:setVisible(g_lglobal.tRedDotHint['bIsExerciseTime']);
        end
    end

    -- 获取活动的红点
    self.pActivityDot = pUILayer:getWidgetByName('btnZcHeros_0'):getChildByName('tipsZcHeros_red');

    -- 获取技能的红点
    if (g_lglobal.tConfig['limitSkillGift'] <= pDNDAccount:getPlayer():getMedalLevel()) then
        local pSkillBtn = pUILayer:getWidgetByName('btnZcjn');
        if (pSkillBtn ~= nil) then
            local pSkillDot = pSkillBtn:getChildByName('tipsZcjn_red');
            if (pSkillDot ~= nil) then
                pSkillDot:setVisible(g_lglobal.isTFSkillRedDot);
            end
        end
    end

    -- 签到红点
    self:lRefSignDot();

    -- 秘境红点
    self.pMiJingDot = pUILayer:getWidgetByName('btnMijing_red');
    if g_lglobal.tConfig['limitGveLevel'] <= iPlayerLev then
        if (self.pMiJingDot ~= nil) then
            if (g_lglobal.iMiJingTimes > 0) and g_lglobal:lIsOpenGve(false) == true then
                self.pMiJingDot:setVisible(true);
            else
                self.pMiJingDot:setVisible(false);
            end
        end
    end


    -- 首充
    if (g_lglobal.isFristPay == true) then
        self:refShouChonglistBtn();
    end


    -- 获取宠物的红点
    if (iPlayerLev >= g_lglobal.tConfig['limitPetLevel']) then
        self.pPetDot = pUILayer:getWidgetByName('btnPet'):getChildByName('txtPet'):getChildByName('btnPet_red');
        -- pet 有免费砸蛋
        local isShowPetRedDot = false;
        if (g_lglobal.tRedDotHintFunctionState['iPetFree1RefTime'] <= g_lglobal.iSysTime) and(g_lglobal.tRedDotHintFunctionState['iPetFree1Time'] > 0) then
            isShowPetRedDot = true;
        end
        if (g_lglobal.tRedDotHintFunctionState['iPetFree2RefTime'] <= g_lglobal.iSysTime) then
            isShowPetRedDot = true;
        end
        if (g_lglobal.tRedDotHintFunctionState['iPetFree3RefTime'] <= g_lglobal.iSysTime) then
            isShowPetRedDot = true;
        end
        -- 宠物派遣提示
        if (g_lglobal.tRedDotHint['iPetSentRefTime'] ~= -1 and g_lglobal.tRedDotHintFunctionState['iPetSentRefTotleTime'] <= g_lglobal.iSysTime) then
            isShowPetRedDot = true;
        end

        self.pPetDot:setVisible(isShowPetRedDot);

    end

    -- 限时宝箱红点
    self.pLimitActivity = self:lInitlimitBox();

    -- 宠物的特殊判断，要时时更新
    if (isRunPet == true) then
        self:lIsPetRedDotHint();
    end

    local pRewardDot = pUILayer:getWidgetByName('btnChouJiang_red');
    pRewardDot:setVisible(false);
    local pveProgress = g_lglobal:getAccount():getPveProgress(1);
    -- 抽奖红点提示
    if (pveProgress > g_lglobal.tConfig['limitRoulette']) then
        local rewardCount = g_lglobal:getAccount():getBagGoodsNumByShopId(926);
        if rewardCount >= 10 then
            pRewardDot:setVisible(true);
        end
    end

    -- 召唤红点
    if (pveProgress > g_lglobal.tConfig['limitPretendLevel']) then
        if (g_lglobal.tRedDotHint['iCallTime'] ~= -1) then
            if (g_lglobal.tRedDotHint['iCallTime'] <= g_lglobal.iSysTime) then
                pRewardDot:setVisible(true);
            end
        end
    end

    -- 铁匠铺红点提示
    local pBlacksmithDot = pUILayer:getWidgetByName('btnTiejiang_red');
    if (pBlacksmithDot ~= nil) then
        local isShow = pDNDAccount:isShowBlacksmithRedDot();
        pBlacksmithDot:setVisible(isShow);
    end

    -- 角色红点
    self.pPlayerDot = pUILayer:getWidgetByName('btnZcjs'):getChildByName('tipsZcjs_red');
    if self.pPlayerDot ~= nil then
        if table.length(g_lglobal.sNewWingRedDotStr) > 0 then
            self.pPlayerDot:setVisible(true);
        else
            self.pPlayerDot:setVisible(false);
        end
    end

    ---- 好友申请红点
    -- local pFriendDot = pUILayer:getWidgetByName('btnZchy'):getChildByName('tipsZchy_red');
    -- if pFriendDot then
    --    if g_lglobal:getAccount():getFriendNum() >= g_lglobal.tConfig['maxFriendCount'] then
    --        pFriendDot:setScale(0);
    --    else
    --        pFriendDot:setScale(0.8);
    --    end
    -- end

    -- 神器红点
    self.pArtifactDot = pUILayer:getWidgetByName('tipsShenqi_red');
    -- 检测神器红点
    if self:lCheckArtifactRedDot() then
        if self.pArtifactDot ~= nil then
            self.pArtifactDot:setVisible(true);
        end
    else
        if self.pArtifactDot ~= nil then
            self.pArtifactDot:setVisible(false);
        end
    end

    -- 背包红点
    local pBagBtn = pUILayer:getWidgetByName('btnZcbb');
    local pBagDot = pBagBtn:getChildByName('tipsZcbb_red');
    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();
    local pBagFill = pUILayer:getWidgetByName('btnZcbb'):getChildByName('imgMan');
    pBagBtn:removeAllNodes();
    pBagDot:setVisible(false);
    pBagFill:setVisible(false);
    -- 本地背包缓存
    if pBagDot ~= nil and bagInfo ~= nil then
        local showDot = false;
        local bagNum = 0;
        -- 找道具宝箱
        for i = 0, bagInfo.vItemId:size() -1 do
            -- 获取物品信息
            local itemInfo = g_lglobal:getOriginalGoodsById(bagInfo.vItemId[i]);

            if itemInfo ~= nil and itemInfo.bag_type == DNDScenePlayerItem.BAG_TYPE_BOX then
                showDot = true;
            end
            -- if itemInfo

            if (itemInfo ~= nil) and(itemInfo.bag_type > 0) and(bagInfo.vLastNum[i] > 0) and(bagInfo.vIsPutOn[i] == 255) then
                bagNum = bagNum + 1;
            end
        end
        -- for
        pBagDot:setVisible(showDot == true);

        local myVip = g_lglobal:getAccount():getPlayer():getVipLevel();
        local vipInfo = g_lglobal:getVipInfo(myVip);
        if (vipInfo) then
            if (bagNum >= vipInfo.maxBagNum) then
                pBagFill:setVisible(true);
                local effect = DNDUiHelper:createCCBEffect('ui_nubiao.ccbi');
                clscast(pBagBtn, 'CCNode'):addNode(clscast(effect, 'CCNode'), 0);
                pBagFill = clscast(pBagFill, 'CCNode');
                clscast(effect, 'CCNode'):setPosition(CCPoint(pBagFill:getPositionX(), pBagFill:getPositionY()));
                clscast(effect, 'CCNode'):setScale(0.85);
                clscast(pBagFill, 'CCNode'):setZOrder(2);
            end
        end
    end
end


-- 刷新签到红点提示
function LSceneIsLand:lRefSignDot()
    local pSignDot = nil;
    local pUILayer = self:getPUILayer();
    local pList = pUILayer:getWidgetByName('ListShanglan');
    if (pList ~= nil) then
        local items = clscast(pList, 'ListView'):getItems();
        local l = items:count();
        for i = 0, l - 1 do
            local node = items:objectAtIndex(i);
            local pNode = clscast(node, 'Layout');
            if (pNode:getName() == 'PanelQiandao') then
                local btn = pNode:getChildByName('btnZcQiandao');
                if (btn ~= nil) then
                    pSignDot = btn:getChildByName('btnZcQiandao_red');
                end
                break;
            end
        end
    end
    if (pSignDot) then
        local keyTime = SYSSIGNTIME .. g_lglobal:getAccount():getPlayer():getPlayerId();
        local iSignTime = DNDUiHelper:getIntegerForKey(keyTime);
        if (g_lglobal.iSysTime >= iSignTime) then
            pSignDot:setVisible(true);
        else
            pSignDot:setVisible(false);
        end
    end
end

-- 判断是否有红点提示
function LSceneIsLand:lIsRedDotHint()

    -- pvp
    local isShowPvpDot = 0;
    -- pvp 可不可以领取奖励
    isShowPvpDot = g_lglobal.tRedDotHintFunctionState['iPvpDraw'];

    -- ranking
    local isShowRankingRedDot = 0;
    -- ranking 可不可以领取奖励
    isShowRankingRedDot = g_lglobal.tRedDotHintFunctionState['iRankingDraw'];

    -- exercise
    local isShowExeRedDot = false;
    -- exercise
    if (g_lglobal.tRedDotHintFunctionState['iExeriseTime'] ~= -1 and g_lglobal.tRedDotHintFunctionState['iExeriseTime'] <= g_lglobal.iSysTime) then
        isShowExeRedDot = true;
    end
    -- refresh red dot show data
    g_lglobal.tRedDotHint['iPvp'] = isShowPvpDot;
    g_lglobal.tRedDotHint['iRanking'] = isShowRankingRedDot;
    g_lglobal.tRedDotHint['bIsExerciseTime'] = isShowExeRedDot;

    -- 天赋技能
    --    local pData = LLoginDispose.new();
    --    pData:lTFSkillRedDot()

end

function LSceneIsLand:lIsShowSQBtn(starNum)
    if self:getPUILayer() and g_lglobal.iSqStarNum ~= -1 then
        local pBtn = self:getPUILayer():getWidgetByName('btnShenqi');
        local lock = _.getImageViewByName(pBtn, 'imgZJSuo');
        if (starNum >= g_lglobal.tConfig.iSQStarNum) then
            lock:setVisible(false);
        else
            lock:setVisible(true);
        end
    end
end

function LSceneIsLand:lIsPetRedDotHint()

    local that = self;
    -- 活动红点
    local countClass = LCountRedDot.new();
    countClass:getTLData();
    countClass:refGitsData();
    countClass:countTaskOpenServeDot();

    local lUpdate = function(dt)

        -- reset
        if (g_lglobal.tRedDotHintFunctionState['iResetTime'] <= g_lglobal.iSysTime) then
            -- 重置
            that:lResetRedDotData();
            -- 刷新红点
            that:lRefreshRedDotShow(false);
            -- 设置下一次重置时间
            g_lglobal.tRedDotHintFunctionState['iResetTime'] = g_lglobal.tRedDotHintFunctionState['iResetTime'] + 24 * 3600;
            -- 重置任务
            countClass:resetTaks();
            return;
        end

        local pDNDAccount = g_lglobal:getAccount();
        local iPlayerLev = pDNDAccount:getPlayer():getPlayerCurLevel();

        ------- 活动红点 ----------
        if (that.pActivityDot ~= nil) then
            local isShow = countClass:countRewards();
            if (isShow ~= nil) then
                that.pActivityDot:setVisible(isShow);
            end
        end

        if g_lglobal.tConfig['limitGveLevel'] <= iPlayerLev then
            if (that.pMiJingDot ~= nil) then
                if (g_lglobal.iMiJingTimes > 0) and g_lglobal:lIsOpenGve(false) == true then
                    that.pMiJingDot:setVisible(true);
                else
                    that.pMiJingDot:setVisible(false);
                end
            end
        end

        -- 限时宝箱红点
        if (that.pLimitActivity ~= nil) then
            that:lRefLimitBox();
        end

        -- open 活动
        if (that.pOptenBtn ~= nil) then
            that:lRefActivityOpen();
        end

        -- 试炼
        if (g_lglobal.tRedDotHintFunctionState['iExeriseTime'] ~= -1 and g_lglobal.tRedDotHintFunctionState['iExeriseTime'] <= g_lglobal.iSysTime) then
            if (iPlayerLev >= g_lglobal.tConfig['limitExeLevel']) then
                if (that.pExeDot ~= nil) then
                    that.pExeDot:setVisible(true);
                end
            end
        end

        -- 检测翅膀红点
        if g_lglobal:getAccount():getPlayer():getVipLevel() > g_lglobal.iOldPlayerVipLevel then
            g_lglobal.iOldPlayerVipLevel = g_lglobal:getAccount():getPlayer():getVipLevel();
            -- 获取对应vip开启的翅膀
            local openWingId = -1;
            local vipInfo = g_lglobal:getVipInfo(g_lglobal.iOldPlayerVipLevel);
            -- 获取翅膀数据
            local goods = nil;
            local wingLen = g_lglobal:getOriginalNum();
            local goodsNum = g_lglobal:getOriginalNum();
            for i = 0, goodsNum do
                goods = g_lglobal:getOriginalGoodsIndex(i);
                if goods ~= nil and vipInfo ~= nil then
                    if goods.type == 8 and goods.subtype == 0 and goods.id == vipInfo.winId then
                        openWingId = goods.id;
                    end
                end
            end

            if openWingId ~= -1 then
                table.insert(g_lglobal.sNewWingRedDotStr, openWingId);
            end

        end

        -- 检测是否有显示翅膀红点
        if self.pPlayerDot ~= nil then
            if table.length(g_lglobal.sNewWingRedDotStr) > 0 then
                self.pPlayerDot:setVisible(true);
            else
                self.pPlayerDot:setVisible(false);
            end
        end


        --------- pet----------
        if (iPlayerLev < g_lglobal.tConfig['limitPetLevel']) then
            return;
        end

        local isShowPetRedDot = false;
        -- pet 有免费砸蛋
        if (g_lglobal.tRedDotHintFunctionState['iPetFree1RefTime'] <= g_lglobal.iSysTime) and(g_lglobal.tRedDotHintFunctionState['iPetFree1Time'] > 0) then
            isShowPetRedDot = true;
        end
        if (g_lglobal.tRedDotHintFunctionState['iPetFree2RefTime'] <= g_lglobal.iSysTime) then
            isShowPetRedDot = true;
        end
        if (g_lglobal.tRedDotHintFunctionState['iPetFree3RefTime'] <= g_lglobal.iSysTime) then
            isShowPetRedDot = true;
        end
        -- 宠物派遣提示
        if (g_lglobal.tRedDotHint['iPetSentRefTime'] ~= -1 and g_lglobal.tRedDotHintFunctionState['iPetSentRefTotleTime'] <= g_lglobal.iSysTime) then
            isShowPetRedDot = true;
        end

        if (isShowPetRedDot == false) then
            return;
        end

        if (that.pPetDot ~= nil) then
            that.pPetDot:setVisible(true);
        end
    end
    lUpdate();
    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(lUpdate, 1, false);
end

-- 检测神器红点
function LSceneIsLand:lCheckArtifactRedDot()
    local hasRedDot = false;
    -- 检测是否有英雄之星
    local heroStarNum = g_lglobal:getAccount():getBagGoodsNumByShopId(20008);

    if heroStarNum <= 0 then
        return hasRedDot;
    end

    -- 检测是否有能加星的神器
    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();
    -- 本地背包缓存
    if bagInfo ~= nil then
        for i = 0, bagInfo.vItemId:size() -1 do
            -- 获取物品信息
            local itemInfo = g_lglobal:getOriginalGoodsById(bagInfo.vItemId[i]);
            local startLevel = 0;
            if itemInfo ~= nil and itemInfo.type == 30 then
                -- 当前级强化信息
                local curEquipInfo = g_lglobal:getEquipmentAttrInfo(bagInfo.vStarLevel[i],
                itemInfo.type,
                itemInfo.quality,
                itemInfo.role);
                if curEquipInfo ~= nil then
                    startLevel = bagInfo.vStarLevel[i] - curEquipInfo.advanced_level;
                    if startLevel <(curEquipInfo.advanced_level - 1) * 3 then
                        hasRedDot = true;
                        break;
                    end
                end
            end


        end
    end


    return hasRedDot;
end

function LSceneIsLand:lResetRedDotData()
    -- 注册时间
    g_lglobal.iRegisterDay = g_lglobal.iRegisterDay + 1;

    -- 登入奖励
    local day = g_lglobal.iRegisterDay;
    if (g_lglobal.iRegisterDay < 7) then
        day = day + 1;
    else
        day = 8;
    end
    local taskInfo = g_lglobal:getGiftsTaskInfo(16, day);
    if taskInfo ~= nil then
        g_lglobal.iLoginTaskId = taskInfo.id;
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_REFCDUI);
    end
    local pDNDAccount = g_lglobal:getAccount();
    local iPlayerId = pDNDAccount:getPlayer():getPlayerId();
    local key = 'CD' .. iPlayerId;
    DNDUiHelper:setIntegerForKey(key, 0);

    -- pvp
    if (g_lglobal.tRedDotHintFunctionState['iPvpDraw'] > 0) then
        g_lglobal.tRedDotHintFunctionState['iPvpDraw'] = 2;
    end
    -- rank
    if (g_lglobal.tRedDotHintFunctionState['iRankingDraw'] > 0) then
        g_lglobal.tRedDotHintFunctionState['iRankingDraw'] = 2;
    end
    -- exerise
    g_lglobal.tRedDotHintFunctionState['iExeriseTime'] = 0;

    -- pet
    g_lglobal.tRedDotHintFunctionState['iPetFree1RefTime'] = 0;
    g_lglobal.tRedDotHintFunctionState['iPetFree1Time'] = 5;

    if (g_lglobal.pRechargeData ~= nil) then
        if (g_lglobal.pRechargeData.iRefTime <= g_lglobal.iSysTime) then
            g_lglobal.pRechargeData.iRefTime = g_lglobal.pRechargeData.iRefTime +(24 * 3600);
            -- 月卡
            if (g_lglobal.pRechargeData.iLastDay > 0) then
                -- 更新数据
                g_lglobal.pRechargeData.iLastDay = g_lglobal.pRechargeData.iLastDay - 1;
                if (g_lglobal.pRechargeData.iLastDay > 0) then
                    g_lglobal.pRechargeData.isDraw = true;
                else
                    g_lglobal.pRechargeData.isDraw = false;
                end
            end
            -- vip宝箱
            if (g_lglobal:getAccount():getPlayer():getVipLevel() > 0) then
                g_lglobal.pRechargeData.isVipDraw = true;
            end
        end
    end

    for k, v in pairs(self.tOpenData) do
        self.tOpenData[k] = 0;
    end

    for k, v in pairs(g_lglobal.tRankKingData) do
        for a, b in pairs(v) do
            CC_SAFE_RELEASE(clscast(b, 'CCObject'));
        end
    end
    g_lglobal.tRankKingData = { { }, { }, { }, { } };

    g_lglobal.isShowCJActivity = nil;
end

function LSceneIsLand:lGoto()
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    if (player == nil) then return; end

    local key = 'Default_name';
    local playerName = DNDUiHelper:getStringForKey(key);

    local tSceneId = { };

    local isShow = false;
    -- 推送
    if (g_lglobal.iPushGotoSceneId > 0) and(playerName == player:getPlayerName()) and(g_lglobal.iPushGotoSceneId ~= g_lglobal.SCENEID_ISLAND) then
        table.insert(tSceneId, g_lglobal.iPushGotoSceneId);
    end
    g_lglobal.iPushGotoSceneId = -1;

    -- 公告
    if (g_lglobal.isNotice == 60) then
        table.insert(tSceneId, g_lglobal.SCENEID_NOTICE);
    end

    -- 活动公告
    if (g_lglobal.isShowNotify == true) then
        table.insert(tSceneId, g_lglobal.tSceneId.SCENEID_ACTIVITYNOTICE);
        g_lglobal.isShowNotify = false
    end

    -- 次登入
    if (self:lIsCDTaksOK() == true) then
        g_lglobal.isShowLogo = true;
    end
    self.isPushTeach = true;
    if (g_lglobal.isShowLogo == false) then
        g_lglobal.isShowLogo = true;
        table.insert(tSceneId, g_lglobal.SCENEID_RESETLOGIN);
        self.isPushTeach = false;
    else
        if (g_lglobal.iRegisterDay < 7) and(g_lglobal.isGetBaseData == false) then
            g_lglobal.iLoginTaskId = -1;
        elseif g_lglobal.iRegisterDay >= 7 then
            g_lglobal.iLoginTaskId = 0;
        end
    end

    -- 签到
    if (g_lglobal.isExamineSign == false) then
        g_lglobal.isExamineSign = true;
        local pDNDAccount = g_lglobal:getAccount();
        local iPlayerLv = pDNDAccount:getPlayer():getPlayerCurLevel();
        local iPlayerId = pDNDAccount:getPlayer():getPlayerId();
        local keyTime = SYSSIGNTIME .. iPlayerId;

        local iSignTime = DNDUiHelper:getIntegerForKey(keyTime);
        if (iPlayerLv >= 2) then
            if (g_lglobal.iSysTime > iSignTime) then
                table.insert(tSceneId, g_lglobal.SCENEID_SIGNIN);
            end
        end
    end



    ---------------------------  这个是显示春节活动的界面 以后可以替换这个 <<<< 不要它的后面加参数 >>>> --------------------------
    --    for k, v in pairs(tSceneId) do
    --        if v == g_lglobal.SCENEID_SIGNIN or v == g_lglobal.SCENEID_RESETLOGIN then
    --            if (g_lglobal.tConfig.IS_SHOW_AV == true) then
    --                table.insert(tSceneId, g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASENTRANCE);
    --                break;
    --            end
    --        end
    --    end
    ---------------------------  这个是显示春节活动的界面 end --------------------------

    if (#tSceneId > 0) then
        isShow = true;
    end

    if (isShow == true) then
        local run = function()
            for k, v in pairs(tSceneId) do
                g_lglobal:addFinishTask(v, 0, 0, 1);
            end
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_PLAYERUPGRADECLOSE);
        end

        local pDelayTime = CCDelayTime:create(0.2);
        local pCallFunc = CCCallFunc:create(run);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
    end

end


function LSceneIsLand:isAddLayer(sceneId)
    if (sceneId == g_lglobal.SCENEID_THEMIDASTOUCH) or
        (sceneId == g_lglobal.SCENEID_RECHARGE) or
        (sceneId == g_lglobal.SCENEID_BUYPOWER) then
        return true;
    else
        return false;
    end
end


function LSceneIsLand:lRefDot()
    if (g_lglobal.isGetBaseData == true) then
        self:lRefreshRedDotShow(true);
    end
end

-- 地精商店huid
function LSceneIsLand:lOnSpriteShop()
    g_lglobal:lGotoScene(g_lglobal.SCENEID_SPRITEMALL, nil);
end


function LSceneIsLand:lOnEnter()

    -- pvp 用的
    self.mUuId = 0

    -- 初始化我要变强
    g_lglobal.isMyBQgotoISLan = false;

    if g_lglobal.iPlayerId == 0 then
        local iPlayerId = g_lglobal:getAccount():getPlayer():getPlayerId();
        g_lglobal.iPlayerId = iPlayerId;
    end
    g_lglobal.tRecordStreng = { index = 0, itemId = 0 };

    local onUpdateForce = function()
        local callback = function() self:lShowDownloadRes(true) end
        self:lNeedDownloadRes(callback)
    end
    -- 监听角色升级时，强制打开下载界面
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_DOWNLOAD_UPDATEFORCE, onUpdateForce))


    -- 任务框 用的值
    g_lglobal:lSetTaskValue(0);
    -- 装备成功的协议
    self:AddNetEventListener(MAIN_PLAYER, PLAYER_TakeOnEquipmentOk);
    self:AddNetEventListener(MAIN_BATTLEPVE, BATTLEPVE_GetBuyPowerOk);
    self:AddNetEventListener(MAIN_PURCHASE, PURCHASE_GetVipInfoOk);
    g_lglobal:addGetPetNetEvent();
    g_lglobal:addGetPretendNetEvent();
    -- 处理组队提示坐标
    if (g_lglobal.pParty ~= nil) then
        g_lglobal.pParty:lRefPosition(true);
    end
    self:lRefDot();
    -- local pUILayer =  clscast(self:getPUILayer(),'TouchGroup')
    self:lEquiRoceShow();
    -- 获取一些常用信息
    self:lGetBuyPowerSend();

    -- 弹出框
    self:lGoto();

    -------事件回调方法-------
    local onAvatarTouch = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local pLayer = LSceneMyInfo.new()
            local function lOnEventType(iEventType)
                if iEventType == kCCNodeOnEnter and nil ~= pLayer.lOnEnter then
                    pLayer:lOnEnter()
                elseif iEventType == kCCNodeOnExit and nil ~= pLayer.lOnExit then
                    pLayer:lOnExit()
                end
            end

            local pNode = clscast(pLayer, "CCNode")
            pNode:registerScriptHandler(lOnEventType)

            if nil ~= pLayer and nil ~= pLayer.lInit then
                pLayer:lInit()
                pLayer:lSetSuper(self)
                CCDirector:sharedDirector():getRunningScene():addChild(pNode)
            end

            --[[ local layer = LDNDLayerBossView.new()
            layer:lSetMapId(9001)
            layer:lInit()]]
        end
    end

    local pUILayer = self:getPUILayer()
    local pImgAvatar = pUILayer:getWidgetByName("imgPlayerIcon")
    pImgAvatar:setTouchEnabled(true)
    pImgAvatar:addTouchEventListener(onAvatarTouch)

    if g_lglobal.iOldPlayerVipLevel == -1 then
        g_lglobal.iOldPlayerVipLevel = g_lglobal:getAccount():getPlayer():getVipLevel();
        cclog("player vip level:" .. g_lglobal.iOldPlayerVipLevel);
    end

    g_lglobal:lOnSdkShowWidget();

    -- test console
    --    g_lglobal:lGotoScene(g_lglobal.SCENEID_CONSOLE, nil);

    self:lInitSpriteShopFlag();

    self:lInitlimitBox();

    self:lInitActivityOpen();

    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
        CCApplication:sharedApplication():callJavaMethod(-10013, 'Invitation');
    end

    self:lIsShowSQBtn(g_lglobal:getDressStarCount());

    self:lReceptionParams();

    self:lIsShowRank();

    g_lglobal:lSetIsLandHaveLayout(false);


    local iJoinMapId = g_lglobal.tConstant.AUTO_JOIN_MAP_ID;
    if iJoinMapId ~= nil and iJoinMapId > 0 then
        local test = LNetTest.new();
        test.iItemId = iJoinMapId;
        lSend(test, self, false);
    end

    -- 无差别跳转 和 多人pvp跳转
    local params = g_lglobal:getGotoSceneParams();
    if (params ~= nil) then
        if params.paramC == -10002 then
            if params.taskId == g_lglobal.tSceneId.SCENEID_LUA_UNDIF_PVP_TASK then
                self:lUndifPvpInto(g_lglobal.tSceneId.SCENEID_LUA_UNDIF_PVP)
                return
            elseif params.taskId == g_lglobal.tSceneId.SCENEID_LUA_SKILL_PVP_TASK then
                self:lOnBtnPvp()(nil, TOUCH_EVENT_ENDED)
                return
            end
        end
    end

    -- 还原防止 其他界面没有释放
    g_lglobal:lSetIsloadingScene(false)
end


function LSceneIsLand:lEquiRoceShow()
    local pDNDAccount = g_lglobal:getAccount();
    local bagInfo = pDNDAccount:getBagBaseInfo();
    if (pDNDAccount == nil) then end;
    if (pDNDAccount:getIsAllBagData() == false) then
        if (table.getn(g_lglobal.tItemId) ~= 0) and(table.getn(g_lglobal.tUnqiId) ~= 0) then
            local equiHint = function()
                -- self:lLoginEquiHint();
                local equiHint = LEquiHint.new();
                equiHint:lLoginEquiHint(self, 0);
            end
            local pDelayTime = CCDelayTime:create(0.2);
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
            equiHint:lEquiHint(self, 0);
        end
        g_lglobal.tItemId = { };
        g_lglobal.tUnqiId = { };
        local pDelayTime = CCDelayTime:create(0.3);
        local pCallFunc = CCCallFunc:create(equiHint);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
    end
end

function LSceneIsLand:lOnExitFromC()
    xpcall( function()
        if g_lglobal.pTouch == nil and g_lglobal.pTouchObj ~= nil then
            local pTouch = g_lglobal.pTouchObj:getTouch(0);
            if nil ~= pTouch then
                g_lglobal.pTouch = pTouch;
                pTouch:retain();
            end
        end
    end ,
    function()
        cclog("LSceneIsLand:lOnExitFromC ...");
    end );

    return g_lglobal.tConstant.NOT_IMPL
end

function LSceneIsLand:lOnExit()

    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
    end
    g_lglobal.bIsShowHint = false;
    clscast(self, 'CCNode'):removeChildByTag(198, true);
    self:removeNetEventListener(MAIN_PLAYER, PLAYER_TakeOnEquipmentOk);
    self:removeNetEventListener(MAIN_BATTLEPVE, BATTLEPVE_GetBuyPowerOk);
    self:removeNetEventListener(MAIN_TASK, TASK_Send7DayLoginTask);
    self:removeNetEventListener(MAIN_PURCHASE, PURCHASE_GetVipInfoOk);

    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    self.tMsgUuid = { };

    -- 处理组队提示坐标
    if (g_lglobal.pParty ~= nil) then
        g_lglobal.pParty:lRefPosition(true);
    end

    g_lglobal:removeGetPetNetEvent();
    g_lglobal:removeGetPretendNetEvent();

    g_lglobal:lOnSdkHideWidget();

    self:lClearNpc();
    CC_SAFE_RELEASE(clscast(self.pIconLayer, 'CCObject'))

    if nil ~= self.pDownloadPanel then
        --        _.removeFromParentAndCleanup(self.pDownloadPanel)
        CC_SAFE_RELEASE(clscast(self.pDownloadPanel, 'CCObject'))
        self.pDownloadPanel = nil
        g_lglobal:setTouchLayerIsTouch(true)
    end

    g_lglobal:lSetIsLandHaveLayout(false);
end

function LSceneIsLand:lRefreshAvatar(avatarName)
    cclog("LSceneIsLand:lRefreshAvatar( %s  )", avatarName)
    self:refreshAvatar(avatarName);
end

LSceneList[g_lglobal.SCENEID_ISLAND] = LSceneIsLand;
-- endregion

function LSceneIsLand:lGetBuyPowerSend()
    -- 清空推送消息
    local pData = DNDPush:sharePush();
    if (pData == nil) then return; end
    local push = clscast(pData, 'DNDPush');
    push:cancalAllLocalNotifications();

    if (g_lglobal.isGetBaseData == false) then

        g_lglobal.bIsCheckDown = nil;

        -- 如果发现有充值数据，发送给服务器，发三次
        local sharedUserObj = CCUserDefault:sharedUserDefault();
        local strPayId = sharedUserObj:getStringForKey('PAY_TID');
        if strPayId ~= nil and strPayId ~= "" then
            local strAuthKey = sharedUserObj:getStringForKey('PAY_AUTHKEY');
            local strItemId = sharedUserObj:getStringForKey('PAY_ITEMID');
            local strPurchaseData = sharedUserObj:getStringForKey('PAY_PURCHASE_DATA');

            local pData = LNetIosPay.new();
            pData.transationId = strPayId;
            pData.authKey = strAuthKey;
            pData.itemId = tonumber(strItemId);
            pData.purchaseData = strPurchaseData

            lSend(pData, self, false);
        end

        local pData = LNetGetBaseState.new();
        lSend(pData, self, false);

        -- 发送获取战队信息
        self:lSendGetTeamInfo();

        if (g_lglobal.iRegisterDay < 7) then
            self:AddNetEventListener(MAIN_TASK, TASK_Send7DayLoginTask);
            g_lglobal.iLoginTaskId = -1;
        end

        if (g_lglobal:getAccount():getPlayer():getVipLevel() > 0) then
            if (g_lglobal.pRechargeData == nil) then
                local pData = LNetGetRechargeInfo.new();
                lSend(pData, self, false);
            end
        end

        -- 地区
        _.scheduleOnce(self, function()
            if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
                CCApplication:sharedApplication():callJavaMethod(-10010, "area");
            elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
                -- 安卓接口
                -- CCApplication:sharedApplication():callJavaMethod(20, "");
            end
            -- 发送区
            local pNet = LNetArea.new();
            local sArea = g_lglobal:lGetLoaclAreaCode();
            local isHave = g_lglobal.lGetAreaIsExist(sArea);
            if isHave == false then
                sArea = 'DEF';
            end
            pNet.sArea = sArea;
            lSend(pNet, self, false);
        end , 1)
    end

    --    if (g_lglobal.isCheckoutBageData == true) then
    --        local pDNDAccount = g_lglobal:getAccount();
    --        if (pDNDAccount:getIsAllBagData() == false) then return; end

    --        local pData = lNetPlayerCheckPlayerItem.new();
    --        local data = pDNDAccount:getBageCheckoutData();
    --        pData.iSumLastNum = data.iSumLastNum;
    --        pData.iSumTypeNum = data.iSumTypeNum;
    --        pData.iSumStarLevNum = data.iSumStarLevNum;
    --        pData.iSumProficiency = data.iSumProficiency;
    --        pData.iSumAtk = data.iSumAtk;
    --        pData.iSumDef = data.iSumDef;
    --        pData.iSumHp = data.iSumHp;
    --        pData.iSumCrit = data.iSumCrit;
    --        pData.iSumCritRate = data.iSumCritRate;
    --        lSend(pData, self, false);
    --        g_lglobal.isCheckoutBageData = false;
    --    end

end

function LSceneIsLand:lSetLowDev()
    if (g_lglobal.isJudgeDev == false) then
        g_lglobal.isJudgeDev = true;
        g_lglobal.isLowDev = CCDirector:sharedDirector():isLowDev();
    end

    local key = 'isLowDev';
    local n = CCUserDefault:sharedUserDefault():getIntegerForKey(key);
    if (n == 1) then
        CCDirector:sharedDirector():setIsLowDev(false);
    elseif (n == 2) then
        CCDirector:sharedDirector():setIsLowDev(true);
    end
end

-- 竞技入口点击回调
-- function LSceneIsLand:lOnAthleticsBtnClick()
--    g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_NEW_PVP, nil);
-- end

-- 刷新次登入的红点
function LSceneIsLand:refCDlistBtn(isShow)
    local pList = self.pUILayer:getWidgetByName('ListShanglan');
    if (pList ~= nil) then
        local items = clscast(pList, 'ListView'):getItems();
        local l = items:count();
        for i = 0, l - 1 do
            local node = items:objectAtIndex(i);
            local pNode = clscast(node, 'Layout');
            if (pNode:getName() == 'PanelCideng') then
                local btn = pNode:getChildByName('btnZcCideng');
                if (btn ~= nil) then
                    local pDot = btn:getChildByName('btnCideng_red');
                    if (pDot ~= nil) then
                        if (isShow == true) then
                            pDot:setVisible(true);
                        else
                            pDot:setVisible(false);
                        end
                    end
                end
                break;
            end
        end
    end
end

function LSceneIsLand:refShouChonglistBtn()
    if (g_lglobal.tConfig.isShowPretend == true) then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/main/imgBtnZ1.plist");
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/main/imgBtnZ2.plist");
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgHDicons.plist");
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgHDicons2.plist");
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgNormal01.plist");
        self:removelistBtn('PanelChongzhi');
        self:refShouChongGift();
        g_lglobal.isFristPay = false;
    end
end

function LSceneIsLand:lGetBtnFromListBtn(name)
    local pList = self:getPUILayer():getWidgetByName('ListShanglan');
    if (pList ~= nil) then
        local items = clscast(pList, 'ListView'):getItems();
        local l = items:count();
        for i = 0, l - 1 do
            local node = items:objectAtIndex(i);
            local pNode = clscast(node, 'Layout');
            if (pNode:getName() == name) then
                return pNode
            end
        end
    end

    return nil
end

function LSceneIsLand:removelistBtn(name)
    self.pUILayer = self:getPUILayer();
    local index = -1;
    local pList = self.pUILayer:getWidgetByName('ListShanglan');
    if (pList ~= nil) then
        local items = clscast(pList, 'ListView'):getItems();
        local l = items:count();
        for i = 0, l - 1 do
            local node = items:objectAtIndex(i);
            local pNode = clscast(node, 'Layout');
            if (pNode:getName() == name) then
                index = i;
                break;
            end
        end
    end

    if (index >= 0) then
        clscast(pList, 'ListView'):removeItem(index);
        if (name == 'PanelJiangli') then
            self:lAddChongZi();
        end
    end

end


-- lua 的重置场景
function LSceneIsLand:lRestScene()
    local pUILayer = self:getPUILayer();
    local pListBtn = pUILayer:getWidgetByName('ListShanglan');
    if (pListBtn:getTag() ~= g_lglobal:getAccount():getPlayer():getPlayerId()) then
        self:lLoadBtnList();
    else
        self:lRestBtn();
    end

    -- 下载资源包按钮
    self:lCheckDownloadRes();

    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_ACTIVITY_UPGRADE and g_lglobal:getOptionsTeachStep() == 2) then
        local pBtnTask = pUILayer:getWidgetByName('btnZcrw');
        pBtnTask:removeNodeByTag(9999);
    end

end

-- 初始化地精商店旗帜
function LSceneIsLand:lInitSpriteShopFlag()
    local pUILayer = self:getPUILayer();
    if pUILayer == nil then
        return;
    end
    -- 旗帜按钮
    local flagBtn = clscast(pUILayer:getWidgetByName('btnKong1'), 'Button');
    local onFlagBtnClick = self:lOnFlagBtnClick();
    flagBtn:addTouchEventListener(onFlagBtnClick)
end

-- 显示和隐藏地精商店旗帜
function LSceneIsLand:lToggleViewSpriteFlag(isView)

    local pUILayer = self:getPUILayer();
    if pUILayer == nil then
        return;
    end
    -- 旗帜按钮
    local flagBtn = clscast(pUILayer:getWidgetByName('btnKong1'), 'Button');

    if isView == true then
        flagBtn:setVisible(true);
        flagBtn:setTouchEnabled(true);
    else
        flagBtn:setVisible(false);
        flagBtn:setTouchEnabled(false);
    end
end

-- 关闭按钮回调
function LSceneIsLand:lOnFlagBtnClick()
    return function(pSender, eventType)
        DNDUiHelper:toggleBtnBgShowHide(pSender, eventType);
        if (eventType == TOUCH_EVENT_ENDED) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_SPRINE_SHOP_CLOSE_TIP"), 2);
        end
    end
end

-- 重置了首充的按钮
function LSceneIsLand:lRestBtn()

    local pList = self.pUILayer:getWidgetByName('ListShanglan');
    if (pList ~= nil) then
        local items = clscast(pList, 'ListView'):getItems();
        local l = items:count();
        for i = 0, l - 1 do
            local node = items:objectAtIndex(i);
            local pNode = clscast(node, 'Layout');
            if (pNode:getName() == 'PanelJiangli') then
                local btn = pNode:getChildByName('btnZcJiangli');
                local effect = DNDUiHelper:createCCBEffect('UI_Shouchong.ccbi');
                if (effect ~= nil) and(btn ~= nil) then

                    if (pNode:getNodeByTag(999) ~= nil) then
                        pNode:removeNodeByTag(999);
                    end

                    pNode:addNode(clscast(effect, 'CCNode'), 0, 999);
                    effect:setPosition(CCPoint(btn:getPositionX(), btn:getPositionY()));
                end
                break;
            end
            if (pNode:getName() == 'PanelChongzhi') then
                local btn = pNode:getChildByName('btnZcChongzhi');
                local effect = DNDUiHelper:createCCBEffect('UI_Shouchong.ccbi');
                if (effect ~= nil) and(btn ~= nil) then

                    if (pNode:getNodeByTag(999) ~= nil) then
                        pNode:removeNodeByTag(999);
                    end

                    pNode:addNode(clscast(effect, 'CCNode'), 0, 999);
                    effect:setPosition(CCPoint(btn:getPositionX(), btn:getPositionY()));
                end
                break;
            end
        end
    end

end

-- 加充值按钮
function LSceneIsLand:lAddChongZi()

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/main/imgBtnZ1.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/main/imgBtnZ2.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgHDicons.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgHDicons2.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgNormal01.plist");

    local pUILayer = self:getPUILayer();
    local pListBtn = pUILayer:getWidgetByName('ListShanglan');
    pListBtn = clscast(pListBtn, 'ListView');

    self:removelistBtn('PanelChongzhi');

    local onBtn = function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local sdkMode = g_lglobal.tSDKConfig.SDK_MODE;
        if (sdkMode == "VN") then
            g_lglobal:lOnSdkPayment();
        else
            local sceneId = pSend:getTag();
            g_lglobal:lGotoScene(sceneId, nil);
        end

    end

    -- 充值
    local pBtnCZPanelClone = pUILayer:getWidgetByName('PanelChongzhi');
    local pBtnCzPanel = pBtnCZPanelClone:clone();
    local pBtncz = pBtnCzPanel:getChildByName('btnZcChongzhi');
    pBtncz:setTouchEnabled(true);
    pBtncz:addTouchEventListener(onBtn);

    pBtncz:setTag(g_lglobal.SCENEID_RECHARGE);

    -- 特效
    local effect = DNDUiHelper:createCCBEffect('UI_Shouchong.ccbi');
    if (effect ~= nil) then
        clscast(pBtnCzPanel, 'Layout'):addNode(clscast(effect, 'CCNode'), 0, 999);
        effect:setPosition(CCPoint(pBtncz:getPositionX(), pBtncz:getPositionY()));
    end

    pListBtn:insertCustomItem(pBtnCzPanel, 0);

end

function LSceneIsLand:lLoadBtnList()
    local pUILayer = self:getPUILayer();
    local pListBtn = pUILayer:getWidgetByName('ListShanglan');
    pListBtn = clscast(pListBtn, 'ListView');
    pListBtn:removeAllItems();
    pListBtn:setTag(g_lglobal:getAccount():getPlayer():getPlayerId());

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/main/imgBtnZ1.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/main/imgBtnZ2.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgHDicons.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgHDicons2.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgNormal01.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_NORMAL_PATH .. "imgTujingIcon.plist");

    local onBtn = function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local sceneId = pSend:getTag();

        if (g_lglobal.SCENEID_SIGNIN == sceneId and g_lglobal:getIsNewMustTeach() and g_lglobal:getOptionsTeachStep() == 2 and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_TEACH_SIGNIN) then
            pUILayer:removeChildByTag(9799, true)
        end
        g_lglobal:lGotoScene(sceneId, nil);

        if (sceneId == g_lglobal.SCENEID_RESETLOGIN) then
            g_lglobal:lSetTaskValue(1);
        end

        if sceneId == g_lglobal.SCENEID_FIRSTRECHARGE then
            local key = "WRITE_SC_TIEM_" .. g_lglobal:getAccount():getPlayer():getPlayerId();
            local time = DNDUiHelper:getIntegerForKey(key, 0);
            if g_lglobal.iSysTime > time then
                local node = pSend:getParent():getNodeByTag(999);
                if node then
                    clscast(node, 'DNDSprite'):runAnimationsForSequenceNamed(DYMAMIC_CCBI_BOX_SEQ);
                end
            end
            local pNode = LLoginDispose.new();
            DNDUiHelper:setIntegerForKey(key, pNode:lCountRefTimes());
        end

    end

    -- 首充
    if (g_lglobal:getAccount():getPlayer():getVipLevel() == 0) and(g_lglobal.tConfig.isShowPretend == true) then
        local pBtnShouChongPanelClone = pUILayer:getWidgetByName('PanelJiangli');
        local pBtnShouChongPanel = pBtnShouChongPanelClone:clone();
        local pBtnShouChong = pBtnShouChongPanel:getChildByName('btnZcJiangli');
        pBtnShouChong:setTouchEnabled(true);
        pBtnShouChong:setTag(g_lglobal.SCENEID_FIRSTRECHARGE);

        local effect = DNDUiHelper:createCCBEffect('UI_Shouchong.ccbi');
        if (effect ~= nil) then
            clscast(pBtnShouChongPanel, 'Layout'):addNode(clscast(effect, 'CCNode'), 0, 999);
            effect:setPosition(CCPoint(pBtnShouChong:getPositionX(), pBtnShouChong:getPositionY()));

            local key = "WRITE_SC_TIEM_" .. g_lglobal:getAccount():getPlayer():getPlayerId();
            local time = DNDUiHelper:getIntegerForKey(key, 0);
            if g_lglobal.iSysTime > time then
                clscast(effect, 'DNDSprite'):runAnimationsForSequenceNamed(STATIC_CCBI_BOX_SEQ);
            end
        end

        pBtnShouChong:addTouchEventListener(onBtn);
        pListBtn:pushBackCustomItem(pBtnShouChongPanel);
    else
        self:lAddChongZi();
    end

    -- 签到
    local pBtnSignPanelClone = pUILayer:getWidgetByName('PanelQiandao');
    local pBtnSignPanel = pBtnSignPanelClone:clone();
    local pBtnSign = pBtnSignPanel:getChildByName('btnZcQiandao');
    pBtnSign:setTouchEnabled(true);
    pBtnSign:setTag(g_lglobal.SCENEID_SIGNIN);
    pBtnSign:addTouchEventListener(onBtn);
    pListBtn:pushBackCustomItem(pBtnSignPanel);

    --    -- 活动
    --    local pBtnHuoDongPanelClone = pUILayer:getWidgetByName('PanelHuodong');
    --    local pBtnHuoDongPanel = pBtnHuoDongPanelClone:clone();
    --    local pBtnHuoDong = pBtnHuoDongPanel:getChildByName('btnZcHuodong');
    --    pBtnHuoDong:setTouchEnabled(true);
    --    pBtnHuoDong:setTag(g_lglobal.SCENEID_ACTIVITY);
    --    pBtnHuoDong:addTouchEventListener(onBtn);
    --    pListBtn:pushBackCustomItem(pBtnHuoDongPanel);

    if (g_lglobal.iRegisterDay < 7) and(g_lglobal.tConfig.isOpenDenngRu == true) then
        -- 送礼
        local pBtnShongLiPanelClone = pUILayer:getWidgetByName('PanelCideng');
        local pBtnShongLiPanel = pBtnShongLiPanelClone:clone();
        local pBtnShongLi = pBtnShongLiPanel:getChildByName('btnZcCideng');
        pBtnShongLi:setTouchEnabled(true);
        pBtnShongLi:setTag(g_lglobal.SCENEID_RESETLOGIN);
        pBtnShongLi:addTouchEventListener(onBtn);
        pListBtn:pushBackCustomItem(pBtnShongLiPanel);
    end

    -- 变强
    --    local pBtnBQPanlenClone = pUILayer:getWidgetByName('PanelBianqiang');
    --    local pBtnBQPanlen = pBtnBQPanlenClone:clone();
    --    local pBtnBQ = pBtnBQPanlen:getChildByName('btnZcBianqiang');
    --    pBtnBQ:setTouchEnabled(true);
    --    pBtnBQ:setTag(g_lglobal.SCENEID_MYGOTOSTRENGTHEN);
    --    pBtnBQ:addTouchEventListener(onBtn);
    --    pListBtn:pushBackCustomItem(pBtnBQPanlen);

    -- 商店
    local pBtnShopPanlenClone = pUILayer:getWidgetByName('PanelShop');
    local pBtnShopPanlen = pBtnShopPanlenClone:clone();
    local pBtnShop = pBtnShopPanlen:getChildByName('btnShop');
    pBtnShop:setTouchEnabled(true);
    pBtnShop:setTag(g_lglobal.SCENEID_SHOPMENU);
    pBtnShop:addTouchEventListener(onBtn);
    pListBtn:pushBackCustomItem(pBtnShopPanlen);

    ----------------------- 动态按钮
    if g_lglobal.tConfig.IS_SHOW_AV == true then
        self:lLoadDynamicBtn();
    else
        self:lLoadDynamicBtnOnly();
    end

    if g_lglobal.tConfig.IS_SHOW_PD then
        -- 排灯节
        local pBtnPaiDeng = pBtnSignPanelClone:clone();
        local pBtnDeng = pBtnPaiDeng:getChildByName('btnZcQiandao');
        pBtnDeng:setTouchEnabled(true);
        pBtnDeng:setTag(g_lglobal.tSceneId.SCENEID_LUA_NEWROULETTEL);
        pBtnDeng:addTouchEventListener(onBtn);
        local pBtnDengName = _.getLabelBMFontByName(pBtnDeng, 'fnt')
        pBtnDengName:setText(g_lglobal:getClientText("E_PAI_DENG"))
        clscast(pBtnDeng, 'Button'):loadTextureNormal(self.ZPImagePath, UI_TEX_TYPE_PLIST);
        pListBtn:pushBackCustomItem(pBtnPaiDeng);
    end

    if (g_lglobal.iUndifPvpLeftTime - g_lglobal.iSysTime) > 0 then
        -- 无差别
        local pBtnPvpDeng = pBtnSignPanelClone:clone();
        local pBtnPvp = pBtnPvpDeng:getChildByName('btnZcQiandao');
        pBtnPvp:setTouchEnabled(true);
        pBtnPvp:setTag(g_lglobal.tSceneId.SCENEID_LUA_UNDIF_PVP);
        pBtnPvp:addTouchEventListener(self:lUndifPvpBtn());
        local pBtnPvpName = _.getLabelBMFontByName(pBtnPvp, 'fnt')
        pBtnPvpName:setText(g_lglobal:getClientText("E_UNDIF_PVP_NAME"))
        clscast(pBtnPvp, 'Button'):loadTextureNormal('imgTJ_pvpjf.png', UI_TEX_TYPE_PLIST);
        pListBtn:pushBackCustomItem(pBtnPvpDeng);
    end
end

-- vn +18 提示按钮
function LSceneIsLand:lAddVnAgeTitle()
    local pUILayer = self:getPUILayer();
    local pAvatarPanel = pUILayer:getWidgetByName('panelTouxiangdi');
    local pBtnSignPanelClone = pUILayer:getWidgetByName('PanelQiandao');

    local pBtnAgePanel = pBtnSignPanelClone:clone();
    local pBtnAge = pBtnAgePanel:getChildByName('btnZcQiandao');
    pBtnAge:setTouchEnabled(true);
    pBtnAge:addTouchEventListener(self:lOnAgeBtn());
    local pBtnAgeName = _.getLabelBMFontByName(pBtnAge, 'fnt')
    pBtnAgeName:setVisible(false)
    clscast(pBtnAge, 'Button'):loadTextureNormal(UI_NORMAL_PATH .. 'img_18sui.png');
    _.addChild(pAvatarPanel, pBtnAgePanel, 20)
    _.setPosition(pBtnAgePanel, ccp(30, -30))
    _.setScale(pBtnAgePanel, 0.7)
end

-- vn +18 提示按钮
function LSceneIsLand:lOnAgeBtn()
    return function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local pGotoParams = DNDGotoSceneParams:create()
        pGotoParams:setParamA(28)
        g_lglobal:lGotoScene(g_lglobal.SCENEID_PKBOOSEXPLAIN, pGotoParams)
    end
end

-- 加载ui
function LSceneIsLand:lLoadUI()
    local pUILayer = self:getPUILayer();
    -- 活动按钮
    local pHouDong = pUILayer:getWidgetByName('btnZcHeros_0');
    pHouDong:setTouchEnabled(true);
    pHouDong:addTouchEventListener(self:onHongDong());


    -- 天梯按钮
    local pTianTi = pUILayer:getWidgetByName('btnTianti');
    pTianTi:setTouchEnabled(true);
    pTianTi:addTouchEventListener(self:onTianTi());

    -- 竞技场
    local pPvpBtn = pUILayer:getWidgetByName('btnJingJi')

    local pBtnSQ = self:getPUILayer():getWidgetByName('btnShenqi');
    pBtnSQ:setVisible(true);
    pBtnSQ:setTouchEnabled(true);

    if (g_lglobal.tConfig.isShowPretend == true) then
        -- 秘境
        local pGVE = pUILayer:getWidgetByName('btnMiJing');
        pGVE:addTouchEventListener(self:lOnBtnGve());

        -- boos
        local pBoos = pUILayer:getWidgetByName('btnBoss');
        pBoos:addTouchEventListener(self:lOnBtnBoos());

        -- 商店
        local pShop = pUILayer:getWidgetByName('btnShop');
        pShop:addTouchEventListener(self:lOnBtnShop());

        -- 宠物
        local pPet = pUILayer:getWidgetByName('btnPet');
        pPet:addTouchEventListener(self:lOnBtnPet());

        -- 英雄
        local pHero = pUILayer:getWidgetByName('btnZcHeros');
        pHero:addTouchEventListener(self:lOnBtnHero());

        -- 公会
        local pGouild = pUILayer:getWidgetByName('btnGonghui');
        pGouild:addTouchEventListener(self:lOnBtnGouild());

        -- 竞技场
        pPvpBtn:setVisible(true);
        pPvpBtn:setTouchEnabled(true);
        pPvpBtn:addTouchEventListener(self:lOnBtnPvp())
    else
        pPvpBtn:setTouchEnabled(false)
        pPvpBtn:setVisible(false)
        pBtnSQ:setVisible(false);
        pBtnSQ:setTouchEnabled(false);
    end

    if g_lglobal.tSDKConfig.SDK_MODE == 'VN' then
        -- vn +18 提示按钮
        self:lAddVnAgeTitle()
    end
end

function LSceneIsLand:lCheckDownloadRes()
    local iLimit = nil ~= g_lglobal.tSDKConfig.SDK_SHOW_DOWNLOAD and g_lglobal.tSDKConfig.SDK_SHOW_DOWNLOAD or 0
    if iLimit <= 0 then return end

    local isCheck = false

    local callback = function()
        if true == isCheck then return end
        isCheck = true

        local btn = self:lGetBtnFromListBtn('PanelDownload')

        if nil == btn then
            -- 主界面图标
            self.pIconLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_zhujie_tubiao.json")
            self.pIconLayer:retain()
            local panel = _.getPanelByName(self.pIconLayer, 'PanelDownload'):clone()
            local pListBtn = clscast(self:getPUILayer():getWidgetByName('ListShanglan'), 'ListView')
            pListBtn:pushBackCustomItem(panel);
            self.pBtnProgress = clscast(UIHelper:seekWidgetByName(panel, "ProgressBar_3"), 'LoadingBar')
            self.pBtnProgress:getParent():setVisible(false)
            self.pBtnProgress:setPercent(10)

            local onBtnClick = function(pSender, iType)
                DNDUiHelper:toggleBtnBgShowHide(pSender, iType)
                if iType ~= TOUCH_EVENT_ENDED then return end

                if nil == self.pDownloadPanel or nil == _.getParent(self.pDownloadPanel) then
                    self:lShowDownloadRes(hasLimit)
                else
                    self.pDownloadPanel:lShow()
                end
            end

            local btnDownload = _.getButtonByName(panel, 'btnZcChongzhi')
            btnDownload:setTouchEnabled(true)
            btnDownload:addTouchEventListener(onBtnClick)
            g_lglobal.isHaveDownLoadBtn = true;
        end

        -- 等级超过上限，强制显示
        local hasLimit = g_lglobal:getAccount():getPlayer():getPlayerCurLevel() >= iLimit
        if true == hasLimit then
            self:lShowDownloadRes(true)
        end
    end

    -- 检查是否需要下载
    _.scheduleOnce(self, function() self:lNeedDownloadRes(callback) end, 0.1)
end

function LSceneIsLand:lShowDownloadRes(isForceUpdate)
    if nil == self.pBtnProgress then
        self:lCheckDownloadRes()
        return
    end

    local onDownloadComplete = function()
        self:removelistBtn("PanelDownload")
    end

    CC_SAFE_RELEASE(clscast(self.pDownloadPanel, 'CCObject'))
    self.pDownloadPanel = LDownloadResView.new()
    self.pDownloadPanel.isForceUpdate = isForceUpdate
    self.pDownloadPanel.downloadComplete = onDownloadComplete
    self.pDownloadPanel.pBtnProgress = self.pBtnProgress
    self.pDownloadPanel:lInit(true)
    local pNode = clscast(self.pDownloadPanel, 'CCNode')
    pNode:retain()
    CCDirector:sharedDirector():getRunningScene():addChild(pNode, 999)
    self.pDownloadPanel:lInitMsg()

    if true == g_lglobal:lGetIsBgDownload() then
        local iPer = self.pBtnProgress:getPercent()
        self.pDownloadPanel.iBtnPercent = iPer
    end
end

function LSceneIsLand:lNeedDownloadRes(callback)
    if true == g_lglobal:lGetIsBgDownload() or g_lglobal.bIsCheckDown ~= nil then return end
    local tmpPanel = LDownloadResView.new()
    clscast(tmpPanel, 'CCObject'):retain()
    tmpPanel:lInit(false)

    local isNeedDownload = false
    local checkCallback = function(isNeed)
        if true == isNeed and nil ~= callback then
            callback()
        else
            g_lglobal.bIsCheckDown = true;
            -- 防止上次在解压缩时关掉了游戏，解压不成功的问题
            local pDown = LDownloadResView.new()
            _.setScale(pDown, 0)
            pDown:lInit(true)
            pDown.isCheckUnZip = true
            pDown:lSendDownloadMsg(pDown.PROCESS_START, pDown.FILE_NAME, pDown.PHPFILE_NAME)
            CCDirector:sharedDirector():getRunningScene():addChild(clscast(pDown, 'CCNode'), 999)
        end

        tmpPanel:lOnExit()
        CC_SAFE_RELEASE(clscast(tmpPanel, 'CCObject'))
        tmpPanel = nil
    end

    tmpPanel:lCheckNeedDownload(checkCallback)
end

-- 活动触发
function LSceneIsLand:onHongDong()
    return function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        g_lglobal:lGotoScene(g_lglobal.SCENEID_ACTIVITY, nil);
    end
end

-- 天梯触发
function LSceneIsLand:onTianTi()
    return function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) or self:getIsLockTouch() == true then return; end
        if (g_lglobal.tConfig.isShowPretend == false) then
            local playerLevle = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();
            if (playerLevle < g_lglobal.tConfig.limitKingPvpLevel) then
                local str = string.format(g_lglobal:getClientText("E_KING_PVP"), g_lglobal.tConfig.limitKingPvpLevel);
                DNDUiHelper:showMessage(str)
                return;
            end
        end
        -- 删除新手引导箭头
        local pUILayer = self:getPUILayer();
        if (g_lglobal:getIsNewMustTeach() and g_lglobal:getOptionsTeachStep() == 2 and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_HIGH_LADDER) then
            pUILayer:removeChildByTag(9799, true)
        end

        g_lglobal:lGotoScene(g_lglobal.SCENEID_KINGPVP, nil);
    end
end

-- 刷新按钮
function LSceneIsLand:lRefLock()
    local pUILayer = self:getPUILayer();
    if pUILayer == nil then return; end
    local playerLevle = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();

    -- 天梯按钮
    local pTianTi = pUILayer:getWidgetByName('btnTianti');
    local pTianTiSou = _.getImageViewByName(pTianTi, 'imgZJSuo');

    if (playerLevle < g_lglobal.tConfig.limitKingPvpLevel) then
        pTianTiSou:setVisible(true);
    else
        pTianTiSou:setVisible(false);
    end

    -- 天梯按钮
    local pPvpBtn = pUILayer:getWidgetByName('btnJingJi');
    local pPvpBtnSou = _.getImageViewByName(pPvpBtn, 'imgZJSuo');
    pPvpBtnSou:setScale(0)

    local run = function()
        pPvpBtnSou:setScale(1)
        if (playerLevle < g_lglobal.tConfig.limitNewPvpLevel) then
            pPvpBtnSou:setVisible(true);
        else
            pPvpBtnSou:setVisible(false);
        end
    end
    _.scheduleOnce(self, run, 0.1)
end

function LSceneIsLand:lIsCDTaksOK()
    if (g_lglobal.tConfig.isOpenDenngRu == false) then
        return true;
    end

    if (g_lglobal.iRegisterDay > 6) then
        return true;
    end
    local pDNDAccount = g_lglobal:getAccount();
    local iPlayerId = pDNDAccount:getPlayer():getPlayerId();
    local key = 'CD' .. iPlayerId;
    local time = DNDUiHelper:getIntegerForKey(key);
    if (g_lglobal.iSysTime <= time) then
        return true;
    else
        return false;
    end
end

function LSceneIsLand:lGetIsTeach()
    return self.isPushTeach;
end

-- 点击排行榜
function LSceneIsLand:lOnRankList()
    if (g_lglobal.tRedDotHintFunctionState['iRankingDraw'] == 2) then
        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:getGotoSceneParams().taskId = -3;
        g_lglobal:lGotoScene(g_lglobal.SCENEID_RANKINGS, pGotoParams);
    else
        g_lglobal:lGotoScene(g_lglobal.SCENEID_RANKINGS, nil);
    end
end

-- 加载 npc
function LSceneIsLand:lLoadNpc(isSaveScene)
    self:lShowLaoTT(true);
    self:lShowApple(true);
    self:lShowXMflag(true);
end

-- 活动 圣诞老人
function LSceneIsLand:onChristmaseBtn()
    return function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASENTRANCE, nil);
        g_lglobal:lSetIsShowActivity();
    end
end

-- 清楚Npc
function LSceneIsLand:lClearNpc()
    self:lShowLaoTT(false);
    self:lShowApple(false);
    self:lShowXMflag(false);
end


-- 限时折扣
function LSceneIsLand:lInitlimitBox()
    local pUILayer = self:getPUILayer();
    local pZcZhe = pUILayer:getWidgetByName('btnZcZhe');
    pZcZhe:setEnabled(false);

    if g_lglobal.tLimitActivity == nil then return nil; end

    for k, v in pairs(g_lglobal.tLimitActivity.tLeftTime) do
        if (v - g_lglobal.iSysTime) > 0 then
            pZcZhe:setEnabled(true);
            break;
        end
    end

    local pImageItem = _.getImageViewByName(pZcZhe, 'imgKuang');
    pImageItem:setTag(-1);
    pImageItem:setEnabled(false);

    local onZcZhe = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        local item = _.getImageViewByName(pSend, 'imgKuang');
        if (item:getTag() == -1) then
            item:setEnabled(true);
            item:setVisible(true);
            item:setTag(0);
            self:lShowLimitBox();
        else
            item:setEnabled(false);
            item:setTag(-1);
        end

    end

    pZcZhe:addTouchEventListener(onZcZhe);

    if pZcZhe:isEnabled() == false then return nil; end

    return pZcZhe;
end

function LSceneIsLand:lShowLimitBox()

    if (self.pLimitActivity == nil) then return; end

    local item = _.getImageViewByName(self.pLimitActivity, 'imgKuang');

    if (item:getTag() == -1) then return; end

    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();

    local tBtn = { };
    for i = 1, 3 do
        local str = 'btnHerobox' .. i;
        local node = _.getButtonByName(item, str);
        node:setTag(-1);
        node:setEnabled(false);
        local time = _.getLabelBMFontByName(node, 'fntTime');
        time:setTag(-1);
        table.insert(tBtn, node);
    end

    local tData = { };
    for k, v in pairs(g_lglobal.tLimitActivity.tLeftTime) do
        if (v - g_lglobal.iSysTime) > 0 then
            local t = { };
            t.time = v;
            t.id = g_lglobal.tLimitActivity.tActivityId[k];
            table.insert(tData, t);
        end
    end

    for k, v in pairs(tData) do
        local btn = tBtn[k];
        btn:setTag(v.id);
        btn:setEnabled(true);
        btn:setTouchEnabled(true);
        local onBtn = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return; end
            local node = LLayerGiftBag.new();
            node.iActivityId = pSend:getTag();
            local pLNode = clscast(node, "CCNode");
            CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
            item:setEnabled(false);
            item:setTag(-1);
        end

        btn:addTouchEventListener(onBtn);

        -- info
        for a, b in pairs(g_lglobal.tLimitActivityViewData) do
            if (b.shop_item_id == v.id) then
                local goods = g_lglobal:getOriginalGoodsById(b.shop_item_id);
                local pName = _.getLabelBMFontByName(btn, 'fntHeros');
                pName:setText(goods.name);
                local pIcon = _.getImageViewByName(btn, 'imgItme');
                local makPhat = UI_AVATAR_PATH .. 'imgtx_white.png'
                local phat = '';
                local goods = g_lglobal:getOriginalGoodsById(b.hero_item_id);

                phat = UI_GOODS_PATH .. b.icon .. '.jpg';

                pIcon:setOpacity(0);
                local ccnode = DNDUiHelper:createClipNode(makPhat, phat);
                if ccnode then
                    pIcon:addNode(clscast(ccnode, 'CCNode'), 0);
                end
                break;
            end
        end

        -- time
        local leftTime = v.time - g_lglobal.iSysTime;
        local str = self:lTimeStr(leftTime);
        local pTime = _.getLabelBMFontByName(btn, 'fntTime');
        pTime:setText(str);
        pTime:setTag(v.time);
    end
end

-- 刷新限时宝箱
function LSceneIsLand:lRefLimitBox()

    if self.pLimitActivity == nil then return; end
    if g_lglobal.tLimitActivity == nil then return; end

    local count = 0;
    local leftTime = 0;
    for k, v in pairs(g_lglobal.tLimitActivity.tLeftTime) do
        local t = v - g_lglobal.iSysTime;
        if t > 0 then
            if t < leftTime or leftTime == 0 then
                leftTime = t;
            end
            count = count + 1;
        end
    end

    if count == 0 then
        self.pLimitActivity:setEnabled(false);
        return;
    end
    local pDotNum = _.getLabelAtlasByName(self.pLimitActivity, 'nlb');
    local pTime = _.getLabelBMFontByName(self.pLimitActivity, 'fntTimeW');

    pDotNum:setStringValue(count);

    local str = self:lTimeStr(leftTime);
    pTime:setText(str);

    local pImageItem = _.getImageViewByName(self.pLimitActivity, 'imgKuang');
    if pImageItem:getTag() == 0 then
        for i = 1, 3 do
            local str = 'btnHerobox' .. i;
            local node = _.getButtonByName(pImageItem, str);
            local time = _.getLabelBMFontByName(node, 'fntTime');

            local iTime = time:getTag();
            if (iTime > 0) then
                local leftTime = iTime - g_lglobal.iSysTime;
                local str = self:lTimeStr(leftTime);
                time:setText(str);

                if (leftTime <= 0) then
                    time:setColor(ccc3(255, 0, 15));
                    node:setEnabled(false);
                    time:setTag(-1);
                end
            end
        end
    end
end

-- 更新所有的限时活动
function LSceneIsLand:lRefLimitBoxActivity()
    self.pLimitActivity = self:lInitlimitBox();
    self:lShowLimitBox();
end

-- 时间转换
function LSceneIsLand:lTimeStr(leftTime)
    local h = math.floor(leftTime / 3600);
    local m = math.floor((leftTime - h * 3600) / 60);
    local s = math.floor((leftTime - h * 3600) % 60);
    local str = string.format("%02d:%02d:%02d", h, m, s);
    return str;
end


-- 初始化活动开启
function LSceneIsLand:lInitActivityOpen()
    if (self.pOptenBtn == nil) then
        local pUILayer = self:getPUILayer();
        local pOpen = pUILayer:getWidgetByName('btnHDkaiqi');
        pOpen:setEnabled(false);
        pOpen:setTag(0);
        self.pOptenBtn = pOpen;
    end

    local tData = { };
    for k, v in pairs(g_lglobal.tActivityOpendData) do
        local dayStr = v.open_day
        local timeStr = v.open_time
        local isOpen = g_lglobal:lIsInOpenTime(dayStr, timeStr);
        if isOpen == true and v.level <= g_lglobal:getAccount():getPlayer():getPlayerCurLevel() and v.type == 1 then
            table.insert(tData, v);
        end
    end

    self.tOpenData = { };
    for k, v in pairs(tData) do
        local str = 'AC_TIME_' .. g_lglobal:getAccount():getPlayer():getPlayerId() .. v.id;
        local strData = DNDUiHelper:getStringForKey(str);
        local t = 0;

        if (strData == '') or(strData == nil) then
            t = 0;
        else
            local data = string.split(strData, ',');
            if (data[1] == nil) then data[1] = 0; end
            if (data[2] == nil) then data[2] = 0; end

            local updataTiem = LLoginDispose:lCountRefTimes();

            if (tonumber(data[2]) ~= updataTiem) then
                t = 0;
                local val = 0 .. ',' .. updataTiem;
                DNDUiHelper:setStringForKey(str, val);
            else
                t = tonumber(data[1]);
            end
        end

        self.tOpenData[v.id] = t;
    end

end

-- 刷新开启活动
function LSceneIsLand:lRefActivityOpen()
    if self.pOptenBtn == nil then return; end
    local pOpen = self.pOptenBtn;
    local tData = { };
    local tData1 = { };
    local tData2 = { };
    for k, v in pairs(g_lglobal.tActivityOpendData) do
        local dayStr = v.open_day
        local timeStr = v.open_time
        local isOpen = g_lglobal:lIsInOpenTime(dayStr, timeStr);
        if (v.type == 0) then
            if isOpen == true and v.level <= g_lglobal:getAccount():getPlayer():getPlayerCurLevel() then
                table.insert(tData1, v);
            end
        else
            if (self.tOpenData[v.id] ~= nil) then
                if isOpen == true and v.level <= g_lglobal:getAccount():getPlayer():getPlayerCurLevel() and self.tOpenData[v.id] <(v.keep_time * 3600) then
                    table.insert(tData2, v);
                end
            end
        end
    end

    if (#tData1 > 0) then
        tData = tData1;
    else
        tData = tData2;
    end

    if #tData <= 0 then
        pOpen:setEnabled(false);
        pOpen:setTag(0);
        return;
    end

    table.sort(tData, function(a, b) return a.order < b.order; end);

    if (tData[1].type == 1) then
        self.tOpenData[tData[1].id] = self.tOpenData[tData[1].id] + 1;

        if (self.tOpenData[tData[1].id] >=(tData[1].keep_time * 3600)) then
            local str = 'AC_TIME_' .. g_lglobal:getAccount():getPlayer():getPlayerId() .. tData[1].id;
            local val = self.tOpenData[tData[1].id] .. ',' .. LLoginDispose:lCountRefTimes();
            DNDUiHelper:setStringForKey(str, val);
        end
    end

    if (pOpen:getTag() == tData[1].id) then
        if (g_lglobal.tActivityShow.id == 0) and tData[1].type == 1 then
            g_lglobal.tActivityShow = { id = tData[1].id, time = self.tOpenData[tData[1].id], limitTime = (tData[1].keep_time * 3600), lastTime = g_lglobal.iSysTime };
        end
        return;
    end
    pOpen:setTag(tData[1].id);

    if (tData[1].type == 1) then
        g_lglobal.tActivityShow = { id = tData[1].id, time = self.tOpenData[tData[1].id], limitTime = (tData[1].keep_time * 3600), lastTime = g_lglobal.iSysTime };
    else
        g_lglobal.tActivityShow = { id = 0, time = 0, limitTime = 0, lastTime = 0 };
    end

    pOpen:setEnabled(true);
    pOpen:setTouchEnabled(true);
    local gotoId = tData[1].goto_scene;
    local onBtn = function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if iType ~= TOUCH_EVENT_ENDED then return; end
        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setParamA(gotoId);
        pGotoParams:setTaskId(-1);
        g_lglobal:lGotoScene(gotoId, nil)
    end
    pOpen:addTouchEventListener(onBtn);

    local name = _.getLabelBMFontByName(pOpen, 'fntHDname');
    local pImgeIcon = _.getImageViewByName(pOpen, 'Image_HDicon');
    name:setText(tData[1].name);
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_NORMAL_PATH .. "imgTujingIcon.plist");
    pImgeIcon:loadTexture(tData[1].icon .. '.png', UI_TEX_TYPE_PLIST);
end

-- 加载动态按钮
function LSceneIsLand:lLoadDynamicBtnOnly()
    local pUILayer = self:getPUILayer();
    local pListBtn = pUILayer:getWidgetByName('ListShanglan');
    pListBtn = clscast(pListBtn, 'ListView');


    local onBtn = function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local sceneId = pSend:getTag();

        if (g_lglobal.SCENEID_SIGNIN == sceneId and g_lglobal:getIsNewMustTeach() and g_lglobal:getOptionsTeachStep() == 2 and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_TEACH_SIGNIN) then
            pUILayer:removeChildByTag(9799, true)
        end

        if (sceneId == g_lglobal.tSceneId.SCENEID_LUA_CHRISTMAS_RECH) or(sceneId == g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASEXCHANGE) then
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setBackSceneId(g_lglobal.SCENEID_ISLAND);
            g_lglobal:lGotoScene(sceneId, pGotoParams);
        else
            g_lglobal:lGotoScene(sceneId, nil);
        end
    end

    if g_lglobal.tConfig.IS_SHOW_CT then
        -- 兑换
        local pBtnDHPanelClone = pUILayer:getWidgetByName('PanelYouhui');
        local pBtnDHPanel = pBtnDHPanelClone:clone();
        local pBtnDH = pBtnDHPanel:getChildByName('btnZcYouhui');
        pBtnDH:setTouchEnabled(true);
        pBtnDH:setTag(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASEXCHANGE);
        pBtnDH:addTouchEventListener(onBtn);
        clscast(pBtnDH, 'Button'):loadTextureNormal('imgMeigui.png', UI_TEX_TYPE_PLIST);
        pListBtn:pushBackCustomItem(pBtnDHPanel);
    end

    if g_lglobal.tConfig.IS_SHOW_RH then
        -- 充值大礼
        local pBtnDLPanelClone = pUILayer:getWidgetByName('PanelGonggao');
        local pBtnDLPanel = pBtnDLPanelClone:clone();
        local pBtnDL = pBtnDLPanel:getChildByName('btnZcGonggao');
        pBtnDL:setTouchEnabled(true);
        pBtnDL:setTag(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMAS_RECH);
        pBtnDL:addTouchEventListener(onBtn);
        clscast(pBtnDL, 'Button'):loadTextureNormal(self.DLimagePath, UI_TEX_TYPE_PLIST);
        pListBtn:pushBackCustomItem(pBtnDLPanel);
    end

    if g_lglobal.tConfig.IS_SHOW_TJ then
        -- 通缉
        local pBtnTJPanelClone = pUILayer:getWidgetByName('PanelHuodong');
        local pBtnTJPanel = pBtnTJPanelClone:clone();
        local pBtnTJ = pBtnTJPanel:getChildByName('btnZcHuodong');
        pBtnTJ:setTouchEnabled(true);
        pBtnTJ:setTag(g_lglobal.tSceneId.SCENEID_LUA_ChRISTMATJ);
        pBtnTJ:addTouchEventListener(onBtn);
        local pBtnName = _.getLabelBMFontByName(pBtnTJ, 'fnt_1')
        pBtnName:setText(g_lglobal:getClientText("E_TJ_NAME"))
        clscast(pBtnTJ, 'Button'):loadTextureNormal('imgLinna.png', UI_TEX_TYPE_PLIST);
        pListBtn:pushBackCustomItem(pBtnTJPanel);
    end
end

-- 加载动态按钮
function LSceneIsLand:lLoadDynamicBtn()
    local pUILayer = self:getPUILayer();
    local pListBtn = pUILayer:getWidgetByName('ListShanglan');
    pListBtn = clscast(pListBtn, 'ListView');


    local onBtn = function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local sceneId = pSend:getTag();

        if (g_lglobal.SCENEID_SIGNIN == sceneId and g_lglobal:getIsNewMustTeach() and g_lglobal:getOptionsTeachStep() == 2 and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_TEACH_SIGNIN) then
            pUILayer:removeChildByTag(9799, true)
        end

        if (sceneId == g_lglobal.tSceneId.SCENEID_LUA_CHRISTMAS_RECH) or(sceneId == g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASEXCHANGE) then
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setBackSceneId(g_lglobal.SCENEID_ISLAND);
            g_lglobal:lGotoScene(sceneId, pGotoParams);
        else
            g_lglobal:lGotoScene(sceneId, nil);
        end
    end

    -- 兑换
    local pBtnDHPanelClone = pUILayer:getWidgetByName('PanelYouhui');
    local pBtnDHPanel = pBtnDHPanelClone:clone();
    local pBtnDH = pBtnDHPanel:getChildByName('btnZcYouhui');
    pBtnDH:setTouchEnabled(true);
    pBtnDH:setTag(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASEXCHANGE);
    pBtnDH:addTouchEventListener(onBtn);
    pListBtn:pushBackCustomItem(pBtnDHPanel);

    -- 充值大礼
    local pBtnDLPanelClone = pUILayer:getWidgetByName('PanelGonggao');
    local pBtnDLPanel = pBtnDLPanelClone:clone();
    local pBtnDL = pBtnDLPanel:getChildByName('btnZcGonggao');
    pBtnDL:setTouchEnabled(true);
    pBtnDL:setTag(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMAS_RECH);
    pBtnDL:addTouchEventListener(onBtn);
    clscast(pBtnDL, 'Button'):loadTextureNormal(self.DLimagePath, UI_TEX_TYPE_PLIST);
    pListBtn:pushBackCustomItem(pBtnDLPanel);

    -- 通缉
    local pBtnTJPanelClone = pUILayer:getWidgetByName('PanelHuodong');
    local pBtnTJPanel = pBtnTJPanelClone:clone();
    local pBtnTJ = pBtnTJPanel:getChildByName('btnZcHuodong');
    pBtnTJ:setTouchEnabled(true);
    pBtnTJ:setTag(g_lglobal.tSceneId.SCENEID_LUA_ChRISTMATJ);
    pBtnTJ:addTouchEventListener(onBtn);
    pListBtn:pushBackCustomItem(pBtnTJPanel);
end

function LSceneIsLand:lShowNewTeachVectorFromC()
    if (g_lglobal:getIsNewMustTeach() and g_lglobal:getOptionsTeachStep() == 2 and(g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_HIGH_LADDER)) then
        -- 竞技场
        local pUILayer = self:getPUILayer();
        local pPvpBtn = pUILayer:getWidgetByName('btnJingJi')
        local BtnTask = pUILayer:getWidgetByName('btnZcrw')
        BtnTask:removeNodeByTag(9999)
        local effect = DNDUiHelper:createCCBEffect('XUI_jiantou.ccbi');
        effect = clscast(effect, 'CCNode')
        effect:playRepeat()
        effect:setTag(9799)
        effect:setScale(0.8)
        effect:setPosition(ccp(0, 50))
        pPvpBtn:addNode(clscast(effect, 'CCNode'), 999);
        return true
    end
    return g_lglobal.tConstant.NOT_IMPL
end

function LSceneIsLand:lCreateTeachConversationFromC()
    if (g_lglobal:getIsNewMustTeach() and g_lglobal:getOptionsTeachStep() == 2 and(g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_HIGH_LADDER or g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_UPGRADE)) then
        local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer")
        local lTeachCallBack = function()
            cclog("lTeachCallBack")
        end

        if g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_HIGH_LADDER then
            self:moveLayerByPercent(50);
        end

        local pCallFunc = CCCallFunc:create(lTeachCallBack);
        local isShow = teachLayer:showTeachConversation(g_lglobal:getNewTeachStep(), 99, pCallFunc)
        if (isShow) then
            clscast(self, "CCNode"):addChild(teachLayer)
        end
    end
    return g_lglobal.tConstant.NOT_IMPL
end

-- 主场景的 OnEnter 只运行一次
function LSceneIsLand:lOnEnterMain()
    self:lLoadBtnList();

    -- 下载资源包按钮
    self:lCheckDownloadRes();

    if (g_lglobal.tSDKConfig.SDK_MODE == 'ID') and g_lglobal.tConfig.isShowPretend == true then
        local pFbLayout = LFacebookBtn.new()
        pFbLayout.pUILayer = nil
        pFbLayout.pKai = nil
        pFbLayout.pGuang = nil
        clscast(self, 'CCNode'):addChild(clscast(pFbLayout, 'CCNode'))
    end
end

-- bos
function LSceneIsLand:lOnBtnBoos()
    return function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) or self:getIsLockTouch() == true then return; end
        g_lglobal:lGotoScene(g_lglobal.SCENEID_PKBOSS, nil);
    end
end

-- 秘境
function LSceneIsLand:lOnBtnGve()
    return function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) or self:getIsLockTouch() == true then return; end
        g_lglobal:lGotoScene(g_lglobal.SCENEID_COPY, nil);
    end
end

-- 商店
function LSceneIsLand:lOnBtnShop()
    return function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) or self:getIsLockTouch() == true then return; end
        g_lglobal:lGotoScene(g_lglobal.SCENEID_MALL, nil);
    end
end

-- 宠物
function LSceneIsLand:lOnBtnPet()
    return function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) or self:getIsLockTouch() == true then return; end
        g_lglobal:lGotoScene(g_lglobal.SCENEID_PET, nil);
    end
end

-- pvp 竞技场
function LSceneIsLand:lOnBtnPvp()
    return function(pSend, iType)
        --        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) or self:getIsLockTouch() == true then return; end

        -- 删除新手引导箭头
        local pUILayer = self:getPUILayer();
        if (g_lglobal:getIsNewMustTeach() and g_lglobal:getOptionsTeachStep() == 2 and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_HIGH_LADDER) then
            pUILayer:removeChildByTag(9799, true)
            g_lglobal:setOptionsTeachStep(1);
        end

        local playerLevle = g_lglobal:getAccount():getPlayer():getPlayerCurLevel()
        if (playerLevle < g_lglobal.tConfig.limitNewPvpLevel) then
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_SKILL_PVP, nil)
            return
        end

        local time = g_lglobal.iSysTime
        local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
        local isOpen = false

        local tTimeTabl = string.split(g_lglobal.tSDKConfig.SDK_PVP_TIME, ';')
        for k, v in pairs(tTimeTabl) do
            local timeStr = string.split(v, '-')
            if #timeStr > 0 then
                local tStart = timeStr[1]
                local tEnd = timeStr[2]
                local tS = string.split(tStart, ':')
                local tE = string.split(tEnd, ':')
                local iTimeS = tonumber(tS[1]) * 3600 + tonumber(tS[2]) * 60
                local iTimeE = tonumber(tE[1]) * 3600 + tonumber(tE[2]) * 60
                if iNowDayTime >= iTimeS and iNowDayTime <= iTimeE then
                    isOpen = true
                    break
                end
            end
        end

        local that = self
        local fun = function()
            g_lglobal.pSysMessge:unsubscribe(that.mUuId);
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_SKILL_PVP, nil)
        end

        if self.mUuId > 0 then
            g_lglobal.pSysMessge:unsubscribe(self.mUuId)
        end

        if isOpen == true then
            -- 监听消息
            self.mUuId = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GETPETDATA, fun);
            table.insert(self.tMsgUuid, self.mUuId);
            g_lglobal:getAccount():getPetData();
        else
            -- 1, 3 期 不显示 杀手榜
            local openType = g_lglobal.tSDKConfig.SDK_PVP_OPEN_TYPE
            if openType == 1 or openType == 3 then
                local str = string.format(g_lglobal:getClientText("E_PVP_OPEN_TIME"), g_lglobal.tSDKConfig.SDK_PVP_TIME)
                DNDUiHelper:showMessage(str, 2)
            else
                local pGotoParams = DNDGotoSceneParams:create()
                pGotoParams:setParamC(-1001)
                g_lglobal:lGotoScene(g_lglobal.SCENEID_RANKINGS, pGotoParams)
            end
        end
    end
end

-- 公会
function LSceneIsLand:lOnBtnGouild()
    return function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) or self:getIsLockTouch() == true then return; end


        local guildId = g_lglobal:getAccount():getPlayer():getCommunityId();
        local playerLv = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();
        local needLv = g_lglobal.tConfig.limitGuildLevel;

        if playerLv < needLv then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD, nil);
        else
            if guildId > 0 then
                g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD, nil);
            else
                g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILDLIST, nil);
            end
        end

    end
end

-- 英雄

function LSceneIsLand:lOnBtnHero()
    return function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) or self:getIsLockTouch() == true then return; end
        g_lglobal:lGotoScene(g_lglobal.SCENEID_PRETEND, nil);
    end
end


function LSceneIsLand:lOnMiJingBtnClick()
    g_lglobal:lGotoScene(g_lglobal.SCENEID_COPY, nil);
end

-- 小苹果
function LSceneIsLand:lShowApple(isShow)
    local pUILayer = self:getPUILayer();

    if g_lglobal.tSDKConfig.SDK_SHOW_XAPPLE == nil then return; end

    if pUILayer == nil or g_lglobal.tSDKConfig.SDK_SHOW_XAPPLE == 0 then return; end

    local pSantaClaus = pUILayer:getWidgetByName('g6_11');

    if isShow == true then
        local effect = DNDUiHelper:createCCBEffect('zui_npc_capple.ccbi');
        clscast(pSantaClaus, 'CCNode'):addNode(clscast(effect, 'CCNode'), 0, 99);
        pSantaClaus:setVisible(true);
        clscast(pSantaClaus, 'Layout'):setBackGroundColorOpacity(0);
        clscast(pSantaClaus, 'CCNode'):setSize(CCSize(80, 120));
        clscast(effect, 'CCNode'):setPositionX(40);
        pSantaClaus:addTouchEventListener(self:lOnApple());
        clscast(effect, 'CCNode'):setScale(0.75);
    else
        pSantaClaus:removeAllNodes();
    end

    local pPanel6 = pUILayer:getWidgetByName('06jinjing')
    local node = _.getPanelByName(pPanel6, '06jinjingNpc')
    if node == nil then
        local pUI = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_zhujie_npc.json")
        node = _.getPanelByName(pUI, '06jinjingNpc'):clone()
        _.addChild(pPanel6, node)
        node:setPosition(ccp(0, 0))
        node:setZOrder(4)
    end

    local npc1 = _.getPanelByName(node, 'npc_01')
    if npc1 == nil then return end
    if isShow == true then
        local effect = DNDUiHelper:createCCBEffect('zui_npc_vivo.ccbi');
        clscast(npc1, 'CCNode'):addNode(clscast(effect, 'CCNode'), 0, 99);
        npc1:setVisible(true);
        clscast(npc1, 'Layout'):setBackGroundColorOpacity(0);
        clscast(npc1, 'CCNode'):setSize(CCSize(80, 120));
        clscast(effect, 'CCNode'):setPositionX(40);
        npc1:addTouchEventListener(self:lOnApple());
        clscast(effect, 'CCNode'):setScale(0.65);
    else
        npc1:removeAllNodes();
    end

end

-- 显示马来旗
function LSceneIsLand:lShowXMflag(isShow)
    if g_lglobal.tSDKConfig.IS_SHOW_FLAG == true then
        local pUILayer = self:getPUILayer();
        local pSantaClaus = pUILayer:getWidgetByName('g7_3');
        if isShow == true then
            -- 旗帜
            local g6 = pUILayer:getWidgetByName('g6_1');
            g6:setTouchEnabled(false);
            g6:removeAllNodes();
            local effectQi = DNDUiHelper:createCCBEffect('zui_guoqi.ccbi');
            clscast(g6, 'CCNode'):addNode(clscast(effectQi, 'CCNode'), 0);

            local effect = DNDUiHelper:createCCBEffect('zui_npc001.ccbi');
            clscast(pSantaClaus, 'CCNode'):addNode(clscast(effect, 'CCNode'), 0);
            clscast(pSantaClaus, 'Layout'):setBackGroundColorOpacity(0);
            pSantaClaus:setVisible(true);
            clscast(pSantaClaus, 'CCNode'):setSize(CCSize(80, 80));
            clscast(effect, 'CCNode'):setPositionX(40);
            pSantaClaus:setTouchEnabled(false);
        else
            pSantaClaus:setVisible(false);
            pSantaClaus:removeAllNodes();
        end
    end
end

-- 老头头
function LSceneIsLand:lShowLaoTT(isShow)
    if (g_lglobal.tConfig.IS_SHOW_AV == true) then
        local pUILayer = self:getPUILayer();
        local pSantaClaus = pUILayer:getWidgetByName('g7_3');
        if isShow == true then

            -- 隐藏 老人
            local g6 = pUILayer:getWidgetByName('g6_1');
            g6:setTouchEnabled(false);
            g6:setVisible(false);

            local effect = DNDUiHelper:createCCBEffect('zui_npc001_cj.ccbi');
            clscast(pSantaClaus, 'CCNode'):addNode(clscast(effect, 'CCNode'), 0);
            clscast(pSantaClaus, 'Layout'):setBackGroundColorOpacity(0);
            pSantaClaus:setVisible(true);
            clscast(pSantaClaus, 'CCNode'):setSize(CCSize(80, 80));
            clscast(effect, 'CCNode'):setPositionX(40);

            if g_lglobal:lIsShowActivity() == true then
                local effectW = DNDUiHelper:createCCBEffect('zui_npc_wenhao.ccbi');
                clscast(pSantaClaus, 'CCNode'):addNode(clscast(effectW, 'CCNode'), 1, 998);
                clscast(effectW, 'CCNode'):setPosition(ccp(40, 20));
            end

            pSantaClaus:addTouchEventListener(self:onChristmaseBtn());
        else
            pSantaClaus:setVisible(false);
            pSantaClaus:removeAllNodes();
        end
    end
end

function LSceneIsLand:lOnApple()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then
            return;
        end

        local effect = pSend:getNodeByTag(99);
        clscast(effect, 'DNDSprite'):runAnimationsForSequenceNamed(STATIC_CCBI_BOX_SEQ);
    end
end

-- 显示下载
function LSceneIsLand:lShowDownLoad()
    if g_lglobal.isHaveDownLoadBtn == false then return; end
    if nil == self.pDownloadPanel or nil == _.getParent(self.pDownloadPanel) then
        self:lShowDownloadRes(hasLimit)
    else
        self.pDownloadPanel:lShow()
    end
end

-- 接收参数
function LSceneIsLand:lReceptionParams()
    local that = self;

    local run = function()
        that:lShowDownLoad();
    end

    local params = g_lglobal:getGotoSceneParams();
    if params == nil then return; end
    if params.paramA == -88 and params.paramA == -88 and params.taskId == -88 then
        _.scheduleOnce(self, run, 0.2)
    end

end


-- 是否显示排行榜
function LSceneIsLand:lIsShowRank()
    local pUILayer = self:getPUILayer()
    if (g_lglobal.tConfig.isShowPretend == false) and pUILayer then
        local pRank = pUILayer:getWidgetByName('btnPaihang');
        pRank:setVisible(false);
        pRank:setTouchEnabled(false);
    end
end

function LSceneIsLand:lUndifPvpBtn()
    return function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local sceneId = pSend:getTag();
        self:lUndifPvpInto(sceneId)
    end
end

function LSceneIsLand:lUndifPvpInto(sceneId)
    local that = self
    local fun = function()
        g_lglobal.pSysMessge:unsubscribe(that.mUuId)
        g_lglobal:lGotoScene(sceneId, nil);
    end

    if self.mUuId > 0 then
        g_lglobal.pSysMessge:unsubscribe(self.mUuId)
    end
    -- 监听消息
    self.mUuId = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GETPETDATA, fun);
    table.insert(self.tMsgUuid, self.mUuId);
    g_lglobal:getAccount():getPetData();
end