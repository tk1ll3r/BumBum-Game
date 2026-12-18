-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/10
-- 此文件由[BabeLua]插件自动生成
LSceneArtifact = class("LSceneArtifact", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_ARTIFACT), "CCNode"):getChildByTag(g_lglobal.SCENEID_ARTIFACT), "DNDScene");
end );

local m = LSceneArtifact
m.tMsgUuid = { };

m.confShowItemCount = 6;        --显示神器个数

m.pUILayer = nil;
m.pItemPageView = nil;
m.pItemUniqId = -1;             --当前选中的物品id
m.pCaiLiaoItemTmp = nil;        --材料列表模板
m.pStarItemTmp = nil;           --星星模板
m.vLockColor = {{52,255,22},    --绿色
                {47,162,255},   --蓝色
                {255,75,250},   --紫色
                {255,158,0}     --黄色
               };               --锁颜色
m.vArtifactType = 30;           --定义神器的类型

m.vStarItemId = 20008;          --星星货币id
m.iCurSelectUniqId = -1;        --当前选中物品唯一id
m.tCurAdvancedInfo = nil;       --当前突破材料信息
m.pAddTupoBtn = nil;            --突破按钮
m.pAddJihuoBtn = nil;           --激活按钮
m.pAddStarBtn = nil;            --加星按钮

m.pShenXingEffect = nil;        --升星特效

m.bPlayingUpgrade = false;      --正在加星中
m.bPlayingAdvance = false;      --正在升星中

m.pAllAttrPanel = nil;          --总属性面板

m.iTeachSetp = 0;
m.pTeachVector = nil;           --教学箭头


function LSceneArtifact:lInit()

    -------------- 监听协议 -----------
    self:AddNetEventListener(MAIN_STAR, STAR_UpgradeResult);

    ------------- 回调 -----------------
    -- 关闭
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil, true)
        end
    end

    -- 右转换回调
    local onRightBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then

            --新手禁止点击
            if self.iTeachSetp > 0 then
                return;
            end

            local len = self.pItemPageView:getPages():count();
            local page = self.pItemPageView:getCurPageIndex() + 1;
            if (page >= len) then return; end
            self.pItemPageView:scrollToPage(page);
        end
    end
    -- 左装回调
    local onLeftBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local page = self.pItemPageView:getCurPageIndex() -1;
            if (page < 0) then return; end
            self.pItemPageView:scrollToPage(page);
        end
    end

    -- 加星按钮回调
    local onStarBtnClick = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local curSelect = clscast(pSender, "Button");

            if self.iCurSelectUniqId < 0 then
                cclog("没有选中物品!!");
                return;
            end

            --加星中
            if self.bPlayingUpgrade == true then
                cclog("加星中!");
                return;
            end

            --升星中
            if self.bPlayingAdvance == true then
                cclog("升星中");
                return;
            end

            curSelect:setTouchEnabled(false);
            self.handleBtn = curSelect
            --本地背包缓存索引
            local cacheIndex = self:lGetBagCacheInfoByUniqId(self.iCurSelectUniqId );
            if cacheIndex == -1 then
                return;
            end

            local bagInfo = g_lglobal:getAccount():getBagBaseInfo();    --本地背包缓存
            if bagInfo == nil then
             return;
            end

            --获取物品信息
            local itemInfo = g_lglobal:getOriginalGoodsById(bagInfo.vItemId[cacheIndex]);

            --当前级强化信息
            local curEquipInfo = g_lglobal:getEquipmentAttrInfo(bagInfo.vStarLevel[cacheIndex], 
                                                                  itemInfo.type, 
                                                                  itemInfo.quality, 
                                                                  itemInfo.role);
            --加星还是突破
            local isTupo = false;
            local startLevel = 0;
            if curEquipInfo ~= nil then
                startLevel = bagInfo.vStarLevel[cacheIndex] - curEquipInfo.advanced_level;
            end

            if startLevel ==  (curEquipInfo.advanced_level - 1) * 3 then
                isTupo = true;
            end
            self:lSetArtifactStar(startLevel, curEquipInfo.advanced_level - 1);

            --发送加星协议
            local pData = LNetStarUpgrade.new();
            pData.iUpgradeId = bagInfo.vUniqId[cacheIndex];
            if isTupo == true then
            --突破
                if self:lIsMaterialFull() == false then
                    --材料不足
                    DNDUiHelper:showMessage(g_lglobal:getClientText("E_ARTIFACT_NOT_ENOUGH_MATERIAL"));
                    curSelect:setTouchEnabled(true);
                    return;
                end
                if self.tCurAdvancedInfo ~= nil then
                    --添加item
                    for i = 1, 4 do
                        if self.tCurAdvancedInfo.uniqId[i] ~= -1 then
                            table.insert(pData.tAddItem, self.tCurAdvancedInfo.uniqId[i]);
                        end
                    end
                    
                end
                pData.bUpgradeType = 1;

                self.bPlayingAdvance = true;

                --TODO 神器突破分享 itemInfo.id
                self:lOnArtifactShare(itemInfo.id);

                --更新新手教学
                if self.iTeachSetp > 0 then
                    if self.iTeachSetp ~= 2 then
                       curSelect:setTouchEnabled(true);
                       self.bPlayingAdvance = false;
                       return;
                    end
                    self:lUpdateNewTeachSetp();
                end

            else
            --强化
                --星星个数
                local starNum = g_lglobal:getAccount():getBagGoodsNumByShopId(self.vStarItemId);

                if starNum < 1 then
                    DNDUiHelper:showMessage(g_lglobal:getClientText("E_ARTIFACT_NOT_ENOUGH_STAR"));
--                    cclog("英雄之星不足!!");
                    curSelect:setTouchEnabled(true);
                    return;
                end

                local starUniqId = g_lglobal:getBagGoodsUniqIdByItemId(self.vStarItemId);
                pData.tAddItem = {starUniqId};
                pData.bUpgradeType = 0; 

                self.bPlayingUpgrade = true;

                --更新新手教学
                if self.iTeachSetp > 0 then
                    if self.iTeachSetp ~= 4 then
                        self.bPlayingUpgrade = false;
                        curSelect:setTouchEnabled(true);
                        return;
                    end
                    self:lUpdateNewTeachSetp();
                end
            end
            
            lSend(pData, self, true);

        end
    end
 
    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_shenqi_1.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    self.pItemPageView = self.pUILayer:getWidgetByName("pageViewItems");
    
    self.pItemPageView = clscast(self.pItemPageView, "PageView");

    --关闭按钮
    local backBtn = self.pUILayer:getWidgetByName("btnBack");
    backBtn:addTouchEventListener(onBtnClose);

    --左翻页
    local pageLeftBtn = self.pUILayer:getWidgetByName("btnLeft");
    pageLeftBtn:addTouchEventListener(onLeftBtn);

    --右翻页
    local pageRightBtn = self.pUILayer:getWidgetByName("btnRight");
    pageRightBtn:addTouchEventListener(onRightBtn);

    --加星按钮 
    self.pAddStarBtn = self.pUILayer:getWidgetByName("btnJiaxing");
    self.pAddStarBtn:addTouchEventListener(onStarBtnClick);

    --突破按钮 
    self.pAddTupoBtn = self.pUILayer:getWidgetByName("btnTupo");
    self.pAddTupoBtn:addTouchEventListener(onStarBtnClick);
    --激活按钮
    self.pAddJihuoBtn = self.pUILayer:getWidgetByName("btnJihuo");
    self.pAddJihuoBtn:setTouchEnabled(true);  
    self.pAddJihuoBtn:addTouchEventListener(onStarBtnClick);
    self.pAddJihuoBtn:setVisible(true);
    self.pAddJihuoBtn:setScale(0);

    --材料列表模板
    self.pCaiLiaoItemTmp = clscast(self.pUILayer:getWidgetByName("panelCaiLiaoTmp"), "Layout");
    self.pCaiLiaoItemTmp:setVisible(false);

    --星星模板
    self.pStarItemTmp = clscast(self.pUILayer:getWidgetByName("panelStarItemTmp"), "Layout");
    self.pStarItemTmp:setVisible(false);

