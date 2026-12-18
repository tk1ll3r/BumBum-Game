-- 定义一个类
LGameLogic = class("LGameLogic", function()
    -- 继承dndscene，获取网络层监听
    return DNDScene:create();
end );

LGameLogic.bInit = false;
LGameLogic.bHasMail = false;
LGameLogic.iUpdateSchedule = 0;
LGameLogic.iFrameUpdateSchedule = 0;
LSceneList = { };

-- 启动游戏逻辑
function LGameLogic:lRun()
    -- 初始化全局变量
end

function LGameLogic:lInit()
    if false == self.bInit then
        -- 初始化文件]
        ldofile("data/LData.lua")
        ldofile("ui/LUi.lua")
        ldofile("battle/LBattle.lua")
        ldofile("protocol/LProtocol.lua")
        ldofile("global/LDNDQuery.lua")

        local pSchedulerObj = CCDirector:sharedDirector():getScheduler();
        if self.iUpdateSchedule > 0 then
            pSchedulerObj:unscheduleScriptEntry(self.iUpdateSchedule);
            self.iUpdateSchedule = 0;
        end

        if self.iFrameUpdateSchedule > 0 then
            pSchedulerObj:unscheduleScriptEntry(self.iFrameUpdateSchedule);
            self.iFrameUpdateSchedule = 0;
        end

        self.bInit = true;
        -- 每一秒执行
        self.iUpdateSchedule = pSchedulerObj:scheduleScriptFunc(lOnCheckTime, 1, false);
        -- 每一帧执行
        self.iFrameUpdateSchedule = pSchedulerObj:scheduleScriptFunc(lOnCheckFrame, 0, false);
        -- 注册回调
        self:lSetLuaCallback();
    end
end

-- 注册回调
function LGameLogic:lSetLuaCallback()

    g_lglobal.pSysMessge = g_lglobal:getSysMsg();

    -- 注册退出回调
    local endCallBack = function()
        local pData = LMsgPush.new();
        pData:lGetpush();
    end

    -- 通知回调
    local notifyCallBack = function()
        local pData = LMsgPush.new();
        pData:pusNotify(g_lglobal:getNotifyId());
    end

    -- 切换回调
    local startCallback = function()
        g_lglobal.iLoginTime = g_lglobal.iSysTime;
    end

    -- 跳转回调
    local gotoCallback = function()
        local pData = LMsgPush.new();
        pData:pusNotifyGoto(g_lglobal:getNotifyId());
    end

    g_lglobal:setEndLuaCallback(endCallBack);
    g_lglobal:setNotifyLuaCallback(notifyCallBack);
    g_lglobal:setStartLuaCallback(startCallback);
    g_lglobal:setNotifyGotoCallback(gotoCallback);
end

function LGameLogic:lOnInitNetWork()
    -- 监听有没有新邮件
    self:AddNetEventListener(CMD_MAIN_MAIL, CMD_MAIL_HasNewMail);
    -- 监听背包装备状态变化
    self:AddNetEventListener(CMD_MAIN_PLAYER, CMD_PLAYER_UPDATEPLAYERSTOREEQUIPMENTOK);
    --
    self:AddNetEventListener(MAIN_SYSTEM, SYSTEM_GetIslandStateOk);
    -- 服务端推送:好友申请
    self:AddNetEventListener(MAIN_FRIEND, CMD_HASADDFRIEND);
    -- 升级
    self:AddNetEventListener(MAIN_PLAYER, PLAYER_UpdatePlayerLevel);
    -- 邀请
    self:AddNetEventListener(MAIN_ROOM, ROOM_BeInvite);
    self:AddNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_BeInvite);
    self:AddNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_EnterRoomOk);
    self:AddNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_UpdateHeroInfo);
    self:AddNetEventListener(MAIN_BATTLE, BATTLE_GotoBattle);
    -- 充值成功
    self:AddNetEventListener(MAIN_PURCHASE, PURCHASE_BuySuccess);

    self:AddNetEventListener(MAIN_PLAYER, PLAYER_SendRecommendBox);
    -- 同步战斗力
    self:AddNetEventListener(MAIN_PLAYER, PLAYER_TakeOnEquipmentOk);
    -- 登录失败
    self:AddNetEventListener(MAIN_ACCOUNT, ACCOUNT_LoginFail);
    self:AddNetEventListener(MAIN_ACCOUNT, ACCOUNT_LoginOk);

    -- 跨服
    self:AddNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_StartKuafuLogin);
    self:AddNetEventListener(MAIN_ACCOUNT, ACCOUNT_KuafuSynOk);
