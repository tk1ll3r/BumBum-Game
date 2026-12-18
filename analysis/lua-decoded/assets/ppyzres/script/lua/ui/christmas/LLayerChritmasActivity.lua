-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/1/13
-- 此文件由[BabeLua]插件自动生成

LLayerChritmasActivity = class("LLayerChritmasActivity", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMAS_RECH), "CCNode"):getChildByTag(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMAS_RECH), "DNDScene");
end );

local m = LLayerChritmasActivity;
m.pUILayer = nil;
m.pLayout = nil;
m.tData = { };
m.iDataLen = 0;
m.pPanTempLast = nil;
m.PagItemNum = 4;
m.isLoad = { };
m.iGroup = 103;
m.tItemList = { };
m.leftTime = 0;
m.iUpdateSchedule = 0
m.iMaxDiamTaksId = 0;

m.tMsgUuid = { };

function LLayerChritmasActivity:lInit()
    return true;
end

function LLayerChritmasActivity:lInitUI()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Christmas02.json");
    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pLayout = pLayout;
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    -- 动画
    self:lAnimotion();
    self:lAddMoney()
end

function LLayerChritmasActivity:lAnimotion()
    local item = self.pUILayer:getWidgetByName('Panel_JCJS');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

function LLayerChritmasActivity:lAddMoney()
    local pMoney = self.pUILayer:getWidgetByName('money');
    if (pMoney ~= nil) then
        local node = DNDPlayerMoney:create();
        pMoney:addNode(clscast(node, 'CCNode'));
    end
end

function LLayerChritmasActivity:lOnEnter()

    -- 外装监听 宠物监听
    g_lglobal:addGetPetNetEvent();
    self:AddNetEventListener(CMD_MAIN_TASK, TASK_GetActivityListOk);
    self:AddNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);
    self:AddNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetRoulettHeroChipOk);

    self:lInitUI();
    self:lInitControl();
    if (g_lglobal.tChritmasTaskData ~= nil) then
        self:lLoadUI();
    else
        self:lLoadData();
    end
end

function LLayerChritmasActivity:lLoadUI()
    self:lInitPag();
    self:lRefCz();
    self:lTime();
    self:lAddEvent();
end

function LLayerChritmasActivity:lLoadData()
    local pData = LNetGetActivityTaskList.new();
    pData.iType = 3;
    lSend(pData, self, true);
end

function LLayerChritmasActivity:lInitControl()
    self.pPanTempLast = _.getPanelByName(self.pLayout, 'Panel_Pan');
    self.pPageView = _.getPageViewByName(self.pLayout, 'PagetView');
    self.pLiftBtn = _.getButtonByName(self.pLayout, 'btnZuoan');
    self.pRightBtn = _.getButtonByName(self.pLayout, 'btnYouan');
    self.pTemplastItmeA = _.getPanelByName(self.pLayout, 'Panel_CZitem01');
    self.pTemplastItmeB = _.getPanelByName(self.pLayout, 'Panel_CZitem02');
    self.pTemplastItmeC = _.getPanelByName(self.pLayout, 'Panel_CZitem03');
    self.pTemplastItmeD = _.getPanelByName(self.pLayout, 'Panel_CZitem04');
    self.pBreak = _.getButtonByName(self.pLayout, 'btnBack');
    self.pBtnChongzhi = _.getButtonByName(self.pLayout, 'btnChongzhi');
    self.pBtnHelp = _.getButtonByName(self.pLayout, 'btnHelp');
    self.pCz = _.getLabelBMFontByName(self.pLayout, 'fnt_Cz');
    self.pTime = _.getLabelBMFontByName(self.pLayout, 'txt_time');

    -- 右转换回调
    local onRightBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if (self.pPageView:isEnabled() == true) then
                local page = clscast(self.pPageView, 'PageView'):getCurPageIndex() + 1;
                if (page >= self.iDataLen) then return; end
                clscast(self.pPageView, 'PageView'):scrollToPage(page);
            else
                local page = clscast(self.pPageViewPet, 'PageView'):getCurPageIndex() + 1;
                if (page >= self.iPetDataLen) then return; end
                clscast(self.pPageViewPet, 'PageView'):scrollToPage(page);
            end
        end
    end

    -- 左装回调
    local onLeftBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if (self.pPageView:isEnabled() == true) then
                local page = clscast(self.pPageView, 'PageView'):getCurPageIndex() -1;
                if (page < 0) then return; end
                clscast(self.pPageView, 'PageView'):scrollToPage(page);
            else
                local page = clscast(self.pPageViewPet, 'PageView'):getCurPageIndex() -1;
                if (page < 0) then return; end
                clscast(self.pPageViewPet, 'PageView'):scrollToPage(page);
            end
        end
    end

    -- break
    local onBreak = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASENTRANCE, nil, true);
        end
    end

    local onGoto = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_RECHARGE, nil);
        end
    end

    -- help
    local onHelp = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then

        end
    end

    self.pBreak:addTouchEventListener(onBreak);
    self.pRightBtn:addTouchEventListener(onRightBtn);
    self.pLiftBtn:addTouchEventListener(onLeftBtn);
    self.pBtnChongzhi:addTouchEventListener(onGoto);
    self.pBtnHelp:addTouchEventListener(onHelp);
