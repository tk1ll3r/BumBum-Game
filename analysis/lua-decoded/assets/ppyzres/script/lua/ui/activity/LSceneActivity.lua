-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/1
-- 此文件由[BabeLua]插件自动生成


-- LSceneActivity = class("LSceneActivity", function()
--    return DNDScene:create();
-- end );

LSceneActivity = class("LSceneActivity", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_ACTIVITY), "CCNode"):getChildByTag(g_lglobal.SCENEID_ACTIVITY), "DNDScene");
end );

m = LSceneActivity;

m.pUILayer = nil;
m.pBtnList = nil;

-- 活动的个数
m.iActivityCount = 0;
m.tBtnImage = { };
m.tPanlen = { };
m.tPanlenNode = { };

-- 发送过来的新活动数据
m.tActivityData = { };

m.iTeachSetp = 0;
m.pTeachVector = nil;           -- 教学箭头

-- 公告
NOTICE = 1;
-- 送体力
SUPPLY = 2;
-- 送礼
GIFTS = 3;
-- 兑换码
CONVERT = 4;
-- 开服赛事
OPENDMATCH = 5;
-- 月卡
RECHARGE = 6;   
-- 成长基金
CCJJ = 7;
-- 限时购买
BUYLIMIT = 8; 
-- vipBox
VIPBOX = 9;
-- 一元
YIYUAN = 10;

-- 赛事
SASHI = 11;

-- 连续充值
CONTINUERECH = 12;

-- 双倍活动
DOUBEL = 13;

-- 不限制兑换
NOTLIMITCONVERT = 14;

-- 显示充值活动
SHOWDOUBLECZ = 15;

-- 显示图片类活动活动
ACTIVITY_IMG = 16;

-- 月卡主
GROUP_YK = 82;
-- vip宝箱
GROUP_VIPBOX = 85;


-- 活动数据
m.tViewActivity = { };

m.isLoad = false;

-- 红点
m.pDot = { };

m.iUpdateScheduleActivity = 0;

m.pCountRedDot = nil;

m.lBackId = 0;

m.iEffectCount = 1000;

-- 初始化函数
function LSceneActivity:lInit()

    return true;
end

function LSceneActivity:IinitUI()
    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();
    ----+1-----
    self.pUILayer:retain();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_huodong.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
        self._pLayout = pLayout
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    cclog("加载界面成功");
    self:lAnima();
end

function LSceneActivity:lOnEnter()
    self:IinitUI();
    if (self.isLoad == true) then
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        g_lglobal.isNotice = 0;
    end

    self.isLoad = true;

    -- 初始化
    self.iEffectCount = 1000;
    self.iActivityCount = 0;
    self.tBtnImage = { };
    self.tPanlen = { };
    self.tPanlenNode = { };
    self.tActivityData = { };
    self.tViewActivity = { };
    self:AddNetEventListener(CMD_MAIN_TASK, TASK_GetActivityListOk);
    self:AddNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);
    -- 监听英雄转碎片
    self:AddNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetRoulettHeroChipOk);
    self:AddNetEventListener(MAIN_PURCHASE, PURCHASE_GetVipInfoOk);

    -- 外装监听 宠物监听
    g_lglobal:addGetPetNetEvent();
    g_lglobal:addGetPretendNetEvent();

    if (self.pUILayer == nil) then clscast(self, 'CCNode'):removeFromParentAndCleanup(true); end

    -- 关闭按钮
    local onCloseBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        -- clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        g_lglobal.isNotice = 0;

        if g_lglobal.tSceneId.SCENEID_LUA_GULIDGVE == self.lBackId and g_lglobal:getAccount():getPlayer():getCommunityId() then
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_GULIDGVE, nil)
        else
            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil, true)
        end
    end
    local pClose = self.pUILayer:getWidgetByName('btnBack');
    if (pClose ~= nil) then
        pClose:setTouchEnabled(true);
        pClose:addTouchEventListener(onCloseBtn);
    end
    -- 按钮列表
    self.pBtnList = self.pUILayer:getWidgetByName('ListViewBtn');
    if (self.pBtnList ~= nil) then
        -- clscast(self.pBtnList, 'ListView'):removeAllItems();
        self.pBtnList:retain();
    end

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgHDicons.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgPve.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/btn/imgBtnHD.plist");


    if (g_lglobal.pRechargeData == nil) then
        local pData = LNetGetRechargeInfo.new();
        lSend(pData, self, false);
    end

    -- 请求数据
    if (g_lglobal.tActivityTaskData == nil) then
        local loadUI = function()
            self:lSenGetTaskList();
        end

        local pDelayTime = CCDelayTime:create(0.1);
        local pCallFunc = CCCallFunc:create(loadUI);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
    else
        self:lLoadBtnData();
    end

    -- webview postion
    self._pPanelWebViewPostion = _.getPanelByName(self._pLayout, 'panelWebViewPosition')
    self.tMsgUuid = { }
    local that = self;
    local callback = function()
        if (that.isLoadNotic == true) then
            LWebView.removeWebView()
        end
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GAMEBRRAKLINE, callback))

    self:lSetMoney();