--    local starNum = g_lglobal:getAccount():getBagGoodsNumByShopId(self.vStarItemId);
--    local hasStarNumLab = clscast(self.pUILayer:getWidgetByName("nlbYihuoxing"), "LabelAtlas");
--    hasStarNumLab:setStringValue(starNum);

    --金币面板
    local panelMoney = self.pUILayer:getWidgetByName("Panel_Huobi");
    local node = DNDPlayerMoney:create();
    panelMoney:addNode(clscast(node, 'CCNode'));

    --第一次加载才设置
    local onAllAttrBtnClick = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            --新手禁止点击
            if self.iTeachSetp > 0 then
                return;
            end
            self.pAllAttrPanel:setEnabled(true);
        end
    end

    --背景点击回调
    local allAttrBgClick = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self.pAllAttrPanel:setEnabled(false);
        end
    end

    self.pAllAttrPanel = self.pUILayer:getWidgetByName("panelAllAttr");
    self.pAllAttrPanel:setVisible(false);
    self.pAllAttrPanel:setTouchEnabled(false);

    --总属性按钮
    local allAttrBtn = self.pUILayer:getWidgetByName("btnZLxiangxi");
    allAttrBtn:addTouchEventListener(onAllAttrBtnClick);

    self.pAllAttrPanel:addTouchEventListener(allAttrBgClick);
    
    self.pAllAttrPanel:setEnabled(false);


    --翻页回调
    local onItemPageChange = function(pSend, iType)
        if (iType ~= PAGEVIEW_EVENT_TURNING) then return; end;
        self:lCheckDisablePageBtn();
    end
    clscast(self.pItemPageView, 'PageView'):addEventListenerPageView(onItemPageChange);
    pageLeftBtn:setTouchEnabled(false);
    pageLeftBtn:setBright(false);

--    local shengqiCcbi = DNDSprite:create();
--    DNDUiHelper:createCCBEffect("UI_shengqi_H.ccbi", shengqiCcbi);
--    shengqiCcbi:playRepeat();
--    shengqiBgAni:setOpacity(0);
--    shengqiBgAni:addNode(shengqiCcbi);


--    local shengqiCcbi = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi");
--    shengqiCcbi = clscast(shengqiCcbi, 'DNDSprite');
--    shengqiCcbi:playRepeat();
--    shengqiBgAni:addNode(clscast(shengqiCcbi, "CCNode"));

--    shengqiBgAni:setVisible(false);


    cclog(self.vLockColor[1][1]);


--    self:lInitItemList();

    
end

--检测翻页按钮是否禁用
function LSceneArtifact:lCheckDisablePageBtn()
    --左翻页
    local pageLeftBtn = self.pUILayer:getWidgetByName("btnLeft");
    --右翻页
    local pageRightBtn = self.pUILayer:getWidgetByName("btnRight");

    local curIndex = clscast(self.pItemPageView, 'PageView'):getCurPageIndex();
    if curIndex == 0 then
        pageLeftBtn:setTouchEnabled(false);
        pageLeftBtn:setBright(false);
    else
        pageLeftBtn:setTouchEnabled(true);
        pageLeftBtn:setBright(true);
    end

    local pageCount = clscast(self.pItemPageView, 'PageView'):getPages():count();
    if curIndex >= pageCount -1 then
        pageRightBtn:setTouchEnabled(false);
        pageRightBtn:setBright(false);
    else
        pageRightBtn:setTouchEnabled(true);
        pageRightBtn:setBright(true);
    end
end

--初始化列表
function LSceneArtifact:lInitItemList()

    if self.pItemPageView == nil then
        return;
    end

    --item点击回调
    local onItemClick = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then

            --加星中
            if self.bPlayingUpgrade == true then
                cclog("加星中!");
                return;
            end

            --升星中
            if self.bPlayingAdvance == true then
                cclog("升星中");
                return;
            end

            --新手禁止点击
            if self.iTeachSetp > 0 then
                return;
            end

            local curSelect = clscast(pSender, "ImageView");
            self:lUnSelectItem();
            --选中框
            local selectImg = clscast(UIHelper:seekWidgetByName(curSelect, "imgSelect"), "ImageView");
            selectImg:setVisible(true);

            self.pItemUniqId = curSelect:getTag();

            self:lUpdateInfoByUniqId(self.pItemUniqId);


            if self.iCurSelectUniqId < 0 then
                --背包中没有该物品用物品id(负数表示是物品id)
                local itemInfo = g_lglobal:getOriginalGoodsById(-self.iCurSelectUniqId);

                if itemInfo ~= nil then
                    --提示多少级开启
                    DNDUiHelper:showMessage(string.format(g_lglobal:getClientText("E_NEED_LEVEL"), itemInfo.level));
                end
            end

        end
    end

    local pageTmp = self.pUILayer:getWidgetByName("panelPageTmp");  --页面模板
    pageTmp:setTouchEnabled(false);

    local listItemTmp = self.pUILayer:getWidgetByName("imgItemTmp");
    listItemTmp:setVisible(false);

--    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();    --本地背包缓存

    local curPage = clscast(pageTmp:clone(), "Layout"); --当前页面
    curPage:setTouchEnabled(true);

    local curItemIndex = 1; --当前页索引
    local itemCount = 0; --item个数
    --创建页
    for i = 1, g_lglobal:getOriginalNum() do
        --限制显示数量
        if itemCount < self.confShowItemCount then
            --获取物品信息
            local itemInfo = g_lglobal:getOriginalGoodsIndex(i - 1);
            if itemInfo ~= nil and itemInfo.type == self.vArtifactType then
                local pGoods = DNDGoods:create(itemInfo.id, false);
                local curUniqId = g_lglobal:getBagGoodsUniqIdByItemId(itemInfo.id);
                if pGoods ~= nil then
                    local pItem = clscast(listItemTmp:clone(), "ImageView");
                    pItem:setVisible(true);
                    pItem:setRotation(-90);
                    if curUniqId > 0 then
                        pItem:setTag(curUniqId);
                        local bagItemLevel = g_lglobal:getBagGoodsStarLvByUniqId(curUniqId);
                        if bagItemLevel <=1 then
                            --未激活灰色
                            clscast(pGoods, "DNDGoods"):setBright(false);
                        end
                    else
                        --如果没有唯一id设置为负的物品id
                        pItem:setTag(-itemInfo.id);
                    end
                
                    pItem:setTouchEnabled(true);

                    pGoods = clscast(pGoods, "CCNode");
                    pGoods:setTag(999);

                
    --                pGoods:setScale(0.9);
                    pItem:addNode(pGoods);
                    pItem:setPositionX(88 * (curItemIndex-1) + 45);
                    pItem:setPositionY(43);
                    curPage:addChild(pItem);

                    itemCount = itemCount + 1;
                    --锁
                    local lockImg = clscast(UIHelper:seekWidgetByName(pItem, "imgLock"), "ImageView");
                    --选中框
                    local selectImg = clscast(UIHelper:seekWidgetByName(pItem, "imgSelect"), "ImageView");
                    if itemCount == 1 then
                        
                        if curUniqId > 0 then
                            self.pItemUniqId = curUniqId;
                        else
                            --如果没有唯一id设置为负的物品id
                            self.pItemUniqId = -itemInfo.id;
                        end
                    else
                        selectImg:setVisible(false);
                    end

                    pItem:addTouchEventListener(onItemClick);

                    

                    if curUniqId > 0 then
                        --背包有该物品
                        lockImg:setVisible(false);
                    else
                        --背包没有该物品
                        clscast(pGoods, "DNDGoods"):setBright(false);
                    end


                    curItemIndex = curItemIndex + 1;
                end

                if math.fmod(itemCount, 5) == 0 then
                    self.pItemPageView:addPage(curPage);
                    curPage = clscast(pageTmp:clone(), "Layout");
                    curPage:setTouchEnabled(true);
                    --初始化索引
                    curItemIndex = 1;
                end
            end
        end
    end
    
    if curPage:getChildrenCount() > 0 then
        self.pItemPageView:addPage(curPage);
    end


    self:lUpdateInfoByUniqId(self.pItemUniqId);
--    self:lUnSelectItem();
--    --初始化总属性
--    self:lInitAllAttrPanel();

    self:lCheckHasNewTeach();

    --星星个数
    self:lUpdateStarCount();

end

--出始化总属性
function LSceneArtifact:lInitAllAttrPanel()



    self.pAllAttrPanel:setVisible(true);
    self.pAllAttrPanel:setTouchEnabled(true);

    --计算属性
    local addHp = 0;
    local addDefend = 0;
    local addAttack = 0;
    local addCrit = 0;
    local addLuck = 0;

    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();    --本地背包缓存
    if bagInfo ~= nil then
        --统计已使用个数
        for i = 0, bagInfo.vItemId:size() -1 do
            --获取物品信息
            local itemInfo = g_lglobal:getOriginalGoodsById(bagInfo.vItemId[i]);
            if itemInfo ~= nil and itemInfo.type == self.vArtifactType then

                local curLevel = bagInfo.vStarLevel[i];
                if curLevel < 2 then
                    curLevel = 2;
                end

                --当前级强化信息
                local curEquipInfo = g_lglobal:getEquipmentAttrInfo(curLevel, 
                                                                      itemInfo.type, 
                                                                      itemInfo.quality, 
                                                                      itemInfo.role);
