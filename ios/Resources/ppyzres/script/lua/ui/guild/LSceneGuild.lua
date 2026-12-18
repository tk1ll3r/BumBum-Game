-- region *.lua
-- Date
-- 此文件由[BabeLua]插件自动生成
LSceneGuild = class("LSceneGuild", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_GUILD), "CCNode"):getChildByTag(g_lglobal.SCENEID_GUILD), "DNDScene");
end );

local m = LSceneGuild;

m.pUILayer = nil;
-- m.bIsLoadHero = false;
-- 成功创建公会后进来：0不是；1是；
m.iCreateGuild = 0;
m.pLayout = nil;
m.pWalkArea = nil;
m.pChatPanel = nil;     -- 聊天面板
m.pImgFbshare = nil;    -- 分享按钮
m.iUpdateSchedule = 0;
-- m.heroNpc = { };
-- m.npcInfos = { };
-- m.npcBodys = { };

m.isCreateOnlineNpc = false;

m.arrHeroNpcInfo = { };
-- 测试用
-- m.friendInfo = { };

m.pNvShenContainer = nil;



-- 初始化函数
function LSceneGuild:lInit()
    -- cclog("Init LSceneGuild");
    local params = g_lglobal:getGotoSceneParams()
    self.gotoSceneTskId = params.taskId
    self.gotoSceneParamA = params.paramA
    self.iCreateGuild = params.paramB
    return true;
end

function LSceneGuild:lInitUI()

    self.pChatPanel = nil;

    self.pUILayer = TouchGroup:create();
    self.pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Gonghui.json");
    if (self.pLayout ~= nil) then
        self.pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        self.pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        self.pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(self.pLayout);
    end
    cclog("width = " .. DNDUtil:GetWindowSizeInPixels().width .. " height = " .. DNDUtil:GetWindowSizeInPixels().height);
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    self.pImgFbshare = _.getImageViewByName(self.pLayout, 'imgFbshare')
    self.pImgFbshare:setVisible(false)

    -- cclog("加载界面成功");
    -- 注册网络监听
    self:AddNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetPlayerBodyEquipmentOk);
    self:AddNetEventListener(CMD_MAIN_PLAYER, PLAYER_SendOnlinePlayer);
    self:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildInfo);
    -- 提前加载英雄时装数据
    g_lglobal:getMyDressData()
    return true;
end

function LSceneGuild:lOnEnter()
    -- cclog("lOnEnter LSceneGuild");
    self:lInitUI();
    -- cclog("width = "..clscast(self.pLayout, "CCNode"):getWidth().." height = "..clscast(self.pLayout, "CCNode"):getHeight());
    -- self.pLayout:setAnchorPoint(ccp(480,320));
    self:setLayoutToCenter();
    -- 初始化按钮事件
    self:lInitBtn();
    self.pWalkArea = _.getPanelByName(self.pLayout, 'PanelWalkArea');

    -- self.pLayout:addChild(goods);
    local that = self;
    local updateFun = function()
        that:lUpdate();
    end
    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(updateFun, 0.2, false);

    -- 判断是否是低端机,若是,则只创建自己
    -- self.isCreateOnlineNpc = CCDirector:sharedDirector():isLowDev();
    -- cclog("CCDirector:sharedDirector():isLowDev() = "..CCDirector:sharedDirector():isLowDev());



    self:lCreateNpcs();

    self:lLoadGuildInfo();
    self:LInitChat();

    if (CCDirector:sharedDirector():isLowDev() == false) then
        self:lPlayAnima();
    end

    self:showGoddess(28000);

    -- 请求背包数据
    g_lglobal:getAccount():getBagData();

    self:lAddEffect();

    self:lRefRouletteDot();
    self:lRefGuildCombatDot();
    self:lRefNvDot();
end

function LSceneGuild:lCreateGuildShare()
    -- 创建成功
    if self.iCreateGuild == 1 then
        -- 触发创建公会SDK分享事件 类型1: 调用即分享
        local iMainType = g_lglobal.tConstant.FB_MAINTYPE_CGH
        local targetVal = g_lglobal.tConstant.FB_VAL_ALWAYSHARE
        local shareType = g_lglobal.tConstant.FB_SHARE_TYPE_1
        local paramsValue = g_lglobal.pMyGuildInfo.sGuildName
        g_lglobal:lCheckShowSdkShare(iMainType, 1, targetVal, shareType, self.pImgFbshare, paramsValue)
    end
end

function LSceneGuild:showGoddess(id)
    self.pNvShenContainer = _.getPanelByName(self.pLayout, 'imgEffShuiJing');
    self.pNvShenContainer:setPositionY(self.pNvShenContainer:getPositionY());
    local gooddess = g_lglobal:getOriginalGoodsById(id);
    local effectName = string.gsub(gooddess.icon, 'jpg', 'ccbi');
    local effect = DNDUiHelper:createCCBEffect(effectName);
    effect:setScale(0.7);
    _.addNode(self.pNvShenContainer, effect);