end

-- 设置货币
function LSceneActivity:lSetMoney()
    local pPanlen = self.pUILayer:getWidgetByName('Panel_4');
    local node = DNDPlayerMoney:create();
    pPanlen:addNode(clscast(node, 'CCNode'));
end

function LSceneActivity:lSenGetTaskList()
    local pData = LNetGetActivityTaskList.new();
    lSend(pData, self, true);
end

function LSceneActivity:lOnExit()
    LWebView.removeWebView()
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end

    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_ACTIVITY_UPGRADE and g_lglobal:getOptionsTeachStep() == 2) then
        g_lglobal:setOptionsTeachStep(1);
        self.iTeachSetp = 0;
    end

    if self.pTeachVector ~= nil then
        CC_SAFE_RELEASE(clscast(self.pTeachVector, 'CCObject'));
    end

    CC_SAFE_RELEASE(self.pUILayer);
    if (self.pBtnList ~= nil) then
        clscast(self.pBtnList, 'ListView'):removeAllItems();
    end
    CC_SAFE_RELEASE(self.pBtnList);

    for k, v in pairs(self.tPanlen) do
        CC_SAFE_RELEASE(v);
    end

    for k, v in pairs(self.tBtnImage) do
        CC_SAFE_RELEASE(v);
    end


    for k, v in pairs(self.tPanlenNode) do
        CC_SAFE_RELEASE(clscast(v, 'CCNode'));
    end
    self:removeNetEventListener(CMD_MAIN_TASK, TASK_GetActivityListOk)
    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);
    self:removeNetEventListener(MAIN_PURCHASE, PURCHASE_GetVipInfoOk);

    self:removeNetEventListener(MAIN_EXCHANGECODE, EXCHANGECODE_SendExchangeCodeOk)
    self.pUILayer = nil;
    self.pBtnList = nil;
    self.tPanlen = { };
    self.tBtnImage = { };
    self.tPanlenNode = { };

    if self.iUpdateScheduleActivity > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateScheduleActivity);
    end

    g_lglobal:removeGetPetNetEvent();
    g_lglobal:removeGetPretendNetEvent();

end

function LSceneActivity:lAnima()
    local pPanlen = self.pUILayer:getWidgetByName('Panel_dingwei');
    local ainmation = DNDAnimation:create(clscast(pPanlen, 'CCNode'));
    ainmation:easebackout();
end


function LSceneActivity:lRecvBtnData(buf)
    self.tActivityData[1] = 0;
    self.tActivityData[2] = 0;
    self.tActivityData[3] = 0;
end

function LSceneActivity:lLoadBtnData()
    local tData = { };
    for k, v in pairs(g_lglobal.tViewActivity) do
        table.insert(tData, v);
    end

    local comps = function(a, b)
        return a.sort < b.sort;
    end
    table.sort(tData, comps)
    self:LoadBtnList(tData);
