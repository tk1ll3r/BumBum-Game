-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/10
-- 此文件由[BabeLua]插件自动生成
LSceneTest = class("LSceneTest", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_TEST), "CCNode"):getChildByTag(g_lglobal.SCENEID_TEST), "DNDScene");
end );

local m = LSceneTest

m.pUILayer = nil;
m.pLayout = nil;
m.pPanel = nil;
-- 物品数量
m.pGoodsNum = nil;
-- 等级
m.pNum = nil; 


function LSceneTest:lInit()
    ------------- 回调 -----------------
    -- 加物品
    local onBtnAdd = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self.pPanel:setScale(0);
            self:lLoadingAddGoodsUI();
        end
    end
    -- 关闭
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil)
        end
    end
    -- 重新的旅途 onBtnClear
    local onBtnClear = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self:lClear(false);
        end
    end
    -- 重新的旅途跳过版 onBtnClear
    local onBtnClear2 = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self:lClear(true);
        end
    end

    -- 升级 onBtnClear  onAddExp
    local onUpdate = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            -- self:lClear();
            self:lUpdate();
        end
    end

    -- 加经验
    local onAddExp = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            -- self:lClear();
            self:lAddExp();
        end
    end

    -- 关卡进度
    local onProgress = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            -- self:lClear();
            self:lProgress();
        end
    end

    -- 显示帧数
    local onShowFPS = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            -- self:lClear();
            self:lShowFPS();
        end
    end

    -- 打开碰撞
    local onBtnPZ = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self:lShowPZ();
        end
    end

    -- 截地图
    local onBtnHideHud = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self:lHideHudLayer();
        end
    end

    --    -- 无限体力
    local onBtnTL = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self:lAddTL();
        end
    end

    --  重载lua
    local onBtnLua = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self:lRestLuaBtn();
        end
    end

    -- 一键杀怪
    local onBtnKillGuais = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self:lOneKeyKillGuais();
        end
    end

    -- 性能测试
    local onBtnXnCs = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self.pPanel:setScale(0);
            self:lLoadingXnCsUI();
        end
    end


    -------------加载页面---------------
    self.pUILayer = TouchGroup:create();
    ----+1-----
    self.pUILayer:retain();

    self.pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/ZUI_xinhao_1.json");
    if (self.pLayout ~= nil) then
        ----+1-----
        self.pLayout:retain();
        self.pUILayer:addWidget(self.pLayout);
    end
    self.pPanel = self.pUILayer:getWidgetByName('Panel_14');
    ----+1-----
    self.pPanel:retain();
    -- zengjiao
    local pBtnAdd = self.pUILayer:getWidgetByName('btnXinzhanghao_0');
    if (pBtnAdd ~= nil) then
        pBtnAdd:setTouchEnabled(true);
        pBtnAdd:addTouchEventListener(onBtnAdd);
    end
    -- 关闭
    local pBtnClose = self.pUILayer:getWidgetByName('btnClose');
    if (pBtnClose ~= nil) then
        pBtnClose:setTouchEnabled(true);
        pBtnClose:addTouchEventListener(onBtnClose);
    end

    -- 重新旅途
    local pBtnClear = self.pUILayer:getWidgetByName('btnXinzhanghao_0_0');
    if (pBtnClear ~= nil) then
        pBtnClear:setTouchEnabled(true);
        pBtnClear:addTouchEventListener(onBtnClear);
    end

    -- 升级
    local pBtnUpdate = self.pUILayer:getWidgetByName('btnXinzhanghao_0_1');
    if (pBtnUpdate ~= nil) then
        pBtnUpdate:setTouchEnabled(true);
        pBtnUpdate:addTouchEventListener(onUpdate);
    end

    -- 加经验
    local pBtnAddExp = self.pUILayer:getWidgetByName('btnXinzhanghao_0_2');
    if (pBtnAddExp ~= nil) then
        pBtnAddExp:setTouchEnabled(true);
        pBtnAddExp:addTouchEventListener(onAddExp);
    end
    --  关卡进度
    local pProgress = self.pUILayer:getWidgetByName('btnXinzhanghao_0_2_0');
    if (pProgress ~= nil) then
        pProgress:setTouchEnabled(true);
        pProgress:addTouchEventListener(onProgress);
    end

    --  显示帧数
    local pProgress = self.pUILayer:getWidgetByName('btnXinzhanghao_0_2_1');
    if (pProgress ~= nil) then
        pProgress:setTouchEnabled(true);
        pProgress:addTouchEventListener(onShowFPS);
    end

    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    -- 重新旅途跳过版
    local pBtnClear = self.pUILayer:getWidgetByName('btnXinzhanghao_0_0_0');
    if (pBtnClear ~= nil) then
        pBtnClear:setTouchEnabled(true);
        pBtnClear:addTouchEventListener(onBtnClear2);
    end

    -- 打开碰撞区域
    local pBtnPZ = self.pUILayer:getWidgetByName('pz');
    if (pBtnPZ ~= nil) then
        pBtnPZ:setTouchEnabled(true);
        pBtnPZ:addTouchEventListener(onBtnPZ);
    end

    -- 截地图
    local pBtnHideHud = self.pUILayer:getWidgetByName('btnHideHud');
    if (pBtnHideHud ~= nil) then
        pBtnHideHud:setTouchEnabled(true);
        pBtnHideHud:addTouchEventListener(onBtnHideHud);
    end

    -- 无限体力
    local pBtnTL = self.pUILayer:getWidgetByName('btnHideHud_0');
    if (pBtnTL ~= nil) then
        pBtnTL:setTouchEnabled(true);
        pBtnTL:addTouchEventListener(onBtnTL);
    end

    -- 无限体力
    local pBtnLua = self.pUILayer:getWidgetByName('btnHideHud_0_0');
    if (pBtnLua ~= nil) then
        pBtnLua:setTouchEnabled(true);
        pBtnLua:addTouchEventListener(onBtnLua);
    end

    -- 一键杀怪
    local pBtnHideHud = self.pUILayer:getWidgetByName('btnKillGuai');
    if (pBtnHideHud ~= nil) then
        pBtnHideHud:setTouchEnabled(true);
        pBtnHideHud:addTouchEventListener(onBtnKillGuais);
    end

    -- 一性能测试
    local pBtnXnCs = self.pUILayer:getWidgetByName('btnHideHud_1');
    if (pBtnXnCs ~= nil) then
        pBtnXnCs:setTouchEnabled(true);
        pBtnXnCs:addTouchEventListener(onBtnXnCs);
    end