end

function LSceneGuild:setLayoutToCenter()
    local pCenterPanel = _.getPanelByName(self.pLayout, 'Panel_move');
    clscast(pCenterPanel, 'CCNode'):setPositionX(DNDUtil:GetWindowSizeInPixels().width * 0.5 + DNDUtil:getXEdgeCut());
end
function LSceneGuild:LInitChat()
    if self.pChatPanel == nil then
        self.pChatPanel = g_lglobal:getChat(0);
        clscast(self, 'CCNode'):addChild(clscast(self.pChatPanel, 'CCNode'));
    end
end

-- 动画
function LSceneGuild:lPlayAnima()
    local yun = ActionManager:shareManager():getActionByName("UI_Gonghui.json", "yun");
    local zp = ActionManager:shareManager():getActionByName("UI_Gonghui.json", "zhuanpan");
    yun:play();
    zp:play();
end

-- 刷新公告
function LSceneGuild:lRefNotice()
    local pNoticeTxt = self.pUILayer:getWidgetByName('imgDi2');
    local pNotic = _.getLabelByName(pNoticeTxt, 'labNeirong');
    pNotic:setText(g_lglobal.pMyGuildInfo.sNotice);
    -- 触发加入公会SDK分享事件 类型:4 值变动时分享
    self:lSdkShareAddInGuild();

end

-- 刷新公会信息
function LSceneGuild:lRefGuildInfo()
    local pInfo = self.pUILayer:getWidgetByName('imgDi1');
    local pLv = _.getLabelByName(pInfo, 'Label_GHlevel');
    local pGuildName = _.getLabelByName(pInfo, 'Label_GHname0');
    local pGuildName1 = _.getLabelByName(pInfo, 'Label_GHname1');
    local pId = _.getLabelByName(pInfo, 'Label_GHid');
    local pName = _.getLabelByName(pInfo, 'Label_GHhuizhang');
    local pMemBer = _.getLabelByName(pInfo, 'Label_GHrenshu_7');
    local pExp = _.getLabelByName(pInfo, 'Label_GHrenshu_7_0');
    local pre = _.getLoadingBarByName(pInfo, 'ProgressBar_82');
    local buf = g_lglobal.pMyGuildInfo;
    pLv:setText(buf.iGuildLevel);
    pGuildName:setText(buf.sGuildName);
    pGuildName1:setText(buf.sGuildName);
    pId:setText(buf.iGuildId);
    pName:setText(buf.sChairmanName);

    local level = buf.iGuildLevel;
    local str = '';
    for k, v in pairs(g_lglobal.tGuildBaseInfo) do
        if (v.level == level) then
            str = string.format('%d/%d', buf.iGuidPresonNum, v.max_member);
            break;
        end
    end
    pMemBer:setText(str);

    local p = 100;
    local isShow = false;
    local exp = 0;
    for k, v in pairs(g_lglobal.tGuildBaseInfo) do
        if (v.level ==(level - 1)) then
            exp = v.need_exp;
        elseif (v.level ==(level)) then
            p = buf.iGuildProsperous /(v.need_exp - exp) * 100;
            str = string.format('%d/%d', buf.iGuildProsperous,(v.need_exp - exp));
            isShow = true;
            break;
        end
    end

    if (p > 100) then p = 100 end
    if (p < 7) then p = 7 end

    pExp:setText(str);
    pExp:setVisible(isShow);
    pre:setPercent(p);
end

function LSceneGuild:lLoadGuildInfo()
    if (g_lglobal.pMyGuildInfo == nil) then
        -- 加载公会信息
        local pData = LNetGetGuildInfo.new();
        lSend(pData, self, false);
    else
        -- 同步数据
        g_lglobal:getAccount():getPlayer():setCommunityId(g_lglobal.pMyGuildInfo.iGuildId);
        g_lglobal:getAccount():getPlayer():setGuildName(g_lglobal.pMyGuildInfo.sGuildName);
        self:lRefNotice();
        self:lRefGuildInfo();
    end
end

