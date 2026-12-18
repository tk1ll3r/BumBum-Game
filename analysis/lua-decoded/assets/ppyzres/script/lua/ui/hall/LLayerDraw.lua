-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/12
-- 此文件由[BabeLua]插件自动生成

LLayerDraw = class('LLayerDraw', function() return { }; end);

function LLayerDraw:lDrawOKShow(object, iType)
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_tishilan_fajiang.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end

    local tAwardShopId = { 0, 0 };
    local tAwardNum = { 0, 0 };
    local j = 1;
    local AwardInfo = nil;
    local iLen = g_lglobal:getBoxInfoNum();

    --    int iItemId;
    --    int iCount;
    if (iType == 0) then
        AwardInfo = g_lglobal:getPvpAwardInfo(object.iRankLevel);
        if (AwardInfo ~= nil) then
            iLen = g_lglobal:getBoxInfoNum();
            for i = 0, iLen - 1 do
                local boxInfo = g_lglobal:getBoxInfo(i);
                if (boxInfo ~= nil) then
                    if (boxInfo.iBoxId == AwardInfo.box_id) then
                        tAwardShopId[j] = boxInfo.iItemId;
                        tAwardNum[j] = boxInfo.iCount;
                        j = j + 1;
                        if (j == 3) then
                            break;
                        end
                    end
                end
            end
        end
    elseif (iType == 1) then
        AwardInfo = g_lglobal:getRankAwardInfo(object.iRankNum);
        if (AwardInfo ~= nil) then
            iLen = g_lglobal:getBoxInfoNum();
            for i = 0, iLen - 1 do
                local boxInfo = g_lglobal:getBoxInfo(i);
                if (boxInfo ~= nil) then
                    if (boxInfo.iBoxId == AwardInfo.iBoxId) then
                        tAwardShopId[j] = boxInfo.iItemId;
                        tAwardNum[j] = boxInfo.iCount;
                        j = j + 1;
                        if (j == 3) then
                            break;
                        end
                    end
                end
            end
        end
    end

    local pListViewA = pUILayer:getWidgetByName('ListView');
    local pListViewB = pUILayer:getWidgetByName('ListViewB');

    local n = 0;
    for i = 1, 2 do
        if (tAwardNum[i] ~= 0) then
            if (tAwardShopId[i] == 920) then
                if (iType == 0) then object:addPveCoin(tAwardNum[i]); end;
            end

            --            elseif (tAwardShopId[i] == 27) then
            --                local pDiamond = pUILayer:getWidgetByName("panelDiamond");
            --                local pItem = pDiamond:clone();
            --                local pNum = pItem:getChildByName("labNum");
            --                clscast(pNum, 'Label'):setText(string.format("x%d", tAwardNum[i]));
            --                pItem:setVisible(true);
            --                clscast(pListViewB, 'ListView'):pushBackCustomItem(pItem);
            --            elseif (tAwardShopId[i] == 26) then
            --                local pGold = pUILayer:getWidgetByName("panelGold");
            --                local pItem = pGold:clone();
            --                local pNum = pItem:getChildByName("labNum");
            --                clscast(pNum, 'Label'):setText(string.format(x "%d", tAwardNum[i]));
            --                pItem:setVisible(true);
            --                clscast(pListViewB, 'ListView'):pushBackCustomItem(pItem);
            --            else
            local pListItemTpl = pUILayer:getWidgetByName("panelListItemTpl");
            local pItem = pListItemTpl:clone();
            pItem:setVisible(true);
            local pTxtName = pItem:getChildByName("labName");
            local pImgPrize = pItem:getChildByName("imgGoods");
            local pTxtNum = pItem:getChildByName("labNum");
            local goods = g_lglobal:getOriginalGoodsById(tAwardShopId[i]);
            clscast(pTxtName, 'Label'):setText(goods.name);
            clscast(pTxtNum, 'Label'):setText(string.format("x%d", tAwardNum[i]));
            --钻石增加的日志监控
            self:lLogAddItem(tAwardShopId[i],tAwardNum[i]);
            --钻石增加的日志监控
            local goodsIcon = DNDGoods:create(tAwardShopId[i]);
            pImgPrize:setOpacity(0);
            clscast(pImgPrize, 'CCNode'):addNode(clscast(goodsIcon, 'CCNode'));
            clscast(pListViewA, 'ListView'):pushBackCustomItem(pItem);
            n = n + 1;
            --            end
        end
    end
    if (n == 1) then
        pListViewA:setPositionX(pListViewA:getPositionX() + 220);
    elseif (n == 2) then
        pListViewA:setPositionX(pListViewA:getPositionX() + 140);
    end

    local pStart = ActionManager:shareManager():getActionByName('UI_tishilan_fajiang.json', 'onEnter');
    pStart:play();

    local pTitle = pUILayer:getWidgetByName('Image_5');
    pTitle:setZOrder(2);

    local loadEff = function()
        local pEffWrap = pUILayer:getWidgetByName('panelEffect');
        local effectLevelC = DNDSprite:create();
        DNDUiHelper:createCCBEffect("UI_Shengji_C.ccbi", effectLevelC);
        effectLevelC:playRepeat();
        effectLevelC:setScale(0.85);
        pEffWrap:addNode(effectLevelC);
        pEffWrap:setZOrder(0);
    end

    local pDelayTime = CCDelayTime:create(0.3);
    local pCallFunc = CCCallFunc:create(loadEff);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(object, 'CCNode'):runAction(pSequence);

    local onOkBtn = function(pSend, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local pStart = ActionManager:shareManager():getActionByName('UI_tishilan_fajiang.json', 'onExit');
            pStart:play();
            local removeNode = function()
                clscast(object, "CCNode"):removeChildByTag(101, true);
            end
            local pDelayTime = CCDelayTime:create(0.3);
            local pCallFunc = CCCallFunc:create(removeNode);
            local arr = CCArray:create();
            arr:addObject(pDelayTime);
            arr:addObject(pCallFunc);
            local pSequence = CCSequence:create(arr);
            clscast(object, 'CCNode'):runAction(pSequence);

        end
    end
    local okBtn = pUILayer:getWidgetByName("btn0");
    okBtn:addTouchEventListener(onOkBtn);


    ---------------------------------------- 导入UI ----------------------------------------
    local pLNode = clscast(object, "CCNode");
    pLNode:addChild(pUILayer, 101, 101);

end
function LLayerDraw:lLogAddItem(logItemId,num)
      g_lglobal:lLogItemNumChange(logItemId,num,0,"",g_lglobal:getNowSceneTag());
end
-- endregion