end


-- m.testId = 0;
-- m.testTimes = 0;
-- m.testInterval = 0;


-- 静态方法                                                                          
function LSceneTest.lOnTimeCheck()
    if (g_lglobal.testId > 0) and(g_lglobal.testTimes >= 0) then

        if (g_lglobal.testTimes % g_lglobal.testInterval) == 0 then
            if (g_lglobal:getNowSceneTag() == g_lglobal.SCENEID_ISLAND) then
                if (g_lglobal.pTestLayer ~= nil) then
                    clscast(g_lglobal.pTestLayer, 'CCNode'):removeFromParentAndCleanup(true);
                else
                    g_lglobal:lGotoScene(g_lglobal.testId, nil);
                end
            else
                g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil);
            end
        end
        g_lglobal.testTimes = g_lglobal.testTimes - 1;
    else
        g_lglobal.testId = 0;
        g_lglobal.testTimes = 0;
        g_lglobal.testInterval = 0;
        g_lglobal.pTestLayer = nil;
    end
end

-- 性能测试
function LSceneTest:lLoadingXnCsUI()
    -- 返回
    local onBtnBack = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeChildByTag(101, true);
            self.pPanel:setScale(1);
            -- g_lglobal:lGotoScene(g_lglobal.SCENEID_TEST, nil)
        end
    end


    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/ZUI_xinhao_2.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
    end
    clscast(self, "CCNode"):addChild(pUILayer, 1, 101);


    local onBtnStra = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local pTimes = pUILayer:getWidgetByName('cstxt');
            local pInterva = pUILayer:getWidgetByName('sjtxt');
            local times = tonumber(clscast(pTimes, 'TextField'):getStringValue());
            local interva = tonumber(clscast(pInterva, 'TextField'):getStringValue());

            g_lglobal.testTimes = times * 2 * interva;
            g_lglobal.testInterval = interva;

            -- 添加定时器监听
            if (LTimeCheckList[g_lglobal.SCENEID_TEST] == nil) then
                LTimeCheckList[g_lglobal.SCENEID_TEST] = LSceneTest.lOnTimeCheck;
            end

        end
    end

    local btnStar = pUILayer:getWidgetByName('star');
    if (btnStar ~= nil) then
        btnStar:addTouchEventListener(onBtnStra);
        btnStar:setTouchEnabled(true);
    end

    local btnClose = pUILayer:getWidgetByName('btnClose');
    if (btnClose ~= nil) then
        btnClose:addTouchEventListener(onBtnBack);
        btnClose:setTouchEnabled(true);
    end

    local txtNmae = pUILayer:getWidgetByName('name');

    local scroll = pUILayer:getWidgetByName('itemScroll');
    scroll = clscast(scroll, 'ScrollView');

    local itemClone = pUILayer:getWidgetByName('ButtonClone');

    local size = 0;
    for k, v in pairs(g_lglobal.tSceneIdToName) do
        size = size + 1;
    end

    local heigth = size / 3 * 50;
    local n = 0;
    local curRow = 0;
    for k, v in pairs(g_lglobal.tSceneIdToName) do
        local name = v;
        local id = g_lglobal[k];

        local onItem = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then
                clscast(txtNmae, 'Label'):setText(name);
                g_lglobal.testId = id;
            end
        end

        local item = itemClone:clone();
        item = clscast(item, 'Button');
        local itemName = item:getChildByName('nameText');
        clscast(itemName, 'Label'):setText(name);
        if(id ~= nil) then
            item:setTag(id);
        else
            cclog('sss');
        end
        item:addTouchEventListener(onItem);
        if (n % 3 == 0) then
            curRow = curRow + 1;
        end
        item:setPosition(CCPoint(130 *(n % 3) + 4, heigth - 42 * curRow));
        scroll:addChild(clscast(item, 'CCNode'));
        n = n + 1;
    end

    scroll:setInnerContainerSize(CCSize(400, heigth));
    itemClone:setScale(0);



    local onBtnRe = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal.testId = 0;
            g_lglobal.testTimes = 0;
            g_lglobal.testInterval = 0;
            g_lglobal.pTestLayer = nil;
            clscast(txtNmae, 'Label'):setText("");
        end
    end

    local resetBtn = pUILayer:getWidgetByName('reset');
    if (resetBtn ~= nil) then
        resetBtn:setTouchEnabled(true);
        resetBtn:addTouchEventListener(onBtnRe);
    end

