-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/9/5
-- 此文件由[BabeLua]插件自动生成
LLayerVipReward = class('LLayerVipReward', function() return { }; end);

local m = LLayerVipReward;
m.iMaxVip = 0;

function LLayerVipReward:lShowVipDraw(object, vipStar, vipEnd, isPushYk)
    if (vipStar < 0) or(vipStar > vipEnd) then
        return;
    end
    local pData = LLayerVipReward.new();
    pData.iMaxVip = vipEnd;
    cclog("show ..............1");
    pData:lShowVip(object, vipStar, isPushYk);
end


function LLayerVipReward:lShowVip(object, vipLv, isPushYk)
    cclog("show ..............2");
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_tishilan_VIP.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        pUILayer:addWidget(pLayout);
    end
    self:lAnima(pLayout);

    local vipTxt = _.getLabelBMFontByName(pLayout, 'fntVip');
    local vipImag = _.getImageViewByName(pLayout, 'imgVip');

    vipTxt:setText(string.format(g_lglobal:getClientText("E_VIP_TITLR"), vipLv));
    local pth = string.format("imgVip%02d.png", vipLv)
    vipImag:loadTexture(pth, UI_TEX_TYPE_PLIST);

    local boxInfo = { };
    local vipInfo = g_lglobal:getVipInfo(vipLv);
    if vipInfo == nil then return; end

    if (vipInfo.winId > 0) then
        boxInfo.iItemId = vipInfo.winId;
        boxInfo.iCount = 1;
    else
        local a, b = self:lGetBoxData(vipInfo.freeBox);
        boxInfo.iItemId = a;
        boxInfo.iCount = b;
    end

    local item = self:lCreateBoxInfoItem(boxInfo, pUILayer);

    local pList = _.getListViewByName(pLayout, 'ListView');
    pList:pushBackCustomItem(item);

    local size = pList:getSize();
    pList:setPositionX(pList:getPositionX() + size.width * 0.5 - 62);


    -- 特效
    local loadEff = function()
        if (pUILayer ~= nil) then
            local pEffWrap = pUILayer:getWidgetByName('panelEffect');
            if (pEffWrap ~= nil) then
                local effectLevelC = DNDSprite:create();
                DNDUiHelper:createCCBEffect("ui_shengji_c.ccbi", effectLevelC);
                effectLevelC:playRepeat();
                effectLevelC:setScale(0.85);
                pEffWrap:addNode(effectLevelC);
                pEffWrap:setZOrder(0);
                pEffWrap:setVisible(true);
            end
        end
    end

    local pDelayTime = CCDelayTime:create(0.3);
    local pCallFunc = CCCallFunc:create(loadEff);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(pUILayer, 'CCNode'):runAction(pSequence);


    local onBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        pUILayer:removeFromParentAndCleanup(true);
        self:lNexDraw(object, vipLv, isPushYk);
        pSend:setTouchEnabled(false);
        pSend:setBright(false);
    end

    local pBtn = _.getButtonByName(pLayout, 'btn0');
    pBtn:addTouchEventListener(onBtn);
    pBtn:setTouchEnabled(true);

    local pLNode = clscast(object, "CCNode");
    pLNode:addChild(pUILayer, 101, 9990);

end


function LLayerVipReward:lGetBoxData(boxId)
    local l = g_lglobal:getBoxInfoNum();
    for j = 0, l - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if (box.iBoxId == boxId) then
                local goods = g_lglobal:getOriginalGoodsById(box.iItemId);
                if (goods ~= nil) then
                    if (goods.role == 0) or(goods.role == job) then
                        return goods.id, box.iCount;
                    end
                end
            end
        end
    end
    return 0, 0;
end


-- 创建一个宝箱信息的奖励
function LLayerVipReward:lCreateBoxInfoItem(boxInfo, pPenlen)
    local pListItemTpl = pPenlen:getWidgetByName("panelListItemTpl");
    if (pListItemTpl == nil) then return nil; end;

    local pItem = pListItemTpl:clone();
    pItem:setVisible(true);
    local pTxtName = pItem:getChildByName("labName");
    local pImgPrize = pItem:getChildByName("imgGoods");
    local pTxtNum = pItem:getChildByName("labNum");
    local goods = g_lglobal:getOriginalGoodsById(boxInfo.iItemId);
    clscast(pTxtName, 'Label'):setText(goods.name);
    DNDUiHelper:setFontColorByQuality(pTxtName, goods.border);
    clscast(pTxtNum, 'Label'):setText(string.format("x%d", boxInfo.iCount));

    local goodsIcon = DNDGoods:create(boxInfo.iItemId);
    pImgPrize:setOpacity(0);
    clscast(pImgPrize, 'CCNode'):addNode(clscast(goodsIcon, 'CCNode'));
    return pItem;
end


function LLayerVipReward:lAnima(pLayout)
    local pPanlen = _.getPanelByName(pLayout, 'imgMBdi');
    local ainmation = DNDAnimation:create(clscast(pPanlen, 'CCNode'));
    ainmation:easebackout();
end

function LLayerVipReward:lNexDraw(object, vipLv, isPushYk)
    if (vipLv + 1) > self.iMaxVip then
        if (isPushYk == true) then
            LLayerYk:lShowYKDraw(object);
        end
        return;
    else
        vipLv = vipLv + 1;
    end

    self:lShowVip(object, vipLv, isPushYk);
end


-- endregion