end

--[[
@desc 添加登陆验证串返回监听
--]]
function LGameLogic:lAddAuthCodeListener()
    self:AddNetEventListener(MAIN_ACCOUNT, ACCOUNT_AuthOk);
end

function LGameLogic:lOnNetRecv(buf)
    -- 有新的邮件
    cclog("-----------------------lOnNetRecv----------------------------")
    if buf.iMainType == MAIN_SYSTEM then
        if buf.iSubType == SYSTEM_GetIslandStateOk then
            g_lglobal.iSysTime = buf.iTime;
            g_lglobal.iLocalStartTiem = os.time();
            g_lglobal.iSysStartTime = buf.iTime;
            -- 设置c++里的服务器时间
            g_lglobal:setServerTime(g_lglobal.iSysTime);
            --
            local loginDiapose = LLoginDispose.new();
            loginDiapose:lSetSpriteShopEndTime();
            -- 公告
            loginDiapose:lSetVrsions(buf);
            -- 第一登入的时间
            if (g_lglobal.iLoginTime == 0) then
                g_lglobal.iLoginTime = buf.iTime;
            end
            -- 注册天数
            g_lglobal.iRegisterDay = buf.iDay;

            -- GM推送的活动公告
            local strKey = 'NOTIFY_VERSION';
            local notifyVersionCache = CCUserDefault:sharedUserDefault():getStringForKey(strKey)
            local version = buf.iVrsions
            -- g_lglobal.isShowNotify = true
            if (notifyVersionCache == nil or notifyVersionCache == '') then
                notifyVersionCache = 0;
            else
                notifyVersionCache = tonumber(notifyVersionCache);
            end
            if notifyVersionCache == 0 then
                notifyVersionCache = 2;
            end

            if (notifyVersionCache < version) then
                g_lglobal.isShowNotify = true
                notifyVersionCache = version
                CCUserDefault:sharedUserDefault():setStringForKey(strKey, notifyVersionCache)
            end
            if (g_lglobal.tSDKConfig.SDK_IOS_BUY == 1) then
                if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
                    -- 添加 ios 内购监听
                    CCApplication:sharedApplication():callJavaMethod(-10008, "on get play data");
                end
            end

            g_lglobal.iMySkilFighting = buf.iFighting;
        end
    elseif buf.iMainType == MAIN_ACCOUNT then
        -- cclog("---------------------------------------------------------------------buf.iMainType == MAIN_ACCOUNT");
        if buf.iSubType == ACCOUNT_LoginFail then
            DNDNotifyManager:shareNotify():EndShowLoading();
            g_lglobal:gotoFirstScene();
        elseif buf.iSubType == ACCOUNT_LoginOk then
            DNDNotifyManager:shareNotify():EndShowLoading();
        elseif buf.iSubType == ACCOUNT_KuafuSynOk then
            -- 删除跨服提示
            LSceneSpanSever:lCheckUI();
        elseif buf.iSubType == ACCOUNT_AuthOk then
            -- 收到账号验证成功
            cclog("authcode=" .. buf.strAuthCode);
            -- CCApplication:sharedApplication():callJavaMethod(10004, "buf.strAuthCode:" .. buf.strAuthCode);
            local sharedUserObj = CCUserDefault:sharedUserDefault();
            sharedUserObj:setStringForKey('HK_SSIONID', buf.strAuthCode);
        end
    elseif buf.iMainType == CMD_MAIN_MAIL then
        if buf.iSubType == CMD_MAIL_HasNewMail then
            local pDNDAccount = g_lglobal:getAccount();
            pDNDAccount:setHasNewMail(true);
            g_lglobal:setMailAccessoryNum(buf.iMailAccessoryNum);
            -- 加入公会
            if (buf.iTemplate == 101) then
                g_lglobal:addGetGuildInfoNetEvent();
                -- 加载公会信息
                local pData = LNetGetGuildInfo.new();
                lSend(pData, nil, false);
            elseif (buf.iTemplate == 103) then
                -- 被踢公会
                if (g_lglobal.pMyGuildInfo ~= nil) then
                    CC_SAFE_RELEASE(clscast(g_lglobal.pMyGuildInfo, 'CCObject'));
                    g_lglobal.pMyGuildInfo = nil;
                end
                g_lglobal:getAccount():getPlayer():setCommunityId(0);
                g_lglobal:getAccount():getPlayer():setGuildName("");
                -- 清空公会主场景NPC缓存
                g_lglobal.arrNpcCache = { };
                self:lKickGuildDispose();
            end
        end
    elseif buf.iMainType == MAIN_FRIEND then
        -- 服务端推送:好友申请
        if buf.iSubType == CMD_HASADDFRIEND then
            cclog("--------------------------服务端推送:好友申请、新时装道具---------------------------------");
            g_lglobal:setAddFriendNum(buf.iCount);
        end
        -- 更新背包[服务端主动推送数据]
    elseif buf.iMainType == CMD_MAIN_PLAYER then
        if buf.iSubType == CMD_PLAYER_UPDATEPLAYERSTOREEQUIPMENTOK then
            local pDate = LUpdateBag.new();
            pDate:lDataProcessing(buf);
        elseif buf.iSubType == PLAYER_SendRecommendBox then
            CC_SAFE_RELEASE(clscast(g_lglobal.tLimitActivity, 'CCObject'));
            g_lglobal.tLimitActivity = buf;
            clscast(g_lglobal.tLimitActivity, 'CCObject'):retain();

            local sene = CCDirector:sharedDirector():getRunningScene();
            local secenTag = sene:getTag();
            if (secenTag == g_lglobal.SCENEID_ISLAND) then
                layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_ISLAND), "DNDSceneIsLand");
                if (layer ~= nil) then
                    layer:lRefLimitBoxActivity();
                end
            end
        elseif buf.iSubType == PLAYER_TakeOnEquipmentOk then
            local pPlayer = g_lglobal:getAccount():getPlayer();
            pPlayer:setPlayerHp(buf.iHp);
            pPlayer:setPlayerAttack(buf.iAttack);
            pPlayer:setPlayerDefend(buf.iDefend);
            pPlayer:setCrit(buf.iCrit);
            pPlayer:setCritRate(buf.iCritRate);
            pPlayer:setFighting(buf.iFighting);

            -- 升级
            -- 接入Android Oas升级追踪事件

        elseif buf.iSubType == PLAYER_UpdatePlayerLevel then
            -- CCApplication:sharedApplication():callJavaMethod(10004, "Oas track level Event");
            -- CCApplication:sharedApplication():callJavaMethod(10004, "iPlayerLevel = " .. buf.iPlayerLevel);
            g_lglobal:lEfunRequestEvent("roleLevel");
            local levelEventStr = g_lglobal:lGetLevelEvent(buf.iPlayerLevel);
            -- CCApplication:sharedApplication():callJavaMethod(10004, "levelEventStr = " .. levelEventStr);
            CCApplication:sharedApplication():callJavaMethod(114, levelEventStr);
        end
    elseif buf.iMainType == MAIN_BATTLE and buf.iSubType == BATTLE_GotoBattle then
        g_lglobal.iRealMapId = buf.mapId
        -- cclog("&&&&&&&&&&&&&&mapId"..buf.mapId);
    elseif buf.iMainType == MAIN_ROOM or buf.iMainType == MAIN_BOSSMAPROOM then
        if buf.iMainType == MAIN_BOSSMAPROOM then
            -- 进入房间协议
            if buf.iSubType == BOSSMAPROOM_EnterRoomOk then
                g_lglobal.iRealMapId = buf.mapId
                g_lglobal.tFbArea = { };
                for k, v in pairs(buf.tPlayerId) do
                    if v > 0 then
                        local t = { };
                        t.sAreaId = buf.tAreaId[k];
                        t.sAreaCode = buf.tAreaCode[k];
                        t.iSiteNo = -1;
                        t.iRoomId = buf.roomId;
                        if buf.tSiteNo[k] ~= nil then
                            t.iSiteNo = buf.tSiteNo[k];
                        end
                        g_lglobal.tFbArea[v] = t;
                    end
                end

                -- 掠夺战更新多个英雄协议
            elseif buf.iSubType == BOSSMAPROOM_UpdateHeroInfo then
                local data = { }
                data.playerId = buf.playerId
                data.tPretendIds = buf.tPretendIds
                data.tPlayerName = buf.tPlayerName
                data.tLevel = buf.tLevel
                data.tHp = buf.tHp
                data.tAttack = buf.tAttack
                data.tDefend = buf.tDefend
                data.tCrit = buf.tCrit
                data.tCritrate = buf.tCritrate
                data.tWingIds = buf.tWingIds
                data.tSkinIds = buf.tSkinIds
                g_lglobal.theHerosData = data

            elseif buf.iSubType == BOSSMAPROOM_StartKuafuLogin then
                LSceneSpanSever:lCheckUI();
                g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_SPANSEVER, nil);
            end
        end

        -- 好友邀请
        if buf.iSubType == ROOM_BeInvite or buf.iSubType == BOSSMAPROOM_BeInvite then
            local pData = LLoginDispose.new();
            pData:lInviteDispose(buf);
            if (g_lglobal.pMsg == nil) then
                if (g_lglobal:getNowSceneTag() ~= g_lglobal.SCENEID_ISLAND) then
                    g_lglobal.pMsgBuf = buf;
                    g_lglobal:lGotoScene(g_lglobal.SCENEID_INVITATIONMSG, nil);
                end
            end
            -- 组队变化
        elseif buf.iSubType == BOSSMAPROOM_GameQueueOk then
            if (g_lglobal.pParty ~= nil) then
                g_lglobal.pParty:lOnNetRecv(buf);
            else
                g_lglobal.partyTable.partyNum = buf.iPlayerNum;
            end
        end
        -- 充值成功
    elseif buf.iMainType == MAIN_PURCHASE then
        if buf.iSubType == PURCHASE_BuySuccess then
            self:lNotificationSDK(buf);
            local sharedUserObj = CCUserDefault:sharedUserDefault();
            sharedUserObj:setStringForKey('PAY_TID', "");
            sharedUserObj:setStringForKey('PAY_AUTHKEY', "");
            sharedUserObj:setStringForKey('PAY_ITEMID', "");
            sharedUserObj:setStringForKey('PAY_PURCHASE_DATA', "");
            -- 清空数据
            cclog('recharge ok .................');
            -- 充值成功的数据采集
            DNDLogManager:shareInstance():logChargeSuccess(buf.iId);
            if (buf.isFrist == true) and(g_lglobal.tConfig.isShowPretend == true) then
                g_lglobal.isDrawFristPay = true;
                g_lglobal.isFristPay = true;

                local sene = CCDirector:sharedDirector():getRunningScene();
                local secenTag = sene:getTag();
                if (secenTag == g_lglobal.SCENEID_ISLAND) then
                    layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_ISLAND), "DNDSceneIsLand");
                    if (layer ~= nil) then
                        layer:refShouChonglistBtn();
                    end
                end
            end

            if (buf.iProgress > 0) then
                g_lglobal.iMyAddDiam = buf.iProgress;
                g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_AXRIVITYREF);
            end

            if (g_lglobal.pRechargeData ~= nil) then

                -- vip 每日宝箱
                if (g_lglobal.pRechargeData.frontVip == 0) and(buf.iVip > 0) then g_lglobal.pRechargeData.isVipDraw = true; end

                -- 充值成功的数据采集 vip
                if g_lglobal.pRechargeData.frontVip < buf.iVip then
                    DNDLogManager:shareInstance():logChargeSuccess(buf.iVip * -1);
                end
                g_lglobal.pRechargeData.frontVip = buf.iVip;

                local info = g_lglobal:getRechargeInfoById(buf.iId);
                if (info ~= nil) then
                    if (info.code == 'S1001') then
                        if (g_lglobal.pRechargeData.iLastDay < 0) then g_lglobal.pRechargeData.iLastDay = 0; end
                        if (g_lglobal.pRechargeData.iLastDay == 0) and(g_lglobal.pRechargeData.isDraw == false) then
                            g_lglobal.pRechargeData.isDraw = true;
                        end
                        g_lglobal.pRechargeData.iLastDay = g_lglobal.pRechargeData.iLastDay + 30;

                        -- 刷新活动
                        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_ACRIVITYK);
                    end
                end

                if (info ~= nil) then
                    if (info.code == 'D1009') then
                        -- 刷新一元
                        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_RRFYIYUAN);
                    end
                end

            end
            cclog('recharge ok .................');
            if (g_lglobal.pRecharLayer ~= nil) then
                cclog('ref recharge ui...............');
                g_lglobal.pRecharLayer:lPayOk(buf);
            else
                cclog('not ref recharge ui...............');
                if (g_lglobal.pRechargeData ~= nil) then
                    table.insert(g_lglobal.pRechargeData.tFristId, buf.iId);
                    table.insert(g_lglobal.pRechargeData.tFristId, g_lglobal.lGetOtherRechId(buf.iId));
                    g_lglobal.pRechargeData.iDiamond = buf.iDiamond;
                end
            end

            local pDNDAccount = g_lglobal:getAccount();
            if (pDNDAccount:getPlayer() ~= nil) and(buf.iVip > 0) then
                pDNDAccount:getPlayer():setVipLevel(buf.iVip);
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgVip.plist");
            end

            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_REFLASHISLANDVIPICON);
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_REFVIPBOX);
        end
        -- 宠物ok
    elseif buf.iMainType == MAIN_PET then
        if buf.iSubType == PET_GetPetOk then
            g_lglobal:getAccount():addPet(buf.iPetId, buf.iPetShopItemId, buf.level);
        end
        -- 外装
    elseif (buf.iMainType == MAIN_TRATE) then
        if (buf.iSubType == TRATE_BuyPretendOk) then
            g_lglobal:addDress(buf.iShopItemId, buf.iLevel, buf.iPretendId, buf.leftTime, buf.toolsItemNum, 0, buf.iStar, buf.iQuailty);
        end
    elseif buf.iMainType == MAIN_GUILD then
        if (buf.iSubType == GUILD_GetGuildInfo) then
            if (g_lglobal.pMyGuildInfo ~= nil) then
                CC_SAFE_RELEASE(clscast(g_lglobal.pMyGuildInfo, 'CCObject'));
                g_lglobal.pMyGuildInfo = nil;
            end
            g_lglobal.pMyGuildInfo = buf;
            clscast(g_lglobal.pMyGuildInfo, 'CCObject'):retain();

            -- 同步数据
            g_lglobal:getAccount():getPlayer():setCommunityId(g_lglobal.pMyGuildInfo.iGuildId);
            g_lglobal:getAccount():getPlayer():setGuildName(g_lglobal.pMyGuildInfo.sGuildName);
        elseif buf.iSubType == GUILD_StartGuildMatch then
            -- 同步报名数据
            if g_lglobal.pMyGuildInfo ~= nil then
                g_lglobal.pMyGuildInfo.bGuildWarCurLevel = buf.bGuildWarCurLevel;
                g_lglobal.pMyGuildInfo.bGuildWardApplyLevel = buf.bGuildWardApplyLevel;
            end
        end
    end