end

function LSceneActivity:lGetTaskIsDot()
    local tGroup = { };
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            if (g_lglobal.tActivityTaskData.tStatus[k] == 2) then
                local taskInfo = g_lglobal:getTaskInfoById(v);
            end
        end
    end
    return tGroup;
end

function LSceneActivity:lOnNetRecv(buf)
    if buf.iMainType == CMD_MAIN_TASK then
        if buf.iSubType == TASK_GetActivityListOk then
            CC_SAFE_RELEASE(clscast(g_lglobal.tActivityTaskData, 'CCObject'));
            g_lglobal.tActivityTaskData = buf;
            clscast(g_lglobal.tActivityTaskData, 'CCObject'):retain();
            self:lLoadBtnData();
        end
    elseif (buf.iMainType == MAIN_TRATE) then
        if (buf.iSubType == TRATE_BuyPretendOk) then
            -- 添加一个外装数据
            g_lglobal:addDress(buf.iShopItemId, buf.iLevel, buf.iPretendId, buf.leftTime, buf.toolsItemNum, 0, buf.iStar, buf.iQuailty);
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
    else
        g_lglobal:lOnReceiveInviteCallback(buf);
    end
end

-- 按钮回调
function LSceneActivity:onBtn(pSend, iType)
    if (iType ~= TOUCH_EVENT_ENDED) then return; end
    self:refBtnList(pSend:getTag());
    self:LoadActivity(pSend:getTag());
end


function LSceneActivity:showDot()
    return function()

        --        cclog("ref red Dot ...");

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

                    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_ACRIVITYK);
                end
                -- vip宝箱
                if (g_lglobal:getAccount():getPlayer():getVipLevel() > 0) then
                    g_lglobal.pRechargeData.isVipDraw = true;
                    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_RRFVIPBOXDAY);
                end
            end
        end


        self.pCountRedDot:refSupplyData();

        for k, v in pairs(self.pDot) do
            clscast(v, 'ImageView'):setVisible(false);
        end

        if (g_lglobal.tActivityTaskData == nil) then
            return;
        end


        if (g_lglobal.pRechargeData ~= nil) then
            -- 月卡
            if (g_lglobal.pRechargeData.isDraw == true) and(g_lglobal.pRechargeData.iLastDay > 0) then
                local pDot = self.pDot[GROUP_YK];
                if (pDot ~= nil) then
                    clscast(pDot, 'ImageView'):setVisible(true);
                end
            end

            -- vip宝箱
            if (g_lglobal.pRechargeData.isVipDraw == true) then
                local pDot = self.pDot[GROUP_VIPBOX];
                if (pDot ~= nil) then
                    clscast(pDot, 'ImageView'):setVisible(true);
                end
            end

        end

        for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
            if (g_lglobal.tActivityTaskData.tStatus[k] == 2) then
                local taskInfo = g_lglobal:getTaskInfoById(v);
                if (taskInfo ~= nil) then
                    local group = taskInfo.group;
                    if (group ~= 84) then
                        local pDot = self.pDot[group];
                        if (pDot ~= nil) then
                            clscast(pDot, 'ImageView'):setVisible(true);
                        end
                    end
                end
            end
        end
    end

end

-- 获取新手按钮
function LSceneActivity:lGetNewTeachItem()
    local teachBtn = nil;
    local pDot = self.pDot[63];
    if (pDot ~= nil) then
        teachBtn = clscast(pDot, 'ImageView');
        teachBtn = clscast(teachBtn:getParent(), "ImageView");
    end
    return teachBtn;
end

