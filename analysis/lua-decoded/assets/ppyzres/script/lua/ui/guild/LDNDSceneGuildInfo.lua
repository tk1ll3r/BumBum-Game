-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/5
-- 此文件由[BabeLua]插件自动生成
LDNDSceneGuildInfo = class("LDNDSceneGuildInfo", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_GUILDINFO), "CCNode"):getChildByTag(g_lglobal.SCENEID_GUILDINFO), "DNDScene");
end );

m = LDNDSceneGuildInfo;
m.pUILayer = nil;
m.pLayout = nil;
-- 控件
m.pGuildName = nil; -- 公会名字
m.pProsperous = nil; -- 繁荣
m.pProsperousBar = nil; -- 繁荣条
m.pProsperousExp = nil -- 经验
m.pGuildLevel = nil; -- 等级
m.pGuildId = nil; -- id
m.pGuildRank = nil; -- 排行
m.pGuildChairmanName = nil; -- 会长名字
m.pGuildPeopleNum = nil; -- 人数
m.pGuildNotice = nil; -- 公告
m.pGuidFund = nil; -- 资金

m.pProsperousExplainBtn = nil; -- 繁荣度说明
m.pGuildEvenBtn = nil; -- 事件
m.pGuildManageBtn = nil; -- 管理
m.pQuiteGuildBtn = nil; -- 退出工会
m.pGuildDonateBtn = nil; -- 捐钱
m.pBackBtn = nil; -- 返回

m.pTabMember = nil; -- 成员
m.pTabAskFor = nil; -- 请求
m.pTabMemberB = nil; -- 成员
m.pTabAskForB = nil; -- 请求


m.pTabMemberTitle = nil;
m.pTabAskForTitle = nil;

m.pMemberList = nil; -- 成员列表
m.pApplyList = nil; --  申请列表

m.pMemberTemplate = nil; -- 成员模板
m.pApplyTemplate = nil; -- 申请模板
m.pRightBtn = nil; -- 下一页
m.pLeftBtn = nil; -- 上一页
m.pPageTitle = nil; -- 页数提示
m.pBtnRefresh = nil; -- 刷新按钮

m.pPanlen = nil;

m.iMyRoleId = 0;
m.sNotice = "";
m.tMemberList = { };
m.tApplyList = { };
m.iMemberNum = 0;
m.iApplyNum = 0;
m.iMode = 1;
m.iNowPage = 0;
m.iNowIndex = 0;
m.iShowPlayerId = 0;

m.tErrorData = { };


-- 初始化函数
function LDNDSceneGuildInfo:lInit()

    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Gonghui_xinxi.json");
    if (pLayout ~= nil) then
        self.pLayout = pLayout;
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    cclog("加载界面成功");
    return true;
end

function LDNDSceneGuildInfo:lOnEnter()
    self:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildInfo);
    self:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildUserList);
    self:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildApplyLis);
    self:AddNetEventListener(MAIN_GUILD, GUILD_DealGuildApply);
    self:AddNetEventListener(MAIN_GUILD, GUILD_ChangeGuildJob);
    self:AddNetEventListener(MAIN_GUILD, GUILD_GuildQuit);
    g_lglobal:removeGuildInfoNetEvent();
    -- 按钮
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/btn/imgBtnTY1.plist");

    self.tMemberList = { };
    self.iMyRoleId = 0;
    self.sNotice = "";
    self.iMemberNum = 0;
    self.iApplyNum = 0;
    self.iMode = 1;
    self.iNowPage = 0;
    self.iNowIndex = 0;

    self:lLoadControl();
    self:lSetGuildBtnEvent();

    -- 加载公会信息
    local pData = LNetGetGuildInfo.new();
    pData.isInGuildInfo = true;
    lSend(pData, self, true);

    -- 加载公会成员
    self:lGetMemBerList(1);
    self:lAddMoney();

    if (g_lglobal.pMyGuildInfo ~= nil) then
        if g_lglobal:lIsHaveGuildPermission(g_lglobal.pMyGuildInfo.iMyRoleId, g_lglobal.tConstant.ACCEPTMEMBER) == true then
            self:lGetApplyList(1);
        end
    end

    self:refApplyRed(false);
end

function LDNDSceneGuildInfo:lOnExit()
    self:removeNetEventListener(MAIN_GUILD, GUILD_GetGuildInfo);
    self:removeNetEventListener(MAIN_GUILD, GUILD_GetGuildUserList);
    self:removeNetEventListener(MAIN_GUILD, GUILD_GetGuildApplyLis);
    self:removeNetEventListener(MAIN_GUILD, GUILD_DealGuildApply);
    self:removeNetEventListener(MAIN_GUILD, GUILD_ChangeGuildJob);
    self:removeNetEventListener(MAIN_GUILD, GUILD_GuildQuit);
end

function LDNDSceneGuildInfo:lOnNetRecv(buf)
    if buf.iMainType == MAIN_GUILD then
        if buf.iSubType == GUILD_GetGuildInfo then

            if (g_lglobal.pMyGuildInfo ~= nil) then
                CC_SAFE_RELEASE(clscast(g_lglobal.pMyGuildInfo, 'CCObject'));
                g_lglobal.pMyGuildInfo = nil;
            end

            g_lglobal.pMyGuildInfo = buf;
            clscast(g_lglobal.pMyGuildInfo, 'CCObject'):retain();
            -- 刷新公会信息
            self:lSetGuildInfo(g_lglobal.pMyGuildInfo);

            -- 同步数据
            g_lglobal:getAccount():getPlayer():setCommunityId(g_lglobal.pMyGuildInfo.iGuildId);
            g_lglobal:getAccount():getPlayer():setGuildName(g_lglobal.pMyGuildInfo.sGuildName);

        elseif buf.iSubType == GUILD_GetGuildUserList then
            self:lLoadMemberList(buf);
            if (g_lglobal.pMyGuildInfo ~= nil) then
                g_lglobal.pMyGuildInfo.iGuidPresonNum = buf.iTotalNum;
                self:lSetPresonNum(buf.iTotalNum, g_lglobal.pMyGuildInfo.iGuildLevel);
            end
        elseif buf.iSubType == GUILD_GetGuildApplyLis then
            self:lLoadApply(buf);
            -- 数据更新
        elseif buf.iSubType == GUILD_DealGuildApply then
            if (buf.iPlayerId > 0) then
                if (buf.iIsAdd == true) then
                    self:lInsertMemeber(buf);
                    -- 加入公会事件
                    g_lglobal:lSendJoinedGuild();
                else
                    self:lRoleUpdate(buf.iPlayerId, buf.iRoleId);
                    if (buf.iRoleId == 1) then
                        -- 会长更新
                        self:lMyGuildUpdate(buf);
                    end
                end
            end
            -- 退出公会
        elseif buf.iSubType == GUILD_GuildQuit then
            if (buf.iPlayerId ~= g_lglobal:getAccount():getPlayer():getPlayerId()) then
                self:lRemoveMenber(buf.iPlayerId);
            else
                if (g_lglobal.pMyGuildInfo ~= nil) then
                    CC_SAFE_RELEASE(clscast(g_lglobal.pMyGuildInfo, 'CCObject'));
                    g_lglobal.pMyGuildInfo = nil;
                end
                -- 同步数据
                g_lglobal:getAccount():getPlayer():setCommunityId(0);
                -- 清空公会主场景NPC缓存
                g_lglobal.arrNpcCache = { };
                g_lglobal:getAccount():getPlayer():setGuildName("");
                g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil);
            end
        end
    end
