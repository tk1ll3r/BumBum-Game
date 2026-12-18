-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/12/1
-- 此文件由[BabeLua]插件自动生成
LSceneLogin = class("LSceneLogin", function()
    return clscast(clscast(DNDSceneLogin:scene(g_lglobal.SCENEID_LOGIN), "CCNode"):getChildByTag(g_lglobal.SCENEID_LOGIN), "DNDSceneLogin");
end );

local m = LSceneLogin;
m.tMsgUuid = { };

-- 初始化函数
function LSceneLogin:lInit()
    local params = g_lglobal:getGotoSceneParams();
    g_lglobal.bIsDownload = params.paramA == 1 and true or false;
    if g_lglobal.bIsDownload == true then
        g_lglobal.pBattleGlobal = nil;
    end
    g_lglobal.iPlayerId = 0;

    self:AddNetEventListener(MAIN_ACCOUNT, ACCOUNT_LoginOk);
    --    self:AddNetEventListener(MAIN_SYSTEM, SYSTEM_GetIslandStateOk);
    -- 重置签到检查
    g_lglobal.isExamineSign = false;
    g_lglobal.tSignData = { tTaskId = { }, tTatus = { }, iDay = 0, isSing = true, iProgres = 0, isloadData = false, iTotalProgres = 0, iRefTime = 0 };
    -- 重置获取登入状态
    g_lglobal:setMailAccessoryNum(-1);
    g_lglobal.isGetBaseData = false;
    -- 重置活动数据
    if (g_lglobal.tActivityTaskData ~= nil) then
        CC_SAFE_RELEASE(clscast(g_lglobal.tActivityTaskData, 'CCObject'));
        g_lglobal.tActivityTaskData = nil;
    end
    -- 重置商店数据
    g_lglobal.iSpriteShopRefTime = 0;
    g_lglobal.iShopRefTime = 0;
    g_lglobal.iPvpShopRefTime = 0;
    g_lglobal.tGuildRefTime = { 0, 0, 0, 0, 0 };
    -- 重置技能数据
    if (g_lglobal.iSkillList ~= nil) then
        CC_SAFE_RELEASE(clscast(g_lglobal.iSkillList, 'CCObject'));
        g_lglobal.iSkillList = nil;
        g_lglobal.isTFSkillRedDot = false;
    end

    -- 背包校验
    g_lglobal.isCheckoutBageData = true;
    --
    if (g_lglobal.isJudgeDev == false) then
        CCDirector:sharedDirector():setIsLowDev(false);
    end

    -- 重置充值的数据
    if (g_lglobal.pRechargeData ~= nil) then
        CC_SAFE_RELEASE(clscast(g_lglobal.pRechargeData, 'CCObject'));
        g_lglobal.pRechargeData = nil;
    end



    -- 清空装备推荐的数据
    g_lglobal.tItemId = { };
    g_lglobal.tUnqiId = { };

    g_lglobal.isShowLogo = false;

    -- 组队
    g_lglobal.partyTable = { partyNum = 0, roomId = 0, mapId = 0, difficulty = 0 };
    g_lglobal.partyRemainingTime = -1;

    -- 充值数据
    g_lglobal.isFristPay = false;
    g_lglobal.isDrawFristPay = false;

    -- 重置当前保存的vip等级
    g_lglobal.iOldPlayerVipLevel = -1;
    -- 重置新开启的翅膀红点提示
    g_lglobal.sNewWingRedDotStr = { };


    -- 重置公会数据
    if (g_lglobal.pMyGuildInfo ~= nil) then
        CC_SAFE_RELEASE(clscast(g_lglobal.pMyGuildInfo, 'CCObject'));
        g_lglobal.pMyGuildInfo = nil;
    end

    -- 清空工会竞技场缓存
    if (g_lglobal.tGuildListCache ~= nil) then
        CC_SAFE_RELEASE(clscast(g_lglobal.tGuildListCache, 'CCObject'));
        g_lglobal.tGuildListCache = nil;
        g_lglobal.sGuildListVer = 0;
    end

    -- 清空竞技场缓存
    if g_lglobal.tHallListCache ~= nil then
        -- 保存房间列表缓存版本
        g_lglobal.sHallListVer = 0;
        -- 缓存列表
        CC_SAFE_RELEASE(g_lglobal.tHallListCache);
        g_lglobal.tHallListCache = nil;
    end

    -- 清空竞技场入口缓存
    if g_lglobal.tPvpEntranceCache ~= nil then
        -- 缓存版本
        g_lglobal.sPvpEntranceVer = 0;
        -- 缓存列表
        CC_SAFE_RELEASE(g_lglobal.tPvpEntranceCache);
        g_lglobal.tPvpEntranceCache = nil;
    end

    -- 清空公会排行
    if g_lglobal.tGoulidProgressRank ~= nil then
        -- 缓存列表
        CC_SAFE_RELEASE(g_lglobal.tGoulidProgressRank);
        g_lglobal.tGoulidProgressRank = nil;
    end
    -- 清空春节排行数据
    if (g_lglobal.tChristmasBellRankData ~= nil) then
        CC_SAFE_RELEASE(clscast(g_lglobal.tChristmasBellRankData, 'CCObject'));
        g_lglobal.tChristmasBellRankData = nil;
    end
    if (g_lglobal.tChristmasTaskCache ~= nil) then
        CC_SAFE_RELEASE(clscast(g_lglobal.tChristmasTaskCache, 'CCObject'));
        g_lglobal.tChristmasTaskCache = nil;
    end

    -- 是否删除了过期的皮肤数据
    g_lglobal.isDeleteOverdueSkin = false;

    -- 次登入
    g_lglobal.iLoginTaskId = -1;

    -- 校验喇叭
    g_lglobal.isCheckHorn = false;

    -- 校验外装
    g_lglobal.isCheckDress = false;

    -- 校验宠物
    g_lglobal.isCheckPet = false;

    -- 商城的数据
    for k, v in pairs(g_lglobal.tShopData) do
        CC_SAFE_RELEASE(clscast(v, 'CCObject'));
    end
    g_lglobal.tShopData = { };

    -- 累计充值奖
    g_lglobal.iMyAddDiam = 0;
    -- 累计消耗奖
    g_lglobal.iMySubDaim = 0;

    -- 清空公会主场景Npc缓存
    g_lglobal.arrNpcCache = { };

    -- 清空王者天梯的数据
    if (g_lglobal.tKingPvpListCache ~= nil) then
        CC_SAFE_RELEASE(clscast(g_lglobal.tKingPvpListCache, 'CCObject'));
        g_lglobal.tKingPvpListCache = nil;
        g_lglobal.sKingPvpListVer = 0;
    end

    if (g_lglobal.tKingPvpTaskData ~= nil) then
        CC_SAFE_RELEASE(clscast(g_lglobal.tKingPvpTaskData, 'CCObject'));
        g_lglobal.tKingPvpTaskData = nil;
    end

    -- 清空战斗力值
    g_lglobal:setCurFightNude(-1);
    g_lglobal:setCurFightEquip(-1);
    g_lglobal:setCurFightArtiface(-1);
    g_lglobal:setCurFightPet(-1);
    g_lglobal:setCurFightSkill(-1);
    g_lglobal:setCurFightGift(-1);
    g_lglobal:setCurFightSkin(-1);
    g_lglobal:setCurFightMedal(-1);
    g_lglobal:setCurFihgtWing(-1);
    g_lglobal:setCurFightTeam(-1);

    -- 重置圣诞活动数据
    if (g_lglobal.tChritmasTaskData ~= nil) then
        CC_SAFE_RELEASE(clscast(g_lglobal.tChritmasTaskData, 'CCObject'));
        g_lglobal.tChritmasTaskData = nil;
    end

    -- 重置限时宝箱
    if (g_lglobal.tLimitActivity ~= nil) then
        CC_SAFE_RELEASE(clscast(g_lglobal.tLimitActivity, 'CCObject'));
        g_lglobal.tLimitActivity = nil;
    end

    -- 开启活动
    g_lglobal.tActivityShow = { id = 0, time = 0, limitTime = 0, lastTime = 0 };

    -- 是否在物品信息里显示数量
    g_lglobal.isShowTitleNum = true;

    -- 公会抢夺
    if g_lglobal.pGuildLootData ~= nil then
        CC_SAFE_RELEASE(clscast(g_lglobal.pGuildLootData, 'CCObject'));
        g_lglobal.pGuildLootData = nil;
    end

    -- 公会秘境战绩排行缓存
    g_lglobal.tGuildBattleMysteryCache = { };
    -- 公会秘境战绩奖励已领取列表
    g_lglobal.tGuildScoreRewardCache = nil;

    g_lglobal.iPvpLadderIntegral = -1
    -- 天梯胜场
    g_lglobal.iPvpLadderWinTimes = 0;

    for k, v in pairs(g_lglobal.tRankKingData) do
        for a, b in pairs(v) do
            CC_SAFE_RELEASE(clscast(b, 'CCObject'));
        end
    end
    g_lglobal.tRankKingData = { { }, { }, { }, { } };

    g_lglobal.isGrade = false;

    self:initLocalAreaInfo()

    g_lglobal.tAtBoxData = { };

    g_lglobal.iSqStarNum = -1;

    g_lglobal.isHaveDownloadLayout = false;

    g_lglobal.iGameDay = g_lglobal.tConfig.pvp_continue_day;

    g_lglobal.isShowCJActivity = nil;