end


function LGameLogic:lNotificationSDK(buf)
    if buf.iId > 0 and buf.sOrderId ~= nil then
        if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
            local str = '' .. buf.iId .. '|' .. buf.sOrderId;
            CCApplication:sharedApplication():callJavaMethod(LUA_IOS_SDKID, str);
        elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
            -- 安卓接口
        end
    end
end
-- 被踢出公会处理
function LGameLogic:lKickGuildDispose()
    -- 处理返回参数
    g_lglobal:kickGuildDispose();
    -- 公会抽奖
    if g_lglobal:lIsGuildId(g_lglobal:getNowSceneTag()) == true then
        g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil);
    end
end

-- c++调用判断是否lua可调用函数
function lIsLuaFunc(obj, funcName)
    if obj[funcName] ~= nil then
        return true;
    end
    return false;
end

function lCallLuaFunc(obj, strObjectName, strFuncName, ...)
    if CC_TARGET_PLATFORM ~= CC_PLATFORM_WIN32 then
        if obj[strFuncName] ~= nil then
            return obj[strFuncName](obj, ...);
        else
            if obj['setsuper'] == nil then
                local strLuaClassName = "L" .. strObjectName;
                local class = _G[strLuaClassName];
                if nil ~= class then
                    lBindLuaClass(obj, strLuaClassName);
                    if obj[strFuncName] ~= nil then
                        return obj[strFuncName](obj, ...);
                    end
                end
            end
        end
        return -444444444;
    else
        local args = { ...};
        local ret, rs = xpcall( function()
            if obj[strFuncName] ~= nil then
                return obj[strFuncName](obj, unpack(args));
            else
                if obj['setsuper'] == nil then
                    local strLuaClassName = "L" .. strObjectName;
                    local class = _G[strLuaClassName];
                    if nil ~= class then
                        lBindLuaClass(obj, strLuaClassName);
                        if obj[strFuncName] ~= nil then
                            return obj[strFuncName](obj, unpack(args));
                        end
                    end
                end
            end
            return -444444444;
        end , __G__TRACKBACK__);
        return rs;
    end