end

-- 加载控件
function LDNDSceneGuildInfo:lLoadControl()
    self.pGuildName = _.getLabelByName(self.pLayout, 'Label_GHname');
    self.pProsperous = _.getLabelAtlasByName(self.pLayout, 'Label_GHfanrongdu');
    self.pProsperousBar = _.getLoadingBarByName(self.pLayout, 'barGHdengji');
    self.pProsperousExp = _.getLabelByName(self.pLayout, 'Label_GHdengjishu')
    self.pGuildLevel = _.getLabelAtlasByName(self.pLayout, 'Label_GHdengji');
    self.pGuildId = _.getLabelByName(self.pLayout, 'Label_GHid');
    self.pGuildRank = _.getLabelByName(self.pLayout, 'Label_GHpaiming');
    self.pGuildChairmanName = _.getLabelByName(self.pLayout, 'Label_GHhuizhang');
    self.pGuildPeopleNum = _.getLabelByName(self.pLayout, 'Label_GHrenshu');
    self.pGuildNotice = _.getLabelByName(self.pLayout, 'Label_Gonggao');
    self.pGuidFund = _.getLabelAtlasByName(self.pLayout, 'nlbZijin');

    self.pProsperousExplainBtn = _.getButtonByName(self.pLayout, 'btnShuoming');
    self.pGuildEvenBtn = _.getButtonByName(self.pLayout, 'btnGHrizhi');
    self.pGuildManageBtn = _.getButtonByName(self.pLayout, 'btnGHguanli');
    self.pQuiteGuildBtn = _.getButtonByName(self.pLayout, 'btnTuichuGH');

    -- 捐献按钮
    self.pGuildDonateBtn = _.getButtonByName(self.pLayout, 'btnJuanxian');
    self.pGuildDonateBtn:setTouchEnabled(false);

    -- tab
    self.pTabMember = self.pUILayer:getWidgetByName('chbGHchengyuan1_0');
    self.pTabMember:setTag(1);
    self.pTabAskFor = self.pUILayer:getWidgetByName('chbGHchengyuan2_0');
    self.pTabAskFor:setTag(2);
    self.pTabMemberB = self.pUILayer:getWidgetByName('chbGHchengyuan1');
    self.pTabAskForB = self.pUILayer:getWidgetByName('chbGHchengyuan2');

    self.pTabMemberTitle = _.getLabelByName(self.pLayout, 'Label_fenlei01');
    self.pTabAskForTitle = _.getLabelByName(self.pLayout, 'Label_fenlei02');

    -- 列表
    self.pMemberList = _.getListViewByName(self.pLayout, 'ListView_GHchengyuan');
    self.pApplyList = self.pMemberList;
    self.pMemberTemplate = _.getImageViewByName(self.pLayout, 'imgHY_Liebiao01');
    self.pApplyTemplate = _.getImageViewByName(self.pLayout, 'imgHY_Liebiao02');
    self.pMemberList:addTouchEventListener(self:lOnPanlen());

    -- 页数
    self.pRightBtn = _.getButtonByName(self.pLayout, 'btnFanye02');
    self.pRightBtn:addTouchEventListener(self:onRightBtn());
    self.pLeftBtn = _.getButtonByName(self.pLayout, 'btnFanye01');
    self.pLeftBtn:addTouchEventListener(self:onLeftBtn());
    self.pPageTitle = _.getLabelByName(self.pLayout, 'Label_Yeshu');

    self.pPanlen = _.getPanelByName(self.pLayout, 'Panel_GH_xinxi');

    local pGuildInfoPanlen = _.getPanelByName(self.pLayout, 'Panel_GHxinxi');
    pGuildInfoPanlen:addTouchEventListener(self:lOnPanlen());

    pGuildInfoPanlen = _.getPanelByName(self.pLayout, 'Panel_GHchengyuan');
    pGuildInfoPanlen:addTouchEventListener(self:lOnPanlen());

    self.pBtnRefresh = _.getButtonByName(self.pTabAskForTitle, 'Button_Ref')
    -- 刷新按钮


    -- 返回 特殊处理
    local onBackBtn = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD, nil, true);
        end
    end
    self.pBackBtn = _.getButtonByName(self.pLayout, 'btnBack');
    self.pBackBtn:setTouchEnabled(true);
    self.pBackBtn:addTouchEventListener(onBackBtn);
end


-- 删除提示
function LDNDSceneGuildInfo:lOnPanlen()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lRemoveShowTitle();
    end
end

-- 添加货币栏
function LDNDSceneGuildInfo:lAddMoney()
    local pMoney = self.pUILayer:getWidgetByName('Panel_Huobi');
    if (pMoney ~= nil) then
        local node = DNDPlayerMoney:create();
        node:setMode(8);
        pMoney:addNode(clscast(node, 'CCNode'));
    end
end

-- 设置资金
function LDNDSceneGuildInfo:lSetFund(num)
    self.pGuidFund:setStringValue(num);
end

-- 获取资金
function LDNDSceneGuildInfo:lGetFund()
    return tonumber(self.pGuidFund:getStringValue());
end