--                if curEquipInfo == nil then
--                    --下一级强化信息
--                    curEquipInfo = g_lglobal:getEquipmentAttrInfo(curLevel + 1, 
--                                                                          itemInfo.type, 
--                                                                          itemInfo.quality, 
--                                                                          itemInfo.role);
--                end

                if curEquipInfo ~= nil then
                    addHp = addHp + curEquipInfo.hp;
                    addDefend = addDefend + curEquipInfo.defend;
                    addAttack = addAttack + curEquipInfo.attack;
                    addCrit = addCrit + curEquipInfo.crit;
                    addLuck = addLuck + curEquipInfo.crit_rate;
                end
            end

        end
    end

        --更新当前属性加成
    for i = 0, 4 do
        local pItem = clscast(self.pUILayer:getWidgetByName("imgAllAttrItem".. i), "ImageView");
        if pItem ~= nil then
            pItem:setVisible(true);
            --属性名称
            local attrName = clscast(UIHelper:seekWidgetByName(pItem, "fntAllAttrName"), "LabelBMFont");
            --增加值
            local curAddrValue = clscast(UIHelper:seekWidgetByName(pItem, "nlbAllAttrVal"), "LabelAtlas");

            if i == 0 then
                attrName:setText(g_lglobal:getClientText("E_INLAYATTRLAB_HP"));
                curAddrValue:setStringValue(addHp);
            elseif i == 1 then
                attrName:setText(g_lglobal:getClientText("E_INLAYATTRLAB_DEFEND"));
                curAddrValue:setStringValue(addDefend);
            elseif i == 2 then
                attrName:setText(g_lglobal:getClientText("E_INLAYATTRLAB_ATTACK"));
                curAddrValue:setStringValue(addAttack);
            elseif i == 3 then
                attrName:setText(g_lglobal:getClientText("E_INLAYATTRLAB_CRITRATE"));
                curAddrValue:setStringValue(addLuck);
            elseif i == 4 then
                attrName:setText(g_lglobal:getClientText("E_INLAYATTRLAB_CRIT"));
                curAddrValue:setStringValue(addCrit);
            else
                pItem:setVisible(false);
            end
        end
    end
end

--选中Item焦点
function LSceneArtifact:lUnSelectItem()

    for i=0, self.pItemPageView:getPages():count()-1 do
        local pPanel = clscast(self.pItemPageView:getPage(i), "Layout");
        --遍历页item
        for j=0, pPanel:getChildrenCount()-1 do
            local pItem = pPanel:getChildren():objectAtIndex(j);

            --选中框
            local selectImg = clscast(UIHelper:seekWidgetByName(pItem, "imgSelect"), "ImageView");

            selectImg:setVisible(false);

        end
    end

end

--激活神器后去掉灰色
function LSceneArtifact:lLightUpItemByUniqId(uniqId)
    for i=0, self.pItemPageView:getPages():count()-1 do
        local pPanel = clscast(self.pItemPageView:getPage(i), "Layout");
        --遍历页item
        for j=0, pPanel:getChildrenCount()-1 do
            local pItem = pPanel:getChildren():objectAtIndex(j);
            if pItem:getTag() == uniqId then
                --点亮item
                local pGoods = pItem:getNodeByTag(999);
                if pGoods ~= nil then
                    pGoods = clscast(pGoods, "DNDGoods");
                    pGoods:setBright(true);
                end
            end

        end
    end
end

--是否可以突破
function LSceneArtifact:lCanAdvance()
    --本地背包缓存索引
    local cacheIndex = self:lGetBagCacheInfoByUniqId(self.iCurSelectUniqId );
    if cacheIndex == -1 then
        return false;
    end

    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();    --本地背包缓存

    --获取物品信息
    local itemInfo = g_lglobal:getOriginalGoodsById(bagInfo.vItemId[cacheIndex]);

    --当前级强化信息
    local curEquipInfo = g_lglobal:getEquipmentAttrInfo(bagInfo.vStarLevel[cacheIndex], 
                                                            itemInfo.type, 
                                                            itemInfo.quality, 
                                                            itemInfo.role);
    --加星还是突破
    local isTupo = false;
    local startLevel = 0;
    if curEquipInfo ~= nil then
        startLevel = bagInfo.vStarLevel[cacheIndex] - curEquipInfo.advanced_level;
    end

    if startLevel ==  (curEquipInfo.advanced_level - 1) * 3 then
        isTupo = true;
    end

    return isTupo;
end

--获取当前星星个数
function LSceneArtifact:lGetCurStarCount()

    local startLevel = 0;

    --本地背包缓存索引
    local cacheIndex = self:lGetBagCacheInfoByUniqId(self.iCurSelectUniqId );
    if cacheIndex == -1 then
        return startLevel;
    end

    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();    --本地背包缓存

    --获取物品信息
    local itemInfo = g_lglobal:getOriginalGoodsById(bagInfo.vItemId[cacheIndex]);

    --当前级强化信息
    local curEquipInfo = g_lglobal:getEquipmentAttrInfo(bagInfo.vStarLevel[cacheIndex], 
                                                            itemInfo.type, 
                                                            itemInfo.quality, 
                                                            itemInfo.role);

    
    if curEquipInfo ~= nil then
        startLevel = bagInfo.vStarLevel[cacheIndex] - curEquipInfo.advanced_level;
    end

    return startLevel;
end


----根据物品id更新信息
--function LSceneArtifact:lUpdateInfoByItemId(itemId)
--    --用于没解锁的item
--    if itemId == -1 then
--        return;
--    end

--    self.iCurSelectUniqId = -1;

--end


--突破材料是否充足
function LSceneArtifact:lIsMaterialFull()
    local hasFull = false;
    if self.tCurAdvancedInfo ~= nil then
        local hasNotFullItem = true;
        --添加item
        for i = 1, 4 do
            if self.tCurAdvancedInfo.hasNum[i] < self.tCurAdvancedInfo.needItemNum[i] then
                hasNotFullItem = false;
            end
        end
        
        if hasNotFullItem == true then
            hasFull = true;
        end 
    end

    return hasFull;
end

--根据唯一id更新信息
function LSceneArtifact:lUpdateInfoByUniqId(uniqId)
    if uniqId == -1 then
        return;
    end

     self.iCurSelectUniqId = uniqId;
    
    local curItemLevel = 1; --当前星级
    --获取物品信息
    local itemInfo = nil;

    if self.iCurSelectUniqId >= 0 then
        --本地背包缓存索引
        local cacheIndex = self:lGetBagCacheInfoByUniqId(uniqId);
        if cacheIndex == -1 then
            return;
        end

        local bagInfo = g_lglobal:getAccount():getBagBaseInfo();    --本地背包缓存

    --    --test
    --    bagInfo.vStarLevel[cacheIndex] = 2;
        cclog("curLevel:" .. bagInfo.vStarLevel[cacheIndex]);

        curItemLevel = bagInfo.vStarLevel[cacheIndex];

        --获取物品信息
        itemInfo = g_lglobal:getOriginalGoodsById(bagInfo.vItemId[cacheIndex]);
    else
        --背包中没有该物品用物品id(负数表示是物品id)
        itemInfo = g_lglobal:getOriginalGoodsById(-self.iCurSelectUniqId);