end

function LSceneLogin:initLocalAreaInfo()
    local country = CCUserDefault:sharedUserDefault():getStringForKey('LOCAL_COUNTRY')
    local language = CCUserDefault:sharedUserDefault():getStringForKey('LOCAL_LANGUAGE')
    if ((language ~= nil and language ~= '') and(country ~= nil and country ~= '')) then
        g_lglobal:lIosSaveLoccaleInfo(language .. "-" .. country, language, country)
    end
end

function LSceneLogin:lOnNetRecv(buf)
    if buf.iMainType == MAIN_ACCOUNT then
        if buf.iSubType == ACCOUNT_LoginOk then
            g_lgameLogic:lOnInitNetWork();
        end
    end

    --    if buf.iMainType == MAIN_SYSTEM then
    --        if buf.iSubType == SYSTEM_GetIslandStateOk then
    --            g_lglobal.iSysTime = buf.iTime;
    --            local loginDiapose = LLoginDispose.new();
    --            loginDiapose:lSetSpriteShopEndTime();
    --            -- 公告
    --            loginDiapose:lSetVrsions(buf);

    --            -- 第一登入的时间
    --            if (g_lglobal.iLoginTime == 0) then
    --                g_lglobal.iLoginTime = buf.iTime;
    --            end

    --            -- 注册天数
    --            g_lglobal.iRegisterDay = buf.iDay;
    --        end
    --    end