end

function lBindLuaClass(obj, strLuaClassName)
    local class = _G[strLuaClassName]
    local setsuper = obj['setsuper']
    if strLuaClassName == 'LDNDSceneIsLand' then
        g_lglobal.bindSceneIsLand = true;
    end

    if (class ~= nil and(setsuper == nil or obj.__cname ~= strLuaClassName)) then
        obj = class.setsuper(obj);

        -- cclog(strLuaClassName);
        if obj.lOnBind ~= nil then
            obj:lOnBind();
        end

        if nil ~= obj.registerScriptHandler then
            local pLNode = tolua.cast(obj, "CCNode");
            if nil ~= pLNode and pLNode:getParent() ~= nil then
                -- 直接onenter
                if obj.lOnEnter ~= nil then
                    obj:lOnEnter();
                end
                cclog("lBindLuaClass onenter!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!" .. strLuaClassName);
            end
        end
    end
    return obj;
end

 
function lDisposeScene(iSceneId)
    local cls = LSceneList[iSceneId];

    -- start
    -- 因公会子场景依赖于公会相关信息，所以先跳到公会主界面加载公会信息完成后再进行跳转,
    -- mw 15.9.4

    -- 女神
    if (iSceneId == g_lglobal.SCENEID_GUILDGODDESS and g_lglobal.pMyGuildInfo == nil) then
        local params = g_lglobal:getGotoSceneParams()
        params.taskId = -1
        params.paramA = g_lglobal.SCENEID_GUILDGODDESS
        cls = LSceneList[g_lglobal.SCENEID_GUILD]
        -- 公会秘境报名
    elseif (iSceneId == g_lglobal.tSceneId.SCENEID_LUA_GUILDWAR_HALL) then
        if (g_lglobal:getAccount():getPlayer():getCommunityId() <= 0) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_GUILD_CHAT"));
            return nil;
        end
        if (g_lglobal.pMyGuildInfo == nil) then
            local params = g_lglobal:getGotoSceneParams()
            params.taskId = -1
            params.paramA = g_lglobal.tSceneId.SCENEID_LUA_GUILDWAR_HALL
            cls = LSceneList[g_lglobal.SCENEID_GUILD]
        elseif g_lglobal.pMyGuildInfo.bGuildWardApplyLevel > 0 then
            cls = LSceneList[g_lglobal.tSceneId.SCENEID_LUA_GULIDGVE];
        end
        -- 公会秘境
    elseif (iSceneId == g_lglobal.tSceneId.SCENEID_LUA_GULIDGVE) then
        if (g_lglobal:lIsOnEnterRoom(DEF_CHAPTER_TYPE_GUILPWAR) == false) then
            return;
        elseif (g_lglobal.partyTable.partyNum > 0) then
            g_lglobal.pParty:lEnterPartyIs();
            return;
        end

        if (g_lglobal:getAccount():getPlayer():getCommunityId() <= 0) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil);
            return nil;
        end
    end
    -- end

    return cls;