-- 加载按钮列表
function LSceneActivity:LoadBtnList(tData)

    self.tViewActivity = tData;
    local onBtn = function(pSend, iType)
        self:onBtn(pSend, iType);
    end

    local initIndex = -1;

    local pBtnPanlen = self.pUILayer:getWidgetByName('PanelBtn');
    local pImageF = pBtnPanlen:getChildByName('ImagBtn');
    local pBtn = pImageF:getChildByName('btnAnniu01');
    pBtn:setEnabled(false);

    local pPanlen = self.pUILayer:getWidgetByName('panlen');
    local pPanlenMain = self.pUILayer:getWidgetByName('Panel_dingwei');

    local sysTime = g_lglobal.iSysTime;
    local len = table.getn(tData);
    local countBtn = 0;
    for i = 1, len do

        local isAdd = false;

        if (g_lglobal.tActivityTaskData.tActivity[tData[i].group] ~= nil) then
            isAdd = true;
        end

        if (tData[i].template_id == CONVERT) and g_lglobal.tConfig.isShowPretend == false then
            isAdd = false
        end

        if (tData[i].group == GROUP_YK) then
            if (g_lglobal.pRechargeData ~= nil) then
                if (g_lglobal.pRechargeData.iLastDay > 0) then
                    isAdd = true;
                    g_lglobal.tActivityTaskData.tActivity[GROUP_YK] = 1;
                else
                    isAdd = false;
                end
            else
                isAdd = false;
            end
        end

        if (isAdd == true) then
            countBtn = countBtn + 1;
            if (initIndex == -1) then
                initIndex = i;
            end
            -- 活动层
            local pPanlenSon = pPanlen:clone();
            self.tPanlen[tData[i].group] = pPanlenSon;
            pPanlenMain:addChild(pPanlenSon);
            pPanlenSon:setPosition(CCPoint(pPanlen:getPositionX(), pPanlen:getPositionY()));
            pPanlenSon:retain();
            -- 活动 按钮
            local pNode = pBtnPanlen:clone();
            table.insert(self.tBtnImage, pNode);
            pNode:retain();
            local pImage = pNode:getChildByName('ImagBtn');
            local pBtn1 = pImage:getChildByName('btnAnniu01');
            local pBtn2 = pImage:getChildByName('btnAnniu02');
            pBtn2:setTag(i);
            pBtn2:addTouchEventListener(onBtn);

            -- 按钮 标志
            local pLogoNew1 = pBtn1:getChildByName('imgHDnew');
            local pLogoHot1 = pBtn1:getChildByName('imgHDhot');
            local pLogoNew2 = pBtn2:getChildByName('imgHDnew');
            local pLogoHot2 = pBtn2:getChildByName('imgHDhot');

            if (tData[i].status == 1) then
                pLogoNew1:setVisible(true);
                pLogoNew2:setVisible(true);
            end

            if (tData[i].status == 2) then
                pLogoHot1:setVisible(true);
                pLogoHot2:setVisible(true);
            end
            -- 图标 名字
            local imag1 = pBtn1:getChildByName('imgWu');
            local imag2 = pBtn2:getChildByName('imgWu');

            key = tData[i].icon .. ".png";
            clscast(imag1, 'ImageView'):loadTexture(key, UI_TEX_TYPE_PLIST);
            clscast(imag2, 'ImageView'):loadTexture(key, UI_TEX_TYPE_PLIST);


            local name1 = pBtn1:getChildByName('fntZi01');
            local name2 = pBtn2:getChildByName('fntZi01');
            clscast(name1, 'LabelBMFont'):setText(tData[i].title);
            clscast(name2, 'LabelBMFont'):setText(tData[i].title);
            clscast(self.pBtnList, 'ListView'):pushBackCustomItem(pNode);
            --            if (self:couUtf8(tData[i].title) > 4) then
            --                clscast(name1, 'LabelBMFont'):setScale(0.9)
            --                clscast(name2, 'LabelBMFont'):setScale(0.9);
            --            end
            local pDot = pImage:getChildByName('red_Imge');
            if (pDot ~= nil) then
                self.pDot[tData[i].group] = pDot;
            end

            local pState = pImage:getChildByName('fntJieshu');
            pState:setVisible(false);
            local pFontTxt = pImage:getChildByName('fntJiezhi');
            pFontTxt:setVisible(false);

            if (tData[i].time_limit == 1) then
                local timeEnd = 0;
                local t = string.split(g_lglobal.tActivityTaskData.tActivityTime[tData[i].group], ',');
                if (#t > 0) then
                    timeEnd = tonumber(t[2]);
                end
                if (timeEnd <= sysTime) then
                    pState:setVisible(true);
                else
                    pFontTxt:setVisible(true);
                    local time = timeEnd - sysTime;
                    local day =(time / 86400);
                    local h =(time / 3600);

                    day = self:lMath(day);
                    h = math.floor(h);

                    local str = '';

                    if (day > 0) then
                        str = string.format(g_lglobal:getClientText("E_END_DAY"), day);
                    elseif (h > 0) then
                        str = string.format(g_lglobal:getClientText("E_END_HOUR"), h);
                    else
                        str = g_lglobal:getClientText("E_END_SECOND");
                    end

                    clscast(pFontTxt, 'LabelBMFont'):setText(str);

                end
            end

        end
    end


    -- 触发一个活动
    local gotoId = 0;
    if (g_lglobal.isNotice == 60) then
        gotoId = g_lglobal.isNotice;
    else
        local params = g_lglobal:getGotoSceneParams();
        if (params ~= nil) then
            if (params.paramA == 1) then
                -- 公告
                gotoId = 60;
            elseif (params.paramA == 2) then
                -- 登入送礼
                gotoId = 62;
            elseif (params.paramA == 3) then
                -- 升级送礼
                gotoId = 63;
            elseif (params.paramA == 4) then
                -- 补给
                gotoId = 61;
            elseif (params.paramA == 5) then
                -- 兑换
                gotoId = 64;
            elseif (params.paramA == 6) then
                -- 赛事—大奖
                gotoId = 87;
            elseif (params.paramA == 7) then
                -- 限时兑换
                gotoId = 84;
            elseif (params.paramA == 8) then
                -- 月卡
                gotoId = 82;
            elseif (params.paramA == 9) then
                -- 成长基金
                gotoId = 83;
            elseif (params.paramA == 10) then
                -- 累计充值
                gotoId = 80;
            elseif (params.paramA == 11) then
                -- 累计消耗
                gotoId = 81;
            elseif (params.paramA == 12) then
                -- 天梯
                gotoId = 88;
            elseif (params.paramA == 13) then
                -- 材料兑换
                gotoId = 106;
                self.lBackId = params.paramB;
            end
        end
    end

    if (gotoId > 0) then
        local index = -1;
        if (g_lglobal.tActivityTaskData.tActivity[gotoId] ~= nil) then
            for i = 1, len do
                if (tData[i].group == gotoId) then
                    index = i;
                    break;
                end
            end
        end

        if (self.pDot[gotoId]) then
            self:refBtnList(index);
            self:LoadActivity(index);
        else
            if (countBtn > 0) then
                self:refBtnList(initIndex);
                self:LoadActivity(initIndex);
            end
        end
    else
        if (countBtn > 0) then
            self:refBtnList(initIndex);
            self:LoadActivity(initIndex);
        end
    end

    -- 下滑按钮
    if (countBtn > 5) then
        self:lSetListEven();
    else
        local pDown = self.pUILayer:getWidgetByName('imgXin');
        pDown:setEnabled(false);
    end

    g_lglobal.isNotice = 0;

    self.pCountRedDot = LCountRedDot.new();
    self.pCountRedDot:getTLData();

    local countClass = LCountRedDot.new();
    if (countClass ~= nil) then
        countClass:getTLData();
        countClass:refGitsData();
        countClass:refSupplyData();
        countClass:countTaskOpenServeDot();
        self:showDot()();
    end

    self.iUpdateScheduleActivity = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(self:showDot(), 1, false);

    -- 检测新手教学
    self:lCheckHasNewTeach();
end


function LSceneActivity:lMath(num)
    if (num < 1) then num = 0; end
    local a, b = math.modf(num);
    if (b > 0.5) then
        return a + 1;
    else
        return a;
    end
end

-- 添加列表事件
function LSceneActivity:lSetListEven()

    local pDown = self.pUILayer:getWidgetByName('imgXin');

    local scroListView1 = function(pSend, iType)
        if (iType == SCROLLVIEW_EVENT_BOUNCE_TOP) then pDown:setEnabled(true); return end
        if (iType == SCROLLVIEW_EVENT_BOUNCE_BOTTOM) then pDown:setEnabled(false); return end
    end
    clscast(self.pBtnList, "ListView"):addEventListenerScrollView(scroListView1);


    local lOnDownButtonClick = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self.pBtnList, 'ListView'):scrollToBottom(0.15, true)
        end
    end

    pDown:setTouchEnabled(true);
    pDown:addTouchEventListener(lOnDownButtonClick);