end                                                                                 
                           
-- removeNetEventListener                                                      
function LSceneLogin:lOnExit()
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    self.tMsgUuid = { };
end                                                                                 
                                                                                    
function LSceneLogin:lOnEnter()
    local callback = function()

        local sdkmode = g_lglobal.tSDKConfig.SDK_MODE;
        -- CCApplication:sharedApplication():callJavaMethod(10004,"sdkmode = " .. sdkmode);
        if (sdkmode == "HK") then
            -- CCApplication:sharedApplication():callJavaMethod(10004,"HK LOGIN");
            g_lgameLogic:lAddAuthCodeListener();
        end


        if (g_lglobal:isAccountLogined() == true) then
            local pData = LNetAccountGetRoleActorList.new();
            lSend(pData, self, false);
        else
            g_lglobal:sendLoginProtocol();
        end
    end

    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GETROLELIST, callback));

    self:lSdkOutRole()
end                                                                                 
  
function LSceneLogin:lInitData(pLayout)
    pLayout = clscast(pLayout, 'Layout');
    local help = _.getListViewByName(pLayout, 'ListView');
    if g_lglobal.tSDKConfig.SDK_MODE ~= 'ID' or g_lglobal.tConfig.isShowPretend == false then
        help:setScale(0);
        return;
    else
        help:setVisible(true);
    end
    local helpBtn = _.getButtonByName(help, 'btn01');
    helpBtn:setTouchEnabled(true);
    helpBtn:addTouchEventListener(self:lOnGotoHelp());