end

-----加载物品列表------------
function LSceneTest:lLoadingAddGoodsUI()

    -- 关闭
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil)
        end
    end

    -- 返回
    local onBtnBack = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeChildByTag(101, true);
            self.pPanel:setScale(1);
            -- g_lglobal:lGotoScene(g_lglobal.SCENEID_TEST, nil)
        end
    end

    -- 获取物品
    local onItem = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local id = clscast(pSender, 'CCNode'):getTag();
            local iNum = tonumber(clscast(self.pGoodsNum, 'TextField'):getStringValue());
            local pData = LNetTest.new();
            cclog("add*******************%d", id);
            pData.iItemId = id;
            pData.iItemNum = iNum;
            lSend(pData, self, false);
            DNDUiHelper:showMessage("ok");
        end
    end

    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/ZUI_xinhao_4.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
    end
    local pBtnClose = pUILayer:getWidgetByName('btnXinzhanghao_0');
    if (pBtnClose ~= nil) then
        pBtnClose:setTouchEnabled(true);
        pBtnClose:addTouchEventListener(onBtnClose);
    end

    local pItemList = pUILayer:getWidgetByName('ListView_1');
    pItemList:setTouchEnabled(true)
    pItemList:setEnabled(true);
    local pItem = pUILayer:getWidgetByName('item');
    local pPaneList = pUILayer:getWidgetByName('Panel_item');
    clscast(self, "CCNode"):addChild(pUILayer, 1, 101);
    -- clscast(self, "CCNode"):removeChild(pUILayer,true);
    local i = 0;
    local goods = nil
    local iWidth = 0;
    local pPaneSon = nil;

    local tGoods = { };
    local goodsNum = g_lglobal:getOriginalNum();
    for i = 0, goodsNum do
        goods = g_lglobal:getOriginalGoodsIndex(i);
        if goods ~= nil then
            table.insert(tGoods, goods);
        else
            break;
        end
    end

    local comps = function(a, b)
        return a.sort_index < b.sort_index;
    end

    table.sort(tGoods, comps);

    local len = table.getn(tGoods);
    --  -- while goods ~= nil do
    for i = 1, len do
        goods = tGoods[i];
        if goods ~= nil then
            if ((i - 1) % 6 == 0) then
                if (pPaneSon ~= nil) then clscast(pItemList, 'ListView'):pushBackCustomItem(pPaneSon); end;
                pPaneSon = pPaneList:clone();
                iWidth = 80;
            end
            local item = pItem:clone();
            local goodsIcon = DNDGoods:create(goods.id, false);
            clscast(item, 'CCNode'):addNode(clscast(goodsIcon, 'CCNode'));
            local itemText = item:getChildByName("goodsName");
            if (string.len(goods.name) > 15) then
                clscast(itemText, 'Label'):setScale(0.75);
            end
            clscast(itemText, 'Label'):setText(goods.name);
            clscast(item, 'CCNode'):setPosition(CCPoint(iWidth, 50));
            item:setTag(goods.id)

            local pBar = item:getChildByName('kuang');
            clscast(pBar, 'ImageView'):setVisible(false);

            iWidth = iWidth + 120;
            pPaneSon:addChild(item);
            item:setTouchEnabled(true);
            item:addTouchEventListener(onItem);
        else
            break;
        end
    end
    if (pPaneSon ~= nil) then
        clscast(pItemList, 'ListView'):pushBackCustomItem(pPaneSon);
    end;
    pItem:setVisible(false);

    -- 数量标签
    CC_SAFE_RELEASE(self.pGoodsNum);
    self.pGoodsNum = pUILayer:getWidgetByName('cin');
    if (self.pGoodsNum ~= nil) then
        --------------+1--------------
        self.pGoodsNum:retain();
    end
    -- 返回按钮
    local pBtnBack = pUILayer:getWidgetByName('btnClose');
    if (pBtnBack ~= nil) then
        pBtnBack:setTouchEnabled(true);
        pBtnBack:addTouchEventListener(onBtnBack);
    end
