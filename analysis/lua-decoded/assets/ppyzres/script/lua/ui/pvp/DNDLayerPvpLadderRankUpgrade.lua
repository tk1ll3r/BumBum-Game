-- region DNDLayerPvpLadderRankUpgrade.lua
-- Author : mw
-- Date   : 2016/2/24
-- 天梯战阶升级
DNDLayerPvpLadderRankUpgrade = class("DNDLayerPvpLadderRankUpgrade", function()
    return DNDScene:create();
end )
local m = DNDLayerPvpLadderRankUpgrade;
-- 消息列表
m.tMsgUuid = { }
m.iMyLevel = 0;

function DNDLayerPvpLadderRankUpgrade:lInit(iIntegral)
    self.iIntegral = iIntegral
    self.tCurrentData = g_lglobal.lGetPvpLadderUpdateInfo(iIntegral)
    self.iMyLevel = g_lglobal.lGetKingPhasesLevel(iIntegral);
    if (self.tCurrentData == nil) then
        return 
    end

    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_PVP_20tianti4_up.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else
        return
    end
    self._pUILayer = lpUILayer
    self._pLayer = lpLayer
    self._pBtnClose = _.getButtonByName(lpLayer, 'btnQueding')

    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)
    self.lpUILayer = lpUILayer
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
    return false
end

