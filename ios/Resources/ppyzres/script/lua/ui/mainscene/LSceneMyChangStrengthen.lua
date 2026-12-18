-- endregion
-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/8
-- 此文件由[BabeLua]插件自动生成
LSceneMyChangStrengthen = class("LSceneMyChangStrengthen", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_MYGOTOSTRENGTHEN), "CCNode"):getChildByTag(g_lglobal.SCENEID_MYGOTOSTRENGTHEN), "DNDScene");
end );

local m = LSceneMyChangStrengthen;
-- 选项中后 的按钮
m.pIWantToStrong = nil;
m.pIWantToDiamond = nil;
m.pIWantToMaterials = nil;
m.pIWantToEquipment = nil;
m.pIWantToGold = nil;
--
m.pListView1 = nil;
m.pListView2 = nil;
m.pListView3 = nil;
m.pListView4 = nil;
m.pListView5 = nil;
m.pUILayer = nil;
--
m.isLoad = { };
-- 箭头
m.pBtnUp = nil;
m.pBtnDown = nil;
m.percentage = { };
m.viwePer = { };
m.isShow = { };

m.selectItem = 0;

function LSceneMyChangStrengthen:lInit()

    self.pUILayer = TouchGroup:create();
    -- +1--
    self.pUILayer:retain();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/youxizhiyin_1.json");
    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end

    -- 初始化UI状态
    self.pBtnUp = self.pUILayer:getWidgetByName('btnUp');
    self.pBtnDown = self.pUILayer:getWidgetByName('btnDown');
    self.pBtnUp:setVisible(false);
    self.pBtnDown:setVisible(false);
    local strName = "";
    for i = 1, 5 do
        strName = string.format("ListView0%d", i);
        self.pUILayer:getWidgetByName(strName):setVisible(false);
    end

    ---------------------------------------- 导入UI ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    return true;
end


function LSceneMyChangStrengthen:lOnEnter()
    self.viwe = { 0, 0, 0, 0, 0 };
    self.percentage = { 0, 0, 0, 0, 0 };
    self.isShow = { false, false, false, false, false };
    local loading = function()
        self:lLoadUI();
    end
    local pDelayTime = CCDelayTime:create(0.2);
    local pCallFunc = CCCallFunc:create(loading);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end