--        --提示多少级开启
--        DNDUiHelper:showMessage(string.format(g_lglobal:getClientText("E_NEED_LEVEL"), itemInfo.level));
    end

    

    --当前级强化信息
    local curEquipInfo = g_lglobal:getEquipmentAttrInfo(curItemLevel, 
                                                          itemInfo.type, 
                                                          itemInfo.quality, 
                                                          itemInfo.role);

    cclog('curItemLevel::::' .. curItemLevel);
    --下一级强化信息
    local nextEquipInfo = g_lglobal:getEquipmentAttrInfo(curItemLevel + 1, 
                                                          itemInfo.type, 
                                                          itemInfo.quality, 
                                                          itemInfo.role);
    
    --材料点击回调
    local onAdvancedBtnClick = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local curSelect = clscast(pSender, "ImageView");
            self:lGotoMergeScene(curSelect:getTag());
        end
    end
                                                         
    --进阶信息
    local caiLiaoListview = clscast(self.pUILayer:getWidgetByName("listviewCailiao"), "ListView");
    caiLiaoListview:removeAllItems();
    --获取突破材料
    local advancedLevel = nextEquipInfo.advanced_level;
    if not self:lCanAdvance() then
        advancedLevel = advancedLevel + 1;
    end
    local advancedInfo = g_lglobal:getAdvancedInfo2(advancedLevel, nextEquipInfo.equip_type, nextEquipInfo.quality);
    self.tCurAdvancedInfo = nil;
    if advancedInfo ~= nil then
        self.tCurAdvancedInfo = {};
        self.tCurAdvancedInfo.itemId = {};
        self.tCurAdvancedInfo.needItemNum = {};
        self.tCurAdvancedInfo.hasNum = {};
        self.tCurAdvancedInfo.uniqId = {};
        
        --进阶材料1
        if advancedInfo.item_id1 ~= nil then
            local itemTmp = clscast(self.pCaiLiaoItemTmp:clone(), "Layout");
            itemTmp:setVisible(true);
            --图标
            local caiLiaoIcon = clscast(UIHelper:seekWidgetByName(itemTmp, "imgIconBg"), "ImageView");
            local pGoods = DNDGoods:create(advancedInfo.item_id1, false);
            if pGoods ~= nil then
                pGoods = clscast(pGoods, "CCNode");
                caiLiaoIcon:setOpacity(0);
                caiLiaoIcon:addNode(pGoods);

                --获得途径
                caiLiaoIcon:setTag(advancedInfo.item_id1);
                caiLiaoIcon:addTouchEventListener(onAdvancedBtnClick);
                caiLiaoIcon:setTouchEnabled(true);

            end
            --数量
            local caiLiaoNum = clscast(UIHelper:seekWidgetByName(itemTmp, "txtItemCount"), "Label");
            caiLiaoNum:setText(advancedInfo.item_num1);
            --拥有数量
            local hasCaiLiaoNum = clscast(UIHelper:seekWidgetByName(itemTmp, "txtHasNum"), "Label");

            --记录信息--
            --物品id
            self.tCurAdvancedInfo.itemId[1] = advancedInfo.item_id1;
            --需要个数
            self.tCurAdvancedInfo.needItemNum[1] = advancedInfo.item_num1;
            --拥有数量
            self.tCurAdvancedInfo.hasNum[1] = g_lglobal:getAccount():getBagGoodsNumByShopId(advancedInfo.item_id1);
            hasCaiLiaoNum:setText(self.tCurAdvancedInfo.hasNum[1]);
            --获取唯一id
            if self.tCurAdvancedInfo.hasNum[1] > 0 then
                self.tCurAdvancedInfo.uniqId[1] = g_lglobal:getBagGoodsUniqIdByItemId(advancedInfo.item_id1);
            else
                self.tCurAdvancedInfo.uniqId[1] = -1;
            end
            

            caiLiaoListview:pushBackCustomItem(itemTmp);
        end
        --进阶材料2
        if advancedInfo.item_id2 ~= nil then
            local itemTmp = clscast(self.pCaiLiaoItemTmp:clone(), "Layout");
            itemTmp:setVisible(true);
            --图标
            local caiLiaoIcon = clscast(UIHelper:seekWidgetByName(itemTmp, "imgIconBg"), "ImageView");
            local pGoods = DNDGoods:create(advancedInfo.item_id2, false);
            if pGoods ~= nil then
                pGoods = clscast(pGoods, "CCNode");
                caiLiaoIcon:setOpacity(0);
                caiLiaoIcon:addNode(pGoods);

                --获得途径
                caiLiaoIcon:setTag(advancedInfo.item_id2);
                caiLiaoIcon:addTouchEventListener(onAdvancedBtnClick);
                caiLiaoIcon:setTouchEnabled(true);
            end
            --数量
            local caiLiaoNum = clscast(UIHelper:seekWidgetByName(itemTmp, "txtItemCount"), "Label");
            caiLiaoNum:setText(advancedInfo.item_num1);
            --拥有数量
            local hasCaiLiaoNum = clscast(UIHelper:seekWidgetByName(itemTmp, "txtHasNum"), "Label");

            --记录信息--
            --物品id
            self.tCurAdvancedInfo.itemId[2] = advancedInfo.item_id2;
            --需要个数
            self.tCurAdvancedInfo.needItemNum[2] = advancedInfo.item_num2;
            --拥有数量
            self.tCurAdvancedInfo.hasNum[2] = g_lglobal:getAccount():getBagGoodsNumByShopId(advancedInfo.item_id2);
            hasCaiLiaoNum:setText(self.tCurAdvancedInfo.hasNum[2]);
            --获取唯一id
            if self.tCurAdvancedInfo.hasNum[2] > 0 then
                self.tCurAdvancedInfo.uniqId[2] = g_lglobal:getBagGoodsUniqIdByItemId(advancedInfo.item_id2);
            else
                self.tCurAdvancedInfo.uniqId[2] = -1;
            end

            caiLiaoListview:pushBackCustomItem(itemTmp);
        end
        --进阶材料3
        if advancedInfo.item_id3 ~= nil then
            local itemTmp = clscast(self.pCaiLiaoItemTmp:clone(), "Layout");
            itemTmp:setVisible(true);
            --图标
            local caiLiaoIcon = clscast(UIHelper:seekWidgetByName(itemTmp, "imgIconBg"), "ImageView");
            local pGoods = DNDGoods:create(advancedInfo.item_id3, false);
            if pGoods ~= nil then
                pGoods = clscast(pGoods, "CCNode");
                caiLiaoIcon:setOpacity(0);
                caiLiaoIcon:addNode(pGoods);

                --获得途径
                caiLiaoIcon:setTag(advancedInfo.item_id3);
                caiLiaoIcon:addTouchEventListener(onAdvancedBtnClick);
                caiLiaoIcon:setTouchEnabled(true);
            end
            --数量
            local caiLiaoNum = clscast(UIHelper:seekWidgetByName(itemTmp, "txtItemCount"), "Label");
            caiLiaoNum:setText(advancedInfo.item_num1);
            --拥有数量
            local hasCaiLiaoNum = clscast(UIHelper:seekWidgetByName(itemTmp, "txtHasNum"), "Label");

            --记录信息--
            --物品id
            self.tCurAdvancedInfo.itemId[3] = advancedInfo.item_id3;
            --需要个数
            self.tCurAdvancedInfo.needItemNum[3] = advancedInfo.item_num3;
            --拥有数量
            self.tCurAdvancedInfo.hasNum[3] = g_lglobal:getAccount():getBagGoodsNumByShopId(advancedInfo.item_id3);
            hasCaiLiaoNum:setText(self.tCurAdvancedInfo.hasNum[3]);
            --获取唯一id
            if self.tCurAdvancedInfo.hasNum[3] > 0 then
                self.tCurAdvancedInfo.uniqId[3] = g_lglobal:getBagGoodsUniqIdByItemId(advancedInfo.item_id3);
            else
                self.tCurAdvancedInfo.uniqId[3] = -1;
            end

            caiLiaoListview:pushBackCustomItem(itemTmp);
        end
        --进阶材料4
        if advancedInfo.item_id4 ~= nil then
            local itemTmp = clscast(self.pCaiLiaoItemTmp:clone(), "Layout");
            itemTmp:setVisible(true);
            --图标
            local caiLiaoIcon = clscast(UIHelper:seekWidgetByName(itemTmp, "imgIconBg"), "ImageView");
            local pGoods = DNDGoods:create(advancedInfo.item_id4, false);
            if pGoods ~= nil then
                pGoods = clscast(pGoods, "CCNode");
                caiLiaoIcon:setOpacity(0);
                caiLiaoIcon:addNode(pGoods);

                --获得途径
                caiLiaoIcon:setTag(advancedInfo.item_id4);
                caiLiaoIcon:addTouchEventListener(onAdvancedBtnClick);
                caiLiaoIcon:setTouchEnabled(true);
            end
            --数量
            local caiLiaoNum = clscast(UIHelper:seekWidgetByName(itemTmp, "txtItemCount"), "Label");
            caiLiaoNum:setText(advancedInfo.item_num1);
            --拥有数量
            local hasCaiLiaoNum = clscast(UIHelper:seekWidgetByName(itemTmp, "txtHasNum"), "Label");


             --记录信息--
            --物品id
            self.tCurAdvancedInfo.itemId[4] = advancedInfo.item_id4;
            --需要个数
            self.tCurAdvancedInfo.needItemNum[4] = advancedInfo.item_num4;
            --拥有数量
            self.tCurAdvancedInfo.hasNum[4] = g_lglobal:getAccount():getBagGoodsNumByShopId(advancedInfo.item_id4);
            hasCaiLiaoNum:setText(self.tCurAdvancedInfo.hasNum[4]);
            --获取唯一id
            if self.tCurAdvancedInfo.hasNum[4] > 0 then
                self.tCurAdvancedInfo.uniqId[4] = g_lglobal:getBagGoodsUniqIdByItemId(advancedInfo.item_id4);
            else
                self.tCurAdvancedInfo.uniqId[4] = -1;
            end

            caiLiaoListview:pushBackCustomItem(itemTmp);
        end

        cclog(advancedInfo.item_id1);
        cclog(advancedInfo.item_id2);
        cclog(advancedInfo.item_id3);
        cclog(advancedInfo.item_id4);