end

--- 清除账号
function LSceneTest:lClear(isJum)

    --- 回调

    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeChildByTag(102, true);
        end
    end

    local onBtnOK = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("清除账号");
            local pData = LNetClear.new();
            lSend(pData, self, true);
            local pDNDAccount = g_lglobal:getAccount();
            pDNDAccount:deleteBageAllData();
            g_lglobal:lGotoScene(g_lglobal.SCENEID_LOGIN, nil)
        end
    end

    -- 加载UI
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/ZUI_xinhao_3.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
    end
    -- txtMsgZi
    local pText = pUILayer:getWidgetByName('text11');
    pText:setVisible(true);

    -- 输入
    local pCin = pUILayer:getWidgetByName('cin');
    pCin:setScale(0);

    -- close
    local pClose = pUILayer:getWidgetByName('btnXinzhanghao_0_4');
    if (pClose ~= nil) then
        pClose:setTouchEnabled(true);
        pClose:addTouchEventListener(onBtnClose);
    end
    -- btnQue
    local pBtnOK = pUILayer:getWidgetByName('btnXinzhanghao_0_3');
    if (pBtnOK ~= nil) then
        pBtnOK:setTouchEnabled(true);
        pBtnOK:addTouchEventListener(onBtnOK);
    end
    clscast(self, "CCNode"):addChild(pUILayer, 1, 102);
end


