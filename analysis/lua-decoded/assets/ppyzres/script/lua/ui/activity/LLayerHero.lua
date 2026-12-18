-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/1/7
-- 此文件由[BabeLua]插件自动生成
-- 连续充值送页面

LLayerHero = class("LLayerHero", function()
    return DNDScene:create();
end );

local m = LLayerHero;
m.pUILayer = nil;
m.pLayout = nil;
m.iGroup = -1;
m.pParent = nil;
m.tData = { };

m.leftTime = 0;
m.iUpdateSchedule = 0;
m.pTimeTxt = nil;

-- 每一次所对应的天数
m.ActionType1 = 101;
m.ActionType2 = 102;
m.ActionType3 = 103;
m.ActionType4 = 104;
m.ActionType5 = 105;

m.tMsgUuid = { };
m.iNowDay = 0;
m.iLeftDay = 0;
m.iLoastId = 0;

m.sHeroEffect = '';

function LLayerHero:lOnEnter()

    if (self.pUILayer ~= nil) then
        self:lRefBox();
        self:lTime();
        self:lAddEvent();
        self:lRefPro();
        self:lRefTaksState();
        return;
    end

    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_huodong_hero.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
        self.pLayout = pLayout;
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    self.pBtnGoto = _.getButtonByName(self.pLayout, 'BtnGotoCz');
    self.pBtnDraw = _.getButtonByName(self.pLayout, 'BtnLiangqu');
    self.pImageYL = _.getButtonByName(self.pLayout, 'imgYiling_bg');

    self.pBtnGoto:setTouchEnabled(true);
    self.pBtnDraw:setTouchEnabled(true);
    self.pImageYL:setVisible(true);
    self.pBtnGoto:setVisible(true);
    self.pBtnDraw:setVisible(true);

    local onGoto = function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return; end
        g_lglobal:lGotoScene(g_lglobal.SCENEID_RECHARGE, nil);
    end

    self.pBtnGoto:addTouchEventListener(onGoto);

    local onDraw = function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return; end
        self.pImageYL:setEnabled(true);
        self.pBtnDraw:setEnabled(false);
        self.pBtnGoto:setEnabled(false);
        self:lSendTask(pSend:getTag());
    end

    self.pBtnDraw:addTouchEventListener(onDraw);
    self.sHeroEffect = '';

    self:lRefBox();
    self:lRefPro();
    self:lRefDraw();
    self:lTime();
    self:lAddEvent();

end

function LLayerHero:lAddEvent()
    -- 监听任务刷新
    local that = self;
    self.tMsgUuid = { };
    local callback = function()
        that:lRefUI();
    end

    local callback2 = function()
        that:lRefDiam(0);
    end

    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_REFCONTINUERECH, callback));
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_UPDATA_HERO_RE, callback2));
end


function LLayerHero:lRefUI()
    self:lRefPro();
    self:lRefDraw();
end

function LLayerHero:lGetTaskData()

    if #self.tData <= 0 then
        local tData = { };
        local len = g_lglobal:getTaskInofNum();
        for i = 0, len - 1 do
            local data = g_lglobal:getTaskInfoByIndex(i);
            if (data ~= nil) then
                if (data.group == self.iGroup) and(data.showLevel ~= 99) then
                    table.insert(tData, data);
                end
            end
        end

        local cmp = function(a, b)
            return a.id < b.id;
        end
        table.sort(tData, cmp);
        self.tData = tData;
    end

    return self.tData;
end