end

function LSceneLogin:lOnGotoHelp()
    return function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            local url = 'https://www.facebook.com/256941691367506/';
            if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
                CCApplication:sharedApplication():callJavaMethod(LUA_IOS_SDKID_URL, url);
            elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
                -- CCApplication:sharedApplication():callJavaMethod(10004, "lOnGotoHelp ");
                CCApplication:sharedApplication():callJavaMethod(22001, url);
            end
        end
    end
end  
       
-- 选择角色
function LSceneLogin:lSdkOutRole()
    if g_lglobal.tSDKConfig.SDK_MODE == 'HK' or g_lglobal.tSDKConfig.SDK_MODE == 'ID' then
        if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
            CCApplication:sharedApplication():callJavaMethod(LUA_IOS_SDKID_SR, 'remove window');
        elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
            CCApplication:sharedApplication():callJavaMethod(31005, 'EFUN-RM-WIDGET');
        end
    end
end
                                                                                    
-- 静态方法                                                                          
function LSceneLogin.lOnTimeCheck()
    -- cclog("ok");
    -- 时间变动
    if (g_lglobal.iSysTime ~= 0) then
        g_lglobal.iSysTime = g_lglobal.iSysTime + 1;

        g_lglobal.iSysTimeTemp = g_lglobal.iSysTimeTemp + 1;

        -- 时间校验
        if (g_lglobal.iSysTimeTemp % 5) == 0 then
            local localTime = os.time();
            -- 本地运行多少秒
            local t1 = localTime - g_lglobal.iLocalStartTiem;
            -- 游戏运行多少秒
            local t2 = g_lglobal.iSysTime - g_lglobal.iSysStartTime;
            -- 本地  和 游戏 的差值
            local s = t1 - t2;

            if (s > 0) and(s < 5) then
                g_lglobal.iSysTime = g_lglobal.iSysTime + s;
            end
            g_lglobal.iSysTimeTemp = 0;
        end

        -- 设置c++里的服务器时间
        g_lglobal:setServerTime(g_lglobal.iSysTime);

        local yTiem = 60;
        if g_lglobal.tActivityShow.id > 0 then
            if g_lglobal.tActivityShow.time < g_lglobal.tActivityShow.limitTime then
                if (g_lglobal.iSysTime - g_lglobal.tActivityShow.lastTime) > yTiem then
                    local str = 'AC_TIME_' .. g_lglobal:getAccount():getPlayer():getPlayerId() .. g_lglobal.tActivityShow.id;
                    g_lglobal.tActivityShow.time = g_lglobal.tActivityShow.time + yTiem;
                    g_lglobal.tActivityShow.lastTime = g_lglobal.iSysTime;
                    local val = g_lglobal.tActivityShow.time .. ',' .. LLoginDispose:lCountRefTimes();
                    DNDUiHelper:setStringForKey(str, val);
                end
            end
        end
    end

end                                                                                 
                                                                                    
-- 添加定时器监听
LTimeCheckList[g_lglobal.SCENEID_LOGIN] = LSceneLogin.lOnTimeCheck; 

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_LOGIN] = LSceneLogin;
-- endregion