--        cclog(advancedInfo.item_id5);
        cclog(advancedInfo.item_num1);
        cclog(advancedInfo.item_num2);
        cclog(advancedInfo.item_num3);
        cclog(advancedInfo.item_num4);
--        cclog(advancedInfo.item_num5);
    end

    --神器名称
    local txtItemName = clscast(self.pUILayer:getWidgetByName("Label_SQname"), "Label");
    txtItemName:setText(itemInfo.name);


    --神器技能
    local weaponSkillId = itemInfo.addition_skill_id;
    if weaponSkillId ~= nil then
        
        cclog("sheng qi skillId:" .. weaponSkillId);
        if weaponSkillId > 0 then
            local skillLevel = curEquipInfo.advanced_level - 1;
            if skillLevel < 1 then
                skillLevel = 1;
            end

            --技能等级
            local curSkillLevelLab = clscast(self.pUILayer:getWidgetByName("SqSkillLevel02"), "LabelAtlas");
            local nextSkillLevelLab = clscast(self.pUILayer:getWidgetByName("SqSkillLevel01"), "LabelAtlas");

            local skillInfo = g_lglobal:getSkillByIdAndLevel(weaponSkillId, skillLevel);
            if skillInfo ~= nil then
                --技能名
                local skillName = clscast(self.pUILayer:getWidgetByName("txtSkillName"), "Label");
                skillName:setText(skillInfo.name);
                --技能描述
                local skillDesc = clscast(self.pUILayer:getWidgetByName("txtSkillDesc"), "Label");
                skillDesc:setText(skillInfo.tool_desc);

                --技能图标
                local skillIconBg = clscast(self.pUILayer:getWidgetByName("imgSQjineng"), "ImageView");
                skillIconBg:removeAllNodes();
                --图标
                local skillIcon = DNDSkillIcon:create(weaponSkillId, skillInfo.level, true);
                if skillIcon ~= nil then
                    skillIcon = clscast(skillIcon, "CCNode");
                    skillIconBg:addNode(skillIcon);
                end

                --等级
                curSkillLevelLab:setStringValue(skillInfo.level);
                
            end

            --获取下一级技能
            --下一级技能描述
            local nextSkillSimpleDesc = clscast(self.pUILayer:getWidgetByName("txtAddDesc"), "Label");
            
            local nextSkillInfo = g_lglobal:getSkillByIdAndLevel(weaponSkillId, skillLevel + 1);
            if nextSkillInfo ~= nil then
                nextSkillSimpleDesc:setText(nextSkillInfo.tool_desc);
                nextSkillLevelLab:setStringValue(nextSkillInfo.level);
                nextSkillSimpleDesc:setVisible(true);
                nextSkillLevelLab:setVisible(true);
            else
                nextSkillSimpleDesc:setVisible(false);
                nextSkillLevelLab:setVisible(false);
            end

        end
    end

    --星星
    local startLevel = 0;
    if curEquipInfo ~= nil then
        startLevel = curItemLevel - curEquipInfo.advanced_level;
    end
    self:lSetArtifactStar(startLevel, curEquipInfo.advanced_level - 1);

    --星星个数
    self:lUpdateStarCount();

    --突破提示
    local advanceTip = clscast(self.pUILayer:getWidgetByName("txtCanAdvanceTip"), "Label");

    --突破按钮
    self.pAddTupoBtn:setScale(1);
    self.pAddJihuoBtn:setScale(0);

    if self.iCurSelectUniqId < 0 then
        --如果背包没有用按钮
        --突破按钮
        self.pAddTupoBtn:setTouchEnabled(false);  
        self.pAddTupoBtn:setBright(false);
        self.pAddTupoBtn:setVisible(true);
          
        --加星按钮       
        self.pAddStarBtn:setTouchEnabled(false);  
        self.pAddStarBtn:setBright(false);   

        
        advanceTip:setVisible(false);
    else
        if self:lCanAdvance() then
            --突破按钮
            self.pAddTupoBtn:setTouchEnabled(true);  
            self.pAddTupoBtn:setBright(true);   
            self.pAddTupoBtn:setVisible(true);

            if startLevel <= 0 then
                --没有星星显示激活
                self.pAddJihuoBtn:setScale(1);
                self.pAddTupoBtn:setScale(0);
            else
                self.pAddTupoBtn:setScale(1);
                self.pAddJihuoBtn:setScale(0);
            end

            --加星按钮       
            self.pAddStarBtn:setTouchEnabled(false);  
            self.pAddStarBtn:setBright(false); 
            
            advanceTip:setVisible(false);            
        else
            --突破按钮
            self.pAddTupoBtn:setTouchEnabled(false);  
            self.pAddTupoBtn:setBright(false);   
            self.pAddTupoBtn:setVisible(false);

            --加星按钮       
            self.pAddStarBtn:setTouchEnabled(true);  
            self.pAddStarBtn:setBright(true); 

            advanceTip:setText(string.format(g_lglobal:getClientText("E_ARTIFACT_ADVANCE_TIP"), (curEquipInfo.advanced_level - 1) * 3));

--            advanceTip:setText("升满".. (curEquipInfo.advanced_level - 1) * 3 .."星后可突破");
            advanceTip:setVisible(true);
        end
    end

    --已经突破到最大等级
    local advanceMaxLevelTip = clscast(self.pUILayer:getWidgetByName("txtAdvanceMaxLevelTip"), "Label");
    local advanceStageLab = clscast(self.pUILayer:getWidgetByName("txtPingjieTupo"), "Label");
    if curEquipInfo.advanced_level >= 5 then
        caiLiaoListview:setScale(0);
        advanceMaxLevelTip:setVisible(true);

        --突破按钮
        self.pAddTupoBtn:setTouchEnabled(false);  
        self.pAddTupoBtn:setBright(false);   
        self.pAddTupoBtn:setVisible(false);

        --突破提示
        advanceTip:setVisible(false);
        --隐藏突破的品阶文本
        advanceStageLab:setVisible(false);

    else
        caiLiaoListview:setScale(1);
        advanceMaxLevelTip:setVisible(false);

        advanceStageLab:setVisible(true);
    end

    
    --更新当前属性加成
    for i = 0, 2 do
        local pItem = clscast(self.pUILayer:getWidgetByName("imgAttrListItem".. i), "ImageView");
        if pItem ~= nil then
            local curAttrVal = self:lGetAttrValueByIndex(curEquipInfo, i);
            local nextAttrVal = self:lGetAttrValueByIndex(nextEquipInfo, i);
            --属性名称
            local attrName = clscast(UIHelper:seekWidgetByName(pItem, "txtAttrName"), "LabelBMFont");
            --增加值
            local curAddrValue = clscast(UIHelper:seekWidgetByName(pItem, "nlbLeftValue"), "LabelAtlas");
            --下一级属性加成
            local nextAddrValue = clscast(UIHelper:seekWidgetByName(pItem, "nlbRightValue"), "LabelAtlas");

            if curAttrVal[1] ~= nil then
                pItem:setVisible(true);
                attrName:setText(curAttrVal[1]);
                --如果没有星级属性值为0
                if startLevel <= 0 then
                    curAddrValue:setStringValue(0);
                else
                    curAddrValue:setStringValue(curAttrVal[2]);
                end
                
                if nextAttrVal[1] ~= nil and startLevel < 12 then
                    nextAddrValue:setVisible(true);
                    nextAddrValue:setStringValue(nextAttrVal[2]);
                else
                    nextAddrValue:setVisible(false);
                end
            elseif nextAttrVal[1] ~= nil then
            --如果当前级没有数据但下一级有读取下一级数量
                pItem:setVisible(true);
                attrName:setText(nextAttrVal[1]);
                curAddrValue:setStringValue(0); --未开启属性值为0

                if startLevel < 12 then
                    --未满级继续读取下一级