-- 时间
function LLayerHero:lTime()

    local Atime = g_lglobal.tActivityTaskData.tActivityTime[self.iGroup];

    local time = 0;
    if (Atime == nil) then
        time = g_lglobal.iSysTime;
    else
        tTiem = string.split(Atime, ',');
        time = tTiem[2];
    end


    local lastTime = time - g_lglobal.iSysTime;
    local t = 24 * 3600;


    self.pTimeTxt = _.getLabelByName(self.pLayout, 'txtZi1_time');
    local pDay = _.getLabelByName(self.pLayout, 'Label_day');

    local day = math.floor(lastTime / t);
    lastTime = lastTime - day * t;
    local strDay = string.format(pDay:getStringValue(), day)
    self.iLeftDay = day;
    pDay:setText(strDay);
    if (day <= 0) then
        pDay:setVisible(false);
        self.pTimeTxt:setPosition(CCPoint(168, 304));
    end

    self.leftTime = lastTime + 1;

    local that = self;
    local run = function()
        that:lRefTime();
    end
    that:lRefTime();
    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(run, 1, false);

end

-- 刷新时间
function LLayerHero:lRefTime()
    self.leftTime = self.leftTime - 1;
    if (self.leftTime < 0) then self.leftTime = 0; end

    local h = math.floor(self.leftTime / 3600);
    local m = math.floor((self.leftTime - h * 3600) / 60);
    local s = math.floor((self.leftTime - h * 3600) % 60);

    local str = string.format("%02d:%02d:%02d", h, m, s);
    self.pTimeTxt:setText(str);

    if (self.leftTime < 3600) then
        self.pTimeTxt:setColor(ccc3(255, 0, 15));
    end

    if (self.leftTime == 0) then
        if self.iUpdateSchedule > 0 then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
            self.iUpdateSchedule = 0;
        end

        if (self.iLeftDay > 0) then
            self:lTime();
        end
    end
end

function LLayerHero:lRefDiam(state)
    local id = self.pBtnDraw:getTag();
    local lable = _.getLabelByName(self.pLayout, 'txt_today');
    local var = _.getLabelByName(lable, 'nlbZuan');
    var:setText(self:lGetTaksPro(id));

    if state ~= nil then
        if state == 3 or state == 2 then
            lable:setVisible(false);
        end
    end
end

-- 刷新奖励
function LLayerHero:lRefDraw()
    local tData = self:lGetTaskData();
    self.iLoastId = tData[5].id

    local currTime = 5;
    local isHave = g_lglobal.pRechargeData.isHaveRech;
    for k, v in pairs(tData) do
        local state = self:lGetTaksState(tData[k].id);
        if (state == 2) then
            currTime = k;
            break;
        end

        if (state == 1) then
            if (isHave == true) then
                currTime = k - 1;
                break;
            else
                currTime = k;
                break;
            end
        end
    end

    self.pBtnDraw:setTag(tData[currTime].id);
    local state = self:lGetTaksState(tData[currTime].id);

    if state == 2 then
        self.pImageYL:setEnabled(false);
        self.pBtnDraw:setEnabled(true);
        self.pBtnGoto:setEnabled(false);
    elseif state == 3 then
        self.pImageYL:setEnabled(true);
        self.pBtnDraw:setEnabled(false);
        self.pBtnGoto:setEnabled(false);
    else
        self.pImageYL:setEnabled(false);
        self.pBtnDraw:setEnabled(false);
        self.pBtnGoto:setEnabled(true);
    end

    if isHave ~= false or state ~= 2 then
        self:lRefDiam(state);
    end

    if self.iNowDay == currTime then return; end

    self.iNowDay = currTime;

    local boxId = tData[currTime].boxId;
    local tShowId, tCount = self:lGetBoxData(boxId, tData[currTime].id);

    for i = 1, 3 do
        local str = 'b_imgItme' .. i;
        local node = _.getImageViewByName(self.pLayout, str);
        node:removeAllNodes();
        local count = _.getLabelAtlasByName(node, 'atlasLabel');

        if tShowId[i] then
            local goodsIcon = DNDGoods:create(tShowId[i]);
            node:addNode(clscast(goodsIcon, 'CCNode'));
            count:setStringValue(tCount[i]);
        else
            node:setVisible(false);
        end
    end

    local pDiam = _.getLabelBMFontByName(self.pLayout, 'fnt50');
    pDiam:setText(tData[currTime].finishNum);

    local tShowId1, tCount2 = self:lGetBoxData(tData[5].boxId, 0);

    local node = _.getImageViewByName(self.pLayout, 'z_imgItme');
    local count = _.getLabelAtlasByName(node, 'atlasLabel');
    local goodsIcon = DNDGoods:create(tShowId1[1]);
    node:addNode(clscast(goodsIcon, 'CCNode'));
    count:setStringValue(tCount2[1]);

    if self.sHeroEffect == '' then
        local goods = g_lglobal:getOriginalGoodsById(tShowId1[1]);
        if goods.pretendItemIds ~= '' then
            info = g_lglobal.lGetHeroShowInfo(tonumber(goods.pretendItemIds));
            if info then
                self.sHeroEffect = info.eff_recharge .. '.ccbi';
                local goodsHero = g_lglobal:getOriginalGoodsById(tonumber(goods.pretendItemIds));
                if goodsHero then
                    local lableName = _.getLabelBMFontByName(self.pLayout, 'BitmapLabel_80');
                    lableName:setText(goodsHero.name);
                end
            end
        end
        self:lAddHeroEffect();
    end