end

function lDisposeScene2(iSceneId)
    if g_lglobal.tSceneId.SCENEID_LUA_GRADE == iSceneId then
        local params = g_lglobal:getGotoSceneParams();
        if params then
            local taskId = params.taskId;
            local pData = LNetTaskStateChange.new();
            pData.iTaskId = taskId;
            g_lglobal:kickGuildDispose();
            g_lglobal.isGrade = true;
            g_lglobal:lGotoScene(g_lglobal.SCENEID_TASK, nil);
            lSend(pData, nil, false);
        end

        local strGradeKey = "GRADE_URL_KEY";
        local url = CCUserDefault:sharedUserDefault():getStringForKey(strGradeKey);
        if url ~= nil and url ~= "" then
            DNDUtil:openURL(url);
        end
        return false;
    end
end

-- 添加场景切换处理
function lOnSceneChange(iSceneId, pScene, strSceneName)

    if lDisposeScene2(iSceneId) == false then return; end
    -- 映射c++ scene对象
    if LSceneList[iSceneId] ~= nil then

        local cls = lDisposeScene(iSceneId);

        if cls == nil then return; end

        local pLScene = nil;
        local bIsNew = false;

        if pScene ~= nil then
            if pScene['setsuper'] == nil then
                local pCastScene = tolua.cast(pScene, strSceneName);
                pLScene = cls.setsuper(pCastScene);
            else
                pLScene = pScene;
            end
        else
            bIsNew = true;
            pLScene = cls.new();
        end


        local bIsAddScene = true;
        if nil ~= pLScene and nil ~= pLScene.lInit then
            bIsAddScene = pLScene:lInit();
        end

        local pLNode = clscast(pLScene, "CCNode");
        local pParent = pLNode:getParent();
        if pParent ~= nil and bIsNew == true and(bIsAddScene == nil or bIsAddScene == true) then
            DNDDirector:sharedDirector():replaceScene(clscast(pLNode:getParent(), 'CCScene'));
        end
    end

    local nextScene = CCDirector:sharedDirector():getNextScene();

    if (g_lglobal.partyTable.partyNum > 0) then
        if (nextScene ~= nil) then
            if (nextScene:getTag() ~= g_lglobal.SCENEID_BOSSMAPROOM) then
                local layer = LLayerParty.new();

                if (nextScene:getTag() == g_lglobal.SCENEID_ISLAND) then
                    nextScene:addChild(clscast(layer, 'CCNode'));
                elseif (nextScene:getTag() ~= g_lglobal.SCENEID_PVEGAMESCENE) then
                    layer:lSetMode(1);
                    nextScene:addChild(clscast(layer, 'CCNode'), 222);
                end
            end
        end
    end

    if g_lglobal.bConsoleEnabled == true then
        if nextScene ~= nil then
            if iSceneId ~= g_lglobal.SCENEID_PVE_GAMEFRONT and iSceneId ~= g_lglobal.SCENEID_CHATNOMAL then
                local consoleLayer = LDNDSceneConsole.new();
                nextScene:addChild(clscast(consoleLayer, 'CCNode'), 9999);
            end
            --    elseif iSceneId == g_lglobal.SCENEID_PVPGAMESCENE and pScene ~= nil then
            --        local consoleLayer = LDNDSceneConsole.new();
            --        clscast(pScene, 'CCNode'):addChild(clscast(consoleLayer, 'CCNode'), 9999);
        elseif nil ~= pScene then
            local pLNode = clscast(pScene, "CCNode");
            if iSceneId ~= g_lglobal.SCENEID_PVE_GAMEFRONT and iSceneId ~= g_lglobal.SCENEID_CHATNOMAL then
                local consoleLayer = LDNDSceneConsole.new();
                pLNode:addChild(clscast(consoleLayer, 'CCNode'), 9999);
            end
        end
    end

    -- 判断是否打开重编译按钮
    if CC_TARGET_PLATFORM == CC_PLATFORM_WIN32 then
        if (g_lglobal.tConstant.ISRESETBTN == true) then
            local nextScene = CCDirector:sharedDirector():getNextScene();
            lResetBtn(nextScene);
        end
    end