end


function LLayerChritmasActivity:lGetMaxTaksId()
    if (self.iMaxDiamTaksId == 0) then
        local len = g_lglobal:getTaskInofNum();
        local id = 0;
        local finishNum = 0;
        for i = 0, len - 1 do
            local data = g_lglobal:getTaskInfoByIndex(i);
            if (data ~= nil) then
                if (data.group == self.iGroup) and(data.showLevel ~= 99) then
                    if (data.finishNum > finishNum) then
                        finishNum = data.finishNum;
                        id = data.id;
                    end
                end
            end
        end
        self.iMaxDiamTaksId = id;
    end
    return self.iMaxDiamTaksId;
end

-- 刷新充值
function LLayerChritmasActivity:lRefCz()
    self:lGetMaxTaksId();
    local state = self:lGetTaksState(self.iMaxDiamTaksId);
    if state == 1 then
        local diam = self:lGetTaskPro(self.iMaxDiamTaksId);
        self.pCz:setText(diam);
    else
        self.pCz:setVisible(false);
        self.pTime:setVisible(false);
        local pImgae = _.getImageViewByName(self.pLayout, 'imgJinerdi');
        pImgae:setVisible(false);
    end
end

-- 初始 page
function LLayerChritmasActivity:lInitPag()

    self.tData = self:lFindData();
    local len = #self.tData;
    self.iDataLen = len;
    if (len == 0) then return; end
    local pageCount = math.ceil(len / self.PagItemNum);

    for i = 1, pageCount do
        local node = self.pPanTempLast:clone();
        node:setTag(999);
        self.pPageView:addPage(clscast(node, 'Layout'));
        table.insert(self.isLoad, false);
    end

    -- 当前页
    local nowPage = 1;

    local onEquipPageChange = function(pSend, iType)
        if (iType ~= PAGEVIEW_EVENT_TURNING) then return; end;
        local pageView = clscast(self.pPageView, 'PageView')
        local couPageIndex = pageView:getCurPageIndex();
        if (couPageIndex ~= self.iPage) then
            self:lLoadPage(couPageIndex + 1);
            self:lIsShowBtn(couPageIndex);
        end
    end
    clscast(self.pPageView, 'PageView'):addEventListenerPageView(onEquipPageChange);
    clscast(self.pPageView, 'PageView'):moveToPage(nowPage - 1);

end