end

function LSceneActivity:couUtf8(str)
    local len = #str;
    local left = len;
    local cnt = 0;
    local arr = { 0, 0xc0, 0xe0, 0xf0, 0xf8, 0xfc };
    while left ~= 0 do
        local tmp = string.byte(str, - left);
        local i = #arr;
        local n = 0;
        while arr[i] do
            if tmp >= arr[i] then left = left - i; break; end
            i = i - 1;
            n = n + 1;
            if (n > 100) then return 0; end
        end
        cnt = cnt + 1;

        if (cnt > 100) then return 0; end
    end
    return cnt;
end

-- 刷新按钮列表
function LSceneActivity:refBtnList(nowTag)
    for k, v in pairs(self.tBtnImage) do
        local pImage = v:getChildByName('ImagBtn');
        local pBtn2 = pImage:getChildByName('btnAnniu02');
        local pBtn1 = pImage:getChildByName('btnAnniu01');
        local pHongGuang = pImage:getChildByName('btnAnniu02_di');
        local tag = pBtn2:getTag();
        if (nowTag ~= tag) then
            pBtn1:setEnabled(false);
            pBtn2:setEnabled(true);
            pHongGuang:setEnabled(false);
            local pPanlen = self.tPanlen[self.tViewActivity[tag].group];
            clscast(pPanlen, 'Widget'):removeAllNodes();
        else
            pBtn1:setEnabled(true);
            pBtn2:setEnabled(false);
            pHongGuang:setEnabled(true);
        end
    end