end

-- 刷新任务状态
function LLayerHero:lRefTaksState()

    local taskId = self.pBtnDraw:getTag();
    local state = self:lGetTaksState(taskId);

    if state == 2 then
        self.pImageYL:setEnabled(false);
        self.pBtnDraw:setEnabled(true);
        self.pBtnGoto:setEnabled(false);
    elseif state == 3 then
        self.pImageYL:setEnabled(true);
        self.pBtnDraw:setEnabled(false);
        self.pBtnGoto:setEnabled(false);
    else
        self.pImageYL:setEnabled(false);
        self.pBtnDraw:setEnabled(false);
        self.pBtnGoto:setEnabled(true);
    end

end

-- 刷新进度
function LLayerHero:lRefPro()
    local tDaat = self:lGetTaskData();
    local pro = -25;
    for k, v in pairs(tDaat) do

        local str = 'imgGou' .. k;
        local pGouImage = _.getImageViewByName(self.pLayout, str);
        pGouImage:setVisible(false);

        local state = self:lGetTaksState(v.id);

        if state == 3 then
            pro = pro + 25;
            pGouImage:setVisible(true);
        elseif state == 2 then
            pro = pro + 25;
        end

    end

    local pLoadBar = _.getLoadingBarByName(self.pLayout, 'barHydtiao');
    if (pro < 0) then pro = 0; end
    pLoadBar:setPercent(pro);

end