function LSceneGuild:lCreateNpcs()
    -- 创建本机玩家NPC
    local pPlayer = g_lglobal:getAccount():getPlayer();
    local pHero = DNDHeroNpc:create();
    local pFriendInfo = pHero:getNpcFriendInfo();
    local pEquipmentInfo = pHero:getNpcEquipmentInfo();

    pFriendInfo.id = pPlayer:getPlayerId();
    pFriendInfo.name = pPlayer:getPlayerName();
    pFriendInfo.level = pPlayer:getPlayerCurLevel();
    pFriendInfo.avatarId = pPlayer:getAvatarId();
    pFriendInfo.atk = pPlayer:getFighting();
    pFriendInfo.vipLevel = pPlayer:getVipLevel();
    if (pPlayer:getPlayerSex() == 1) then pFriendInfo.gender = true else pFriendInfo.gender = false end
    pFriendInfo.role = pPlayer:getJobType();

    pEquipmentInfo.bSex = pPlayer:getPlayerSex();
    pEquipmentInfo.bJobType = pPlayer:getJobType();
    pEquipmentInfo.bMedalLevel = g_lglobal:getAdvancedLevelById(pPlayer:getSuitMedalId());
    local arrItemId = { };
    table.insert(arrItemId, pPlayer:getSuitHead());
    table.insert(arrItemId, pPlayer:getSuitBody());
    table.insert(arrItemId, pPlayer:getNecklaceId());
    table.insert(arrItemId, pPlayer:getRRingId());
    table.insert(arrItemId, pPlayer:getSuitWeapon());
    table.insert(arrItemId, pPlayer:getSuitWing());
    table.insert(arrItemId, pPlayer:getSuitFace());
    table.insert(arrItemId, pPlayer:getLRingId());
    table.insert(arrItemId, pPlayer:getSuitPretend());
    table.insert(arrItemId, pPlayer:getSuitMedalId());
    pEquipmentInfo.vItemId = table:toShorts(arrItemId);

    local pretendId = pPlayer:getSuitPretend();
    local zh = pPlayer:getBattleSpiritsLv();

    pEquipmentInfo.vTeamId = table:toShorts( { pretendId });
    pEquipmentInfo.vBattleSpiritsLv = table:toBytes( { zh });
    local iSkinId = pPlayer:getSkinId();
    pEquipmentInfo.vSkinId = table:toShorts( { iSkinId });

    pHero:setPlayerInfo(pFriendInfo);
    pHero:setPlayerBodyInfo(pEquipmentInfo);
    pHero:retain();

    local tHeroInfo = { };
    tHeroInfo.pHeroNpc = pHero;
    tHeroInfo.added = true;
    tHeroInfo.iPlayerId = pPlayer:getPlayerId();

    table.insert(self.arrHeroNpcInfo, tHeroInfo);


    -- pHero:setHeroScale(0.42);


    if (#(g_lglobal.arrNpcCache) > 0) then
        self:lAutoAddNpcsByCache();
        self:lAddNpcToWalkArea(pHero);
        return;
    else
        self:lAddNpcToWalkArea(pHero);
    end



    cclog("getScaleX = " .. pHero:getScaleX() .. "getScaleY = " .. pHero:getScaleY());

    -- 创建其余在线玩家Npc
    if (self.isCreateOnlineNpc == false) then
        self.isCreateOnlineNpc = true;
        --        local pData = LNetGetOnlinePlayer.new();
        local pData = LNetGetMemberListOK.new();
        pData.iIndex = 0;
        lSend(pData, self, false);
        -- lSend(pData, self, true);
    end
end

function LSceneGuild:lUpdate()
    -- 更新随机走动玩家Npc的Z坐标
    self:lRefreshHeroNpcOrder();
end

function LSceneGuild:lOnNetRecv(buf)
    -- cclog("lOnNetRecv LSceneGuild");
    if buf.iMainType == MAIN_PLAYER then
        --        if (buf.iSubType == PLAYER_SendOnlinePlayer) then
        --            self:lCreateNpcFriendInfo(buf);

        if (buf.iSubType == PLAYER_GetPlayerBodyEquipmentOk) then
            self:lCreateNpcEquipmentInfo(buf);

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
            self:lRefNotice();
            self:lRefGuildInfo();

            -- begin
            -- 公会子场景依赖于公会相关信息，必须等公会信息加载完成才进行跳转
            -- mw 15.9.3
            if (self.gotoSceneTskId == -1) then
                g_lglobal:lGotoScene(self.gotoSceneParamA, nil)
                self.gotoSceneTskId = 0
                self.gotoSceneParamA = 0
            end
            -- end

            -- 成功创建公会分享
            self:lCreateGuildShare();

            self:lRefRouletteDot();

        elseif (buf.iSubType == GUILD_GetGuildUserList) then
            self:lCreateNpcFriendInfo(buf);
        end
    end
end




function LSceneGuild:lOnExit()
    -- cclog("lOnExit LSceneGuild");
    self:removeNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetPlayerBodyEquipmentOk);
    self:removeNetEventListener(CMD_MAIN_PLAYER, PLAYER_SendOnlinePlayer);
    for i = 1, #(self.arrHeroNpcInfo) do
        CC_SAFE_RELEASE(self.arrHeroNpcInfo[i].pHeroNpc);
    end
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
    end
end 



-- 公会排行榜点击事件
function LSceneGuild:lOnRankBtnClick()
    return function(pSender, eventType)
        DNDUiHelper:toggleBtnBgShowHide(pSender, eventType);
        if (eventType == TOUCH_EVENT_ENDED) then
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:getGotoSceneParams().taskId = -1;
            pGotoParams:setBackSceneId(g_lglobal.SCENEID_GUILD);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_RANKINGS, pGotoParams);
        end
    end
end