--- 显示帧数
function LSceneTest:lShowFPS()

    --- 回调

    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeChildByTag(110, true);
        end
    end

    local onBtnOK = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("显示帧数");
            CCDirector:sharedDirector():setDisplayStats(true);
            clscast(self, 'CCNode'):removeChildByTag(110, true);
        end
    end

    -- 加载UI
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/ZUI_xinhao_3.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
    end
    -- txtMsgZi
    local pText = pUILayer:getWidgetByName('text11');
    clscast(pText, 'Label'):setText("是否显示帧数");
    pText:setVisible(true);

    -- 输入
    local pCin = pUILayer:getWidgetByName('cin');
    pCin:setScale(0);

    -- close
    local pClose = pUILayer:getWidgetByName('btnXinzhanghao_0_4');
    if (pClose ~= nil) then
        pClose:setTouchEnabled(true);
        pClose:addTouchEventListener(onBtnClose);
    end
    -- btnQue
    local pBtnOK = pUILayer:getWidgetByName('btnXinzhanghao_0_3');
    if (pBtnOK ~= nil) then
        pBtnOK:setTouchEnabled(true);
        pBtnOK:addTouchEventListener(onBtnOK);
    end
    clscast(self, "CCNode"):addChild(pUILayer, 1, 110);
end

--- 显示碰撞区域
function LSceneTest:lShowPZ()

    --- 回调
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeChildByTag(110, true);
        end
    end

    local onBtnOK = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("显示碰撞区域");
            clscast(self, 'CCNode'):removeChildByTag(110, true);
            g_lglobal:setIsOpenHarrisModel(true);
        end
    end

    -- 加载UI
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/ZUI_xinhao_3.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
    end
    -- txtMsgZi
    local pText = pUILayer:getWidgetByName('text11');
    clscast(pText, 'Label'):setText("是否打开碰撞区域");
    pText:setVisible(true);

    -- 输入
    local pCin = pUILayer:getWidgetByName('cin');
    pCin:setScale(0);

    -- close
    local pClose = pUILayer:getWidgetByName('btnXinzhanghao_0_4');
    if (pClose ~= nil) then
        pClose:setTouchEnabled(true);
        pClose:addTouchEventListener(onBtnClose);
    end
    -- btnQue
    local pBtnOK = pUILayer:getWidgetByName('btnXinzhanghao_0_3');
    if (pBtnOK ~= nil) then
        pBtnOK:setTouchEnabled(true);
        pBtnOK:addTouchEventListener(onBtnOK);
    end
    clscast(self, "CCNode"):addChild(pUILayer, 1, 110);
end


--- 无限体力
function LSceneTest:lAddTL()

    --- 回调
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeChildByTag(110, true);
        end
    end

    local onBtnOK = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("无限体力");
            clscast(self, 'CCNode'):removeChildByTag(110, true);
            g_lglobal.iAddPveEng = 1000;
        end
    end

    -- 加载UI
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/ZUI_xinhao_3.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
    end
    -- txtMsgZi
    local pText = pUILayer:getWidgetByName('text11');
    clscast(pText, 'Label'):setText("是否从第二轮开始无限体力");
    pText:setVisible(true);

    -- 输入
    local pCin = pUILayer:getWidgetByName('cin');
    pCin:setScale(0);

    -- close
    local pClose = pUILayer:getWidgetByName('btnXinzhanghao_0_4');
    if (pClose ~= nil) then
        pClose:setTouchEnabled(true);
        pClose:addTouchEventListener(onBtnClose);
    end
    -- btnQue
    local pBtnOK = pUILayer:getWidgetByName('btnXinzhanghao_0_3');
    if (pBtnOK ~= nil) then
        pBtnOK:setTouchEnabled(true);
        pBtnOK:addTouchEventListener(onBtnOK);
    end
    clscast(self, "CCNode"):addChild(pUILayer, 1, 110);
end

--- 无限体力
function LSceneTest:lRestLuaBtn()

    --- 回调
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal.bConsoleEnabled = false;
            clscast(self, 'CCNode'):removeChildByTag(110, true);
        end
    end

    local onBtnOK = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal.bConsoleEnabled = true;
            clscast(self, 'CCNode'):removeChildByTag(110, true);
        end
    end

    -- 加载UI
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/ZUI_xinhao_3.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
    end
    -- txtMsgZi
    local pText = pUILayer:getWidgetByName('text11');
    clscast(pText, 'Label'):setText("是否打开控制台输出？");
    pText:setVisible(true);

    -- 输入
    local pCin = pUILayer:getWidgetByName('cin');
    pCin:setScale(0);

    -- close
    local pClose = pUILayer:getWidgetByName('btnXinzhanghao_0_4');
    if (pClose ~= nil) then
        pClose:setTouchEnabled(true);
        pClose:addTouchEventListener(onBtnClose);
    end
    -- btnQue
    local pBtnOK = pUILayer:getWidgetByName('btnXinzhanghao_0_3');
    if (pBtnOK ~= nil) then
        pBtnOK:setTouchEnabled(true);
        pBtnOK:addTouchEventListener(onBtnOK);
    end
    clscast(self, "CCNode"):addChild(pUILayer, 1, 110);