end



-- 加载活动页面
function LSceneActivity:LoadActivity(nowTag)

    local group = self.tViewActivity[nowTag].group;
    for k, v in pairs(self.tPanlen) do
        if (k ~= group) then
            v:setEnabled(false);
        else
            v:setEnabled(true);
        end
    end

    local pPanlen = self.tPanlen[group];
    local node = pPanlen:getNodeByTag(8888);
    if (node ~= nil) then return; end

    local mode = self.tViewActivity[nowTag].template_id;
    LWebView.removeWebView()
    if (mode == NOTICE) then
        if (self._pPanelWebViewPostion ~= nil) then
            local point = _.convertToWorldSpace(self._pPanelWebViewPostion, CCPoint(0, 0))
            point = CCDirector:sharedDirector():convertToUI(point)
            local fSale = CCDirector:sharedDirector():getRunningScene():getScale()
            local bUseSsl = g_lglobal.tSDKConfig.SDK_USE_SSL;
            local strHead = "http://";
            if bUseSsl ~= nil and true == bUseSsl then
                strHead = "https://";
            end
            local url = strHead .. LConnectCenter:lGetIp() .. ":" .. LConnectCenter:lGetPort() .. "/gameNotice/" .. DNDUtil:getAreaId() .. "_3.html"
            LWebView.showWebView(url, point.x, point.y, 600 * fSale, 430 * fSale)
        end
    elseif (mode == CONVERT) then
        self:loadConver(group);
    elseif (mode == SUPPLY) then
        self:loadDrawProw(group);
    elseif (mode == GIFTS) then
        if self.iTeachSetp == 2 then
            self:lUpdateNewTeachSetp();
        end
        self:loadGifts(group);
    elseif (mode == OPENDMATCH) then
        self:loadOpendSevereGifts(group);
    elseif (mode == RECHARGE) then
        self:lLoadYk(group);
    elseif (mode == BUYLIMIT) then
        self:LloadLimitBuy(group);
    elseif (mode == CCJJ) then
        self:lLoadJJ(group);
    elseif (mode == VIPBOX) then
        self:lLoadVIP(group);
    elseif (mode == YIYUAN) then
        self:lLoadYiYuan(group);
    elseif (mode == SASHI) then
        self:loadSaShiGifts(group);
    elseif (mode == CONTINUERECH) then
        self:loadContinueRecharge(group);
    elseif (mode == DOUBEL) then
        self:lLoadDoubel(group);
    elseif (mode == NOTLIMITCONVERT) then
        self:LloadLimitBuy2(group);
    elseif (mode == SHOWDOUBLECZ) then
        self:lShowDoubleCz(group);
    elseif (mode == ACTIVITY_IMG) then
        self:LLayerActivityImg(group)
    end
