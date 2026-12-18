-- region LDNDPVEMapItem.lua
-- Author : wm
-- Date   : 2016/1/11
LDNDPVEMapItem = class("LDNDPVEMapItem", function()
    return DNDPVEMapItem:create()

end )

m.pLayer = nil
m.pStarHelp = nil


function LDNDPVEMapItem:lOnEnter()
    self.pLayer = clscast(self:getPLayout(), "Layout")
    if nil == self.pLayer then return end

    self.pStarHelp = _.getImageViewByName(self.pLayer, 'imgShuju')
    self:lShowStarHelp(false)

    local btnStarHelp = _.getButtonByName(self.pLayer, 'btnStarHelp')
    local mapInfo = g_lglobal:getBattleGlobal():getCurrMapInfo()

    if nil ~= mapInfo and mapInfo.type ~= DEF_MAP_TYPE_EXERCISE then
        _.bindEvent(btnStarHelp, self:lOnBtnStarHelpClick())
        self:lInitStarHelp(mapInfo)
    else
        btnStarHelp:setVisible(false)
    end

    local buyCardWrap = _.getImageViewByName(self.pLayer, 'imgxiaohaodi_0')

    local buyCardBtn = _.getButtonByName(buyCardWrap, 'btnBuyCard')
    _.setVisible2(buyCardBtn, false)
    if (buyCardWrap ~= nil and buyCardWrap:isVisible()) then
        local buyCardBtn = _.getButtonByName(buyCardWrap, 'btnBuyCard')
        _.setVisible2(buyCardBtn, true)
        self.pCardNum = _.getLabelByName(buyCardWrap, 'txtTiLi_0')
        _.bindEvent(buyCardBtn, self:lOnBuyCardBtnTouch());
    end

    self:lAddEffect();
end

function LDNDPVEMapItem:lInitStarHelp(mapInfo)
    -- MAPEXTRAINFO*
    local extraInfo = g_lglobal:getMapExtraInfoByMapId(mapInfo.id)
    if nil == extraInfo then return end

    local pLabStar2 = _.getLabelByName(self.pLayer, 'txtzi_2star')
    local pLabStar3 = _.getLabelByName(self.pLayer, 'txtzi_3star')

    local iHPPercent = extraInfo.towStarHp / 100
    local str2 = pLabStar2:getStringValue()
    pLabStar2:setText(string.format(str2, iHPPercent))
    local str3 = pLabStar3:getStringValue()
    pLabStar3:setText(string.format(str3, extraInfo.fullStarRound))
end

function LDNDPVEMapItem:lOnBtnStarHelpClick()
    return function(pSender, eventType)
        if eventType == TOUCH_EVENT_BEGAN then
            self:lShowStarHelp(true)
        elseif eventType == TOUCH_EVENT_ENDED then
            self:lShowStarHelp(false)
        elseif eventType == TOUCH_EVENT_CANCELED then
            self:lShowStarHelp(false)
        end
    end
end

function LDNDPVEMapItem:lOnBuyCardBtnTouch()
    return function(pSender, eventType)
        local shopType = 19
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog('LDNDPVEMapItem:lOnBuyCardBtnTouch')
            local priceInfo = g_lglobal.lGetGoodsPriceInfo(GOODS_SDCARD_ID, shopType)
            if (priceInfo ~= nil) then
                local price = 0
                local currencyType = 0
                if (priceInfo.costUseTickets > 0) then
                    price = priceInfo.costUseTickets
                    currencyType = 1
                else
                    price = priceInfo.costUseGold
                end

                local t = { }
                t.buyId = priceInfo.id
                t.iItemId = GOODS_SDCARD_ID
                t.iGoodsNum = 1
                t.iOriginalGold = price
                t.iDiscountGold = 0
                t.iGoldType = currencyType
                t.iBuyTimes = 100
                t.buyType = shopType
                local node = LLayerBuyGoods.new()
                node.iParent = self
                node:lSetData(t)
                local pLNode = clscast(self, "CCNode")
                pLNode:addChild(clscast(node, 'CCNode'))

            end
        end
    end
end

function LDNDPVEMapItem:lShowStarHelp(isShow)
    if nil ~= self.pStarHelp then
        self.pStarHelp:setVisible(isShow)
        self.pStarHelp:setScale(isShow and 1 or 0)
    end
end

-- 购买回调方法
function LDNDPVEMapItem:lBuyOk2(data)
    local label = _.getLabelByName(self.pLayer, 'txtTiLi_0')
    local num = label:getStringValue()
    num = tonumber(num) + data.iTime
    label:setText(num)
    if (num <= 0) then
        _.setColor(label, g_lglobal.tConstant.COLOR_RED)

    else
        _.setColor(label, g_lglobal.tConstant.COLOR_WHITE)
    end

end

function LDNDPVEMapItem:lAddEffect()
    if g_lglobal:getAccount():getPveProgress(1) == 1 and g_lglobal.pveyd == true then
        g_lglobal.pveyd = false;

        local params = g_lglobal:getGotoSceneParams();
        if (params == nil) then return; end
        if params.paramA > 0 then
            local btn = _.getButtonByName(self.pLayer, 'btnChuang');
            local pTeachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi");
            pTeachVector = clscast(pTeachVector, 'DNDSprite');
            pTeachVector:playRepeat();
            btn:addNode(pTeachVector);
        end
    end
end