function LLayerChritmasActivity:lFindData()
    local tData = { };

    local tData1 = { };
    local tData2 = { };
    local tData3 = { };

    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == self.iGroup) and(data.showLevel ~= 99) then
                local state = self:lGetTaksState(data.id);
                if (state == 1) then
                    table.insert(tData1, data);
                elseif (state == 2) then
                    table.insert(tData2, data);
                else
                    table.insert(tData3, data);
                end
            end
        end
    end

    for k, v in pairs(tData2) do
        table.insert(tData, v);
    end

    for k, v in pairs(tData1) do
        table.insert(tData, v);
    end

    for k, v in pairs(tData3) do
        table.insert(tData, v);
    end

    return tData;
end

function LLayerChritmasActivity:lLoadPage(page)

    if (self.isLoad[page] == false) then
        self:lLoadPageB(page);
    end

    if (self.isLoad[page + 1] == false) then
        self:lLoadPageB(page + 1);
    end

    if (self.isLoad[page - 1] == false) then
        self:lLoadPageB(page - 1);
    end
end

function LLayerChritmasActivity:lLoadPageB(page)
    self.isLoad[page] = true;
    local run = function()
        local pageLayer = clscast(self.pPageView:getPage(page - 1), 'Layout');
        if (pageLayer == nil) then
            return
        end

        local index =(page - 1) * self.PagItemNum + 1;
        local len = index + self.PagItemNum - 1;
        local point = 0;
        for n = index, len do

            if (n > self.iDataLen) then break; end;
            local item = self:lCreateItem(n);
            item = clscast(item, 'Layout');
            pageLayer:addChild(item);
            item:setPosition(CCPoint(point * 210 + 6, 0));
            point = point + 1;
        end
    end

    local pDelayTime = CCDelayTime:create(0.25);
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end

