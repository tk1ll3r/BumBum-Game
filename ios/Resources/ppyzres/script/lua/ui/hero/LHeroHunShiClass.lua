LHeroHunShiClass = class("LHeroHunShiClass", function()
    return DNDScene:create(999);
end );

local m = LHeroHunShiClass;
m.pUILayerHunshi = nil;

function LHeroHunShiClass:lOnEnter()

    self.pUILayerHunshi = TouchGroup:create();
    local pLayoutHunshi = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_wai_hunshi.json");
    if (pLayoutHunshi ~= nil) then
        self.pUILayerHunshi:addWidget(pLayoutHunshi);
        pLayoutHunshi:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width, DNDUtil:GetWindowSizeInPixels().height));
        -- 这是一个层，不应该再设置位置，不然会导致这个层相对于背景错位
        -- pLayoutHunshi:setPositionX(- DNDUtil:getXEdgeCut());
        -- pLayoutHunshi:setPositionY(- DNDUtil:getYEdgeCut());
        pLayoutHunshi:setTouchEnabled(false);
    end
    -- 获取滚动层容器
    local pScrollViewHunshi = clscast(self.pUILayerHunshi:getWidgetByName('ScrollView_Hunshi'), 'ScrollView');
    pScrollViewHunshi:removeAllChildrenWithCleanup(true);
    -- **初始状态应该把列表容器中的所有子节点全部删除
    -- 获取魂石模板
    local pPanelHunshi = clscast(self.pUILayerHunshi:getWidgetByName('Panel_Hunshi'), 'Layout');
    -- **LUA中没有Panel，只有Layout
    pPanelHunshi:setVisible(false);
    -- **隐藏魂石模板，并屏蔽触摸事件
    pPanelHunshi:setTouchEnabled(false);

    -- 获取本地背包缓存
    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();
    if bagInfo == nil then
        return;
    end

    -- 遍历整个背包缓存，找出魂石以及数量，并显示在列表容器里面,需要注意的是图标在列表容器中的位置需要自己来计算
    local iRow = 0;
    local iColumn = 0;
    local iNum = -1;
    local iLen = bagInfo.vItemId:size();
    local iGoodsNum = g_lglobal:getOriginalNum();
    local iHeroNum = 0;
    for iI = 0, iGoodsNum - 1 do
        -- **C++容器的下标是从0开始的，LUA表的下标是从1开始的
        local pGoods1 = g_lglobal:getOriginalGoodsIndex(iI);
        if (pGoods1.type == 18) then
            iHeroNum = iHeroNum + 1;
        end
    end
    local iScrollHeight = math.ceil(iHeroNum / 7) *(100 + 10) + 20;
    pScrollViewHunshi:setContentSize(CCSize(795, iScrollHeight))
    for iI = 0, iGoodsNum - 1 do
        -- **C++容器的下标是从0开始的，LUA表的下标是从1开始的
        local pGoods = g_lglobal:getOriginalGoodsIndex(iI);
        if (pGoods.isChip == true) then
            if (pGoods.type == 23) then
                local i = pGoods.id;
                -- 计算出当前魂石图标在列表容器中的坐标
                iNum = iNum + 1;
                iColumn = iNum % 7;
                iRow =(iNum - iColumn) / 7;
                -- 克隆一个魂石模板
                local pHunshi = pPanelHunshi:clone();
                pHunshi:setVisible(true);
                pHunshi:setTouchEnabled(true);
                -- 创建物品图标
                local itemIcon = clscast(UIHelper:seekWidgetByName(pHunshi, "imgHunshi"), "ImageView")
                local goods = clscast(DNDGoods:create(i, false), 'CCNode');
                goods:setAnchorPoint(0.5, 0.5)
                -- **将锚点设置在中间
                itemIcon:addNode(goods);
                itemIcon:setTouchEnabled(true);
                itemIcon:setTag(i);
                itemIcon:addTouchEventListener(self:lOnIconClick());
                -- 添加魂石图标点击事件

                -- 遍历背包缓存，找到对应物品的数量，如果数量为0，显示为灰色
                local numberLab = clscast(UIHelper:seekWidgetByName(pHunshi, "Label_hunshishu"), "Label");
                numberLab:setText("x0");
                local iNumber = 0;
                for j = 0, iLen - 1 do
                    if (bagInfo.vItemId[j] == i) then
                        iNumber = bagInfo.vLastNum[j];
                        local strNum = string.format("x%d", iNumber);
                        -- **格式化字符串
                        numberLab:setText(strNum);
                        break;
                    end
                end
                if (iNumber == 0) then
                    DNDUiHelper:addColorGray(clscast(pHunshi, "CCNode"), true);
                    DNDUiHelper:addColorGray(goods, true);
                end

                -- 添加到滚动层容器
                local iX = 10 + iColumn *(102 + 8)
                local iY = 10 + iRow *(128 + 11)
                pHunshi:setPosition(ccp(iX, iScrollHeight - 50 - iY));
                -- 魂石模板为102*128,8为列间距，11为行间距,其中296=435-128-11为调节在滚动层中的Y坐标而计算出的值（435为滚动层高度）
                pScrollViewHunshi:addChild(pHunshi);
            end
        end
    end
    pScrollViewHunshi:setVisible(true);
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayerHunshi, 2);

    return false;
end

-- 图标点击回调函数
function LHeroHunShiClass:lOnIconClick()
    return function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            -- 这个条件很重要，表示点击事件结束后才做后面的任务，如果不加这个条件，在接触到按钮的一瞬间就会做后面的任务
            local currentSelectIcon = clscast(pSend, 'ImageView');
            -- **下面是弹出物品出处的接口，已经写好，直接使用
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setParamA(currentSelectIcon:getTag());
            pGotoParams:setTaskId(1);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_MERGE, pGotoParams);
        end
    end
end

function LHeroHunShiClass:lOnExit()
    return;
end