function LSceneMyChangStrengthen:lLoadUI()

    -- -
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgWyb01.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgWyb02.plist");
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/btn/imgBtnTY1.plist");
    ------------------回调事件--------------------------
    -- 选项回调
    local onIWantToBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local count = 0;
            cclog("Tag=%d", pSender:getTag());
            local tag = pSender:getTag();
            if (tag % 2 ~= 0) then
                self.pListView1:setScale(0);
                self.pListView2:setScale(0);
                self.pListView3:setScale(0);
                self.pListView4:setScale(0);
                self.pListView5:setScale(0);
            end
            if (tag == 1) then
                cclog("我要变强");
                self.selectItem = tag;
                self.pIWantToStrong:setScale(1);
                self.pIWantToDiamond:setScale(0);
                self.pIWantToMaterials:setScale(0)
                self.pIWantToEquipment:setScale(0);
                self.pIWantToGold:setScale(0);
                self:lRefListView(1);
                self.pListView1:setScale(1);
                count = clscast(self.pListView1, "ListView"):getItems():count();
                self:lIsShowBtnDown(1, count);
            elseif (tag == 3) then
                cclog("我要钻石");
                self.selectItem = tag;
                self.pIWantToStrong:setScale(0);
                self.pIWantToDiamond:setScale(1);
                self.pIWantToMaterials:setScale(0)
                self.pIWantToEquipment:setScale(0);
                self.pIWantToGold:setScale(0);
                self:lRefListView(2);
                self.pListView2:setScale(1);
                count = clscast(self.pListView2, "ListView"):getItems():count();
                self:lIsShowBtnDown(2, count);
            elseif (tag == 5) then
                self.selectItem = tag;
                self.pIWantToStrong:setScale(0);
                self.pIWantToDiamond:setScale(0);
                self.pIWantToMaterials:setScale(1)
                self.pIWantToEquipment:setScale(0);
                self.pIWantToGold:setScale(0);
                self:lRefListView(3);
                self.pListView3:setScale(1);
                count = clscast(self.pListView3, "ListView"):getItems():count();
                self:lIsShowBtnDown(3, count);
                cclog("我要材料");
            elseif (tag == 7) then
                self.selectItem = tag;
                self.pIWantToStrong:setScale(0);
                self.pIWantToDiamond:setScale(0);
                self.pIWantToMaterials:setScale(0)
                self.pIWantToEquipment:setScale(1);
                self.pIWantToGold:setScale(0);
                self:lRefListView(4);
                self.pListView4:setScale(1);
                count = clscast(self.pListView4, "ListView"):getItems():count();
                self:lIsShowBtnDown(4, count);
                cclog("我要装备");
            elseif (tag == 9) then
                self.selectItem = tag;
                self.pIWantToStrong:setScale(0);
                self.pIWantToDiamond:setScale(0);
                self.pIWantToMaterials:setScale(0)
                self.pIWantToEquipment:setScale(0);
                self.pIWantToGold:setScale(1);
                self:lRefListView(5);
                self.pListView5:setScale(1);
                count = clscast(self.pListView5, "ListView"):getItems():count();
                self:lIsShowBtnDown(5, count);
                cclog("我要金币");
            end
        end
    end

    -- 关闭回调
    local onCloseBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if g_lglobal.isMyBQgotoISLan == true then
                g_lglobal.isMyBQgotoISLan = false;
                g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil)
            else
                g_lglobal:lGotoScene(g_lglobal.SCENEID_PLAYERINFO, nil)
            end
        end
    end
    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    local tag = 1
    -- 我要变强
    for i = 1, 2 do
        local strName = string.format("btnWyzbq%d", i);
        local pIWantToStrong = self.pUILayer:getWidgetByName(strName);
        pIWantToStrong:setTag(tag);
        pIWantToStrong:setVisible(true);
        pIWantToStrong:addTouchEventListener(onIWantToBtn);
        tag = tag + 1;
        if (i == 2) then
            self.pIWantToStrong = pIWantToStrong;
            -- +1--
            -- self.pIWantToStrong:retain();
        end
    end

    -- 我要钻石
    for i = 1, 2 do
        local strName = string.format('btnWyzzs%d', i);
        local pIWantToDiamond = self.pUILayer:getWidgetByName(strName);
        pIWantToDiamond:setTag(tag);
        pIWantToDiamond:setVisible(true);
        pIWantToDiamond:addTouchEventListener(onIWantToBtn);
        tag = tag + 1;
        if (i == 2) then
            pIWantToDiamond:setScale(0);
            self.pIWantToDiamond = pIWantToDiamond;
            -- +1--
            -- self.pIWantToDiamond:retain();
        end
    end

    -- 我要材料
    for i = 1, 2 do
        local strName = string.format('btnWyzcl%d', i);
        local pIWantToMaterials = self.pUILayer:getWidgetByName(strName);
        pIWantToMaterials:setTag(tag);
        pIWantToMaterials:setVisible(true);
        pIWantToMaterials:addTouchEventListener(onIWantToBtn);
        tag = tag + 1;
        if (i == 2) then
            pIWantToMaterials:setScale(0);
            self.pIWantToMaterials = pIWantToMaterials;
            -- +1--
            -- self.pIWantToMaterials:retain();
        end
    end

    -- 我要装备
    for i = 1, 2 do
        local strName = string.format('btnWyzzb%d', i);
        local pIWantToEquipment = self.pUILayer:getWidgetByName(strName);
        pIWantToEquipment:setTag(tag);
        pIWantToEquipment:setVisible(true);
        pIWantToEquipment:addTouchEventListener(onIWantToBtn);
        tag = tag + 1;
        if (i == 2) then
            pIWantToEquipment:setScale(0);
            self.pIWantToEquipment = pIWantToEquipment;
            -- +1--
            -- self.pIWantToEquipment:retain();
        end
    end

    -- 我要金币
    for i = 1, 2 do
        local strName = string.format('btnWyzbj%d', i);
        local pIWantToGold = self.pUILayer:getWidgetByName(strName);
        pIWantToGold:setTag(tag);
        pIWantToGold:setVisible(true);
        pIWantToGold:addTouchEventListener(onIWantToBtn);
        tag = tag + 1;
        if (i == 2) then
            pIWantToGold:setScale(0);
            self.pIWantToGold = pIWantToGold;
            -- +1--
            -- self.pIWantToGold:retain();
        end
    end

    -- 返回按钮
    local pCloseBtn = self.pUILayer:getWidgetByName('btnBack');
    pCloseBtn:setName("btnBack");
    pCloseBtn:addTouchEventListener(onCloseBtn);


    -- 向上箭头
    -- self.pBtnUp:retain();
    self.pBtnUp:setVisible(true);

    -- 向下箭头
    -- self.pBtnDown:retain();
    self.pBtnDown:setVisible(true);

    self.isLoad = { false, false, false, false, false };
    -- 选项列表 pListView
    -- 滑动触发事件
    local scroListView1 = function(pSend, iType)
        if (iType == SCROLLVIEW_EVENT_BOUNCE_TOP) then self.pBtnUp:setEnabled(false); return end
        if (iType == SCROLLVIEW_EVENT_BOUNCE_BOTTOM) then self.pBtnDown:setEnabled(false); return end
        local item = self.pListView1:getInnerContainer();
        local iY = clscast(item, 'CCNode'):getPositionY();
        if (iY > 0) then return; end
        local y = iY * -1;
        if (self.viwe[1] == 0) and(y > 0) then
            self.viwe[1] = math.ceil(y);
            self.percentage[1] = 0;
        else
            if (self.viwe[1] ~= 0) then
                local temp = math.ceil(y);
                local per =(self.viwe[1] - temp) / self.viwe[1] * 100;
                if (per < 0) then per = 0; end
                if (per > 100) then per = 100; end
                self.percentage[1] = per;
                self:lIsShowBtn(per, 1);
            end
        end
    end

    local scroListView2 = function(pSend, iType)
        if (iType == SCROLLVIEW_EVENT_BOUNCE_TOP) then self.pBtnUp:setEnabled(false); return end
        if (iType == SCROLLVIEW_EVENT_BOUNCE_BOTTOM) then self.pBtnDown:setEnabled(false); return end
        local item = self.pListView2:getInnerContainer();
        local iY = clscast(item, 'CCNode'):getPositionY();
        if (iY > 0) then return; end
        local y = iY * -1;
        if (self.viwe[2] == 0) and(y > 0) then
            self.viwe[2] = math.ceil(y);
            self.percentage[2] = 0;
        else
            if (self.viwe[2] ~= 0) then
                local temp = math.ceil(y);
                local per =(self.viwe[2] - temp) / self.viwe[2] * 100;
                if (per < 0) then per = 0; end
                if (per > 100) then per = 100; end
                self.percentage[2] = per;
                self:lIsShowBtn(per, 2);
            end
        end
    end

    local scroListView3 = function(pSend, iType)
        if (iType == SCROLLVIEW_EVENT_BOUNCE_TOP) then self.pBtnUp:setEnabled(false); return end
        if (iType == SCROLLVIEW_EVENT_BOUNCE_BOTTOM) then self.pBtnDown:setEnabled(false); return end
        local item = self.pListView3:getInnerContainer();
        local iY = clscast(item, 'CCNode'):getPositionY();
        if (iY > 0) then return; end
        local y = iY * -1;
        if (self.viwe[3] == 0) and(y > 0) then
            self.viwe[3] = math.ceil(y);
            self.percentage[3] = 0;
        else
            if (self.viwe[3] ~= 0) then
                local temp = math.ceil(y);
                local per =(self.viwe[3] - temp) / self.viwe[3] * 100;
                if (per < 0) then per = 0; end
                if (per > 100) then per = 100; end
                self.percentage[3] = per;
                self:lIsShowBtn(per, 3);
            end
        end
    end


    local scroListView4 = function(pSend, iType)
        if (iType == SCROLLVIEW_EVENT_BOUNCE_TOP) then self.pBtnUp:setEnabled(false); return end
        if (iType == SCROLLVIEW_EVENT_BOUNCE_BOTTOM) then self.pBtnDown:setEnabled(false); return end
        local item = self.pListView4:getInnerContainer();
        local iY = clscast(item, 'CCNode'):getPositionY();
        if (iY > 0) then return; end
        local y = iY * -1;
        if (self.viwe[4] == 0) and(y > 0) then
            self.viwe[4] = math.ceil(y);
            self.percentage[4] = 0;
        else
            if (self.viwe[4] ~= 0) then
                local temp = math.ceil(y);
                local per =(self.viwe[4] - temp) / self.viwe[4] * 100;
                if (per < 0) then per = 0; end
                if (per > 100) then per = 100; end
                self.percentage[4] = per;
                self:lIsShowBtn(per, 4);
            end
        end
    end


    local scroListView5 = function(pSend, iType)
        if (iType == SCROLLVIEW_EVENT_BOUNCE_TOP) then self.pBtnUp:setEnabled(false); return end
        if (iType == SCROLLVIEW_EVENT_BOUNCE_BOTTOM) then self.pBtnDown:setEnabled(false); return end
        local item = self.pListView5:getInnerContainer();
        local iY = clscast(item, 'CCNode'):getPositionY();
        if (iY > 0) then return; end
        local y = iY * -1;
        if (self.viwe[5] == 0) and(y > 0) then
            self.viwe[5] = math.ceil(y);
            self.percentage[5] = 0;
        else
            if (self.viwe[5] ~= 0) then
                local temp = math.ceil(y);
                local per =(self.viwe[5] - temp) / self.viwe[5] * 100;
                if (per < 0) then per = 0; end
                if (per > 100) then per = 100; end
                self.percentage[5] = per;
                self:lIsShowBtn(per, 5);
            end
        end
    end

    --

    self.pListView1 = self.pUILayer:getWidgetByName('ListView01');
    if (self.pListView1 ~= nil) then
        -- +1---
        -- self.pListView1:retain();
        self.pListView1:setTouchEnabled(true);
        clscast(self.pListView1, "ListView"):addEventListenerScrollView(scroListView1);
    end
    self.pListView2 = self.pUILayer:getWidgetByName('ListView02');
    if (self.pListView2 ~= nil) then
        -- +1---
        -- self.pListView2:retain();
        self.pListView2:setTouchEnabled(true);
        self.pListView2:setScale(0);
        clscast(self.pListView2, "ListView"):addEventListenerScrollView(scroListView2);
    end
    self.pListView3 = self.pUILayer:getWidgetByName('ListView03');
    if (self.pListView3 ~= nil) then
        -- +1---
        -- self.pListView3:retain();
        self.pListView3:setTouchEnabled(true);
        self.pListView3:setScale(0);
        clscast(self.pListView3, "ListView"):addEventListenerScrollView(scroListView3);
    end
    self.pListView4 = self.pUILayer:getWidgetByName('ListView04');
    if (self.pListView4 ~= nil) then
        -- +1---
        -- self.pListView4:retain();
        self.pListView4:setTouchEnabled(true);
        self.pListView4:setScale(0);
        clscast(self.pListView4, "ListView"):addEventListenerScrollView(scroListView4);
    end
    self.pListView5 = self.pUILayer:getWidgetByName('ListView05');
    if (self.pListView5 ~= nil) then
        -- +1---
        --  self.pListView5:retain();
        self.pListView5:setTouchEnabled(true);
        self.pListView5:setScale(0);
        clscast(self.pListView5, "ListView"):addEventListenerScrollView(scroListView5);
    end
    local pImag = ImageView:create();
    local params = g_lglobal:getGotoSceneParams();
    if (params.paramA ~= 0) then
        pImag:setTag(params.paramA);
    else
        pImag:setTag(1);
    end
    onIWantToBtn(pImag, TOUCH_EVENT_ENDED)
    -- self:lRefListView(1);