function LLayerChritmasActivity:lCreateItem(index)

    local data = self.tData[index];

    local tShopId, tCount = self:lGetBoxData(data.boxId);
    local len = #tShopId;
    local item = nil;
    local iType = 2;
    if len == 4 then
        item = self.pTemplastItmeA:clone();
        iType = 1;
    elseif len == 3 then
        item = self.pTemplastItmeD:clone();
        iType = 4;
    elseif len == 5 then
        item = self.pTemplastItmeC:clone();
        iType = 2;
    else
        item = self.pTemplastItmeB:clone();
    end

    local cz = _.getLabelBMFontByName(item, 'fnt_Jiner');
    cz:setText(data.finishNum);

    if iType ~= 1 then
        for k, v in pairs(tShopId) do
            local str = 'imgJiangli0' .. k;
            local node = _.getImageViewByName(item, str);
            local nlb = _.getLabelAtlasByName(node, 'nlbShuliang');
            local kuang = _.getImageViewByName(node, 'imgKuang');
            kuang:setVisible(false);
            local goodsIcon = DNDGoods:create(v);
            clscast(node, 'CCNode'):addNode(clscast(goodsIcon, 'CCNode'), 0);
            nlb:setStringValue(tCount[k]);
            nlb:setZOrder(2);
        end
    else
        for k, v in pairs(tShopId) do
            if (k > 1) then
                local str = 'imgJiangli0' ..(k - 1);
                local node = _.getImageViewByName(item, str);
                local nlb = _.getLabelAtlasByName(node, 'nlbShuliang');
                local kuang = _.getImageViewByName(node, 'imgKuang');
                kuang:setVisible(false);
                local goodsIcon = DNDGoods:create(v);
                clscast(node, 'CCNode'):addNode(clscast(goodsIcon, 'CCNode'), 0);
                nlb:setStringValue(tCount[k]);
                nlb:setZOrder(2);
            end
        end
    end

    local pBtnDraw = _.getButtonByName(item, 'btnLingqu');
    pBtnDraw:setTag(data.id);
    pBtnDraw:setVisible(true);
    local YL = _.getImageViewByName(item, 'YL');
    YL:setVisible(true);
    local WWC = _.getImageViewByName(item, 'WWC');
    WWC:setVisible(true);

    local onBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        pBtnDraw:setEnabled(false);
        YL:setEnabled(true);
        WWC:setVisible(false);
        self:lSendTask(pBtnDraw:getTag());
    end

    pBtnDraw:setTouchEnabled(true);
    pBtnDraw:addTouchEventListener(onBtn);

    local state = self:lGetTaksState(data.id);

    -- 未完成
    if (state == 1) then
        WWC:setEnabled(true);
        YL:setEnabled(false);
        pBtnDraw:setEnabled(false);
        -- 领奖
    elseif (state == 2) then
        WWC:setEnabled(false);
        YL:setEnabled(false);
        pBtnDraw:setEnabled(true);
        -- 已领
    else
        WWC:setEnabled(false);
        YL:setEnabled(true);
        pBtnDraw:setEnabled(false);
    end

    if iType == 1 then
        local pHeroImgae = _.getImageViewByName(item, 'imgHero');
        local pHeroImgae2 = _.getImageViewByName(item, 'imgHero_2');
        local pPerpetualSkin = _.getImageViewByName(item, 'fnt_zi')
        pHeroImgae:setVisible(false);
        pHeroImgae2:setVisible(true);
        pPerpetualSkin:setVisible(false)

        local run = function()
            pHeroImgae2:setVisible(false);
            pHeroImgae:setOpacity(0);
            pHeroImgae:setVisible(true);
            local goods = g_lglobal:getOriginalGoodsById(tShopId[1]);
            if goods.type ~= g_lglobal.tConstant.ITEM_TYPE_PET then
                local pretendId = tonumber(goods.pretendItemIds);
                local winId = 0;
                local skinId = 0;
                if (pretendId == nil) or(pretendId <= 0) then
                    pretendId = g_lglobal.tConfig.iActivityShowPretnedId;
                    winId = tShopId[1];
                elseif goods.type == g_lglobal.tConstant.ITEM_TYPE_SKIN then
                    pPerpetualSkin:setVisible(true)
                    skinId = goods.id;
                end

                local hero = DNDHero:BuildHero(self:buildHeroData(pretendId, winId, skinId));
                clscast(pHeroImgae, 'ImageView'):removeAllNodes();
                clscast(hero, 'CCNode'):setScale(1.3);
                clscast(pHeroImgae, 'ImageView'):addNode(clscast(hero, 'CCNode'), 2);
            else
                clscast(pHeroImgae, 'ImageView'):removeAllNodes();
                local pPet = LDNDPet:lCreate(goods.id, 1);
                clscast(pPet, 'CCNode'):setScale(1.2);
                clscast(pHeroImgae, 'ImageView'):addNode(clscast(pPet, 'CCNode'), 2);
                pHeroImgae:setPositionY(pHeroImgae:getPositionY() + 25)
            end
        end

        local pDelayTime = CCDelayTime:create(0.3)
        local pCallFunc = CCCallFunc:create(run);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);

        local goods = g_lglobal:getOriginalGoodsById(tShopId[1]);
        local xxBg = _.getImageViewByName(item, 'imgXingdi');
        if ((tonumber(goods.pretendItemIds) ~= nil) and goods.type ~= g_lglobal.tConstant.ITEM_TYPE_SKIN) or(goods.type == g_lglobal.tConstant.ITEM_TYPE_PET) then
            local star = 0;
            if goods.type == g_lglobal.tConstant.ITEM_TYPE_PET then
                star = self:lGetPetData(goods.id).star;
            else
                star = goods.quality;
            end
            local n = 5 - star;
            for i = 1, 5 do
                local str = 'imgXing' .. i;
                local xNode = _.getImageViewByName(xxBg, str);
                if (i <= star) then
                    local x = 19.5 * n;
                    xNode:setPositionX(xNode:getPositionX() + x);
                else
                    xNode:setVisible(false);
                end
            end
        else
            xxBg:setVisible(false);
            for i = 1, 5 do
                local str = 'imgXing' .. i;
                local xNode = _.getImageViewByName(xxBg, str);
                xNode:setVisible(false);
            end
        end
    end
    table.insert(self.tItemList, item);
    return item;