-- 公会大厅点击事件
function LSceneGuild:lOnGuildBtnClick()
    return function(pSender, eventType)
        DNDUiHelper:toggleBtnBgShowHide(pSender, eventType);
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILDINFO, nil);
        end
    end
end

-- 公会商店点击事件
function LSceneGuild:lOnShopBtnClick()
    return function(pSender, eventType)
        DNDUiHelper:toggleBtnBgShowHide(pSender, eventType);
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("lOnShopBtnClick");
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILDMALL, nil);
        end
    end
end

-- 公会战役点击事件
function LSceneGuild:lOnBattleBtnClick()
    return function(pSender, eventType)
        DNDUiHelper:toggleBtnBgShowHide(pSender, eventType);
        if (eventType == TOUCH_EVENT_ENDED) then
            if (g_lglobal.tConfig.isOpenGuildZhang == true) then
                g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_PVP, nil);
            end
        end
    end
end

-- 守护女神点击事件
function LSceneGuild:lOnGoddessBtnClick()
    return function(pSender, eventType)
        DNDUiHelper:toggleBtnBgShowHide(pSender, eventType);
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILDGODDESS, nil);
        end
    end
end

-- 公会福利点击事件
function LSceneGuild:lOnWealBtnClick()
    return function(pSender, eventType)
        DNDUiHelper:toggleBtnBgShowHide(pSender, eventType);
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_ROULETTE, nil);
            cclog("lOnWealBtnClick");
        end
    end
end

-- 门点击事件
function LSceneGuild:lOnQiangBtnClick()
    return function(pSender, eventType)
        DNDUiHelper:toggleBtnBgShowHide(pSender, eventType);
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("lOnQiangBtnClick");
        end
    end
end

-- 泉水点击事件
function LSceneGuild:lOnQuanShuiBtnClick()
    return function(pSender, eventType)
        DNDUiHelper:toggleBtnBgShowHide(pSender, eventType);
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("lOnQuanShuiBtnClick");
        end
    end
end

-- 公会战点击事件
function LSceneGuild:lOnGuildWarBtnClick()
    return function(pSender, eventType)
        DNDUiHelper:toggleBtnBgShowHide(pSender, eventType);
        if (eventType == TOUCH_EVENT_ENDED) then
            if g_lglobal.pMyGuildInfo ~= nil and g_lglobal.pMyGuildInfo.bGuildWardApplyLevel > 0 then
                -- 如果已经报名直接进入公会地图
                g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_GULIDGVE, nil);
            else
                g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_GUILDWAR_HALL, nil);
            end
        end
    end
end


-- 英雄点击事件
function LSceneGuild:lOnHeroTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            -- local panel =  clscast(pSender, "Layout");
            local iPlayerId = pSender:getTag();
            if (iPlayerId == -1) then return; end
            local pDataPlayer = g_lglobal:getAccount():getPlayer();


            if (iPlayerId == pDataPlayer:getPlayerId()) then
                local pGotoParams = DNDGotoSceneParams:create();
                pGotoParams:setBackSceneId(g_lglobal.SCENEID_GUILD);
                g_lglobal:lGotoScene(g_lglobal.SCENEID_PLAYERINFO, pGotoParams);

            else
                local pGotoParams = DNDGotoSceneParams:create();
                pGotoParams:getGotoSceneParams().taskId = -1;
                pGotoParams:getGotoSceneParams().paramA = iPlayerId;
                g_lglobal:lGotoScene(g_lglobal.SCENEID_PLAYERINFONEW, pGotoParams);
            end
        end
    end
end



function LSceneGuild:lCreateNpcEquipmentInfo(buf)
    for i = 1, #(self.arrHeroNpcInfo) do
        if (self.arrHeroNpcInfo[i].iPlayerId == buf.iPlayerId) then
            local npcEquipmentInfo = self.arrHeroNpcInfo[i].pHeroNpc:getNpcEquipmentInfo();
            npcEquipmentInfo.vItemId = table:toShorts(buf.tItemId);
            npcEquipmentInfo.vTeamId = table:toShorts(buf.tTeamId);
            npcEquipmentInfo.vBattleSpiritsLv = table:toBytes(buf.tBattleSpiritsLv);
            npcEquipmentInfo.vSkinId = table:toShorts(buf.tSkinId);
            npcEquipmentInfo.bSex = buf.bSex;
            npcEquipmentInfo.bJobType = buf.bJobType;
            npcEquipmentInfo.bMedalLevel = buf.bMedalLevel;
            npcEquipmentInfo.vSkinId = table:toShorts(buf.tSkinId);
            self.arrHeroNpcInfo[i].pHeroNpc:setPlayerBodyInfo(npcEquipmentInfo);
            -- 设置Npc装备信息,并将Npc加入到移动层.
            if (self.arrHeroNpcInfo[i].added == false) then
                self.arrHeroNpcInfo[i].added = true;
                self:lAddNpcToWalkArea(self.arrHeroNpcInfo[i].pHeroNpc);
            end
        end
    end
    -- 创建下一个Npc
    self:lCreateNextNpc();