--                    --下二级强化信息
--                    local next2EquipInfo = g_lglobal:getEquipmentAttrInfo(curItemLevel + 2, 
--                                                                          itemInfo.type, 
--                                                                          itemInfo.quality, 
--                                                                          itemInfo.role);
                    local next2AttrVal = self:lGetAttrValueByIndex(nextEquipInfo, i);
                    if next2AttrVal[1] ~= nil then
                        nextAddrValue:setVisible(true);
                        nextAddrValue:setStringValue(next2AttrVal[2]);
                    end
                    nextAddrValue:setVisible(true);
                else
                    nextAddrValue:setVisible(false);
                end
            else
                pItem:setVisible(false);
            end
        end
    end

    --------- 神器动画 ----------
    local artifactInfo = g_lglobal:getArtifactInfoById(itemInfo.id);

    --神器背景
    local shengqiBgAni = clscast(self.pUILayer:getWidgetByName("imgSqItemBg"), "ImageView");
    shengqiBgAni:setOpacity(0);
    
    --神器item特效
    local shengqiAni = clscast(self.pUILayer:getWidgetByName("imgShenqi"), "ImageView");
    shengqiAni:setOpacity(0);
    
    --当前进阶等级
    local effAdvanceVal = 0;
    if curEquipInfo ~= nil then
        effAdvanceVal = curEquipInfo.advanced_level - 1;
    end

    if artifactInfo ~= nil then
        if artifactInfo.shop_item_id ~= shengqiAni:getTag() or effAdvanceVal ~= shengqiBgAni:getTag() then
            shengqiAni:setTag(artifactInfo.shop_item_id);
            shengqiBgAni:setTag(effAdvanceVal);
            shengqiBgAni:removeAllNodes();
            shengqiAni:removeAllNodes();

            local effAdvanceStr = "_A";
            if curEquipInfo ~= nil then
                if effAdvanceVal == 1 then
                    effAdvanceStr = "_A";
                elseif effAdvanceVal == 2 then
                    effAdvanceStr = "_B";
                elseif effAdvanceVal == 3 then
                    effAdvanceStr = "_C";
                elseif effAdvanceVal == 4 then
                    effAdvanceStr = "_D";
                end
            end

            local effect = DNDUiHelper:createCCBEffect(artifactInfo.eff_bg .. effAdvanceStr .. '.ccbi');
            if (effect ~= nil) then
                effect:setPositionY(60);
                shengqiBgAni:addNode(clscast(effect, 'CCNode'));
            end

            local shengQieffect = DNDUiHelper:createCCBEffect(artifactInfo.eff_item .. effAdvanceStr .. '.ccbi');
            if (shengQieffect ~= nil) then
            --        shengQieffect:setPositionY(60);
                shengqiAni:addNode(clscast(shengQieffect, 'CCNode'));
            end
        end
    end



    --设置品阶
    local itemStageLab = clscast(self.pUILayer:getWidgetByName("txtPingjieItem"), "Label");
--    local advanceStageLab = clscast(self.pUILayer:getWidgetByName("txtPingjieTupo"), "Label");
    local stageVal = effAdvanceVal;
    if stageVal == 0 then
        stageVal = 1;
    end
    itemStageLab:setText("(" .. self:lGetAdvanceName(stageVal) .. ")");
    advanceStageLab:setText(self:lGetAdvanceName(stageVal + 1));

    --设置名称颜色
    if effAdvanceVal == 2 then
        txtItemName:setColor(ccc3(23,146,226));
        itemStageLab:setColor(ccc3(23,146,226));
    elseif effAdvanceVal == 3 then
        txtItemName:setColor(ccc3(189,89,225));
        itemStageLab:setColor(ccc3(189,89,225));
    elseif effAdvanceVal == 4 then
        txtItemName:setColor(ccc3(255,126,0));
        itemStageLab:setColor(ccc3(255,126,0));
    else
        txtItemName:setColor(ccc3(49,190,1));
        itemStageLab:setColor(ccc3(49,190,1));
    end

    --总战斗力
    local allArtifactFight = clscast(self.pUILayer:getWidgetByName("nlbArtifactAllFight"), "LabelAtlas");
    allArtifactFight:setStringValue(g_lglobal:getPlayerAllFightArtifact());
    cclog(itemInfo.id);

    --星级数
    local curStarLevelLab = clscast(self.pUILayer:getWidgetByName("nlbCurStarlevel"), "LabelAtlas");
    local nextStarLevelLab = clscast(self.pUILayer:getWidgetByName("nlbNextStarlevel"), "LabelAtlas");

    curStarLevelLab:setStringValue(startLevel);
    nextStarLevelLab:setStringValue(startLevel + 1);

    if startLevel >= 12 then
        --已经是最大等级
        nextStarLevelLab:setVisible(false);
    else
        nextStarLevelLab:setVisible(true);
    end

    --更新总属性
    self:lInitAllAttrPanel();
end

--获取品阶
function LSceneArtifact:lGetAdvanceName(advance)
    local strName = "";

    if advance == 2 then
        strName = g_lglobal:getClientText("E_ARTIFACT_STAGE_BLUE");
    elseif advance == 3 then
        strName = g_lglobal:getClientText("E_ARTIFACT_STAGE_PURPLE");
    elseif advance == 4 then
        strName = g_lglobal:getClientText("E_ARTIFACT_STAGE_GOLDEN");
    else
        strName = g_lglobal:getClientText("E_ARTIFACT_STAGE_GREEN");
    end

    return strName;

end

--获得途径提示
function LSceneArtifact:lGotoMergeScene(itemId)
    local pGotoParams = DNDGotoSceneParams:create();
    pGotoParams:setParamA(itemId);
    pGotoParams:setTaskId(1);
    g_lglobal:lGotoScene(g_lglobal.SCENEID_MERGE, pGotoParams);
end

--返回对应对强化属性名称与值
function LSceneArtifact:lGetAttrValueByIndex(pAttrInfo, index)
    local attrInfo = {nil, nil};
    local curIndex = 0;
    if pAttrInfo == nil then
        return attrInfo;
    end
    if pAttrInfo.hp > 0 then
        if index == curIndex then
            attrInfo = {g_lglobal:getClientText("E_INLAYATTRLAB_HP"), pAttrInfo.hp};
        end
        curIndex = curIndex + 1;
    end

    if pAttrInfo.attack > 0 then
        if index == curIndex then
            attrInfo = {g_lglobal:getClientText("E_INLAYATTRLAB_ATTACK"), pAttrInfo.attack};
        end
        curIndex = curIndex + 1;
    end

    if pAttrInfo.crit > 0 then
        if index == curIndex then
            attrInfo = {g_lglobal:getClientText("E_INLAYATTRLAB_CRIT"), pAttrInfo.crit};
        end
        curIndex = curIndex + 1;
    end

    if pAttrInfo.crit_rate > 0 then
        if index == curIndex then
            attrInfo = {g_lglobal:getClientText("E_INLAYATTRLAB_CRITRATE"), pAttrInfo.crit_rate};
        end
        curIndex = curIndex + 1;
    end

    if pAttrInfo.defend > 0 then
        if index == curIndex then
            attrInfo = {g_lglobal:getClientText("E_INLAYATTRLAB_DEFEND"), pAttrInfo.defend};
        end
        curIndex = curIndex + 1;
    end

    return attrInfo;
end

--更新星星数量
function LSceneArtifact:lUpdateStarCount()
    --可用数量
    local starNum = g_lglobal:getAccount():getBagGoodsNumByShopId(self.vStarItemId);
    local canUseStarNumLab = clscast(self.pUILayer:getWidgetByName("nlbUseStar"), "LabelAtlas");
    canUseStarNumLab:setStringValue(starNum);

    --已经使用数量
    local usedStarNum = 0;
    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();    --本地背包缓存
    if bagInfo ~= nil then
        --统计已使用个数
        for i = 0, bagInfo.vItemId:size() -1 do
            --获取物品信息
            local itemInfo = g_lglobal:getOriginalGoodsById(bagInfo.vItemId[i]);
            local startLevel = 0;
            if itemInfo ~= nil and itemInfo.type == self.vArtifactType then
                --当前级强化信息
                local curEquipInfo = g_lglobal:getEquipmentAttrInfo(bagInfo.vStarLevel[i], 
                                                                      itemInfo.type, 
                                                                      itemInfo.quality, 
                                                                      itemInfo.role);
                if curEquipInfo ~= nil then
                    startLevel = bagInfo.vStarLevel[i] - curEquipInfo.advanced_level;
                end
            end

            usedStarNum = usedStarNum + startLevel;
        end
    end
    local usedStarNumLab = clscast(self.pUILayer:getWidgetByName("nlbYijihuo"), "LabelAtlas");
    usedStarNumLab:setStringValue(usedStarNum);

    --总数量
    local allStarNumLab = clscast(self.pUILayer:getWidgetByName("nlbYihuoxing"), "LabelAtlas");
    allStarNumLab:setStringValue(starNum + usedStarNum);
