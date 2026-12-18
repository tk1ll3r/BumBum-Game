-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/10
-- 此文件由[BabeLua]插件自动生成
LSelectHeroScene = class("LSelectHeroScene", function()
    return(LSelectHeroClass.new());
end
);

local m = LSelectHeroScene;

-- 私有变量切勿继承
m.sCocosJsonName = nil;

m.pPanTempLast = nil;
m.pPageView = nil;
m.isLoad = { };
m.tData = { };
m.iDataLen = 0;
m.pRightBtn = nil;
m.pLiftBtn = nil
m.PagItemNum = 8;
m.pCheckBox = { };--**相当于C++中在类里面添加一个私有成员
m.pUILayerHuishou=nil;
m.iCurTag=1;--当前选中的按钮的Tag
m.bIsLoad={true,false,false,false}--标记各个页面是否已经加载过
m.lOnBtnCloseClick=nil;
m.pLayoutBG=nil;
m.pSceneHunshi=nil;
m.pSceneSuipian=nil;
m.pYieldBtn=nil;
m.pPanel = nil;

-- 初始化ui  传json 的名字
function LSelectHeroScene:lInitData(name)
    self.sCocosJsonName = name;
    self.pUILayer = TouchGroup:create();
    local pLayoutZhuye = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/" .. name .. ".json");
    if (pLayoutZhuye ~= nil) then
        self._Layout = pLayoutZhuye;
        self.pUILayer:addWidget(pLayoutZhuye);
        pLayoutZhuye:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayoutZhuye:setPositionX(- DNDUtil:getXEdgeCut());
        pLayoutZhuye:setPositionY(- DNDUtil:getYEdgeCut());
        pLayoutZhuye:setTouchEnabled(false);--**因为UI_wai_zhuye02.json是覆盖在UI_wai_bg02.json之上的，想要复选框能被点击到，需要把前面覆盖层的交互设置为false
    end
    local lOnbtnSQClick = function(pSened, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        -- 新手引导屏蔽期它时装的点击事件
        if (self.teachGoodsId ~= nil) then
            return;
        end

        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setBackSceneId(g_lglobal.SCENEID_PRETEND);
        g_lglobal:lGotoScene(g_lglobal.SCENEID_ARTIFACT, pGotoParams);
    end
    local btnSQ = clscast(self.pUILayer:getWidgetByName('btnSQ'),'Button');
    btnSQ:addTouchEventListener(lOnbtnSQClick);

    local pUILayer = TouchGroup:create();
    self.pLayoutBG = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_wai_bg02.json");
    if (self.pLayoutBG ~= nil) then
        pUILayer:addWidget(self.pLayoutBG);
        self.pLayoutBG:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        self.pLayoutBG:setPositionX(- DNDUtil:getXEdgeCut());
        self.pLayoutBG:setPositionY(- DNDUtil:getYEdgeCut());
    end
    --添加返回按钮和事件监听
    local btnClose=clscast(pUILayer:getWidgetByName('btnBack'),'Button');
    btnClose:setTouchEnabled(true);
    btnClose:setVisible(true);
    btnClose:addTouchEventListener(self:lOnBtnCloseClick());
    --添加金钱和钻石显示
    local pMoney = pUILayer:getWidgetByName('panelPlayerMoney');
    if (pMoney ~= nil) then
        local node = DNDPlayerMoney:create();
        node:setMode(3);
        pMoney:addNode(clscast(node, 'CCNode'));
    end

    --通过UI_wai_bg02.json做一个复选框
    self.pCheckBox[1]=clscast(pUILayer:getWidgetByName('chbYingxiong'),'CheckBox');--**LUA字符串单引号和双引号皆可
    self.pCheckBox[1]:setTag(1);--**LUA中没有“->”符号，类的成员变量一律用“.”，类的成员函数一律用“:”
    self.pCheckBox[1]:addEventListenerCheckBox(self:lOnCheckBoxClick());
    self.pCheckBox[1]:setSelectedState(true);
    self.pCheckBox[1]:setZOrder(999);
    self.pCheckBox[2]=clscast(pUILayer:getWidgetByName('chbHunshi'),'CheckBox');--**注意LUA和C++的区别，“CheckBox”写为“cocos2d:ui:UICheckBox”或“cocos2d::ui::UICheckBox”都是错的
    self.pCheckBox[2]:setTag(2);
    self.pCheckBox[2]:addEventListenerCheckBox(self:lOnCheckBoxClick());
    self.pCheckBox[2]:setTouchEnabled(true);
    self.pCheckBox[3]=clscast(pUILayer:getWidgetByName('chbSuipian'),'CheckBox');
    self.pCheckBox[3]:setTag(3);
    self.pCheckBox[3]:addEventListenerCheckBox(self:lOnCheckBoxClick());
    self.pCheckBox[4]=clscast(pUILayer:getWidgetByName('chbHuishou'),'CheckBox');
    self.pCheckBox[4]:setTag(4);
    self.pCheckBox[4]:addEventListenerCheckBox(self:lOnCheckBoxClick());
    --第四个按钮逻辑还没做，先影藏掉
    self.pCheckBox[4]:setVisible(false);
    self.pCheckBox[4]:setTouchEnabled(false);

    self.pPanel = clscast(pUILayer:getWidgetByName('panel_subWrap'),'CCNode');
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(pUILayer, 1);
    self.pPanel:addNode(self.pUILayer);
    self:lInitClone();
    --self:lInitYield();--**这个函数不能放在这儿，移到lOnEnterSon()函数末尾
end

--复选框回调函数
function LSelectHeroScene:lOnCheckBoxClick()
    return function(pSend,iType)
        if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
            clscast(pSend, 'CheckBox'):setSelectedState(true);
            return;
        end

        local currentSelect=clscast(pSend,'CheckBox');
        --**选中复选框中的一个按钮后，其他的按钮状态应该设置为false
        for i = 1,4 do
            if (currentSelect:getTag()~=i) then
                self.pCheckBox[i]:setSelectedState(false);
            end
        end
        --如果选中的按钮和原来的按钮不是同一个按钮，应该把原来的页面影藏掉再显示新的页面
        local oldTag=self.iCurTag;
        self.iCurTag=currentSelect:getTag();
        if (oldTag~=self.iCurTag) then
            if (oldTag==1) then
                if (self.pUILayer~=nil) then
                    --self.pUILayer:setVisible(false);
                    --self.pUILayer:setTouchEnabled(false);--**不仅要隐藏界面，还要让界面不可触摸，不然新显示的界面不能被触摸到
                    self.pUILayer:setScale(0);
                    self.pCheckBox[1]:getChildByName("txtYX01"):setVisible(false);
                    self.pCheckBox[1]:getChildByName("txtYX02"):setVisible(true);
                end
            elseif (oldTag==2) then
                if (self.pSceneHunshi~=nil) then
                    self.pSceneHunshi:setVisible(false);
                    self.pSceneHunshi:setScale(0);
                    self.pCheckBox[2]:getChildByName("txtHS01"):setVisible(false);
                    self.pCheckBox[2]:getChildByName("txtHS02"):setVisible(true);
                end
            elseif (oldTag==3) then
                if (self.pSceneSuipian~=nil) then
                    self.pSceneSuipian:setVisible(false);
                    self.pSceneSuipian:setScale(0);
                    self.pCheckBox[3]:getChildByName("txtZB01"):setVisible(false);
                    self.pCheckBox[3]:getChildByName("txtSP01"):setVisible(false);
                    self.pCheckBox[3]:getChildByName("txtYX02"):setVisible(true);
                    self.pCheckBox[3]:getChildByName("txtSP02"):setVisible(true);
                end
            elseif (oldTag==4) then
                --回收逻辑还没写
            end
        end
        
        --根据点击按钮的Tag分别处理不同按钮的事件，如果对应的界面已经加载过了，只需要显示出来就可以了，不需要重复加载
        if (currentSelect:getTag()==1) then
            self.pCheckBox[1]:getChildByName("txtYX01"):setVisible(true);
            self.pCheckBox[1]:getChildByName("txtYX02"):setVisible(false);
            self.pUILayer:setVisible(true);
            self.pUILayer:setTouchEnabled(true);--相应的复选框按钮被点击后，应该恢复触摸事件
            self.pUILayer:setScale(1);

        elseif (currentSelect:getTag()==2) then
            self.pCheckBox[2]:getChildByName("txtHS01"):setVisible(true);
            self.pCheckBox[2]:getChildByName("txtHS02"):setVisible(false);
            if (self.bIsLoad[2]==true) then
                self.pSceneHunshi:setVisible(true);
                self.pSceneHunshi:setScale(1);
            else
                self.bIsLoad[2]=true;
                self:linitHunshi();
            end

        elseif (currentSelect:getTag()==3) then
            self.pCheckBox[3]:getChildByName("txtZB01"):setVisible(true);
            self.pCheckBox[3]:getChildByName("txtSP01"):setVisible(true);
            self.pCheckBox[3]:getChildByName("txtYX02"):setVisible(false);
            self.pCheckBox[3]:getChildByName("txtSP02"):setVisible(false);
            if (self.bIsLoad[3]==true) then
                self.pSceneSuipian:setVisible(true);
                self.pSceneSuipian:setScale(1);
            else
                self.bIsLoad[3]=true;
                self:linitSuipian();
            end

        elseif (currentSelect:getTag()==4) then
            --回收逻辑还没写
        end

    end
end
--初始化魂石界面
function LSelectHeroScene:linitHunshi()
    local node = LHeroHunShiClass.new();
    node.pUILayerHunshi = nil;
    self.pSceneHunshi = clscast(node, 'CCNode');
    clscast(self.pPanel, 'CCNode'):addNode(self.pSceneHunshi,9999);
end
--初始化装备碎片界面
function LSelectHeroScene:linitSuipian()
    local node = LHeroSuipianClass.new();
    node.pUILayerSuipian = nil;
    self.pSceneSuipian = clscast(node, 'CCNode');
    clscast(self.pPanel, 'CCNode'):addNode(self.pSceneSuipian,9999);
end
--初始化回收界面
function LSelectHeroScene:linitHuishou()

end

--返回按钮点击回调
function LSelectHeroScene:lOnBtnCloseClick()
    return function(pSened, iType)
        if (iType == TOUCH_EVENT_ENDED) then

            local newTeachStep = g_lglobal:getNewTeachStep();

            if (newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_ZIZHI)-- or newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_ADAMWAR)
                 and g_lglobal:getOptionsTeachStep() == 2 then
                --关闭结束教学
                g_lglobal:setOptionsTeachStep(0);
            end

            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil);
        end
    end