end

function LLayerChritmasActivity:lGetPetData(petId)
    local goods = g_lglobal:getOriginalGoodsById(petId);
    if goods == nil then return nil; end
    local t = { };
    local equInfo = g_lglobal:getEquipmentAttrInfo(1, goods.type, goods.quality, goods.role);
    local star = equInfo.advanced_level + equInfo.quality;
    t.star = star;
    t.skillId1 = goods.addition_skill_id;
    t.skillId2 = goods.addition_skill_id2;
    t.icon = goods.icon;
    return t;
end

function LLayerChritmasActivity:buildHeroData(pretendId, win, skinId)
    local pDNDAccount = g_lglobal:getAccount();
    local info = pDNDAccount:getBuildHeroInfo();
    info.accessories:push_back(pretendId);
    if (pretendId > 0) then
        info.isWearPretend = true;
    else
        info.isWearPretend = false;
    end

    info.pretendId = pretendId;
    info.skinId = skinId;
    info.zhLevel = 0;

    info.accessories:push_back(win);
    info.randEffect:clear();

    if g_lglobal:lGetWingIsFly(win) == true then
        info.mode = DEF_HERO_MODE_E;
        info.randEffect:push_back(DNDHero.DEF_FLOAT_POSE);
        info.randEffect:push_back(DNDHero.DEF_FLY_NORMAL);
        info.hasWing = true;
    else
        info.mode = DEF_HERO_MODE_A;
        info.randEffect:push_back(DNDHero.DEF_STANDING);
        info.randEffect:push_back(DNDHero.DEF_POSE);
        info.hasWing = false;
    end

    return info;
end
function LLayerChritmasActivity:lIsShowBtn(page)
    if (page == 0) then
        self.pLiftBtn:setEnabled(false);
    else
        self.pLiftBtn:setEnabled(true);
    end

    local len = math.ceil(self.iDataLen / self.PagItemNum) -1;
    if (page >= len) then
        self.pRightBtn:setEnabled(false);
    else
        self.pRightBtn:setEnabled(true);
    end
end


-- 获取任务状态
function LLayerChritmasActivity:lGetTaksState(id)
    local ids = g_lglobal.tChritmasTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            return g_lglobal.tChritmasTaskData.tStatus[k];
        end
    end
    return 3;
end

-- 获取任务进度
function LLayerChritmasActivity:lGetTaskPro(id)
    local ids = g_lglobal.tChritmasTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            return g_lglobal.tChritmasTaskData.tProgress[k];
        end
    end
    return 0;
end

function LLayerChritmasActivity:lSetTask(id)
    local ids = g_lglobal.tChritmasTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            g_lglobal.tChritmasTaskData.tStatus[k] = 3;
            break;
        end
    end
end

function LLayerChritmasActivity:lSendTask(id)
    self:lShowDraw(id);
    local pData = LNetCommitActivityTask.new();
    pData.iTaskId = id;
    lSend(pData, self, false);
    self:lSetTask(id);
end 

function LLayerChritmasActivity:lShowDraw(id)
    local pData = LLayerSignInDraw.new();
    pData:lDrawOKShowByTaskId(self, id);
end

function LLayerChritmasActivity:lRefItem()
    for k, v in pairs(self.tItemList) do
        local pBtnDraw = _.getButtonByName(v, 'btnLingqu');
        local YL = _.getImageViewByName(v, 'YL');
        local WWC = _.getImageViewByName(v, 'WWC');
        local state = self:lGetTaksState(pBtnDraw:getTag());

        -- 未完成
        if (state == 1) then
            WWC:setEnabled(true);
            YL:setEnabled(false);
            pBtnDraw:setEnabled(false);
            -- 领奖
        elseif (state == 2) then
            WWC:setEnabled(false);
            YL:setEnabled(false);
            pBtnDraw:setEnabled(true);
            -- 已领
        else
            WWC:setEnabled(false);
            YL:setEnabled(true);
            pBtnDraw:setEnabled(false);
        end
    end