end

--显示星级 (当前星星， 突破等级)
function LSceneArtifact:lSetArtifactStar(level, advance)
    --星星分组个数
    local starSetpNum = 3;
    
--    --如果等级等于0，所有星星未解锁
--    if level == 0 then
--        advance = 0;
--    end

    if level > advance * starSetpNum then
        level = advance * starSetpNum;
    end

    --星星列表
    local listviewStar = clscast(self.pUILayer:getWidgetByName("listviewStar"), "ListView");
    if listviewStar:getItems():count() <= 0 then
        --初始化星星
        for i = 1, 12 do
            --星星模板
            local pStarTmp = clscast(self.pStarItemTmp:clone(), "Layout");
            pStarTmp:setVisible(true);
            
            listviewStar:pushBackCustomItem(pStarTmp);
        end
    end

    --更新
    local curStarStep = 1;  --当前星星阶
    for i = 1, listviewStar:getItems():count() do
        local pStarTmp = clscast(listviewStar:getItem(i - 1), "Layout");

        --锁
        local pLockImg = clscast(UIHelper:seekWidgetByName(pStarTmp, "imgSuo"), "ImageView");
        pLockImg:setColor(ccc3(self.vLockColor[curStarStep][1], self.vLockColor[curStarStep][2], self.vLockColor[curStarStep][3]));
        if i <= advance * starSetpNum then
            pLockImg:setVisible(false);
        else
            pLockImg:setVisible(true);
        end
        --星星图标
        local pStarIcon = clscast(UIHelper:seekWidgetByName(pStarTmp, "imgIcon"), "ImageView");
        if i <= level then
            pStarIcon:loadTexture(UI_PATH_COCOUINEW .. "normal/" .. "imgXing3.png");
            pStarIcon:setScale(0.43);
            pStarIcon:setOpacity(255);
        else
            pStarIcon:loadTexture(UI_PATH_COCOUINEW .. "normal/" .. "imgKongxing.png");
            pStarIcon:setScale(1);
            pStarIcon:setOpacity(150);
        end

        if math.fmod(i, starSetpNum) == 0 then
            curStarStep = curStarStep + 1;
        end

    end

end

--根据唯一id返回对应的背包缓存索引
function LSceneArtifact:lGetBagCacheInfoByUniqId(uniqId)
    local cacheIndex = -1;
    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();    --本地背包缓存

    if bagInfo == nil then
        return cacheIndex;
    end

    --创建页
    for i = 0, bagInfo.vUniqId:size() -1 do
        if bagInfo.vUniqId[i] == uniqId then
            cacheIndex = i;
            break;
        end
    end

    return cacheIndex;
end

function LSceneArtifact:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_STAR) then
        if (buf.iSubType == STAR_UpgradeResult) then
            
            if buf.bUpgradeType == 0 then
                --加星返回更新
                self:updateAfterUpgrade(buf);
            elseif buf.bUpgradeType == 1 then
                --突破返回更新
                self:updateAfterAdvance(buf);
                if(self.handleBtn) then
                    self.handleBtn:setTouchEnabled(true);
                end
            
            end
            cclog("STAR_UpgradeResult");
        end
    end
end

function LSceneArtifact:updateAfterUpgrade(buf)

    --星星个数
    local starNum = g_lglobal:getAccount():getBagGoodsNumByShopId(self.vStarItemId);

    if starNum > 0 then
        local starUniqId = g_lglobal:getBagGoodsUniqIdByItemId(self.vStarItemId);
        --更新星星数量
        g_lglobal:getAccount():refreshBagItemByUniqId(starUniqId, -1);
    end

    -------更新属性---
    --本地背包缓存索引
    local cacheIndex = self:lGetBagCacheInfoByUniqId(buf.iUpgradeId);
    if cacheIndex ~= -1 then
        local bagInfo = g_lglobal:getAccount():getBagBaseInfo();    --本地背包缓存
        bagInfo.vStarLevel[cacheIndex] = buf.iLevel;
        bagInfo.vProficiency[cacheIndex] = buf.iExp;
        --更新背包本地数据
        g_lglobal:getAccount():overridePartBageDataByIndex(cacheIndex);

    end

    self:lPlayUpgradeAnimation(self:lGetCurStarCount());

--    self:lUpdateInfoByUniqId(self.iCurSelectUniqId);

end

--播放升级动画
function LSceneArtifact:lPlayUpgradeAnimation(level)

    local curSceneNode = clscast(self, "CCNode");   --当前场景节点

    local starImg = clscast(self.pUILayer:getWidgetByName("imgCanUseStarIcon"), "ImageView"); --起始位置

    local starPos = clscast(curSceneNode:convertToNodeSpace(clscast(starImg:getWorldPosition(), "CCPoint")), "CCPoint");

    --神器升级特效
    local imgShengqiBg = clscast(self.pUILayer:getWidgetByName("imgShenqi"), "ImageView");
    local shengqiBgEffect = DNDUiHelper:createCCBEffect('UI_Shengqi_sj.ccbi');
--    shengqiBgEffect:setPositionY(60);
    clscast(shengqiBgEffect, 'DNDSprite'):autoRemoveAnimation(true);
    imgShengqiBg:addNode(clscast(shengqiBgEffect, 'CCNode'));

    self.pShenXingEffect = DNDUiHelper:createCCBEffect('UI_Shengqi_sx.ccbi');
    self.pShenXingEffect:setPosition(starPos);
    curSceneNode:addChild(clscast(self.pShenXingEffect, 'CCNode'));
    self.pShenXingEffect = clscast(self.pShenXingEffect, 'DNDSprite');

    self.pShenXingEffect:runAnimationsForSequenceNamed("a");

    ----移动到回调B
    local moveToCallBackB = function()
        

        --更新信息
        self:lUpdateInfoByUniqId(self.iCurSelectUniqId);

        clscast(self.pShenXingEffect, 'CCNode'):removeFromParentAndCleanup(true);

        --检测神器战力
        g_lglobal:checkPlayerFightArtifact();
--        self.pShenXingEffect = nil;

        -- 完成升星
        self.bPlayingUpgrade = false;
    end

    ----特效回调B
    local effectCallbackB = function()

        self.pShenXingEffect:registerEndHandler(function() end);

        self.pShenXingEffect:setVisible(false);

        local pCallFunc = CCCallFunc:create(moveToCallBackB);
        local pArr = CCArray:create();
        pArr:addObject(pCallFunc);
        local sequence = CCSequence:create(pArr);
        self.pShenXingEffect:runAction(sequence);


    end
    --移动到位置
    local moveToPos = ccp(0,0);

    --移动到回调
    local moveToCallBack = function()
        
        --星星列表
        local listviewStar = clscast(self.pUILayer:getWidgetByName("listviewStar"), "ListView");
        if listviewStar:getItems():count() >= level then
            local pStarTmp = clscast(listviewStar:getItem(level - 1), "Layout");
            moveToPos = clscast(curSceneNode:convertToNodeSpace(clscast(pStarTmp:getWorldPosition(), "CCPoint")), "CCPoint");
        end

        self.pShenXingEffect:setPosition(ccp(moveToPos.x + 15, moveToPos.y + 14));
        self.pShenXingEffect:runAnimationsForSequenceNamed("c");
        self.pShenXingEffect:registerEndHandler(effectCallbackB);
    end

    --特效回调
    local effectCallback = function()

        --星星列表
        local listviewStar = clscast(self.pUILayer:getWidgetByName("listviewStar"), "ListView");
        if listviewStar:getItems():count() >= level then
            local pStarTmp = clscast(listviewStar:getItem(level - 1), "Layout");
            moveToPos = clscast(curSceneNode:convertToNodeSpace(clscast(pStarTmp:getWorldPosition(), "CCPoint")), "CCPoint");
        end

        local move = CCMoveTo:create(0.32, ccp(moveToPos.x + 14, moveToPos.y + 100));
        local pCallFunc = CCCallFunc:create(moveToCallBack);
        local pArr = CCArray:create();
        pArr:addObject(move);
        pArr:addObject(pCallFunc);
        local sequence = CCSequence:create(pArr);
        self.pShenXingEffect:runAction(sequence);

        self.pShenXingEffect:runAnimationsForSequenceNamed("b");
        self.pShenXingEffect:registerEndHandler(function() end);
    end
    self.pShenXingEffect:registerEndHandler(effectCallback);