function DNDLayerPvpLadderRankUpgrade:lOnEnter()
    local pImg9 = self.lpUILayer:getWidgetByName('img9')
    local ainmation = DNDAnimation:create(clscast(pImg9, 'CCNode'))
    ainmation:easebackout()
    self.animation = ainmation
    self.animation:retain()
    _.bindEvent(self._pBtnClose, self:lOnCloseBtnTouch())

    local el_icon = _.getImageViewByName(self._pLayer, 'imgPVPcup_icon')
    local el_lv = _.getLabelAtlasByName(self._pLayer, 'nlbZZlevel')
    local el_fntLv = _.getLabelBMFontByName(self._pLayer, 'fntLv')
    local el_txtPVPcup_jifen = _.getLabelByName(self._pLayer, 'txtPVPcup_jifen')
    -- local el_txtJiangpaiLab    = _.getLabelByName(self._pLayer,'txtJiangpaiLab')
    local attrEl = { }
    for i = 1, 5 do
        attrEl[i] = _.getPanelByName(self._pLayer, 'Panel_shuxing' .. i)
        _.setVisible(attrEl[i], false)
    end

    local lv = self.tCurrentData.level % 3
    if (lv == 0) then
        lv = 3
    end
    el_icon:setOpacity(0);
    local effInfo = g_lglobal.lGetKingPvpDataByLevel(self.iMyLevel);
    if effInfo then
        local effect = DNDUiHelper:createCCBEffect(effInfo.eff_normal);
        clscast(effect, 'CCNode'):setScale(0.5);
        el_icon:removeAllNodes();
        el_icon:addNode(clscast(effect, 'CCNode'));
    end

    _.setStringValue(el_lv, lv)
    if self.tCurrentData.level == 22 then
        _.getImageViewByName(self._pLayer, 'imgPVPcup_level'):setVisible(false);
        el_lv:setVisible(false);
    end
    _.setText(el_fntLv, self.tCurrentData.name)
    _.setVisible(el_fntLv, true)
    local tpl = _.getStringValue(el_txtPVPcup_jifen)
    _.setText(el_txtPVPcup_jifen, string.format(tpl, self.iIntegral))

    local modeLevel = math.floor((self.tCurrentData.level - 1)/3)
    modeLevel = modeLevel * 3 + 1;

    local goodsNum = g_lglobal:getOriginalNum();
    local goodsMode = nil;
    for i = 0, goodsNum - 1 do
        local goods = g_lglobal:getOriginalGoodsIndex(i);
        if (goods.type == g_lglobal.tConstant.ITEM_TYPE_MEDAL) and goods.advanced_level == modeLevel then
            goodsMode = goods;
            break;
        end
    end

    local attrInfo = nil;
    if goodsMode then
        attrInfo = g_lglobal:getEquipmentAttrInfo2(modeLevel, goodsMode.type, goodsMode.quality)
    end

    if (attrInfo ~= nil) then
        local position = { CCPoint(-310, - 117), CCPoint(-15, - 117), CCPoint(-310, - 148), CCPoint(-15, - 148),  CCPoint(-310, -179), CCPoint(-15, - 179) }
        local arrEl = { }
        if (attrInfo.hp > 0) then
            local el_nlbShuxingVal = _.getLabelByName(attrEl[1], 'nlbShuxingVal')
            _.setText(el_nlbShuxingVal,(attrInfo.hp * 0.01) .. '%')
            table.insert(arrEl, attrEl[1])
        end
        if (attrInfo.attack > 0) then
            local el_nlbShuxingVal = _.getLabelByName(attrEl[2], 'nlbShuxingVal')
            _.setText(el_nlbShuxingVal,(attrInfo.attack * 0.01) .. '%')
            table.insert(arrEl, attrEl[2])
        end
        if (attrInfo.defend > 0) then
            local el_nlbShuxingVal = _.getLabelByName(attrEl[3], 'nlbShuxingVal')
            _.setText(el_nlbShuxingVal,(attrInfo.defend * 0.01) .. '%')
            table.insert(arrEl, attrEl[3])
        end
        if (attrInfo.crit > 0) then
            local el_nlbShuxingVal = _.getLabelByName(attrEl[4], 'nlbShuxingVal')
            _.setText(el_nlbShuxingVal,(attrInfo.crit * 0.01) .. '%')
            table.insert(arrEl, attrEl[4])
        end
        if (attrInfo.crit_rate > 0) then
            local el_nlbShuxingVal = _.getLabelByName(attrEl[5], 'nlbShuxingVal')
            _.setText(el_nlbShuxingVal,(attrInfo.crit_rate * 0.01) .. '%')
            table.insert(arrEl, attrEl[5])
        end

        local len = table.length(arrEl)
        for i = 1, len do
            _.setVisible(arrEl[i], true)
            arrEl[i]:setPosition(position[i])
        end
    end

    -- 分享
    self:lFbShare();
    --[[tpl = _.getStringValue(el_txtJiangpaiLab)
    local data = g_lglobal:getBoxGoodsByBoxID(self.tCurrentData.box_id)
    data = string.split(data, ',')
    if (table.length(data) == 2) then
        num = tonumber(data[2])
            _.setText(el_txtJiangpaiLab,string.format( tpl, num) )
    end]]
end

function DNDLayerPvpLadderRankUpgrade:lOnExit()
    if (self.animation ~= nil) then
        self.animation:autorelease()
    end
end

function DNDLayerPvpLadderRankUpgrade:lOnNetRecv(buf)
end

-- 关闭按钮回调
function DNDLayerPvpLadderRankUpgrade:lOnCloseBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if (self.animation) then
                self.animation:hide()
            end
            _.scheduleOnce(self, self:close(), 0.1)
        end
    end
end

-- 删除自己
function DNDLayerPvpLadderRankUpgrade:close()
    return function()
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end


function DNDLayerPvpLadderRankUpgrade:lFbShare()
    -- 分享按钮
    local pImgFbshare = _.getImageViewByName(self._pLayer, 'imgFbshare')
    pImgFbshare:setVisible(false)

    --触发战阶提升分享事件
    local iMainType = g_lglobal.tConstant.FB_MAINTYPE_ZJ
    local iSubType = self.tCurrentData.level
    local targetVal = g_lglobal.tConstant.FB_VAL_DAYSHARE
    local shareType = g_lglobal.tConstant.FB_SHARE_TYPE_6
    g_lglobal:lCheckShowSdkShare(iMainType, iSubType, targetVal, shareType, pImgFbshare)
end
-- endregion