end
-- 截地图
function LSceneTest:lHideHudLayer(buf)
    --- 回调
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeChildByTag(110, true);
        end
    end

    local onBtnOK = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("截地图");
            clscast(self, 'CCNode'):removeChildByTag(110, true);
            g_lglobal:setIsHideHudLayer(true);
        end
    end

    -- 加载UI
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/ZUI_xinhao_3.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
    end
    -- txtMsgZi
    local pText = pUILayer:getWidgetByName('text11');
    clscast(pText, 'Label'):setText("是否打开截地图功能");
    pText:setVisible(true);

    -- 输入
    local pCin = pUILayer:getWidgetByName('cin');
    pCin:setScale(0);

    -- close
    local pClose = pUILayer:getWidgetByName('btnXinzhanghao_0_4');
    if (pClose ~= nil) then
        pClose:setTouchEnabled(true);
        pClose:addTouchEventListener(onBtnClose);
    end
    -- btnQue
    local pBtnOK = pUILayer:getWidgetByName('btnXinzhanghao_0_3');
    if (pBtnOK ~= nil) then
        pBtnOK:setTouchEnabled(true);
        pBtnOK:addTouchEventListener(onBtnOK);
    end
    clscast(self, "CCNode"):addChild(pUILayer, 1, 110);
end

-- 升级
function LSceneTest:lUpdate(buf)

    ----
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeChildByTag(103, true);
        end
    end

    local onBtnOK = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("升级%d", clscast(self.pNum, 'TextField'):getStringValue());
            local pData = LNetTest.new();
            pData.iLevel = tonumber(clscast(self.pNum, 'TextField'):getStringValue());
            lSend(pData, self, true);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_LOGIN, nil)
        end
    end
    -- 加载UI
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/ZUI_xinhao_3.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
    end
    -- txtMsgZi
    local pText = pUILayer:getWidgetByName('text11');
    pText:setScale(0);

    -- 输入
    CC_SAFE_RELEASE(self.pNum);
    self.pNum = pUILayer:getWidgetByName('cin');
    self.pNum:setVisible(true);
    self.pNum:retain();
    -- close
    local pClose = pUILayer:getWidgetByName('btnXinzhanghao_0_4');
    if (pClose ~= nil) then
        pClose:setTouchEnabled(true);
        pClose:addTouchEventListener(onBtnClose);
    end
    -- btnQue
    local pBtnOK = pUILayer:getWidgetByName('btnXinzhanghao_0_3');
    if (pBtnOK ~= nil) then
        pBtnOK:setTouchEnabled(true);
        pBtnOK:addTouchEventListener(onBtnOK);
    end


    clscast(self, "CCNode"):addChild(pUILayer, 1, 103);
end


-- 加经验
function LSceneTest:lAddExp(buf)
    ----
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeChildByTag(104, true);
        end
    end

    local onBtnOK = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("经验加%d", clscast(self.pNum, 'TextField'):getStringValue());
            local pData = LNetTest.new();
            pData.iExp = tonumber(clscast(self.pNum, 'TextField'):getStringValue());
            lSend(pData, self, false);
            DNDUiHelper:showMessage("ok");
            clscast(self, 'CCNode'):removeChildByTag(104, true);
        end
    end
    -- 加载UI
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/ZUI_xinhao_3.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
    end
    -- txtMsgZi
    local pText = pUILayer:getWidgetByName('text11');
    pText:setScale(0);

    -- 输入
    CC_SAFE_RELEASE(self.pNum);
    self.pNum = pUILayer:getWidgetByName('cin');
    self.pNum:setVisible(true);
    self.pNum:retain();
    -- close
    local pClose = pUILayer:getWidgetByName('btnXinzhanghao_0_4');
    if (pClose ~= nil) then
        pClose:setTouchEnabled(true);
        pClose:addTouchEventListener(onBtnClose);
    end
    -- btnQue
    local pBtnOK = pUILayer:getWidgetByName('btnXinzhanghao_0_3');
    if (pBtnOK ~= nil) then
        pBtnOK:setTouchEnabled(true);
        pBtnOK:addTouchEventListener(onBtnOK);
    end

    clscast(self, "CCNode"):addChild(pUILayer, 1, 104);