end

function LSceneArtifact:updateAfterAdvance(buf)
    --更新材料数据
    if self.tCurAdvancedInfo ~= nil then
        --添加item
        for i = 1, 4 do
            if self.tCurAdvancedInfo.uniqId[i] ~= -1 then
                g_lglobal:getAccount():refreshBagItemByUniqId(self.tCurAdvancedInfo.uniqId[i], -1 * self.tCurAdvancedInfo.needItemNum[i]);
            end
        end            
    end

    -------更新属性---
    --本地背包缓存索引
    local cacheIndex = self:lGetBagCacheInfoByUniqId(buf.iUpgradeId);
    if cacheIndex ~= -1 then
        local bagInfo = g_lglobal:getAccount():getBagBaseInfo();    --本地背包缓存
        bagInfo.vStarLevel[cacheIndex] = buf.iLevel;
        bagInfo.vProficiency[cacheIndex] = buf.iExp;
        --更新背包本地数据
        g_lglobal:getAccount():overridePartBageDataByIndex(cacheIndex);

    end

--    self:lUpdateInfoByUniqId(self.iCurSelectUniqId);
    self:lPlayAdvanceAnimation(self:lGetCurStarCount());

    --激活后点亮item
    self:lLightUpItemByUniqId(buf.iUpgradeId);

end

--播放进阶动画
function LSceneArtifact:lPlayAdvanceAnimation(level)

    local curSceneNode = clscast(self, "CCNode");   --当前场景节点

    --开启到的位置
    local openToLevel = level + 3;
    --星星列表
    local listviewStar = clscast(self.pUILayer:getWidgetByName("listviewStar"), "ListView");
    --防止越界
    if listviewStar:getItems():count() >= openToLevel then
        for i = level + 1, openToLevel do
            local pStarTmp = clscast(listviewStar:getItem(i - 1), "Layout");
            if pStarTmp ~= nil then
                local moveToPos = clscast(curSceneNode:convertToNodeSpace(clscast(pStarTmp:getWorldPosition(), "CCPoint")), "CCPoint");
                local unLockEffect = DNDUiHelper:createCCBEffect('UI_Shengqi_js.ccbi');
                if (unLockEffect ~= nil) then
                    unLockEffect:setPosition(ccp(moveToPos.x + 15, moveToPos.y + 15));
                    clscast(unLockEffect, 'DNDSprite'):autoRemoveAnimation(true);
                    curSceneNode:addChild(clscast(unLockEffect, 'CCNode'));
                end
            end
        end
    end

    self:lUpdateInfoByUniqId(self.iCurSelectUniqId);

    --检测神器战力
    g_lglobal:checkPlayerFightArtifact();

    self.bPlayingAdvance = false;

end

function LSceneArtifact:lOnExit()
    --结束新手教学
    if self.iTeachSetp > 0 then
        g_lglobal:setOptionsTeachStep(1);
        self.iTeachSetp = 0;
    end

    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
end 

function LSceneArtifact:lOnEnter()

    local callback = function()
        self:lInitItemList();
    end


    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_ALLBAGDATA, callback));

    g_lglobal:getAccount():getBagData();

--    self:lCheckHasNewTeach();
    --test code
--    self:lPlayUpgradeAnimation(1);

end

--检测新手教学
function LSceneArtifact:lCheckHasNewTeach()
    local lTeachCallBack = function()
        self:lUpdateNewTeachSetp();
        cclog("lTeachCallBack");
    end

    local pCallFunc = CCCallFunc:create(lTeachCallBack);

    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_ARTIFACT and g_lglobal:getOptionsTeachStep() == 2) then

        self.iTeachSetp = 1;

        local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer");
        teachLayer:showTeachConversation(g_lglobal.DEF_NEWTEACH_GUIDE_ARTIFACT, 3, pCallFunc);
        clscast(self, "CCNode"):addChild(teachLayer);


    end
end

--根据uniqId获取神器升星数
function LSceneArtifact:lGetStarLevelByUniqId(uniqId)
    local starLevel = 0; --当前星级
    local curItemLevel = 1; --等级
    --获取物品信息
    local itemInfo = nil;

    --本地背包缓存索引
    local cacheIndex = self:lGetBagCacheInfoByUniqId(uniqId);
    if cacheIndex == -1 then
        return starLevel;
    end

    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();    --本地背包缓存

--    --test
--    bagInfo.vStarLevel[cacheIndex] = 2;
    cclog("curLevel:" .. bagInfo.vStarLevel[cacheIndex]);

    curItemLevel = bagInfo.vStarLevel[cacheIndex];

    itemInfo = g_lglobal:getOriginalGoodsById(bagInfo.vItemId[cacheIndex]);

    --当前级强化信息
    local curEquipInfo = g_lglobal:getEquipmentAttrInfo(curItemLevel, 
                                                          itemInfo.type, 
                                                          itemInfo.quality, 
                                                          itemInfo.role);

    

    --星星
    if curEquipInfo ~= nil then
        starLevel = curItemLevel - curEquipInfo.advanced_level;
    end

    return starLevel;
end

--更新新手教学步骤
function LSceneArtifact:lUpdateNewTeachSetp()
    if self.iTeachSetp <= 0 then
        return;
    end

    local lTeachCallBack = function()
        self:lUpdateNewTeachSetp();
        cclog("lTeachCallBack");
    end

    local pCallFunc = CCCallFunc:create(lTeachCallBack);


    if self.iTeachSetp == 1 then
        --添加箭头
        local panelShengqi = clscast(self.pUILayer:getWidgetByName("Panel_shenqi"), "Layout");
        self.pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
        self.pTeachVector = clscast(self.pTeachVector, 'DNDSprite')
        self.pTeachVector:playRepeat()
        self.pTeachVector:setTag(9999)
        self.pTeachVector:setPosition(ccp(270, -255));
        panelShengqi:addNode(self.pTeachVector, 999);

        self.iTeachSetp = 2;

    elseif self.iTeachSetp == 2 then

        local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer");
        teachLayer:showTeachConversation(g_lglobal.DEF_NEWTEACH_GUIDE_ARTIFACT, 4, pCallFunc);
        clscast(self, "CCNode"):addChild(teachLayer);
        if self.pTeachVector ~= nil then
            self.pTeachVector:setVisible(false);
        end
        self.iTeachSetp = 3;

    elseif self.iTeachSetp == 3 then

        if self.pTeachVector ~= nil then
            self.pTeachVector:setVisible(true);
            self.pTeachVector:setPosition(ccp(-34, -261));
        end
        self.iTeachSetp = 4;

    elseif self.iTeachSetp == 4 then

        local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer");
        teachLayer:showTeachConversation(g_lglobal.DEF_NEWTEACH_GUIDE_ARTIFACT, 5, pCallFunc);
        clscast(self, "CCNode"):addChild(teachLayer);

        if self.pTeachVector ~= nil then
            self.pTeachVector:setVisible(false);
        end
        self.iTeachSetp = 5;

    elseif self.iTeachSetp == 5 then

        g_lglobal:setOptionsTeachStep(1);
        self.iTeachSetp = 0;

        --引导退出不强制
        local backBtn = self.pUILayer:getWidgetByName("btnBack");
        local pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi");
        pTeachVector = clscast(pTeachVector, 'DNDSprite');
        pTeachVector:playRepeat();
        pTeachVector:setTag(9999);
        pTeachVector:setRotation(-90);
        backBtn:addNode(pTeachVector, 999);

    end
end

function LSceneArtifact:lOnArtifactShare(itemId)
    local shareArtifactFun = function()
         g_lglobal:lSdkShareArtifact(itemId);
    end
    local pDelayTime = CCDelayTime:create(1);
    local pCallFunc = CCCallFunc:create(shareArtifactFun);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end

LSceneList[g_lglobal.SCENEID_ARTIFACT] = LSceneArtifact;
-- endregion