-- 设置繁荣度
function LDNDSceneGuildInfo:lSetProsperous(num, totalNum, level)
    self.pGuildLevel:setStringValue(level);
    self.pProsperous:setStringValue(totalNum);
    local str = "";
    local p = 100;
    local isShow = false;
    local exp = 0;
    for k, v in pairs(g_lglobal.tGuildBaseInfo) do
        if (v.level ==(level - 1)) then
            exp = v.need_exp;
        elseif (v.level ==(level)) then
            p = num /(v.need_exp - exp) * 100;
            str = string.format('%d/%d', num,(v.need_exp - exp));
            isShow = true;
            break;
        end
    end

    if (p > 100) then p = 100 end
    if (p < 5) then p = 5 end

    self.pProsperousExp:setText(str);
    self.pProsperousExp:setVisible(isShow);
    self.pProsperousBar:setPercent(p);
end

-- 获取繁荣度
function LDNDSceneGuildInfo:lGetProsperous()
    return tonumber(self.pGuildLevel:getStringValue()), tonumber(self.pProsperous:getStringValue());
end

-- 设置公告
function LDNDSceneGuildInfo:lSetNotice(str)
    if (str ~= nil) then
        self.pGuildNotice:setText(str);
    end
end

-- 设置公会人数
function LDNDSceneGuildInfo:lSetPresonNum(num, level)
    local str = '';
    for k, v in pairs(g_lglobal.tGuildBaseInfo) do
        if (v.level == level) then
            str = string.format('%d/%d', num, v.max_member);
            break;
        end
    end

    self.pGuildPeopleNum:setText(str);
end


-- 获取公会人数的上限
function LDNDSceneGuildInfo:lGetMaxPresonNum(level)
    for k, v in pairs(g_lglobal.tGuildBaseInfo) do
        if (v.level == level) then
            return v.max_member;
        end
    end
    return 0;
end

-- 设置公会信息
function LDNDSceneGuildInfo:lSetGuildInfo(buf)
    self.pGuildId:setText(buf.iGuildId);
    self.pGuildRank:setText(buf.iGuildRank);
    self.pGuildChairmanName:setText(buf.sChairmanName);
    self.pGuildName:setText(buf.sGuildName);
    -- self:lSetFund(buf.iGuidFund); --资金
    self:lSetProsperous(buf.iGuildProsperous, buf.iGuildTotalProsperous, buf.iGuildLevel);
    self:lSetNotice(buf.sNotice);
    self:lSetPresonNum(buf.iGuidPresonNum, buf.iGuildLevel);

    self.pGuildManageBtn:setTouchEnabled(true);
    self.pGuildManageBtn:setEnabled(true);
    self.pGuildManageBtn:setVisible(true);

    self.iMyRoleId = buf.iMyRoleId;
    self.sNotice = buf.sNotice;

    -- 设置是否可以刷新
    if g_lglobal:lIsHaveGuildPermission(self.iMyRoleId, g_lglobal.tConstant.ACCEPTMEMBER) == false then
        self.pBtnRefresh:setEnabled(false);
    else
        self.pBtnRefresh:setEnabled(true);
    end

end

-- 说明
function LDNDSceneGuildInfo:lOnExplainBtn()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lRemoveShowTitle();
        self:lLoadExplainUI();
    end
end

-- 事件
function LDNDSceneGuildInfo:lOnEvenBtn()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lRemoveShowTitle();
        local node = LLayerGuildEvent.new();
        local pLNode = clscast(self, "CCNode");
        pLNode:addChild(clscast(node, 'CCNode'));
    end
end

-- 管理
function LDNDSceneGuildInfo:lOnManageBtn()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lRemoveShowTitle();
        local node = LLayerGuildManage.new();
        node:lSetRoleId(self.iMyRoleId);
        node:lSetParent(self);
        local pLNode = clscast(self, "CCNode");
        pLNode:addChild(clscast(node, 'CCNode'));
        node:lSetNotice(g_lglobal.pMyGuildInfo.sNotice);
    end
end

-- 退出公会
function LDNDSceneGuildInfo:lOnQuiteGuildBtn()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lRemoveShowTitle();
        if (g_lglobal:lIsHaveGuildPermission(self.iMyRoleId, g_lglobal.tConstant.GUILDtRANSFER) == true) and(g_lglobal.pMyGuildInfo.iGuidPresonNum > 1) then
            self:lLoadQuitUI(false);
        else
            self:lLoadQuitUI(true);
        end
    end
end

-- 捐献
function LDNDSceneGuildInfo:lOnDonateBtn()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lRemoveShowTitle();
    end
end

function LDNDSceneGuildInfo:lOnCheckBox2()
    return function(pSend, iType)
        self:lRemoveShowTitle();
        if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
            clscast(pSend, 'CheckBox'):setSelectedState(true);
        end
    end
end