end

function LSceneGuild:lCreateNpcFriendInfoByOnlineFlag(buf, useOnline)
    for i = 1, #(buf.tPlayerId) do
        if (#(self.arrHeroNpcInfo) < 4) then
            local havedNpc = false;
            for j = 1, #(self.arrHeroNpcInfo) do
                if (self.arrHeroNpcInfo[j].iPlayerId == buf.tPlayerId[i]) then
                    havedNpc = true;
                end
            end
            local isOnline = buf.tState[i];
            if (useOnline == false) then isOnline = true; end;
            if (havedNpc == false and isOnline == true) then
                local pCurrentNpc = DNDHeroNpc:create();
                local pNpcFriendInfo = pCurrentNpc:getNpcFriendInfo();
                pNpcFriendInfo.id = buf.tPlayerId[i];
                pNpcFriendInfo.name = buf.tName[i];
                pNpcFriendInfo.level = buf.tLevel[i];
                pCurrentNpc:setPlayerInfo(pNpcFriendInfo);
                pCurrentNpc:retain();
                local tCNpcInfo = { };
                tCNpcInfo.pHeroNpc = pCurrentNpc;
                tCNpcInfo.added = false;
                tCNpcInfo.iPlayerId = buf.tPlayerId[i];
                -- 将生成的NPC数据存储到heroNpcInfo数组里
                table.insert(self.arrHeroNpcInfo, tCNpcInfo);
            end
        end
    end
    -- 创建下一个Npc
    self:lCreateNextNpc();
end

function LSceneGuild:lCreateNpcFriendInfo(buf)
    --    for i = 1, #(buf.tPlayerId) do
    --        if (#(self.arrHeroNpcInfo) < 4) then
    --            local havedNpc = false;
    --            for j = 1, #(self.arrHeroNpcInfo) do
    --                if (self.arrHeroNpcInfo[j].iPlayerId == buf.tPlayerId[i]) then
    --                    havedNpc = true;
    --                end
    --            end
    --            if (havedNpc == false) then
    --                local pCurrentNpc = DNDHeroNpc:create();
    --                local pNpcFriendInfo = pCurrentNpc:getNpcFriendInfo();
    --                pNpcFriendInfo.id = buf.tPlayerId[i];
    --                pNpcFriendInfo.name = buf.tPlayerName[i];
    --                pNpcFriendInfo.level = buf.tLevel[i];
    --                pNpcFriendInfo.gender = buf.tSex[i];
    --                pNpcFriendInfo.avatarId = buf.tAvatars[i];
    --                pNpcFriendInfo.atk = buf.tFighting[i];
    --                pNpcFriendInfo.vipLevel = buf.tVipLevel[i];
    --                pNpcFriendInfo.role = buf.tRoles[i];
    --                pNpcFriendInfo.isFriend = buf.tIsFriend[i];

    --                pCurrentNpc:setPlayerInfo(pNpcFriendInfo);
    --                pCurrentNpc:retain();
    --                local tCNpcInfo = { };
    --                tCNpcInfo.pHeroNpc = pCurrentNpc;
    --                tCNpcInfo.added = false;
    --                tCNpcInfo.iPlayerId = buf.tPlayerId[i];
    --                -- 将生成的NPC数据存储到heroNpcInfo数组里
    --                table.insert(self.arrHeroNpcInfo, tCNpcInfo);
    --            end
    --        end
    --    end
    self:lCreateNpcFriendInfoByOnlineFlag(buf, true);
    data = { };
    data.tPlayerId = buf.tPlayerId;
    data.tState = buf.tState;
    data.tName = buf.tName;
    data.tLevel = buf.tLevel;
    if (#(self.arrHeroNpcInfo) < 4) then
        -- self:lCreateNpcFriendInfoByOnlineFlag(buf, false);
        local that = self;
        local fun = function()
            that:lCreateNpcFriendInfoByOnlineFlag(data, false);
        end
        local pDelayTime = CCDelayTime:create(1.6);
        local pCallFunc = CCCallFunc:create(fun);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
    end
end

function LSceneGuild:lAutoAddNpcsByCache()
    local pPlayer = g_lglobal:getAccount():getPlayer();
    for kk, vv in pairs(g_lglobal.arrNpcCache) do
        if (pPlayer:getPlayerId() ~= vv.frId) then
            local pCurrentNpc = DNDHeroNpc:create();
            local pNpcFriendInfo = pCurrentNpc:getNpcFriendInfo();
            pNpcFriendInfo.id = vv.frId;
            pNpcFriendInfo.name = vv.frName;
            pNpcFriendInfo.level = vv.frLevel;
            pCurrentNpc:setPlayerInfo(pNpcFriendInfo);
            local npcEquipmentInfo = pCurrentNpc:getNpcEquipmentInfo();
            npcEquipmentInfo.vItemId = table:toShorts(vv.eqVitemId);
            npcEquipmentInfo.bJobType = vv.eqBjobType;
            npcEquipmentInfo.bMedalLevel = vv.eqBmedalLevel;
            npcEquipmentInfo.bSex = vv.eqBsex;

            npcEquipmentInfo.vTeamId = table:toShorts(vv.vTeamId);
            npcEquipmentInfo.vBattleSpiritsLv = table:toBytes(vv.vBattleSpiritsLv);
            npcEquipmentInfo.vSkinId = table:toShorts(vv.vSkinId);

            pCurrentNpc:setPlayerBodyInfo(npcEquipmentInfo);
            pCurrentNpc:retain();
            local tHeroInfo = { };
            tHeroInfo.pHeroNpc = pCurrentNpc;
            tHeroInfo.added = false;
            tHeroInfo.iPlayerId = vv.frId;
            table.insert(self.arrHeroNpcInfo, tHeroInfo);
        end
    end

    local callFun = function()
        for k, v in pairs(self.arrHeroNpcInfo) do
            if (v.added == false) then
                self:lAddNpcToWalkArea(v.pHeroNpc);
                v.added = true;
                break;
            end
        end
    end
    --        for k, v in pairs(self.arrHeroNpcInfo) do
    --            if (v.added == false) then
    --                local pDelayTime = CCDelayTime:create(3);
    --                local pCallFunc = CCCallFunc:create(callFun);
    --                local arr = CCArray:create();
    --                arr:addObject(pDelayTime);
    --                arr:addObject(pCallFunc);
    --                local pSequence = CCSequence:create(arr);
    --                clscast(self, 'CCNode'):runAction(pSequence);
    --                break;
    --            end
    --        end
    --    end

    local startTime = 3;

    for k, v in pairs(self.arrHeroNpcInfo) do
        if (v.added == false) then
            local pDelayTime = CCDelayTime:create(startTime);
            local pCallFunc = CCCallFunc:create(callFun);
            local arr = CCArray:create();
            arr:addObject(pDelayTime);
            arr:addObject(pCallFunc);
            local pSequence = CCSequence:create(arr);
            clscast(self, 'CCNode'):runAction(pSequence);
            startTime = startTime + 3;
        end
    end

end
-- 创建下一个Npc
function LSceneGuild:lCreateNextNpc()
    local createOneNpcFun = function()
        for j = 1, #(self.arrHeroNpcInfo) do
            if (self.arrHeroNpcInfo[j].added == false) then
                local pData = LNetGetBodyEquipment.new();
                pData.iPlayerId = self.arrHeroNpcInfo[j].iPlayerId;
                lSend(pData, self, false);
                break;
            end
        end
    end

    --    if (#(self.arrHeroNpcInfo) == 4 and #(g_lglobal.arrNpcCache) == 0) then
    --        for i = 1, #(self.arrHeroNpcInfo) do
    --            local pHeroNpc = self.arrHeroNpcInfo[i].pHeroNpc;
    --            tNpcCache = { };
    --            local pNpcFriendInfo = pHeroNpc:getNpcFriendInfo();
    --            local npcEquipmentInfo = pHeroNpc:getNpcEquipmentInfo();

    --            tNpcCache.frId = pNpcFriendInfo.id;
    --            tNpcCache.frName = pNpcFriendInfo.name;
    --            tNpcCache.frLevel = pNpcFriendInfo.level;

    --            tNpcCache.eqVitemId = npcEquipmentInfo.vItemId;
    --            tNpcCache.eqBsex = npcEquipmentInfo.bSex;
    --            tNpcCache.eqBjobType = npcEquipmentInfo.bJobType;
    --            tNpcCache.eqBmedalLevel = npcEquipmentInfo.bMedalLevel;

    --            table.insert(g_lglobal.arrNpcCache, tNpcCache);
    --        end
    --    end


    local pDelayTime = CCDelayTime:create(3);
    local pCallFunc = CCCallFunc:create(createOneNpcFun);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end

function LSceneGuild:lAddNpcToWalkArea(pHeroNpc)
    if (self.pWalkArea) then
        pHeroNpc:setPosition(self:lGetRandomNpcPosition());
        pHeroNpc:setTouchEnabled(true);
        pHeroNpc:addTouchEventListener(self:lOnHeroTouch());
        self.pWalkArea:addChild(pHeroNpc);
        pHeroNpc:setHeroScale(0.42);
    end
    local addNpcFinish = true;
    for i = 1, #(self.arrHeroNpcInfo) do
        if (self.arrHeroNpcInfo[i].added == false) then
            addNpcFinish = false;
            break;
        end
    end
    if (addNpcFinish == true) then
        g_lglobal.arrNpcCache = { };
        for k, v in pairs(self.arrHeroNpcInfo) do
            local pHeroNpc = v.pHeroNpc;
            tNpcCache = { };
            local pNpcFriendInfo = pHeroNpc:getNpcFriendInfo();
            local npcEquipmentInfo = pHeroNpc:getNpcEquipmentInfo();

            tNpcCache.frId = pNpcFriendInfo.id;
            tNpcCache.frName = pNpcFriendInfo.name;
            tNpcCache.frLevel = pNpcFriendInfo.level;
            tNpcCache.eqVitemId = { };
            local size = npcEquipmentInfo.vItemId:size();
            for i = 0, size - 1 do
                table.insert(tNpcCache.eqVitemId, npcEquipmentInfo.vItemId[i]);
            end

            tNpcCache.eqBjobType = npcEquipmentInfo.bJobType;
            tNpcCache.eqBmedalLevel = npcEquipmentInfo.bMedalLevel;
            tNpcCache.eqBsex = npcEquipmentInfo.bSex;

            tNpcCache.vTeamId = { };
            size = npcEquipmentInfo.vTeamId:size();
            for i = 0, size - 1 do
                table.insert(tNpcCache.vTeamId, npcEquipmentInfo.vTeamId[i]);
            end

            tNpcCache.vBattleSpiritsLv = { };
            size = npcEquipmentInfo.vBattleSpiritsLv:size();
            for i = 0, size - 1 do
                table.insert(tNpcCache.vBattleSpiritsLv, npcEquipmentInfo.vBattleSpiritsLv[i]);
            end

            tNpcCache.vSkinId = { };
            size = npcEquipmentInfo.vSkinId:size();
            for i = 0, size - 1 do
                table.insert(tNpcCache.vSkinId, npcEquipmentInfo.vSkinId[i]);
            end

            table.insert(g_lglobal.arrNpcCache, tNpcCache);
        end
    end
end


function LSceneGuild:lRefreshHeroNpcOrder()
    for i = 1, #(self.arrHeroNpcInfo) do
        if (self.arrHeroNpcInfo[i].added == true) then
            local pHeroNpc = self.arrHeroNpcInfo[i].pHeroNpc;
            pHeroNpc:setZOrder(- pHeroNpc:getPositionY());
        end
    end
end



function LSceneGuild:lGetRandomNpcPosition()
    local npcPosition = ccp(0, 0);
    if (self.pWalkArea ~= nil) then
        local area = self.pWalkArea:getSize();
        npcPosition.x = math.random(0, area.width);
        npcPosition.y = math.random(0, area.height);
    end
    return npcPosition;
end


function LSceneGuild:lInitBtn()
    local onCloseClick = function(pSend, iType)
        DNDUiHelper:toggleBtnBgShowHide(pSend, iType);
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil, true);
    end

    local pClose = self.pUILayer:getWidgetByName('btnFanHui');
    if (pClose ~= nil) then
        pClose:setTouchEnabled(true);
        pClose:addTouchEventListener(onCloseClick);
    end

    local pRankBtn = self.pUILayer:getWidgetByName('btnPaiHang');
    if (pRankBtn ~= nil) then
        pRankBtn:setTouchEnabled(true);
        pRankBtn:addTouchEventListener(self:lOnRankBtnClick());
    end

    local pGuildBtn = self.pUILayer:getWidgetByName('btnGongHui');
    if (pGuildBtn ~= nil) then
        pGuildBtn:setTouchEnabled(true);
        pGuildBtn:addTouchEventListener(self:lOnGuildBtnClick());
    end

    local pShopBtn = self.pUILayer:getWidgetByName('btnShanDian');
    if (pShopBtn ~= nil) then
        pShopBtn:setTouchEnabled(true);
        pShopBtn:addTouchEventListener(self:lOnShopBtnClick());
    end

    local pBattleBtn = self.pUILayer:getWidgetByName('btnGongHuiZhan');
    if (pBattleBtn ~= nil) then
        pBattleBtn:setTouchEnabled(true);
        pBattleBtn:addTouchEventListener(self:lOnBattleBtnClick());
    end

    local pGoddessBtn = self.pUILayer:getWidgetByName('btnNvShen');
    if (pGoddessBtn ~= nil) then
        pGoddessBtn:setTouchEnabled(true);
        pGoddessBtn:addTouchEventListener(self:lOnGoddessBtnClick());
    end

    local pWealBtn = self.pUILayer:getWidgetByName('btnFuLi');
    if (pWealBtn ~= nil) then
        pWealBtn:setTouchEnabled(true);
        pWealBtn:addTouchEventListener(self:lOnWealBtnClick());
    end

    local pQiangBtn = self.pUILayer:getWidgetByName('btnQiang');
    if (pQiangBtn ~= nil) then
        pQiangBtn:setTouchEnabled(true);
        pQiangBtn:addTouchEventListener(self:lOnQiangBtnClick());
    end

    local pQuanShuiBtn = self.pUILayer:getWidgetByName('btnQuanShui');
    if (pQuanShuiBtn ~= nil) then
        pQuanShuiBtn:setTouchEnabled(true);
        pQuanShuiBtn:addTouchEventListener(self:lOnQuanShuiBtnClick());
    end

    local pGuildWarHall = self.pUILayer:getWidgetByName('btnYuanzheng');
    if (pGuildWarHall ~= nil) then
        pGuildWarHall:setTouchEnabled(true);
        pGuildWarHall:addTouchEventListener(self:lOnGuildWarBtnClick());
    end

end

function LSceneGuild:lSdkShareAddInGuild()
    if (g_lglobal.pMyGuildInfo.bIsOwner == false) then
        local iMainType = g_lglobal.tConstant.FB_MAINTYPE_AGH
        local targetVal = g_lglobal.pMyGuildInfo.iGuildId
        local shareType = g_lglobal.tConstant.FB_SHARE_TYPE_3
        local paramsValue = g_lglobal.pMyGuildInfo.sGuildName
        g_lglobal:lCheckShowSdkShare(iMainType, 1, targetVal, shareType, self.pImgFbshare, paramsValue)
    end
end


function LSceneGuild:lAddEffect()
    -- 门
    local pGuildWarHall = self.pUILayer:getWidgetByName('btnYuanzheng');
    pGuildWarHall = clscast(pGuildWarHall, 'Button')
    pGuildWarHall:removeAllNodes();
    local effectH1 = DNDUiHelper:createCCBEffect("ui_gh_huo.ccbi");
    local effectH2 = DNDUiHelper:createCCBEffect("ui_gh_huo.ccbi");
    local effectM = DNDUiHelper:createCCBEffect("ui_gh_men.ccbi");
    pGuildWarHall:addNode(clscast(effectH1, 'CCNode'));
    pGuildWarHall:addNode(clscast(effectH2, 'CCNode'));
    pGuildWarHall:addNode(clscast(effectM, 'CCNode'));
    clscast(effectH1, 'CCNode'):setPosition(CCPoint(42, -38));
    clscast(effectH2, 'CCNode'):setPosition(CCPoint(-43, -38));
    clscast(effectM, 'CCNode'):setPosition(CCPoint(0, -10));
    clscast(effectM, 'CCNode'):setScale(0.5);
    clscast(effectH2, 'CCNode'):setScale(0.5);
    clscast(effectH1, 'CCNode'):setScale(0.5);

    -- 女神
    local pGoddessBtn = self.pUILayer:getWidgetByName('btnNvShen');
    pGoddessBtn = clscast(pGoddessBtn, 'Button')
    pGoddessBtn:removeAllNodes();
    local effectNv = DNDUiHelper:createCCBEffect("ui_gh_nvshentai.ccbi");
    pGoddessBtn:addNode(clscast(effectNv, 'CCNode'));
    clscast(effectNv, 'CCNode'):setScale(0.35);
    clscast(effectNv, 'CCNode'):setPosition(CCPoint(0, 25));

    -- 泉水
    local pQuanShuiBtn = self.pUILayer:getWidgetByName('btnQuanShui');
    pQuanShuiBtn = clscast(pQuanShuiBtn, 'Button')
    pQuanShuiBtn:removeAllNodes();
    local effectQ = DNDUiHelper:createCCBEffect("ui_gh_shui.ccbi");
    pQuanShuiBtn:addNode(clscast(effectQ, 'CCNode'));
    clscast(effectQ, 'CCNode'):setScale(0.5);

end

function LSceneGuild:lRefRouletteDot()
    if g_lglobal.pMyGuildInfo ~= nil then
        local pBtn = _.getButtonByName(self.pLayout, 'btnFuLi');
        local dot = _.getImageViewByName(pBtn, 'btnShop_red');

        if g_lglobal.pMyGuildInfo.bRouletteDot == true then
            dot:setVisible(true);
        else
            dot:setVisible(false);
        end
    end
end

function LSceneGuild:lRefGuildCombatDot()
    --    if g_lglobal.pMyGuildInfo ~= nil then
    --        local pBtn = _.getButtonByName(self.pLayout, 'btnYuanzheng');
    --        local dot = _.getImageViewByName(pBtn, 'btnJingji_red');

    --        if g_lglobal.pMyGuildInfo.bGuildWarRewardRedDot == true or g_lglobal.pMyGuildInfo.iGuildZBDot == true then
    --            dot:setVisible(true);
    --        else
    --            dot:setVisible(false);
    --        end
    --    end
end

function LSceneGuild:lRefNvDot()
    --    if g_lglobal.pMyGuildInfo ~= nil then
    --        local pBtn = _.getButtonByName(self.pLayout, 'btnNvShen');
    --        local dot = _.getImageViewByName(pBtn, 'btnHuodong_red');

    --        if g_lglobal:lIsFendNvHero(g_lglobal.pMyGuildInfo.iNvId, 0) == true then
    --            dot:setVisible(true);
    --        else
    --            dot:setVisible(false);
    --        end
    --    end
end

LSceneList[g_lglobal.SCENEID_GUILD] = LSceneGuild;
-- endregion