end

function lResetBtn(pParent)

    local onBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end
        lReloadLua();
        g_lgameLogic:lOnInitNetWork()
    end

    local pUILayer = TouchGroup:create();
    local pLayout = Layout:create();
    pUILayer:addWidget(pLayout);
    local pBtn = Button:create();
    pBtn:loadTextures(UI_PATH_COCOUINEW .. 'btn/imgPQjiasu.png', UI_PATH_COCOUINEW .. 'btn/imgPQjiasu.png', '');
    pBtn:setPosition(CCPoint(DNDUtil:GetWindowSizeInPixels().width - 30, DNDUtil:GetWindowSizeInPixels().height * 0.5));
    pBtn:setTouchEnabled(true);
    pLayout:addChild(clscast(pBtn, 'CCNode'));
    pBtn:addTouchEventListener(onBtn);
    if (pParent ~= nil) then
        pParent:removeChildByTag(4443, true);
        pParent:addChild(clscast(pUILayer, 'CCNode'), 2000, 4443);
    else
        pLayout:removeChildByTag(4443, true);
        pLayout:addNode(clscast(pUILayer, 'CCNode'), 2000, 4443);
    end
end

function CC_SAFE_RELEASE(obj)
    if obj ~= nil then
        if obj.release ~= nil then
            obj:release();
        else
            clscast(obj, "CCObject"):release();
        end
    end
end

function CC_SAFE_DELETE(obj)
    CC_SAFE_DELETE_FUNC(obj);
end


-- lua命名规则
-- 1.所有自定义类都要以L开头，代表lua的类
-- 2.所有类的方法都要以l开头,代表lua的方法
-- 3.所有变量的声明都要添加类型前缀，例如int类型的 local iNum;  string类型的 local strContent 实例类型 local pLGameLogic 数组类型 local arrTitles table类型 local tTitles 等等