-- 却换
function LDNDSceneGuildInfo:lOnCheckBox()
    return function(pSend, iType)
        self:lRemoveShowTitle();
        if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
            clscast(pSend, 'CheckBox'):setSelectedState(true);

            local mode = pSend:getTag();

            self.pMemberList:removeAllItems();
            self.pMemberList:stopAllActions();
            self.pRightBtn:setTouchEnabled(false);
            self.pRightBtn:setBright(false);
            self.pLeftBtn:setTouchEnabled(false);
            self.pLeftBtn:setBright(false);
            self.iNowIndex = 0;

            if (mode == 1) then
                self.pTabMemberTitle:setVisible(true);
                self.pTabAskForTitle:setVisible(false);
                self.pTabMemberTitle:setScale(1);
                self.pTabAskForTitle:setScale(0);
                self.pTabAskForB:setEnabled(false);
                self.pTabMemberB:setEnabled(true);
                self.iMode = 1;
                if (self.tMemberList.tPlayerId ~= nil) then
                    if (self.iMemberNum <= #self.tMemberList.tPlayerId) then
                        self:lRefMemberList(1);
                    else
                        if (#self.tMemberList.tPlayerId < 6) and(self.iMemberNum > #self.tMemberList.tPlayerId) then
                            self:lGetMemBerList(#self.tMemberList.tPlayerId + 1);
                        else
                            self:lRefMemberList(1);
                        end
                    end
                else
                    self:lGetMemBerList(1);
                end

            elseif (mode == 2) then
                self:refApplyRed(false);
                self.pTabMemberTitle:setVisible(false);
                self.pTabAskForTitle:setVisible(true);
                self.pTabMemberTitle:setScale(0);
                self.pTabAskForTitle:setScale(1);
                self.pTabAskForB:setEnabled(true);
                self.pTabMemberB:setEnabled(false);
                self.iMode = 2;

                if (self.tApplyList.tPlayerId ~= nil) then
                    if (self.iApplyNum <= #self.tApplyList.tPlayerId) then
                        self:lRefApplyList(1);
                    else
                        if (#self.tApplyList.tPlayerId < 6) then
                            self:lGetApplyList(#self.tApplyList.tPlayerId + 1);
                        else
                            self:lRefApplyList(1);
                        end
                    end
                else
                    self:lGetApplyList(1);
                end
            end
        end
    end
end

-- 刷新按钮回调
function LDNDSceneGuildInfo:lOnRefreshBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            pSender:setTouchEnabled(false);
            pSender:setBright(false);

            local run = function()
                pSender:setTouchEnabled(true);
                pSender:setBright(true);
            end

            local pDelayTime = CCDelayTime:create(1.5);
            local pCallFunc = CCCallFunc:create(run);
            local arr = CCArray:create();
            arr:addObject(pDelayTime);
            arr:addObject(pCallFunc);
            local pSequence = CCSequence:create(arr);
            clscast(pSender, 'CCNode'):runAction(pSequence);

            self.iApplyNum = 0;
            self.tApplyList = { };
            self.iNowIndex = 0;
            self:lGetApplyList(self.iNowIndex + 1);
        end
    end
end

function LDNDSceneGuildInfo:lRemoveMenber(playerId)
    local index = -1
    for k, v in pairs(self.tMemberList.tPlayerId) do
        if (v == playerId) then
            index = k;
            break;
        end
    end
    if (index ~= -1) then
        table.remove(self.tMemberList.tPlayerId, index);
        table.remove(self.tMemberList.tName, index);
        table.remove(self.tMemberList.tLevel, index);
        table.remove(self.tMemberList.tRoleId, index);
        table.remove(self.tMemberList.tContribute, index);
        table.remove(self.tMemberList.tState, index);
        table.remove(self.tMemberList.tLineTime, index);

        if (self.iMode == 1) then
            self.iNowIndex = self.iNowIndex - 1;
            self.iMemberNum = self.iMemberNum - 1;
            g_lglobal.pMyGuildInfo.iGuidPresonNum = g_lglobal.pMyGuildInfo.iGuidPresonNum - 1;
            self:lSetPresonNum(g_lglobal.pMyGuildInfo.iGuidPresonNum, g_lglobal.pMyGuildInfo.iGuildLevel);
            self:lRemoveListItem(playerId);

            if (self.iNowIndex == self.iMemberNum) then
                if (self.iNowIndex % 6) == 0 then
                    self.iNowIndex = self.iNowIndex - 6;
                    if (self.iNowIndex < 0) then self.iNowIndex = 0; end
                    self:lRefMemberList(self.iNowIndex + 1);
                else
                    self:lRefPage(math.ceil(self.iNowIndex / 6));
                end
                return;
            end

            if (#self.tMemberList.tPlayerId > self.iNowIndex) then
                self:lInsertMemberList(self.iNowIndex + 1);
            else
                self:lGetMemBerList(self.iNowIndex + 1);
            end
        end

    end

end

function LDNDSceneGuildInfo:lInsertMemberList(index)
    local len = #self.tMemberList.tPlayerId;
    local items = self.pMemberList:getItems();
    local count = items:count();
    for i = index, len do
        local isHave = false;
        for k = 0, count - 1 do
            local node = items:objectAtIndex(k);
            node = clscast(node, 'CCNode');
            if (node ~= nil) then
                if (node:getTag() == self.tMemberList.tPlayerId[i]) then
                    isHave = true;
                    break;
                end
            end
        end
        if (isHave == true) then
            index = -1;
        else
            index = i;
            break;
        end
    end

    if (index == -1) then
        local pageIndex =(self.iNowPage - 1) * 6 + 1;
        self:lGetMemBerList(pageIndex);
        return;
    end

    local t = { };
    t.playerId = self.tMemberList.tPlayerId[index];
    t.name = self.tMemberList.tName[index];
    t.level = self.tMemberList.tLevel[index];
    t.roleId = self.tMemberList.tRoleId[index];
    t.contribute = self.tMemberList.tContribute[index];
    t.state = self.tMemberList.tState[index];
    t.lineTime = self.tMemberList.tLineTime[index];

    self:lCheckData(t.playerId);
    local item = self:lCreateMemberItem(t);
    self.pMemberList:pushBackCustomItem(item);
    self.iNowIndex = self.iNowIndex + 1;
    self:lRefPage(math.ceil(self.iNowIndex / 6));
end

function LDNDSceneGuildInfo:lInsertApplyList(index)
    local t = { };
    t.playerId = self.tApplyList.tPlayerId[index];
    t.name = self.tApplyList.tName[index];
    t.level = self.tApplyList.tLevel[index];
    t.fighting = self.tApplyList.tFighting[index];

    local item = self:lCreateApplyItem(t);
    self.pApplyList:pushBackCustomItem(item);
    self.iNowIndex = self.iNowIndex + 1;
    self:lRefPage(math.ceil(self.iNowIndex / 6));
end

function LDNDSceneGuildInfo:lRemoveApply(playerId)
    local index = -1
    for k, v in pairs(self.tApplyList.tPlayerId) do
        if (v == playerId) then
            index = k;
            break;
        end
    end
    if (index ~= -1) then
        table.remove(self.tApplyList.tPlayerId, index);
        table.remove(self.tApplyList.tName, index);
        table.remove(self.tApplyList.tLevel, index);
        table.remove(self.tApplyList.tFighting, index);

        self.iNowIndex = self.iNowIndex - 1;
        self.iApplyNum = self.iApplyNum - 1;
        self:lRemoveListItem(playerId);

        if (self.iNowIndex == self.iApplyNum) then
            if (self.iNowIndex % 6) == 0 then
                self.iNowIndex = self.iNowIndex - 6;
                if (self.iNowIndex < 0) then self.iNowIndex = 0; end
                self:lRefApplyList(self.iNowIndex + 1);
            else
                self:lRefPage(math.ceil(self.iNowIndex / 6));
            end
            return;
        end

        if (#self.tApplyList.tPlayerId > self.iNowIndex) then
            self:lInsertApplyList(self.iNowIndex + 1);
        else
            self:lGetApplyList(self.iNowIndex + 1);
        end
    end
end


function LDNDSceneGuildInfo:lRemoveListItem(playerId)
    local items = nil;
    local index = -1;
    local template = nil;
    if (self.iMode == 1) then
        items = self.pMemberList:getItems();
        template = self.pMemberList;
    else
        items = self.pApplyList:getItems();
        template = self.pApplyList;
    end

    local tempIndex = -1;

    if items then
        local coutn = items:count();
        for i = 0, coutn - 1 do
            local node = items:objectAtIndex(i);
            if (node:getTag() == playerId) then
                index = i;
                break;
            elseif (node:getTag() == self.iShowPlayerId) then
                tempIndex = i;
            end
        end
    end

    if (index ~= -1) and(template ~= nil) then
        template:removeItem(index);
    end

    if (self.iShowPlayerId == playerId) or(index > tempIndex) then
        self:lRemoveShowTitle();
    end

end

-- 设置按钮
function LDNDSceneGuildInfo:lSetGuildBtnEvent()
    self.pProsperousExplainBtn:setTouchEnabled(true);
    self.pGuildEvenBtn:setTouchEnabled(true);
    self.pGuildManageBtn:setTouchEnabled(true);
    self.pQuiteGuildBtn:setTouchEnabled(true);
    self.pGuildDonateBtn:setTouchEnabled(true);

    self.pProsperousExplainBtn:addTouchEventListener(self:lOnExplainBtn());
    self.pGuildEvenBtn:addTouchEventListener(self:lOnEvenBtn());
    self.pGuildManageBtn:addTouchEventListener(self:lOnManageBtn());
    self.pQuiteGuildBtn:addTouchEventListener(self:lOnQuiteGuildBtn());
    self.pGuildDonateBtn:addTouchEventListener(self:lOnDonateBtn());

    self.pGuildManageBtn:setTouchEnabled(false);
    self.pGuildManageBtn:setEnabled(false);

    clscast(self.pTabMember, 'CheckBox'):setSelectedState(true);
    clscast(self.pTabAskFor, 'CheckBox'):setSelectedState(true);
    clscast(self.pTabMemberB, 'CheckBox'):setSelectedState(true);
    clscast(self.pTabAskForB, 'CheckBox'):setSelectedState(true);
    self.pTabMemberB:setVisible(true);
    self.pTabAskForB:setVisible(true)
    self.pTabMemberB:setEnabled(true);
    self.pTabAskForB:setEnabled(false);

    clscast(self.pTabMember, 'CheckBox'):addEventListenerCheckBox(self:lOnCheckBox());
    clscast(self.pTabAskFor, 'CheckBox'):addEventListenerCheckBox(self:lOnCheckBox());

    clscast(self.pTabMemberB, 'CheckBox'):addEventListenerCheckBox(self:lOnCheckBox2());
    clscast(self.pTabAskForB, 'CheckBox'):addEventListenerCheckBox(self:lOnCheckBox2());

    self.pBtnRefresh:addTouchEventListener(self:lOnRefreshBtnTouch());

end


function LDNDSceneGuildInfo:lGetMemBerList(index)
    local pData = LNetGetMemberListOK.new();
    pData.iIndex = index - 1;
    lSend(pData, self, true);
end

function LDNDSceneGuildInfo:lGetApplyList(index)
    local pData = LNetGetApplyListOk.new();
    pData.iIndex = index - 1;
    lSend(pData, self, true);
end

-- 加载成员列表
function LDNDSceneGuildInfo:lLoadMemberList(buf)
    -- 保存数据

    if (self.tMemberList.tName == nil) then
        local data = { };
        data.tPlayerId = buf.tPlayerId;
        data.tName = buf.tName;
        data.tLevel = buf.tLevel;
        data.tRoleId = buf.tRoleId;
        data.tContribute = buf.tContribute;
        data.tState = buf.tState;
        data.tLineTime = buf.tLineTime;
        self.tMemberList = data;
    else
        local n = buf.iIndex + 1;
        for k, v in pairs(buf.tPlayerId) do
            self.tMemberList.tPlayerId[n] = buf.tPlayerId[k];
            self.tMemberList.tName[n] = buf.tName[k];
            self.tMemberList.tLevel[n] = buf.tLevel[k];
            self.tMemberList.tRoleId[n] = buf.tRoleId[k];
            self.tMemberList.tContribute[n] = buf.tContribute[k];
            self.tMemberList.tState[n] = buf.tState[k];
            self.tMemberList.tLineTime[n] = buf.tLineTime[k];
            n = n + 1;
        end
    end

    self.iMemberNum = buf.iTotalNum;

    -- if (self.iNowIndex > self.iMemberNum) then self.iNowIndex = self.iMemberNum; end

    if (self.iMemberNum > 0) and(self.iNowIndex < self.iMemberNum) then
        self.iNowPage = math.ceil((self.iNowIndex + 1) / 6);
    else
        self.iNowIndex = 0;
        self:lRefPage(0);
        return;
    end

    local n = self.iNowIndex % 6;
    if n ~= 0 then
        for i = n, 6 - 1 do
            self:lInsertMemberList(self.iNowIndex + 1);
        end
    else
        self:lRefMemberList(self.iNowIndex + 1);
    end

end

function LDNDSceneGuildInfo:lCheckData(playerId)
    for k, v in pairs(self.tMemberList.tPlayerId) do
        if v == playerId then
            local page = math.ceil(k / 6);
            if (page ~= self.iNowPage) then
                self.tErrorData[page] = true;
            end
            break;
        end
    end
end


-- 加载申请列表
function LDNDSceneGuildInfo:lLoadApply(buf)
    -- 保存数据

    if (self.tApplyList.tName == nil) then
        local data = { };
        data.tPlayerId = buf.tPlayerId;
        data.tName = buf.tName;
        data.tLevel = buf.tLevel;
        data.tFighting = buf.tFighting;
        self.tApplyList = data;
    else
        local n = buf.iIndex + 1;
        for k, v in pairs(buf.tPlayerId) do
            self.tApplyList.tPlayerId[n] = buf.tPlayerId[k];
            self.tApplyList.tName[n] = buf.tName[k];
            self.tApplyList.tLevel[n] = buf.tLevel[k];
            self.tApplyList.tFighting[n] = buf.tFighting[k];
            n = n + 1;
        end
    end

    self.iApplyNum = buf.iTotalNum;

    if (self.iMode == 1) then
        if (self.iApplyNum > 0) then
            self:refApplyRed(true);
        end
        return;
    end

    -- if (self.iNowIndex > self.iApplyNum) then self.iNowIndex = self.iApplyNum; end
    if (self.iApplyNum > 0) and(self.iNowIndex < self.iApplyNum) then
        self.iNowPage = math.ceil(self.iNowIndex + 1 / 6);
    else
        self.iNowIndex = 0;
        self:lRefPage(0);
    end

    local n = self.iNowIndex % 6;
    if n ~= 0 then
        for i = n, 6 - 1 do
            self:lInsertApplyList(self.iNowIndex + 1);
        end
    else
        self:lRefApplyList(self.iNowIndex + 1);
    end



end


function LDNDSceneGuildInfo:lRefApplyList(index)
    self.pApplyList:removeAllItems();
    self.pApplyList:stopAllActions();
    local len = #self.tApplyList.tPlayerId;
    local n = 0;
    for i = index,(index + 5) do
        if (i > len) then break; end
        local run = function()
            local t = { };
            t.playerId = self.tApplyList.tPlayerId[i];
            t.name = self.tApplyList.tName[i];
            t.level = self.tApplyList.tLevel[i];
            t.fighting = self.tApplyList.tFighting[i];

            local item = self:lCreateApplyItem(t);
            self.pApplyList:pushBackCustomItem(item);
        end
        local pDelayTime = CCDelayTime:create(0.02 * n);
        local pCallFunc = CCCallFunc:create(run);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self.pMemberList, 'CCNode'):runAction(pSequence);

        self.iNowIndex = self.iNowIndex + 1;
        n = n + 1;
    end

    self:lRefPage(math.ceil(self.iNowIndex / 6));

end

function LDNDSceneGuildInfo:lRefMemberList(index)

    self.pMemberList:removeAllItems();
    self.pMemberList:stopAllActions();
    local len = #self.tMemberList.tPlayerId;
    local n = 0;
    for i = index,(index + 5) do
        if (i > len) then break; end
        local run = function()
            local t = { };
            t.playerId = self.tMemberList.tPlayerId[i];
            t.name = self.tMemberList.tName[i];
            t.level = self.tMemberList.tLevel[i];
            t.roleId = self.tMemberList.tRoleId[i];
            t.contribute = self.tMemberList.tContribute[i];
            t.state = self.tMemberList.tState[i];
            t.lineTime = self.tMemberList.tLineTime[i];

            self:lCheckData(t.playerId);
            local item = self:lCreateMemberItem(t);
            self.pMemberList:pushBackCustomItem(item);
        end
        local pDelayTime = CCDelayTime:create(0.02 * n);
        local pCallFunc = CCCallFunc:create(run);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self.pMemberList, 'CCNode'):runAction(pSequence);
        self.iNowIndex = self.iNowIndex + 1;
        n = n + 1;
    end

    self.pRightBtn:setTouchEnabled(true);
    self.pRightBtn:setBright(true);

    local page = math.ceil(self.iNowIndex / 6);
    self.tErrorData[page] = false;

    self:lRefPage(page);

end

function LDNDSceneGuildInfo:lRefPage(page)
    local totalPage = 0;
    if (self.iMode == 1) then
        totalPage = math.ceil(self.iMemberNum / 6);
        self.pRightBtn:setTag(1);
        self.pLeftBtn:setTag(1);
    else
        totalPage = math.ceil(self.iApplyNum / 6);
        self.pRightBtn:setTag(2);
        self.pLeftBtn:setTag(2)
    end

    local str = string.format('%d/%d', page, totalPage);
    self.pPageTitle:setText(str);

    if (page >= totalPage) then
        self.pRightBtn:setTouchEnabled(false);
        self.pRightBtn:setBright(false);
    else
        self.pRightBtn:setTouchEnabled(true);
        self.pRightBtn:setBright(true);
    end

    if (page <= 1) then
        self.pLeftBtn:setTouchEnabled(false);
        self.pLeftBtn:setBright(false);
    else
        self.pLeftBtn:setTouchEnabled(true);
        self.pLeftBtn:setBright(true);
    end

    self.iNowPage = page;

end

function LDNDSceneGuildInfo:onRightBtn()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lRemoveShowTitle();

        pSend:setTouchEnabled(false);
        pSend:setBright(false);

        if (self.iNowIndex % 6 ~= 0) then return; end
        local len = self.iNowIndex + 6;

        if (pSend:getTag() == 1) then
            local count = #self.tMemberList.tPlayerId;
            local page = math.ceil((self.iNowIndex + 1) / 6);

            if (self.tErrorData[page] == true) then
                self:lGetMemBerList(self.iNowIndex + 1);
                return;
            end

            if (len > count) then
                if (self.iMemberNum <= count) then
                    self:lRefMemberList(self.iNowIndex + 1);
                else
                    if (self.iNowIndex < count) then
                        self:lGetMemBerList(count + 1);
                    else
                        self:lGetMemBerList(self.iNowIndex + 1);
                    end
                end
            else
                self:lRefMemberList(self.iNowIndex + 1);
            end

        else
            local count = #self.tApplyList.tPlayerId;

            if (len > count) then
                if (self.iApplyNum <= count) then
                    self:lRefApplyList(self.iNowIndex + 1);
                else
                    if (self.iNowIndex < count) then
                        self:lGetApplyList(count + 1);
                    else
                        self:lGetApplyList(self.iNowIndex + 1);
                    end
                end
            else
                self:lRefApplyList(self.iNowIndex + 1);
            end
        end
    end
end

function LDNDSceneGuildInfo:onLeftBtn()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lRemoveShowTitle();

        local page = self.iNowPage - 1;
        if (page < 1) then return; end
        local index =(page - 1) * 6 + 1;
        self.iNowIndex = index - 1;

        if (pSend:getTag() == 1) then
            if (self.tErrorData[page] == true) then
                self:lGetMemBerList(index);
            else
                self:lRefMemberList(index);
            end
        else
            self:lRefApplyList(index);
        end
    end
end

function LDNDSceneGuildInfo:lCreateMemberItem(data)
    local item = self.pMemberTemplate:clone();
    item = clscast(item, 'ImageView');
    item:setTag(data.playerId);
    local pName = _.getLabelByName(item, 'Label_Nicheng');
    local pLevel = _.getLabelByName(item, 'Label_Dengji');
    local pRole = _.getLabelByName(item, 'Label_Zhiwu');
    local pContribute = _.getLabelByName(item, 'Label_Gongxian');
    -- 是否在线
    local pStateOnline = _.getLabelByName(item, 'Label_Zaixian');
    pStateOnline:setVisible(false);
    local pStateNotline = _.getLabelByName(item, 'Label_Lixian');
    pStateNotline:setVisible(false);

    pName:setText(data.name);
    pLevel:setText(data.level);
    pRole:setText(g_lglobal.lGetGuildRoleName(data.roleId));
    pContribute:setText(data.contribute);

    if (data.state == true) then
        pStateOnline:setVisible(true);
    else
        pStateNotline:setVisible(true);
        local tiem = g_lglobal.iSysTime - data.lineTime;
        local day = math.floor(tiem /(3600 * 24));
        local str = pStateNotline:getStringValue();
        local tpl = g_lglobal:getClientText("E_GUILDBATTLE_DAYAGO");

        if day > 15 then
            day = 15;
            tpl = '>' .. tpl;
        end

        if day > 0 then
            str = string.format(tpl, day);
        else
            str = g_lglobal:getClientText("E_GUILDE_NOW");
        end
        pStateNotline:setText(str);
    end

    pName:setTag(data.roleId);

    item:addTouchEventListener(self:lOnItem());
    item:setTouchEnabled(true);
    return item;
end

function LDNDSceneGuildInfo:lRemoveShowTitle()
    if (self.iShowPlayerId == 0) then return; end
    self.pPanlen:removeNodeByTag(self.iShowPlayerId);
    self.iShowPlayerId = 0;
end

function LDNDSceneGuildInfo:lOnItem()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        self.pPanlen:removeNodeByTag(self.iShowPlayerId);

        pSend = clscast(pSend, 'CCNode');
        local pName = _.getLabelByName(pSend, 'Label_Nicheng');
        local roleId = pName:getTag();
        local playerId = pSend:getTag();
        local iMyplayerId = g_lglobal:getAccount():getPlayer():getPlayerId();

        if (playerId == self.iShowPlayerId) or(iMyplayerId == playerId) then
            self.iShowPlayerId = 0;
            return;
        end

        self.iShowPlayerId = playerId;

        local node = LLayerGuildPlayerView.new();
        node:lSetMyRoleId(self.iMyRoleId);
        node:lSetRoleId(roleId);
        node:lSetPlayerId(playerId);
        node:lSetParent(self);

        local worldSpace = pSend:convertToWorldSpace(CCPoint(0, 0));
        local nodeSpace = self.pPanlen:convertToNodeSpace(worldSpace);

        if (nodeSpace.y < -140) then
            node:lNotDisposeY();
        end
        self.pPanlen:addNode(clscast(node, 'CCNode'));
        clscast(node, 'CCNode'):setTag(playerId);
        clscast(node, 'CCNode'):setPosition(CCPoint(nodeSpace.x, nodeSpace.y - 27));
    end
end

function LDNDSceneGuildInfo:lCreateApplyItem(data)
    local item = self.pApplyTemplate:clone();
    item = clscast(item, 'ImageView');
    item:setTag(data.playerId);
    local pName = _.getLabelByName(item, 'Label_Nicheng');
    local pLevel = _.getLabelByName(item, 'Label_Dengji');
    local pFight = _.getLabelByName(item, 'Label_Zhanli');
    local pBtnOK = _.getButtonByName(item, 'btnTongyi');
    local pBtnNot = _.getButtonByName(item, 'btnJujue');

    pName:setText(data.name);
    pLevel:setText(data.level);
    pFight:setText(data.fighting);

    -- 公会玩家等级
    pName:setTag(0);

    if g_lglobal:lIsHaveGuildPermission(self.iMyRoleId, g_lglobal.tConstant.ACCEPTMEMBER) == true then
        pBtnOK:setTouchEnabled(true);
        pBtnNot:setTouchEnabled(true);
        pBtnOK:setTag(data.playerId);
        pBtnNot:setTag(data.playerId);
        pBtnOK:addTouchEventListener(self:lOnItemAgree());
        pBtnNot:addTouchEventListener(self:lOnItemNotAgree());
    else
        pBtnOK:setTouchEnabled(false);
        pBtnNot:setTouchEnabled(false);
        pBtnOK:setBright(false);
        pBtnNot:setBright(false);
    end

    item:addTouchEventListener(self:lOnItem());
    item:setTouchEnabled(true);
    return item;
end


-- 同意
function LDNDSceneGuildInfo:lOnItemAgree()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        local num = self:lGetMaxPresonNum(g_lglobal.pMyGuildInfo.iGuildLevel);

        if (g_lglobal.pMyGuildInfo.iGuidPresonNum >= num) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_SHOP_NOT5"))
            return;
        end

        local pData = lNetDealGuildApply.new();
        pData.iPlayerId = pSend:getTag();
        pData.isAgree = true;
        lSend(pData, self, true);
        self:lRemoveApply(pSend:getTag());
    end
end

function LDNDSceneGuildInfo:lInsertMemeber(buf)

    local index = -1;

    for k, v in pairs(self.tMemberList.tState) do
        if (v == false) then
            index = k;
            break;
        end
    end


    if (index ~= -1) and(buf.bIsOnlin == true) then
        table.insert(self.tMemberList.tPlayerId, index, buf.iPlayerId);
        table.insert(self.tMemberList.tName, index, buf.sName);
        table.insert(self.tMemberList.tLevel, index, buf.iPlayerLevel);
        table.insert(self.tMemberList.tRoleId, index, 4);
        table.insert(self.tMemberList.tContribute, index, 0);
        table.insert(self.tMemberList.tState, index, buf.bIsOnlin);
        table.insert(self.tMemberList.tLineTime, index, buf.iLineTime);
    else
        if (#self.tMemberList.tPlayerId % 6 == 0) then
            self.iMemberNum = self.iMemberNum + 1;
            g_lglobal.pMyGuildInfo.iGuidPresonNum = g_lglobal.pMyGuildInfo.iGuidPresonNum + 1;
            self:lSetPresonNum(g_lglobal.pMyGuildInfo.iGuidPresonNum, g_lglobal.pMyGuildInfo.iGuildLevel);
            return;
        end

        if (#self.tMemberList.tPlayerId >= self.iMemberNum) then
            table.insert(self.tMemberList.tPlayerId, buf.iPlayerId);
            table.insert(self.tMemberList.tName, buf.sName);
            table.insert(self.tMemberList.tLevel, buf.iPlayerLevel);
            table.insert(self.tMemberList.tRoleId, 4);
            table.insert(self.tMemberList.tContribute, 0);
            table.insert(self.tMemberList.tState, buf.bIsOnlin);
            table.insert(self.tMemberList.tLineTime, buf.iLineTime);
        end

    end

    self.iMemberNum = self.iMemberNum + 1;
    g_lglobal.pMyGuildInfo.iGuidPresonNum = g_lglobal.pMyGuildInfo.iGuidPresonNum + 1;
    self:lSetPresonNum(g_lglobal.pMyGuildInfo.iGuidPresonNum, g_lglobal.pMyGuildInfo.iGuildLevel);

end

-- 不同意
function LDNDSceneGuildInfo:lOnItemNotAgree()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        pSend:setTouchEnabled(false);
        local pData = lNetDealGuildApply.new();
        pData.iPlayerId = pSend:getTag();
        pData.isAgree = false;
        lSend(pData, self, false);
        self:lRemoveApply(pSend:getTag());
    end
end

-- 刷新公会的信息
function LDNDSceneGuildInfo:lMyGuildUpdate(buf)
    local iMyplayerId = g_lglobal:getAccount():getPlayer():getPlayerId();

    if (self.iMyRoleId == 1) and(buf.iPlayerId ~= iMyplayerId) then
        self.iMyRoleId = 4;
        self:lRoleUpdate(iMyplayerId, 4);
        g_lglobal.pMyGuildInfo.bIsOwner = false;
    else
        self:lRoleUpdate(g_lglobal.pMyGuildInfo.ChairmanId, 4);
    end

    -- 新会长
    local str = buf.sName;
    self.pGuildChairmanName:setText(str);
    g_lglobal.pMyGuildInfo.ChairmanId = buf.iPlayerId;
    g_lglobal.pMyGuildInfo.sChairmanName = str;

end

-- 更新职位
function LDNDSceneGuildInfo:lRoleUpdate(playerId, id)

    local index = -1
    for k, v in pairs(self.tMemberList.tPlayerId) do
        if (v == playerId) then
            index = k;
            self.tMemberList.tRoleId[k] = id;
            break;
        end
    end

    local iMyplayerId = g_lglobal:getAccount():getPlayer():getPlayerId();

    if (playerId == iMyplayerId) then
        self.iMyRoleId = id;
        g_lglobal.pMyGuildInfo.iMyRoleId = id;
        local str = string.format(g_lglobal:getClientText("E_MANAGE_TITLE3"), g_lglobal.lGetGuildRoleName(id));
        self:lRemoveShowTitle();
        DNDUiHelper:showMessage(str);

        -- 设置是否可以刷新
        if g_lglobal:lIsHaveGuildPermission(self.iMyRoleId, g_lglobal.tConstant.ACCEPTMEMBER) == false then
            self.pBtnRefresh:setEnabled(false);
        else
            self.pBtnRefresh:setEnabled(true);
        end

        if (self.iMode == 2) then
            self.iNowIndex = 0;
            if (self.tApplyList.tPlayerId ~= nil) then
                if (self.iApplyNum <= #self.tApplyList.tPlayerId) then
                    self:lRefApplyList(1);
                else
                    if (#self.tApplyList.tPlayerId < 6) and(self.iMemberNum > #self.tApplyList.tPlayerId) then
                        self:lGetApplyList(#self.tApplyList.tPlayerId + 1);
                    else
                        self:lRefApplyList(1);
                    end
                end
            else
                self:lGetApplyList(1);
            end
        end
    end


    local items = self.pMemberList:getItems();
    local template = self.pMemberList;

    if items then
        local coutn = items:count();
        for i = 0, coutn - 1 do
            local node = items:objectAtIndex(i);
            if (node:getTag() == playerId) then
                local pName = _.getLabelByName(node, 'Label_Nicheng');
                local pRole = _.getLabelByName(node, 'Label_Zhiwu');
                pRole:setText(g_lglobal.lGetGuildRoleName(id));
                pName:setTag(id);
                break;
            end
        end
    end
end

-- 说明
function LDNDSceneGuildInfo:lLoadExplainUI()
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Gonghui_tishi03.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        pUILayer:addWidget(pLayout);
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(pUILayer);

    local onCloseBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        clscast(pUILayer, 'CCNode'):removeFromParentAndCleanup(true);
    end

    local pBtnClose = pUILayer:getWidgetByName('btnClose');
    pBtnClose:setTouchEnabled(true);
    pBtnClose:addTouchEventListener(onCloseBtn);


    local iType = 8;
    local listView = pUILayer:getWidgetByName('content');
    local params = { };
    for k, v in pairs(g_lglobal.tExplain) do
        if v.type == iType then
            params.text = v.text;
            if v.content_size then
                local t = string.split(v.content_size, ',');
                params.dimensions = CCSize(t[1], t[2]);
            end
            break;
        end
    end

    if (params.text) then
        local panlen = RichLabel:create(params);
        listView = clscast(listView, 'ListView');
        listView:pushBackCustomItem(panlen);
    end

    local item = pUILayer:getWidgetByName('imgTanchuangdi');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end


-- 退出公会
function LDNDSceneGuildInfo:lLoadQuitUI(isNotQuit)
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Gonghui_tishi02.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        pUILayer:addWidget(pLayout);
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(pUILayer);

    local onCloseBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        clscast(pUILayer, 'CCNode'):removeFromParentAndCleanup(true);
    end

    -- 确定退出公会
    local onOKBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        local pData = lNetQuitGuild.new();
        pData.iPlayerId = g_lglobal:getAccount():getPlayer():getPlayerId();
        lSend(pData, nil, false);
        clscast(pUILayer, 'CCNode'):removeFromParentAndCleanup(true);
    end


    local pBtnClose = pUILayer:getWidgetByName('btnClose');
    pBtnClose:setTouchEnabled(true);
    pBtnClose:addTouchEventListener(onCloseBtn);

    local pBtnOK = pUILayer:getWidgetByName('btnTuichu');
    pBtnOK:setTouchEnabled(true);
    pBtnOK:addTouchEventListener(onOKBtn);

    local listView = _.getListViewByName(pLayout, 'content');
    local iType = 7;
    if (isNotQuit == false) then
        iType = 6;
        pBtnOK:setTouchEnabled(false);
        pBtnOK:setBright(false);
    end
    local params = { };
    for k, v in pairs(g_lglobal.tExplain) do
        if v.type == iType then
            params.text = v.text;
            if v.content_size then
                local t = string.split(v.content_size, ',');
                params.dimensions = CCSize(t[1], t[2]);
            end
            break;
        end
    end
    if (params.text) then
        local panlen = RichLabel:create(params);
        listView = clscast(listView, 'ListView');
        listView:pushBackCustomItem(panlen);
    end


    local item = pUILayer:getWidgetByName('imgTanchuangdi');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

function LDNDSceneGuildInfo:refApplyRed(isShow)
    local dot = self.pUILayer:getWidgetByName('Image_dot');
    if (dot) then
        dot:setVisible(isShow);
    end
end


LSceneList[g_lglobal.SCENEID_GUILDINFO] = LDNDSceneGuildInfo;


-- endregion