-- 获取任务状态
function LLayerHero:lGetTaksState(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            return g_lglobal.tActivityTaskData.tStatus[k];
        end
    end
    return 3;
end

function LLayerHero:lGetTaksPro(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            return g_lglobal.tActivityTaskData.tProgress[k];
        end
    end
    return 3;
end

function LLayerHero:lSetTask(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            g_lglobal.tActivityTaskData.tStatus[k] = 3;
            break;
        end
    end
end

function LLayerHero:lSendTask(id)
    self:lShowDraw(id);
    local pData = LNetCommitActivityTask.new();
    pData.iTaskId = id;
    lSend(pData, self, false);
    self:lSetTask(id);

    self:lRefUI();
end 

function LLayerHero:lShowDraw(id)
    if (self.pParent ~= nil) then
        local pData = LLayerSignInDraw.new();
        pData:lDrawOKShowByTaskId(self.pParent, id);
    end
end

-- 刷新宝箱
function LLayerHero:lRefBox()
    local tDaat = self:lGetTaskData();

    local onBox = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            self:lShowBoxInfo(self.tData[pSend:getTag()].boxId, self.tData[pSend:getTag()].id);
        end
    end

    for k, v in pairs(tDaat) do
        local str = 'box_imgItme' .. k;
        local node = _.getImageViewByName(self.pLayout, str);
        node:setOpacity(0);
        node:removeAllNodes();
        node:setTouchEnabled(true);
        node:setTag(k);

        local effect = nil;
        if k ~= 5 then
            effect = DNDUiHelper:createCCBEffect("ui_baobox_4.ccbi");
        else
            effect = DNDUiHelper:createCCBEffect("ui_baobox_5.ccbi");
        end

        node:addTouchEventListener(onBox);
        clscast(effect, 'CCNode'):setScale(0.8);
        node:addNode(clscast(effect, 'CCNode'));
        node:setVisible(true);
        clscast(effect, 'DNDSprite'):runAnimationsForSequenceNamed(STATIC_CCBI_BOX_SEQ);
    end

    self:lAddHeroEffect();
end

function LLayerHero:lAddHeroEffect()
    if self.sHeroEffect == '' then return; end
    local gtxEff = _.getImageViewByName(self.pLayout, 'imgXpp');
    gtxEff:setOpacity(0);
    gtxEff:setVisible(true);
    gtxEff:removeAllNodes();
    local gtxEffect = DNDUiHelper:createCCBEffect(self.sHeroEffect);
    clscast(gtxEffect, 'CCNode'):setScale(0.6);
    clscast(gtxEffect, 'DNDSprite'):setRotationY(180);
    gtxEff:addNode(clscast(gtxEffect, 'CCNode'));
end

-- 显示宝箱数据
function LLayerHero:lShowBoxInfo(boxId, TaskId)
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_huodong_hero_tishi.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        pUILayer:addWidget(pLayout);
    end

    local onBtnClose = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        pUILayer:removeFromParentAndCleanup(true);
    end

    local pLNode = clscast(self.pParent, "CCNode");
    pLNode:addChild(pUILayer, 101);

    local pBtn = _.getButtonByName(pLayout, 'btnQue');
    pBtn:addTouchEventListener(onBtnClose);
    pBtn:setTouchEnabled(true);

    local pPanlen = _.getPanelByName(pLayout, 'imgDi');
    local ainmation = DNDAnimation:create(clscast(pPanlen, 'CCNode'));
    ainmation:easebackout();


    local tShowId, tCount = self:lGetBoxData(boxId, TaskId);

    for i = 1, 3 do
        local str = 'imgItme' .. i;
        local node = _.getImageViewByName(pLayout, str);
        local count = _.getLabelAtlasByName(node, 'atlasLabel');
        local name = _.getLabelByName(node, 'Label_3');
        if tShowId[i] then
            local goodsIcon = DNDGoods:create(tShowId[i]);
            node:addNode(clscast(goodsIcon, 'CCNode'));
            count:setStringValue(tCount[i]);
            local goods = g_lglobal:getOriginalGoodsById(tShowId[i]);
            name:setText(goods.name);
            DNDUiHelper:setFontColorByQuality(name, goods.border);
        else
            node:setVisible(false);
        end
    end
end

-- 获取宝箱数据
function LLayerHero:lGetBoxData(boxId, taskId)
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();
    local tShopId = { };
    local tCount = { };

    local l = g_lglobal:getBoxInfoNum();
    for j = 0, l - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if (box.iBoxId == boxId) then
                local goods = g_lglobal:getOriginalGoodsById(box.iItemId);
                if (goods ~= nil) then
                    if (goods.role == 0) or(goods.role == job) then
                        table.insert(tShopId, goods.id);
                        table.insert(tCount, box.iCount);
                    end
                end
            end
        end
    end

    if (self.iLoastId == taskId) then
        table.remove(tShopId, 1);
        table.remove(tCount, 1);
    end

    return tShopId, tCount;
end


function LLayerHero:lOnExit()
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
    end

    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
end

function LLayerHero:lOnNetRecv()

end

-- endregion