end


function LSceneMyChangStrengthen:lIsShowBtn(per, iType)

    if (self.isShow[iType] == false) then return; end
    if (per <= 100) then
        self.pBtnUp:setEnabled(true);
    end
    if (per >= 0) then
        self.pBtnDown:setEnabled(true);
    end

    if (per >= 90) then
        self.pBtnDown:setEnabled(false);
    end
    if (per <= 10) then
        self.pBtnUp:setEnabled(false);
    end

end

function LSceneMyChangStrengthen:lIsShowBtnDown(iSelectType, count)
    local n = count - 6;
    local percen = math.ceil((count - n) / count * 100);
    local i = iSelectType;
    local pTemp = nil;
    if (i == 1) then
        pTemp = self.pListView1;
    elseif (i == 2) then
        pTemp = self.pListView2;
    elseif (i == 3) then
        pTemp = self.pListView3;
    elseif (i == 4) then
        pTemp = self.pListView4;
    elseif (i == 5) then
        pTemp = self.pListView5;
    end
    local onDown = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end
        if (self.percentage[i] < 100) then
            if (self.percentage[i] < 0) then self.percentage[i] = 0; end
            self.percentage[i] = self.percentage[i] + percen;
        end
        if (self.percentage[i] > 99) then
            self.percentage[i] = 100;
        end

        local per = self.percentage[i];
        clscast(pTemp, 'ListView'):scrollToPercentVertical(per, 0.5, true);
    end

    local onUp = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end
        if (self.percentage[i] > 0) then
            if (self.percentage[i] > 100) then self.percentage[i] = 100; end
            self.percentage[i] = self.percentage[i] - percen;
        end
        if (self.percentage[i] < 1) then
            self.percentage[i] = 0;
        end
        local per = self.percentage[i];
        clscast(pTemp, 'ListView'):scrollToPercentVertical(per, 0.5, true);
    end

    self.pBtnDown:addTouchEventListener(onDown);
    self.pBtnUp:addTouchEventListener(onUp);

    if (self.isShow[iSelectType] == false) then
        if (count > 5) then
            self.isShow[iSelectType] = true;
            self.pBtnUp:setEnabled(false);
            self.pBtnDown:setEnabled(true);
        else
            self.pBtnUp:setEnabled(false);
            self.pBtnDown:setEnabled(false);
        end
    else
        self:lIsShowBtn(self.percentage[iSelectType], iSelectType);
    end
