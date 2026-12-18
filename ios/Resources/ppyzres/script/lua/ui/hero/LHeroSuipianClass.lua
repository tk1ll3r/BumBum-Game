LHeroSuipianClass = class("LHeroSuipianClass", function()
    return DNDScene:create(999);
end );

local m = LHeroSuipianClass;
m.pUILayerSuipian = nil;

function LHeroSuipianClass:lOnEnter()

    self.pUILayerSuipian = TouchGroup:create();
    local pLayoutSuipian = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_wai_suipian.json");
    if (pLayoutSuipian ~= nil) then
        self.pUILayerSuipian:addWidget(pLayoutSuipian);
        pLayoutSuipian:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width, DNDUtil:GetWindowSizeInPixels().height));
        -- 这是一个层，不应该再设置位置，不然会导致这个层相对于背景错位
        -- pLayoutSuipian:setPositionX(- DNDUtil:getXEdgeCut());
        -- pLayoutSuipian:setPositionY(- DNDUtil:getYEdgeCut());
        pLayoutSuipian:setTouchEnabled(false);
    end
    -- 获取滚动层容器
    local pScrollViewSuipian = clscast(self.pUILayerSuipian:getWidgetByName('ScrollView_Suipian'), 'ScrollView');
    pScrollViewSuipian:removeAllChildrenWithCleanup(true);
    -- **初始状态应该把列表容器中的所有子节点全部删除
    -- 获取装备碎片模板
    local pPanelSuipian = clscast(self.pUILayerSuipian:getWidgetByName('imgDaojudi'), 'Layout');
    -- **LUA中没有Panel，只有Layout
    pPanelSuipian:setVisible(false);
    -- **隐藏装备碎片模板，并屏蔽触摸事件
    pPanelSuipian:setTouchEnabled(false);

    -- 获取本地背包缓存
    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();
    if bagInfo == nil then
        return;
    end
    -- 遍历整个背包缓存，找出装备碎片以及数量，并显示在列表容器里面,需要注意的是图标在列表容器中的位置需要自己来计算
    local iRow = 0;
    local iColumn = 0;
    local iNum = -1;
    local iLen = bagInfo.vItemId:size();
    local iHeroNum = 0;
    local iGoodsNum = g_lglobal:getOriginalNum();
    for iI = 0, iGoodsNum - 1 do
        -- **C++容器的下标是从0开始的，LUA表的下标是从1开始的
        local pGoods = g_lglobal:getOriginalGoodsIndex(iI);
        if (pGoods.type == 18) then
            iHeroNum = iHeroNum + 1;
        end
    end
    local iScrollHeight = math.ceil(iHeroNum / 2) *(100 + 10) + 20;
    pScrollViewSuipian:setInnerContainerSize(CCSize(795, iScrollHeight));
    for iI = 0, iGoodsNum - 1 do
        -- **C++容器的下标是从0开始的，LUA表的下标是从1开始的
        local pGoods = g_lglobal:getOriginalGoodsIndex(iI);
        if (pGoods.type == 18) then
            local i = pGoods.id;
            -- 计算出当前装备碎片图标在列表容器中的坐标
            iNum = iNum + 1;
            iColumn = iNum % 2;
            iRow =(iNum - iColumn) / 2;
            -- 克隆一个装备碎片模板
            local pSuipian = pPanelSuipian:clone();
            pSuipian:setVisible(true);
            -- 创建图标
            local heroIcon = clscast(UIHelper:seekWidgetByName(pSuipian, "imgKuang"), "ImageView");
            local heroName = clscast(UIHelper:seekWidgetByName(pSuipian, "Label_Heroname"), "Label");
            local suipianIcon1 = clscast(UIHelper:seekWidgetByName(pSuipian, "imgHerozb01"), "ImageView");
            local suipianNum1 = clscast(UIHelper:seekWidgetByName(pSuipian, "nlbItem1"), "LabelAtlas");
            suipianNum1:setStringValue(0);
            local suipianIcon2 = clscast(UIHelper:seekWidgetByName(pSuipian, "imgHerozb02"), "ImageView");
            local suipianNum2 = clscast(UIHelper:seekWidgetByName(pSuipian, "nlbItem2"), "LabelAtlas");
            suipianNum2:setStringValue(0);
            -- 创建英雄图标和名字
            local goods0 = clscast(DNDGoods:create(i, false), 'CCNode');
            goods0:setAnchorPoint(0.5, 0.5);
            -- **将锚点设置在中间
            heroIcon:addNode(goods0);
            heroIcon:setTouchEnabled(false);
            local name = g_lglobal:getOriginalGoodsById(i);
            if (name ~= nil) then
                heroName:setText(name.name);
            end

            -- 在背包缓存中找到对应英雄的第一种装备碎片，并设置碎片图标和数量,如果数量为零则显示为灰色
            local pEquipmentData1 = g_lglobal:getPretendEquipmentDataByPretendId(i);
            local pMergeInfo1 = g_lglobal:getMergeGoodsByTargetId(pEquipmentData1.itemAId);
            if (pMergeInfo1 ~= nil) then
                local iId1 = pMergeInfo1.source_id;
                local iNumber1 = 0;
                for j = 0, iLen - 1 do
                    if (bagInfo.vItemId[j] == iId1) then
                        iNumber1 = bagInfo.vLastNum[j]
                        suipianNum1:setStringValue(iNumber1);
                        break;
                    end
                end
                local goods1 = clscast(DNDGoods:create(iId1, false), 'CCNode');
                goods1:setAnchorPoint(0.5, 0.5)
                -- **将锚点设置在中间
                suipianIcon1:addNode(goods1);
                suipianIcon1:setTouchEnabled(true);
                suipianIcon1:setTag(iId1);
                suipianIcon1:addTouchEventListener(self:lOnIconClick());
                -- 添加装备碎片图标点击事件
                if (iNumber1 == 0) then
                    DNDUiHelper:addColorGray(clscast(suipianIcon1, "CCNode"), true);
                    DNDUiHelper:addColorGray(goods1, true);
                end
            end


            -- 在背包缓存中找到对应英雄的第二种装备碎片数量，并设置碎片图标和数量,如果数量为零则显示为灰色
            local pEquipmentData2 = g_lglobal:getPretendEquipmentDataByPretendId(i);
            local pMergeInfo2 = g_lglobal:getMergeGoodsByTargetId(pEquipmentData2.itemBId);
            if (pMergeInfo2 ~= nil) then
                local iId2 = pMergeInfo2.source_id;
                local iNumber2 = 0;
                for k = 0, iLen - 1 do
                    if (bagInfo.vItemId[k] == iId2) then
                        iNumber2 = bagInfo.vLastNum[k]
                        suipianNum2:setStringValue(iNumber2);
                        break;
                    end
                end
                local goods2 = clscast(DNDGoods:create(i + 6000, false), 'CCNode');
                goods2:setAnchorPoint(0.5, 0.5)
                -- **将锚点设置在中间
                suipianIcon2:addNode(goods2);
                suipianIcon2:setTouchEnabled(true);
                suipianIcon2:setTag(iId2);
                suipianIcon2:addTouchEventListener(self:lOnIconClick());
                -- 添加装备碎片图标点击事件
                if (iNumber2 == 0) then
                    DNDUiHelper:addColorGray(clscast(suipianIcon2, "CCNode"), true);
                    DNDUiHelper:addColorGray(goods2, true);
                end
            end

            -- 添加到滚动层容器
            local iX = 1 + iColumn *(390 + 8) + 390 / 2;
            local iY = 10 + iRow *(100 + 10) + 100 / 2 - 100;
            pSuipian:setPosition(ccp(iX, iScrollHeight - 100 - 10 - iY));
            pScrollViewSuipian:addChild(pSuipian);
        end
    end
    -- end for

    pScrollViewSuipian:setVisible(true);
    pScrollViewSuipian:setTouchEnabled(true);
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayerSuipian, 2);

end

-- 图标点击回调函数
function LHeroSuipianClass:lOnIconClick()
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

function LHeroSuipianClass:lOnExit()

end