end

-- 双倍
function LSceneActivity:lLoadDoubel(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LLayerDouble.new();
        layer.pUILayer = nil;
        layer.tData = { };
        layer.iGroup = group;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end

-- 连续充值
function LSceneActivity:loadContinueRecharge(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LLayerHero.new();
        layer.pUILayer = nil;
        layer.tData = { };
        layer.iGroup = group;
        layer.pParent = self;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end

-- 一元宝箱
function LSceneActivity:lLoadYiYuan(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LLayerYiYuan.new();
        layer.pUILayer = nil;
        layer.iGroup = group;
        layer.pParent = self;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end

-- vip宝箱
function LSceneActivity:lLoadVIP(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LLayerVip.new();
        layer.pUILayer = nil;
        layer.iGroup = group;
        layer.pParent = self;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end

-- 成长基金
function LSceneActivity:lLoadJJ(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LLayerJJ.new();
        layer.pUILayer = nil;
        layer.iGroup = group;
        layer.pParent = self;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end

-- 限时限制兑换
function LSceneActivity:LloadLimitBuy(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LLayerConvertGoods.new();
        layer.pUILayer = nil;
        layer.iGroup = group;
        layer.pParent = self;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end

-- 限时不限制兑换
function LSceneActivity:LloadLimitBuy2(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LLayerConvertGoodsNotLimit.new();
        layer.pUILayer = nil;
        layer.iGroup = group;
        layer.pParent = self;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end

function LSceneActivity:lShowDoubleCz(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LDoubleCz.new();
        layer.pUILayer = nil;
        layer.pParent = self;
        layer.iGroup = group;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end

-- 领奖
function LSceneActivity:loadGifts(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LLayerGifts.new();
        layer.pUILayer = nil;
        layer.iGroup = group;
        layer.pParent = self;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end

-- 公告
function LSceneActivity:loadNotice(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LLayerNotice.new();
        layer.pUILayer = nil;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end

-- 送体力
function LSceneActivity:loadDrawProw(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LLayerSupply.new();
        layer.pUILayer = nil;
        layer.iGroup = group;
        layer.pParent = self;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end

-- 兑换奖励
function LSceneActivity:loadConver(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LLayerConvert.new();
        layer.pUILayer = nil;
        layer.iGroup = group;
        layer.pParent = self;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end

-- 开服7天奖励
function LSceneActivity:loadOpendSevereGifts(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LLayerOpenServeGifts.new();
        layer.pUILayer = nil;
        layer.iGroup = group;
        layer.pParent = self;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end

function LSceneActivity:loadSaShiGifts(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LLayerSaShi.new();
        layer.pUILayer = nil;
        layer.iGroup = group;
        layer.pParent = self;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end



-- 月卡
function LSceneActivity:lLoadYk(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LLayerYeKa.new();
        layer.pUILayer = nil;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end

-- 图片
function LSceneActivity:LLayerActivityImg(group)
    local pPanlen = self.tPanlen[group];
    if (self.tPanlenNode[group] ~= nil) then
        pPanlen:addNode(clscast(self.tPanlenNode[group], "CCNode"), 1, 8888);
        return;
    end
    if (pPanlen ~= nil) then
        local layer = LLayerActivityImg.new();
        layer.pUILayer = nil;
        pPanlen:addNode(clscast(layer, "CCNode"), 1, 8888);
        self.tPanlenNode[group] = layer;
        clscast(layer, "CCNode"):retain();
    end
end



-- 更新新手教学步骤
function LSceneActivity:lUpdateNewTeachSetp()
    if self.iTeachSetp <= 0 then
        return;
    end

    local lTeachCallBack = function()
        self:lUpdateNewTeachSetp();
        cclog("lTeachCallBack");
    end

    local pCallFunc = CCCallFunc:create(lTeachCallBack);

    local panelHuoDong = clscast(self.pUILayer:getWidgetByName("Panel_8"), "Layout");


    if self.iTeachSetp == 1 then
        -- 添加箭头

        self.pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
        self.pTeachVector = clscast(self.pTeachVector, 'DNDSprite')
        self.pTeachVector:playRepeat()
        self.pTeachVector:setTag(9999)
        self.pTeachVector:retain();

        local teachBtn = clscast(self:lGetNewTeachItem(), 'ImageView');
        --        teachBtn:setScale(0);
        teachBtn:addNode(self.pTeachVector, 999);

        --        local teachBtn = clscast(self.pUILayer:getWidgetByName("btnBack"), "Button");

        --        local worldSpace = teachBtn:getWorldPosition();
        --        local nodeSpace = panelHuoDong:convertToNodeSpace(worldSpace);

        --        local p1 = clscast(teachBtn:getWorldPosition(), "CCPoint");
        --        cclog("teachBtn::x:" .. p1.x .. "y:" .. p1.y);
        --        local p2 = clscast(panelHuoDong:convertToNodeSpace(p1), "CCPoint");
        --        cclog("teachBtn::x:" .. p2.x .. "y:" .. p2.y);

        --        self.pTeachVector:setPosition(nodeSpace);

        --        panelHuoDong:addNode(self.pTeachVector, 999);

        self.iTeachSetp = 2;

    elseif self.iTeachSetp == 2 then

        clscast(self.pTeachVector, "CCNode"):removeFromParentAndCleanup(true);

        panelHuoDong:addNode(self.pTeachVector, 999);


        if self.pTeachVector ~= nil then
            self.pTeachVector:setVisible(false);
        end
        self.iTeachSetp = 3;

    elseif self.iTeachSetp == 3 then


        local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer");
        teachLayer:showTeachConversation(g_lglobal.DEF_NEWTEACH_ACTIVITY_UPGRADE, 3, pCallFunc);
        clscast(self, "CCNode"):addChild(teachLayer, 9999);

        if self.pTeachVector ~= nil then
            self.pTeachVector:setVisible(false);
            --            self.pTeachVector:setPosition(ccp(-34, -261));
        end
        self.iTeachSetp = 4;

    elseif self.iTeachSetp == 4 then

        g_lglobal:setOptionsTeachStep(1);
        self.iTeachSetp = 0;

        -- 引导退出不强制
        local backBtn = self.pUILayer:getWidgetByName("btnBack");
        local pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi");
        pTeachVector = clscast(pTeachVector, 'DNDSprite');
        pTeachVector:playRepeat();
        pTeachVector:setTag(9999);
        pTeachVector:setRotation(-90);
        backBtn:addNode(pTeachVector, 999);

    end
end

-- 检测新手教学
function LSceneActivity:lCheckHasNewTeach()

    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_ACTIVITY_UPGRADE and g_lglobal:getOptionsTeachStep() == 2) then

        self.iTeachSetp = 1;

        self:lUpdateNewTeachSetp();
    end
end

LSceneList[g_lglobal.SCENEID_ACTIVITY] = LSceneActivity;
-- endregion