end

function LSceneMyChangStrengthen:lRefListView(iType)

    if (self.isLoad[iType] == true) then return; end
    local pListView = nil;
    if (iType == 1) then
        pListView = self.pListView1
    elseif (iType == 2) then
        pListView = self.pListView2
    elseif (iType == 3) then
        pListView = self.pListView3
    elseif (iType == 4) then
        pListView = self.pListView4
    elseif (iType == 5) then
        pListView = self.pListView5
    end



    local pListItem = pListView:getChildByName('img9changlan');
    local pItem = nil;
    clscast(pListView, 'ListView'):setVisible(true);
    local onGoToBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local temp = iType;
            cclog("%d goto_id=%d", temp, pSender:getTag());

            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setBackSceneId(g_lglobal.SCENEID_MYGOTOSTRENGTHEN);
            pGotoParams:setBackParamA(self.selectItem);

            if (pSender:getTag() == g_lglobal.SCENEID_GUILDGODDESS) or(pSender:getTag() == g_lglobal.SCENEID_GUILD_PVP) or(pSender:getTag() == g_lglobal.SCENEID_GUILD_ROULETTE) then
                pGotoParams:setTaskId(-1);
                pGotoParams:setParamA(g_lglobal.SCENEID_GUILDGODDESS);
                pGotoParams:setParamC(-1);
            end

            if (pSender:getTag() == g_lglobal.SCENEID_PLAYERINFO) or(pSender:getTag() == g_lglobal.SCENEID_PLAYERINFO_MEDAL) or(pSender:getTag() == g_lglobal.SCENEID_PLAYERINFO_WING) then
                g_lglobal.isMyBQgotoISLan = false;
                g_lglobal:lGotoScene(pSender:getTag(), nil)
            else
                g_lglobal:lGotoScene(pSender:getTag(), pGotoParams)
            end
        end
    end

    -- 玩家等级
    local pDNDAccount = g_lglobal:getAccount();
    local iPlayerLev = pDNDAccount:getPlayer():getPlayerCurLevel();
    -- 更新列表
    local iItemNum = 0;
    for i = 1, table.getn(g_lglobal.tViewBS) do
        if (g_lglobal.tViewBS[i].type == iType) then
            if (iPlayerLev >= g_lglobal.tViewBS[i].start_level) and(iPlayerLev <= g_lglobal.tViewBS[i].end_level) then
                if (iItemNum == 0) then
                    pItem = pListItem;
                else
                    pItem = pListItem:clone();
                    -- 添加 item
                    clscast(pListView, 'ListView'):pushBackCustomItem(pItem);
                end
                -- 头像
                local key = g_lglobal.tViewBS[i].content_icon .. ".png";
                local pHIcon = pItem:getChildByName('imgTYround1'):getChildByName('imgChibang');
                clscast(pHIcon, 'ImageView'):loadTexture(key, UI_TEX_TYPE_PLIST);

                -- 名字
                key = g_lglobal.tViewBS[i].title_icon;
                local pNameIcon = pItem:getChildByName('imgCb');
                clscast(pNameIcon, 'LabelBMFont'):setText(key);

                -- 内容
                local pConten = pItem:getChildByName('txtZi');
                clscast(pConten, 'Label'):setText(g_lglobal.tViewBS[i].content);

                -- 按钮
                local pBtn = pItem:getChildByName('btnTy');
                pBtn:setTag(g_lglobal.tViewBS[i].goto_scene);
                pBtn:addTouchEventListener(onGoToBtn);
                iItemNum = iItemNum + 1;
            end
        end
    end
    self.isLoad[iType] = true;
    if (iItemNum == 0) then
        clscast(pListView, 'ListView'):removeAllItems();
    end
    clscast(pListView, 'ListView'):refreshView();