end
--主页英雄技能产出初始化
function LSelectHeroScene:lInitYield()
    --**先获得self.pUILayer里面的一个孩子节点，确保后面根据名字获得组件的时候不会和其他地方重名
    local uilayoutChild=clscast(self.pUILayer:getWidgetByName('PanelHeroSkill'), "ImageView");
    --获取技能列表容器
    local skillListView=clscast(UIHelper:seekWidgetByName(uilayoutChild, "ListView_21"), "ListView");
    skillListView:setVisible(true);
    skillListView:setTouchEnabled(true);
    --获取技能图标模板
    local skillIconMode=clscast(UIHelper:seekWidgetByName(uilayoutChild, "imgHeroSkill"), "Layout");
    skillIconMode:setTouchEnabled(false);
    skillIconMode:setVisible(false);
    skillIconMode:getChildByName("imgBDJNkuang2"):setVisible(false);
    skillIconMode:getChildByName("imgT_R"):setVisible(false);
    skillIconMode:getChildByName("Image_24"):setVisible(false);
    skillListView:removeAllChildrenWithCleanup(true);--**将列表容器中的模板移除，不然会显示出一个空位
    --“全部收取”按钮
    self.pYieldBtn=clscast(self.pUILayer:getWidgetByName('btnLingqu'),'Button');
    self.pYieldBtn:setVisible(true);
    self.pYieldBtn:setTouchEnabled(true);
    self.pYieldBtn:addTouchEventListener(self:onYieldBtnClick());

    --依次获得各个英雄信息，如果技能产出不为0，则显示出对应技能图标和产出数量
    local bHaveSkill=false;
    local iGoodsNum = g_lglobal:getOriginalNum();
    for iI = 0, iGoodsNum - 1 do    -- **C++容器的下标是从0开始的，LUA表的下标是从1开始的
        local pGoods = g_lglobal:getOriginalGoodsIndex(iI);
        if (pGoods.type == 18) then
            local i=pGoods.id;
            local dressInfo = g_lglobal:getMyDressByItemId(i);
            if (dressInfo~=nil) then
                local iSkillNum = math.floor(dressInfo.genTime/dressInfo.cycleTime);
                if (iSkillNum>0) then
                    bHaveSkill=true;
                    local skillIcon = clscast(DNDSkillIcon:create(g_lglobal:getOriginalGoodsById(dressInfo.toolsItemId).addition_skill_id, dressInfo.level, true),"CCNode");--**获取技能图标
                    clscast(skillIcon, "DNDSkillIcon"):hideSkillBorder(true);
                    local skillIconModeClone=clscast(skillIconMode:clone(), "Layout");
                    skillIconModeClone:setVisible(true);
                    local m_icon = clscast(skillIconModeClone:getChildByName('imgT_R'),"ImageView");
                    local pKuang = clscast(skillIconModeClone:getChildByName('imgBDJNkuang2'),"ImageView");
                    pKuang:setVisible(true);
                    m_icon:setOpacity(0);
                    skillIcon:setScale(0.8);
                    m_icon:setVisible(true);
                    m_icon:addNode(skillIcon);--**记住，这儿只能用addNode()，不能用addChild(),addNode()是添加组件对象
                    local m_num=clscast(UIHelper:seekWidgetByName(skillIconModeClone, "nlabSkillNumB"), "LabelAtlas");
                    m_num:setStringValue(iSkillNum);
                    pKuang:loadTexture(UI_PATH_HUD .. "imgBDJNkuang2" .. ".png");
                    skillListView:pushBackCustomItem(skillIconModeClone);
                end 
            end
        end 
    end
    --如果技能产出不为0，则让“全部获取”按钮动起来
    if (bHaveSkill==true) then
        local pAinmation = DNDAnimation:create(clscast(self.pYieldBtn, 'CCNode'));
        pAinmation:scaling();
        local pLabel = clscast(self.pUILayer:getWidgetByName('LabelNoHeroSkill'),'Label');
        pLabel:setVisible(fasle);
    else
        self.pYieldBtn:setVisible(false);
        self.pYieldBtn:setTouchEnabled(false);
        local pLabel = clscast(self.pUILayer:getWidgetByName('LabelNoHeroSkill'),'Label');
        pLabel:setVisible(true);
    end
    