end

-- 关卡进度
function LSceneTest:lProgress(buf)
    ----
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeChildByTag(105, true);
        end
    end

    local onBtnOK = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("关卡进度%d", clscast(self.pNum, 'TextField'):getStringValue());
            local pData = LNetTest.new();
            pData.iProgress = tonumber(clscast(self.pNum, 'TextField'):getStringValue());
            lSend(pData, self, false);
            local pDNDAccount = g_lglobal:getAccount();
            pDNDAccount:setPveProgress(tonumber(clscast(self.pNum, 'TextField'):getStringValue()), 1);
            pDNDAccount:setPveProgress(tonumber(clscast(self.pNum, 'TextField'):getStringValue()), 2);
            DNDUiHelper:showMessage("ok");
            clscast(self, 'CCNode'):removeChildByTag(105, true);
        end
    end
    -- 加载UI
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/ZUI_xinhao_3.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
    end
    -- txtMsgZi
    local pText = pUILayer:getWidgetByName('text11');
    pText:setVisible(true);
    pText:setPositionY(pText:getPositionY() -50);
    clscast(pText, 'Label'):setText('友情提示，不需要重启就可以调整进度了');
    -- pText:setScale(0);

    -- 输入
    CC_SAFE_RELEASE(self.pNum);
    self.pNum = pUILayer:getWidgetByName('cin');
    self.pNum:setVisible(true);
    self.pNum:retain();
    -- close
    local pClose = pUILayer:getWidgetByName('btnXinzhanghao_0_4');
    if (pClose ~= nil) then
        pClose:setTouchEnabled(true);
        pClose:addTouchEventListener(onBtnClose);
    end
    -- btnQue
    local pBtnOK = pUILayer:getWidgetByName('btnXinzhanghao_0_3');
    if (pBtnOK ~= nil) then
        pBtnOK:setTouchEnabled(true);
        pBtnOK:addTouchEventListener(onBtnOK);
    end

    clscast(self, "CCNode"):addChild(pUILayer, 1, 105);
end

-- 一键杀怪
function LSceneTest:lOneKeyKillGuais(buf)
    --- 回调
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeChildByTag(110, true);
        end
    end

    local onBtnOK = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("一键杀怪");
            clscast(self, 'CCNode'):removeChildByTag(110, true);
            g_lglobal:setIsOneKeyKillGuais(true);
        end
    end

    -- 加载UI
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/ZUI_xinhao_3.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
    end
    -- txtMsgZi
    local pText = pUILayer:getWidgetByName('text11');
    clscast(pText, 'Label'):setText("是否一键杀怪");
    pText:setVisible(true);

    -- 输入
    local pCin = pUILayer:getWidgetByName('cin');
    pCin:setScale(0);

    -- close
    local pClose = pUILayer:getWidgetByName('btnXinzhanghao_0_4');
    if (pClose ~= nil) then
        pClose:setTouchEnabled(true);
        pClose:addTouchEventListener(onBtnClose);
    end
    -- btnQue
    local pBtnOK = pUILayer:getWidgetByName('btnXinzhanghao_0_3');
    if (pBtnOK ~= nil) then
        pBtnOK:setTouchEnabled(true);
        pBtnOK:addTouchEventListener(onBtnOK);
    end
    clscast(self, "CCNode"):addChild(pUILayer, 1, 110);
end


function LSceneTest:lOnNetRecv(buf)

end


function LSceneTest:lOnExit()
    self.pUILayer:release();
    self.pLayout:release();
    self.pPanel:release();
    CC_SAFE_RELEASE(self.pGoodsNum);
    CC_SAFE_RELEASE(self.pNum);
end 

function LSceneTest:lOnEnter()

end

LSceneList[g_lglobal.SCENEID_TEST] = LSceneTest;
-- endregion