end

function LSceneMyChangStrengthen:lRefListViewEqui(iType)

    if (self.isLoad[iType] == true) then return; end
    local pListView = self.pListView4

    local pListItem = pListView:getChildByName('img9changlan');
    local pItem = nil;
    clscast(pListView, 'ListView'):setVisible(true);

    local tDefaultEquiId = { 0, 0, 0, 0, 0, 0 }
    local pDNDAccount = g_lglobal:getAccount();

    for i = 1, table.getn(g_lglobal.tViewBS) do
        if (g_lglobal.tViewBS[i].type == iType) then
            local goods = g_lglobal:getOriginalGoodsById(g_lglobal.tViewBS[i].recommend_ids);
            if (goods.type == 6) then
                tDefaultEquiId[6] = g_lglobal.tViewBS[i];
            elseif (goods.type == 4) then
                tDefaultEquiId[4] = g_lglobal.tViewBS[i];
            elseif (goods.type == 3) then
                if (pDNDAccount:getPlayer():getJobType() == goods.role) then
                    tDefaultEquiId[3] = g_lglobal.tViewBS[i];
                end
            elseif (pDNDAccount:getPlayer():getJobType() == goods.role) then
                if (pDNDAccount:getPlayer():getPlayerSex() == goods.sex) then
                    tDefaultEquiId[goods.type] = g_lglobal.tViewBS[i];
                end
            end
        end
    end

    local that = self;
    local onGoToBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local temp = iType;
            cclog(" %d goto_id=%d", temp, pSender:getTag());

            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setParamA(pSender:getTag());
            pGotoParams:setTaskId(1);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_MERGE, pGotoParams);
        end
    end


    ------------- 更新列表
    self.isLoad[iType] = true;
    local equiId = { 0, 0, 0, 0, 0, 0 };
    -- 武器
    local iEquieId = pDNDAccount:getPlayer():getSuitWeapon();
    if (iEquieId > 0) then
        equiId[3] = iEquieId;
    else
        equiId[3] = tonumber(tDefaultEquiId[3].recommend_ids);
    end
    -- 衣服
    local iBodyId = pDNDAccount:getPlayer():getSuitBody();
    if (iBodyId > 0) then
        equiId[2] = iBodyId;
    else
        equiId[2] = tonumber(tDefaultEquiId[2].recommend_ids);
    end
    -- 头盔
    local iHeadId = pDNDAccount:getPlayer():getSuitHead();
    if (iHeadId > 0) then
        equiId[1] = iHeadId;
    else
        equiId[1] = tonumber(tDefaultEquiId[1].recommend_ids);
    end
    -- 项链
    local iNecklaceId = pDNDAccount:getPlayer():getNecklaceId();
    if (iNecklaceId > 0) then
        equiId[6] = iNecklaceId;
    else
        equiId[6] = tonumber(tDefaultEquiId[6].recommend_ids);
    end
    -- 戒指
    local iLRigId = pDNDAccount:getPlayer():getLRingId();
    local iRRingId = pDNDAccount:getPlayer():getRRingId();
    if (iLRigId > 0) then
        equiId[4] = iLRigId;
    else
        equiId[4] = tonumber(tDefaultEquiId[4].recommend_ids);
    end
    if (iRRingId > 0) then

        local goods1 = g_lglobal:getOriginalGoodsById(equiId[4]);
        local goods2 = g_lglobal:getOriginalGoodsById(iRRingId);
        if (goods1.quality > goods2.quality) then
            equiId[4] = iRRingId;
        end

    else
        equiId[4] = tonumber(tDefaultEquiId[4].recommend_ids);
    end

    -- 调换顺序 1 3 调换

    local temp1 = equiId[1];
    equiId[1] = equiId[3];
    equiId[3] = temp1;

    local temp2 = tDefaultEquiId[1];
    tDefaultEquiId[1] = tDefaultEquiId[3];
    tDefaultEquiId[3] = temp2;

    -- 过滤
    for i = 1, table.getn(equiId) do
        if (equiId[i] > 0) then
            local recoDate = g_lglobal:getRecoEquipByShopId(equiId[i]);
            if (recoDate == nil) then
                equiId[i] = 0;
            elseif (recoDate.recoEquipId <= 0) then
                equiId[i] = 0;
            end
        end
    end
    --
    local iItemNum = 0;
    for i = 1, table.getn(equiId) do
        if (equiId[i] > 0) and(tDefaultEquiId[i] ~= 0) then
            if (iItemNum == 0) then
                pItem = pListItem;
            else
                pItem = pListItem:clone();
                -- 添加 item
                clscast(pListView, 'ListView'):pushBackCustomItem(pItem);
            end
            -- 头像
            local key = tDefaultEquiId[i].content_icon .. ".png";
            local pHIcon = pItem:getChildByName('imgTYround1'):getChildByName('imgChibang');
            clscast(pHIcon, 'ImageView'):loadTexture(key, UI_TEX_TYPE_PLIST);

            -- 名字
            key = tDefaultEquiId[i].title_icon;
            local pNameIcon = pItem:getChildByName('imgCb');
            clscast(pNameIcon, 'LabelBMFont'):setText(key);

            -- 内容
            local pConten = pItem:getChildByName('txtZi');
            clscast(pConten, 'Label'):setText(tDefaultEquiId[i].content);

            -- 按钮
            local pBtn = pItem:getChildByName('btnTy');
            pBtn:setTag(equiId[i]);
            pBtn:addTouchEventListener(onGoToBtn);

            iItemNum = iItemNum + 1;
        end
    end

    if (iItemNum == 0) then
        clscast(pListView, 'ListView'):removeAllItems();
    end
    clscast(pListView, 'ListView'):refreshView();
end


function LSceneMyChangStrengthen:lOnNetRecv(buf)

end


function LSceneMyChangStrengthen:lOnExit()
    --
    --    CC_SAFE_RELEASE(self.pIWantToStrong);
    --    CC_SAFE_RELEASE(self.pIWantToDiamond);
    --    CC_SAFE_RELEASE(self.pIWantToMaterials);
    --    CC_SAFE_RELEASE(self.pIWantToEquipment);
    --    CC_SAFE_RELEASE(self.pIWantToGold);
    --    --
    CC_SAFE_RELEASE(self.pUILayer);
    --    CC_SAFE_RELEASE(self.pListView1);
    --    CC_SAFE_RELEASE(self.pListView2);
    --    CC_SAFE_RELEASE(self.pListView3);
    --    CC_SAFE_RELEASE(self.pListView4);
    --    CC_SAFE_RELEASE(self.pListView5);
    --    --
    --    CC_SAFE_RELEASE(self.pBtnUp);
    --    CC_SAFE_RELEASE(self.pBtnDown);
end 


LSceneList[g_lglobal.SCENEID_MYGOTOSTRENGTHEN] = LSceneMyChangStrengthen;
-- endregion