end
--"全部收取"按钮点击回调
function LSelectHeroScene:onYieldBtnClick()
    return function(pSened, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then 
            return;
        end

        local iGoodsNum = g_lglobal:getOriginalNum();
        for iI = 0, iGoodsNum - 1 do    -- **C++容器的下标是从0开始的，LUA表的下标是从1开始的
            local pGoods = g_lglobal:getOriginalGoodsIndex(iI);
            if (pGoods.type == 18) then
                local i=pGoods.id;
                local dressInfo = g_lglobal:getMyDressByItemId(i);
                if (dressInfo~=nil) then
                    local iSkillNum = math.floor(dressInfo.genTime/dressInfo.cycleTime);
                    if (iSkillNum>0) then
                        --更新全局生产时间
                        g_lglobal:updateGemTime(dressInfo.itemId,iSkillNum * dressInfo.cycleTime);
                        --发送领取协议
                        local pData=LNetGetPretendGenItem.new();
                        pData.iDressUniqId=dressInfo.uniqId;
                        lSend(pData, self, false);--第二个参数可传可不传，不传时可写为nil，第三个参数为是否在屏幕上显示旋转型进度条。
                    end 
                end
            end 
        end
        --领取完过后，删除所有的列表容器中的技能图标,并使“全部获取”按钮消失
        local uilayoutChild=clscast(self.pUILayer:getWidgetByName('PanelHeroSkill'), "ImageView");
        local skillListView=clscast(UIHelper:seekWidgetByName(uilayoutChild, "ListView_21"), "ListView");
        skillListView:removeAllChildren();
        --self.pYieldBtn:stopAllActions();
        self.pYieldBtn:setVisible(false);
        self.pYieldBtn:setTouchEnabled(false);
        DNDUiHelper:addColorGray(clscast(self.pYieldBtn,"CCNode"), true); 
        --刷新红点
        self:lRefAllRedDot();
        
    end
end

function LSelectHeroScene:lOnEnterSon()
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/main/imgBtnZ2.plist");
    self.isLoad = { };
    self.tData = { };
    self.pPanTempLast = self.pUILayer:getWidgetByName('Panel_Page');
    self.pPageView = self.pUILayer:getWidgetByName('pagetView');
    local pItemTempLast = self.pUILayer:getWidgetByName('item');
    self.pPageView = clscast(self.pPageView, 'PageView');

    self.pRightBtn = self.pUILayer:getWidgetByName('btnZuojian');
    self.pLiftBtn = self.pUILayer:getWidgetByName('btnYoujian');

    -- 右转换回调
    local onRightBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local page = clscast(self.pPageView, 'PageView'):getCurPageIndex() + 1;
            if (page >= self.iDataLen) then return; end
            clscast(self.pPageView, 'PageView'):scrollToPage(page);
        end
    end
    -- 左装回调
    local onLeftBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local page = clscast(self.pPageView, 'PageView'):getCurPageIndex() -1;
            if (page < 0) then return; end
            clscast(self.pPageView, 'PageView'):scrollToPage(page);
        end
    end

    self.pRightBtn:addTouchEventListener(onRightBtn);
    self.pLiftBtn:addTouchEventListener(onLeftBtn);


    self.tData = self:lGetAllPretendData();
    local len = #self.tData;
    self.iDataLen = len;
    if (len == 0) then return; end
    local pageCount = math.ceil(len / self.PagItemNum);

    -- 装备中,选中
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local pretendId = player:getSuitPretend();


    local myIndex = -1;
    if (pretendId > 0) then
        for k, v in pairs(self.tData) do
            if (v.iItemId == pretendId) then
                myIndex = k;
                break;
            end
        end
    end

    for i = 1, pageCount do
        local node = self.pPanTempLast:clone();
        node:setTag(999);
        self.pPageView:addPage(clscast(node, 'Layout'));
        table.insert(self.isLoad, false);
    end

    -- 当前页
    local nowPage = 1;
    if (myIndex > 0) then
        nowPage = math.ceil(myIndex / self.PagItemNum);
    end

    local onEquipPageChange = function(pSend, iType)
        if (iType ~= PAGEVIEW_EVENT_TURNING) then return; end;
        local count = clscast(self.pPageView, 'PageView'):getCurPageIndex();

        --新手禁止翻页
        if (g_lglobal:getIsNewMustTeach() and
            g_lglobal:getOptionsTeachStep() == 2
            and self.teachElement ~= nil) then
            if count ~= 0 then
                clscast(self.pPageView, 'PageView'):moveToPage(0);
            end
        end

        if (count ~= self.iPage) then
            self:lLoadPageA(count + 1);
            self:lIsShowBtn(count);
        end
    end
    clscast(self.pPageView, 'PageView'):addEventListenerPageView(onEquipPageChange);

    self:lLoadPageAnima(nowPage);
    clscast(self.pPageView, 'PageView'):moveToPage(nowPage - 1);
    self:lUpdateTeachVectorPos()

    -- 英雄点击层
    local pHeroLayer = self.pUILayer:getWidgetByName('Panel_HeroTouch');
    local onHeroLayerTouch = function(pSend, iType)
        if (iType ~= PAGEVIEW_EVENT_TURNING or self.hero == nil) then return; end
        self.hero:showPose()
    end
    if (pHeroLayer ~= nil) then
        pHeroLayer = clscast(pHeroLayer, 'Layout')
        _.bindEvent(pHeroLayer, onHeroLayerTouch)
    end

    self:lInitYield()

end

function LSelectHeroScene:lIsShowBtn(page)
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


function LSelectHeroScene:lLoadPageAnima(page)
    self.isLoad[page] = true;
    local run = function()
        local pageLayer = clscast(self.pPageView:getPage(page - 1), 'Layout');
        local x = 142;
        local y = 210;

        local n =(page - 1) * self.PagItemNum + 1;
        local len = n + self.PagItemNum - 1;
        local length = self.iDataLen;
        if (len > length) then
            len = length;
        end

        local k = 1;
        for i = n, len do
            local item = self:lCreateItem(self.tData[i]);
            pageLayer:addChild(item);
            item = clscast(item, 'CCNode');
            local a = k % 2;
            local b = math.ceil(k / 2);
            if (k == 1) or(k == 4) or(k == 5) or(k == 8) then
                self:lPlayAnima(item, false);
            else
                self:lPlayAnima(item, true);
            end
            item:setPosition(CCPoint(x *(b - 1) + 4, y * a));
            k = k + 1;
        end
    end

    run();

end

function LSelectHeroScene:lPlayAnima(item, isDelay)
    item:setVisible(false);
    local run = function()
        local ainmation = DNDAnimation:create(clscast(item:getChildByName('imgWaidi'), 'CCNode'));
        item:setVisible(true);
        ainmation:easebackout();
    end

    local pDelayTime = nil;
    if (isDelay == true) then
        pDelayTime = CCDelayTime:create(0.25);
        local pCallFunc = CCCallFunc:create(run);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
    else
        run();
    end
end

function LSelectHeroScene:lLoadPageA(page)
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

function LSelectHeroScene:lLoadPageB(page)
    self.isLoad[page] = true;
    local run = function()
        local pageLayer = clscast(self.pPageView:getPage(page - 1), 'Layout');
        if (pageLayer == nil) then
            return
        end
        local x = 142;
        local y = 210;

        local n =(page - 1) * self.PagItemNum + 1;
        local len = n + self.PagItemNum - 1;
        local length = self.iDataLen;
        if (len > length) then
            len = length;
        end

        local k = 1;
        for i = n, len do
            local item = self:lCreateItem(self.tData[i]);
            _.addChild(pageLayer, item)
            item = clscast(item, 'CCNode');
            local a = k % 2;
            local b = math.ceil(k / 2);
            item:setPosition(CCPoint(x *(b - 1) + 4, y * a));
            k = k + 1;
        end
    end

    local pDelayTime = CCDelayTime:create(0.55);
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end

--[[
--更新引导剪头位置
]]
function LSelectHeroClass:lUpdateTeachVectorPos()
    
    self._Layout:removeNodeByTag(9999)
    local m_teachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
    m_teachVector = clscast(m_teachVector, 'DNDSprite')
    m_teachVector:playRepeat()
    m_teachVector:setTag(9999)
    -- 穿戴时装引导
    local newTeachStep = g_lglobal:getNewTeachStep()
    if (g_lglobal:getIsNewMustTeach() and
        g_lglobal:getOptionsTeachStep() == 2
        and self.teachElement ~= nil) then

        local pNode = clscast(self.teachElement, 'CCNode')
        local pPos = pNode:getWorldPosition()
        local newPos = self._Layout:convertToNodeSpace(pPos)

        if newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION then
            m_teachVector:setPosition(newPos)
        elseif (newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_UPGRADE or
        newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_UPGRADE2) then
            local pSize = pNode:getContentSize();
            newPos.x = newPos.x + pSize.width * 0.5;
            newPos.y = newPos.y + pSize.height * 0.5;
            m_teachVector:setPosition(newPos)
        elseif newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_ZIZHI then
            local pSize = pNode:getContentSize();
            newPos.x = newPos.x + pSize.width * 0.5;
            newPos.y = newPos.y + pSize.height * 0.5;
            m_teachVector:setPosition(newPos)
        elseif newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_ADAMWAR then
            local pSize = pNode:getContentSize();
            newPos.x = newPos.x + pSize.width * 0.5;
            newPos.y = newPos.y + pSize.height * 0.5;
            m_teachVector:setPosition(newPos)
        end

        self._Layout:addNode(m_teachVector, 9999);

        local curPageView = clscast(self.pPageView, 'PageView');
        curPageView:setTouchEnabled(false);

--        for i = 0, curPageView:getPages():count() -1 do
--            local curPageIndex =(curPageView:getPages():count() -1) - i;
--            if curPageIndex ~= 0 then
--                curPageView:removePageAtIndex(curPageIndex);
--            end
--        end
    end
end

function LSelectHeroClass:lOnHeroIconCallback(pretendId)
    local pGotoParams = DNDGotoSceneParams:create();
    pGotoParams:setParamA(pretendId);
    pGotoParams:setBackSceneId(g_lglobal.SCENEID_PRETEND);
    g_lglobal:lGotoScene(g_lglobal.SCENEID_HERODRESS, pGotoParams);
end

function LSelectHeroScene:lOnClose()
    g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil, true);
end

function LSelectHeroScene:lOnNetRecv(buf)

end

function LSelectHeroScene:lOnExitSon()

end



LSceneList[g_lglobal.SCENEID_PRETEND] = LSelectHeroScene;