end

-- 刷新ui
function LLayerChritmasActivity:lRefUI()
    self:lRefCz();
    self:lRefItem();
end

function LLayerChritmasActivity:lOnNetRecv(buf)
    if buf.iMainType == CMD_MAIN_TASK then
        if buf.iSubType == TASK_GetActivityListOk then
            CC_SAFE_RELEASE(clscast(g_lglobal.tChritmasTaskData, 'CCObject'));
            g_lglobal.tChritmasTaskData = buf;
            clscast(g_lglobal.tChritmasTaskData, 'CCObject'):retain();
            self:lLoadUI();
        end
    elseif (buf.iMainType == MAIN_TRATE) then
        if (buf.iSubType == TRATE_BuyPretendOk) then
            -- 添加一个外装数据
            g_lglobal:addDress(buf.iShopItemId, buf.iLevel, buf.iPretendId, buf.leftTime, buf.toolsItemNum, 0, buf.iStar, buf.iQuailty);
        end
    else
        g_lglobal:lOnReceiveInviteCallback(buf);
    end
end

function LLayerChritmasActivity:lOnExit()
    g_lglobal:removeGetPetNetEvent();
    self:removeNetEventListener(CMD_MAIN_TASK, TASK_GetActivityListOk);
    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);
    self:removeNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetRoulettHeroChipOk);

    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
        self.iUpdateSchedule = 0;
    end

    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
end

-- 获取宝箱数据
function LLayerChritmasActivity:lGetBoxData(boxId)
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
    return tShopId, tCount;
end

-- 时间
function LLayerChritmasActivity:lTime()

    do return; end
    local Atime = g_lglobal.tChritmasTaskData.tActivityTime[self.iGroup];

    local time = 0;
    if (Atime == nil) then
        time = g_lglobal.iSysTime;
    else
        tTiem = string.split(Atime, ',');
        time = tTiem[2];
    end

    local lastTime = time - g_lglobal.iSysTime;
    self.leftTime = lastTime + 1;

    local that = self;
    local run = function()
        that:lRefTime();
    end
    that:lRefTime();
    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(run, 1, false);

end

-- 刷新时间
function LLayerChritmasActivity:lRefTime()
    self.leftTime = self.leftTime - 1;
    if (self.leftTime < 0) then self.leftTime = 0; end
    local at = 3600 * 24;

    local day = math.floor(self.leftTime / at);
    local h = math.floor((self.leftTime -(day * at)) / 3600);

    local str = '';
    if (day > 0) then
        local str1 = string.format(g_lglobal:getClientText("E_EXCHANGE_ITEM_LIMIT_DAY"), day);
        local str2 = string.format(g_lglobal:getClientText("E_EXCHANGE_ITEM_LIMIT_HOUR"), h);
        str = str1 .. str2;
    else
        local m = math.floor((self.leftTime - h * 3600) / 60);
        local s = math.floor((self.leftTime - h * 3600) % 60);
        str = string.format("%02d:%02d:%02d", h, m, s);
    end
    self.pTime:setText(str);

    if (self.leftTime < 3600) then
        self.pTime:setColor(ccc3(255, 0, 15));
    end

    if (self.leftTime == 0) then
        if self.iUpdateSchedule > 0 then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
            self.iUpdateSchedule = 0;
        end
    end
end

function LLayerChritmasActivity:lAddEvent()
    local that = self;
    local callback = function()
        that:lRefUI();
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_REFSDCZ, callback));
end


LSceneList[g_lglobal.tSceneId.SCENEID_LUA_CHRISTMAS_RECH] = LLayerChritmasActivity;
-- endregion
