-- region LDNDLayerGoddessBlessing.lua
-- Author : mw
-- Date   : 2015/8/11
-- 祝福女神
LDNDLayerGoddessBlessing = class("LDNDLayerGoddessBlessing", function()
    return DNDScene:create()
end )
local m = LDNDLayerGoddessBlessing
m.tGoddessData = { }
m.fnCallback = function() end
m.tMsgUuid = { };
m.pLayout = nil;

function LDNDLayerGoddessBlessing:lSetTgoddessData(data)
    if (data ~= nil) then
        self.tGoddessData = data
    end
end

function LDNDLayerGoddessBlessing:lSetFnCallback(cb)
    if (type(cb) == 'function') then
        self.fnCallback = cb
    end
end

function LDNDLayerGoddessBlessing:lInit()
    self.aHeroItemIndex = { }
    self.hasHeroNum = 0
    self.iGoddessId = self.tGoddessData['shopItemId']
    self.vBlessingData = g_lglobal.getNormalBlessingData(self.iGoddessId)
    self.blessingData = g_lglobal.getHeroBlessingData(self.iGoddessId)
    self.iBlessingLoveNumber = g_lglobal.tConfig.BLESSINGGODDESSNUMBER
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Gonghui_nvshen2_Zhufu.json")
    if (lpLayer ~= nil and self.iGoddessId > 0) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
        self.pLayout = lpLayer;
    else
        return false
    end

    -- 礼物宝箱
    self._pImgPrizeBoxes = { }
    self._pImgPrizeBoxes[1] = _.getImageViewByName(lpLayer, 'effBox0')
    self._pImgPrizeBoxes[2] = _.getImageViewByName(lpLayer, 'effBox1')
    self._pImgPrizeBoxes[3] = _.getImageViewByName(lpLayer, 'effBox2')
    self._pImgPrizeBoxes[4] = _.getImageViewByName(lpLayer, 'effBox3')

    -- 今日爱心值
    self._pLabLoveNumber = _.getLabelByName(lpLayer, 'alabActive')
    local num = self.tGoddessData['todayExp']
    if (num == nil) then
        num = 0
    end
    _.setText(self._pLabLoveNumber, num)
    -- 公会祝福人数
    self._pLabBlessingNumber = _.getLabelByName(lpLayer, 'alabActive2')
    _.setText(self._pLabBlessingNumber, self.tGoddessData['playerNum'])
    -- 普通、钻石、精心祝福
    self.pImgBlessing = { }
    self.pImgBlessing[1] = _.getImageViewByName(lpLayer, 'imgMobai1')
    self.pImgBlessing[2] = _.getImageViewByName(lpLayer, 'imgMobai2')
    self.pImgBlessing[3] = _.getImageViewByName(lpLayer, 'imgMobai3')
    -- 英雄祝福
    self._pImgHeroBoxes = { }
    self._pImgHeroBoxes[1] = _.getImageViewByName(lpLayer, 'imgheroiocn0')
    self._pImgHeroBoxes[2] = _.getImageViewByName(lpLayer, 'imgheroiocn1')
    self._pImgHeroBoxes[3] = _.getImageViewByName(lpLayer, 'imgheroiocn2')
    self._pImgHeroBoxes[4] = _.getImageViewByName(lpLayer, 'imgheroiocn3')
    -- 拥有英雄的数量
    self._pLabHeroNumber = _.getLabelByName(lpLayer, 'labHavaNumber')
    self._pLabAddExp = _.getLabelByName(lpLayer, 'labAddExp')
    self._pLabAddContribution = _.getLabelByName(lpLayer, 'labAddContribution')
    self._pImgHeroPrizeIcon = _.getImageViewByName(lpLayer, 'imgHeroPrize')
    self._pFntHeroPrizeNum = _.getLabelBMFontByName(lpLayer, 'fntHeroPrize')
    -- 祝福按钮
    self.pBtnBlessing = _.getButtonByName(lpLayer, 'btnXiugai')
    -- 关闭按钮
    self._pBtnClose = _.getButtonByName(lpLayer, 'btnClose')

    -- 星星模板
    self._pImgStarBgTpl = _.getImageViewByName(lpLayer, 'imgXingdiTpl')
    self._pPanelStarTpl = _.getPanelByName(lpLayer, 'panelStarTpl')
    _.setVisible( { self._pImgStarBgTpl, self._pPanelStarTpl }, false)

    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)
    self._pLpLayer = lpLayer
    self.lpUILayer = lpUILayer
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
end
function LDNDLayerGoddessBlessing:lOnEnter()

    local pImg9 = self.lpUILayer:getWidgetByName('imgGHshenqingdi')
    local ainmation = DNDAnimation:create(clscast(pImg9, 'CCNode'))
    ainmation:easebackout()
    ainmation:retain()
    self.animation = ainmation
    _.bindEvent(self._pBtnClose, self:lOnCloseBtnTouch())

    -- 祝福按钮
    for i = 1, 3 do
        local hbIcon = _.getImageViewByName(self.pImgBlessing[i], 'imgJinbi');
        local numA = _.getLabelAtlasByName(self.pImgBlessing[i], 'nlbJB')
        local numB = _.getLabelByName(self.pImgBlessing[i], 'Label_JY1')
        local numD = _.getLabelByName(self.pImgBlessing[i], 'Label_JY3')
        local btn = _.getButtonByName(self.pImgBlessing[i], 'btnQue')
        local parzeIcon = _.getImageViewByName(self.pImgBlessing[i], 'imgitem')
        local parzeNum = _.getLabelBMFontByName(self.pImgBlessing[i], 'txtShu')
        local times = _.getLabelByName(self.pImgBlessing[i], 'lefttime')
        _.setStringValue(numA, self.vBlessingData[i].item_num)
        _.setText(numB, '+' .. self.vBlessingData[i].add_exp)
        _.setText(numD, '+' .. self.vBlessingData[i].add_my_prestige)
        _.setText(times, self.vBlessingData[i].times - self.tGoddessData.blessyTimes[i] .. '/' .. self.vBlessingData[i].times)
        local shopItemId, num = g_lglobal.getBlessingPrize(self.vBlessingData[i].id)
        _.setOpacity(parzeIcon, 0)
        if (shopItemId ~= nil) then
            local prizeNode = DNDGoods:create(shopItemId, false)
            if (prizeNode ~= nil and parzeIcon ~= nil) then
                prizeNode = clscast(prizeNode, 'CCNode')
                prizeNode:setScale(0.7)
                parzeIcon:addNode(prizeNode)
            end
            _.setText(parzeNum, 'x' .. num)
        end

        _.setTag(btn, i)
        if (self.tGoddessData.blessyTimes[i] >= self.vBlessingData[i].times) then
            _.setVisible2(btn, false)
            local labelMaxTips = _.getLabelByName(self.pImgBlessing[i], 'Label_finish')
            _.setVisible(labelMaxTips, true)
        else
            _.bindEvent(btn, self:lOnBlessionBtnTouch())
        end

        local itemId = self.vBlessingData[i].item_id1;
        local goods = g_lglobal:getOriginalGoodsById(itemId);
        if goods then
            local phat = goods.icon;
            phat = string.gsub(phat, '.jpg', '.png');
            hbIcon:loadTexture(UI_COIN_PATH .. phat);
        end
    end

    -- 英雄祝福
    local hasHeroNum = 0
    local heroStarTotal = 0
    for i = 1, 4 do
        local key = 'item_id' .. i
        local itemId = self.blessingData[key]
        if (itemId ~= nil) then
            local node = DNDGoods:create(itemId, false)
            local dress = g_lglobal:getMyDressByItemId(itemId)
            if (node ~= nil) then
                if (dress == nil) then
                    node:setBright(false)
                else
                    hasHeroNum = hasHeroNum + 1
                    table.insert(self.aHeroItemIndex, i)
                end

                local star = g_lglobal:getDressStarById(itemId)


                heroStarTotal = heroStarTotal + star
                _.addNode(self._pImgHeroBoxes[i], node)
                local starBar = self:lcreateStarBar(star)
                if (starBar ~= nil) then
                    starBar:setPosition(ccp(0, -30))
                    self._pImgHeroBoxes[i]:addChild(starBar)
                end
            end
        end
    end

    local id, exp, contributio = g_lglobal.getHeroBlessingData2(self.tGoddessData.shopItemId, heroStarTotal)
    local shopItemId, num = g_lglobal.getBlessingPrize(id)
    _.setText(self._pLabHeroNumber, hasHeroNum)
    _.setText(self._pLabAddExp, '+' .. exp)
    _.setText(self._pLabAddContribution, '+' .. contributio)
    _.setOpacity(self._pImgHeroPrizeIcon, 0)
    if (shopItemId ~= nil) then
        local prizeNode = DNDGoods:create(shopItemId, false)
        if (prizeNode ~= nil and self._pImgHeroPrizeIcon ~= nil) then
            prizeNode = clscast(prizeNode, 'CCNode')
            prizeNode:setScale(0.7)
            self._pImgHeroPrizeIcon:addNode(prizeNode)
        end
        _.setText(self._pFntHeroPrizeNum, 'x' .. num)
    else
        _.setVisible(self._pFntHeroPrizeNum, false)
    end

    local pBinDot = _.getImageViewByName(self.pBtnBlessing, 'red_dot');
    pBinDot:setVisible(false);
    _.setTag(self.pBtnBlessing, id)
    local progress = bit.band(self.tGoddessData.playerProgress, 2)
    if (progress == 0) then
        _.bindEvent(self.pBtnBlessing, self:lOnBlessionBtnTouch2())

        if hasHeroNum > 0 then
            pBinDot:setVisible(true);
        end
    else
        -- _.setTouchEnabled(self.pBtnBlessing, false)
        _.setVisible2(self.pBtnBlessing, false)
        --        local labelMaxTips = _.getLabelByName(self._pLpLayer,'labelHeroMaxTips')
        --        _.setVisible( labelMaxTips, true )
    end
    self.hasHeroNum = hasHeroNum

    self:AddNetEventListener(MAIN_STAR, STAR_UpgradeNvShenStarOk)

    self:lRefMyGoodsNum();

    local that = self;
    local callback4 = function()
        that:lRefMyGoodsNum();
    end

    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_UPDATEBAGCACHE, callback4));
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_CURRENCYCHANGE, callback4));

end

function LDNDLayerGoddessBlessing:lOnExit()
    if (self.animation ~= nil) then
        self.animation:autorelease()
    end
    self:removeNetEventListener(MAIN_STAR, STAR_UpgradeNvShenStarOk)

    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = { }
end

function LDNDLayerGoddessBlessing:lOnNetRecv(buf)
    cclog("%d,,%d", buf.iMainType, buf.iSubType)
    if (buf.iMainType == MAIN_STAR and buf.iSubType == STAR_UpgradeNvShenStarOk) then
        local nsId = buf.iReUpgradeId
        local star = buf.iReLevel
        local exp = buf.iReExp
        local playerNum = buf.iRePlayerNum

        if (self.tGoddessData.nsId == goddessId) then
            self.tGoddessData.star = star
            self.tGoddessData.exp = exp
            if (self.tGoddessData.playerNum ~= playerNum) then
                self.tGoddessData.playerNum = playerNum
                _.setText(self._pLabBlessingNumber, playerNum)
            end
        end

    end
end
-- 关闭按钮回调
function LDNDLayerGoddessBlessing:lOnCloseBtnTouch()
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
function LDNDLayerGoddessBlessing:close()
    return function()
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
        self.fnCallback()
    end
end
-- 祝福按钮点击回调
function LDNDLayerGoddessBlessing:lOnBlessionBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then

            local node = clscast(pSender, 'Button')
            local index = node:getTag()
            dataId = self.vBlessingData[index].id

            if (self.saving == true and self.iSeveId == dataId) then
                return
            end

            -- 祝福次数检查
            local blessyTimes = self.tGoddessData.blessyTimes[index]
            if (blessyTimes >= self.vBlessingData[index].times) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_TXTTPL_24"))
                return
            end

            local callback = function()
                self.saving = false
            end
            self.saving = true
            self.iSeveId = dataId
            _.scheduleOnce(self, callback, 1)

            -- 消耗数量检查
            local pPlayer = g_lglobal:getAccount():getPlayer()
            local data
            for k, v in pairs(self.vBlessingData) do
                if (v.id == dataId) then
                    data = v
                    break
                end
            end

            if (data == nil) then
                return
            end
            local myGoldCount = pPlayer:getPlayerGold()
            -- 金币不足
            if (data.item_id1 == g_lglobal.tConstant.ITEM_ID_GOLD and myGoldCount < data.item_num) then
                g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_NOGOLD)
                return
                -- 钻石不足
            elseif (data.item_id1 == g_lglobal.tConstant.ITEM_ID_DIAMOND and pPlayer:getTickets() < data.item_num) then
                g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
                -- DNDUiHelper:showMessage(g_lglobal:getClientText("E_TIP_DIAMOND_NOT_ENOUGH"))
                return
            elseif data.item_id1 > 0 and data.item_id1 ~= g_lglobal.tConstant.ITEM_ID_GOLD and data.item_id1 ~= g_lglobal.tConstant.ITEM_ID_DIAMOND then
                if (g_lglobal:getAccount():getBagLastNumByItemId(data.item_id1) < data.item_num) then
                    DNDUiHelper:showMessage(g_lglobal:getClientText("E_NV_CL_NOT"))
                    return
                else
                    g_lglobal:getAccount():refreshBagItemByItemId(data.item_id1, data.item_num * -1);
                    self:lRefMyGoodsNum();
                end
            end

            -- 发送祝福协议
            local sendData = lNetUpgradeGoddess.new()
            sendData.iSendNsId = self.tGoddessData.nsId
            sendData.iSendType = dataId
            lSend(sendData, self, false)

            -- 播放特效
            local pParent = node:getParent()
            pEffContianer = _.getImageViewByName(pParent, 'imgGhzf1')
            if (pEffContianer ~= nil) then
                pEffContianer:removeNodeByTag(9989)
                local effName = 'ui_npcns_zfk1.ccbi'
                if (data.item_id1 == g_lglobal.tConstant.ITEM_ID_DIAMOND) then
                    effName = 'ui_npcns_zfk2.ccbi'
                end

                local effect = DNDUiHelper:createCCBEffect(effName)
                if (effect ~= nil) then
                    effect = clscast(effect, 'CCNode')
                    effect:setTag(9989)
                    _.addNode(pEffContianer, effect)
                end

            end

            -- 更新UI爱心值
            local num = tonumber(self._pLabLoveNumber:getStringValue())
            if (num == nil) then
                num = 0
            end
            self.tGoddessData['playerNum'] = self.tGoddessData['playerNum'] + 1
            _.setText(self._pLabBlessingNumber, self.tGoddessData['playerNum'])

            num = num + data.add_exp
            _.setText(self._pLabLoveNumber, num)
            self.tGoddessData['todayExp'] = num

            -- 修改本地数据
            g_lglobal.pMyGuildInfo:lSetGuildProsperous(data.add_guild_prestige)
            g_lglobal.pMyGuildInfo:lSetMyPrestige(data.add_my_prestige)
            g_lglobal.pMyGuildInfo:lUpdateGuildAtivity(data.add_my_prestige)
            -- 贡献度
            self.tGoddessData.blessyTimes[index] = self.tGoddessData.blessyTimes[index] + 1
            local times = _.getLabelByName(self.pImgBlessing[index], 'lefttime')
            _.setText(times, self.vBlessingData[index].times - self.tGoddessData.blessyTimes[index] .. '/' .. self.vBlessingData[index].times)
            if (self.tGoddessData.blessyTimes[index] >= self.vBlessingData[index].times) then
                _.setVisible2(node, false)
                _.setTouchEnabled(node, false)
                local labelMaxTips = _.getLabelByName(self.pImgBlessing[index], 'Label_finish')
                _.setVisible(labelMaxTips, true)
            end
            -- 弹出祝福成功提示
            local shopItemId, num = g_lglobal.getBlessingPrize(dataId)
            if (shopItemId ~= nil) then
                self:showAcquireTip(shopItemId, num)
            end
        end
    end
end

function LDNDLayerGoddessBlessing:lOnBlessionBtnTouch2()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local node = clscast(pSender, 'Button')
            if (self.saving2 == true) then
                return
            end
            local callback = function()
                self.saving2 = false
            end
            self.saving2 = true
            _.scheduleOnce(self, callback, 0.5)



            local titleNode = _.getLabelBMFontByName(node, 'fntMobai1')
            local dataId = node:getTag()

            -- 每天只能点一次。如果当前玩家进度与上2不等0说明已经祝福过了
            --            local progress = bit.band( self.tGoddessData.playerProgress ,2 )
            --            if( progress ~= 0 ) then
            --                DNDUiHelper:showMessage(g_lglobal:getClientText("E_TXTTPL_20"))
            --                return
            --            end
            if (self.hasHeroNum <= 0) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_TXTTPL_21"))
                return
            end

            _.setVisible2(node, false)
            node:setTouchEnabled(false);
            local labelMaxTips = _.getLabelByName(self._pLpLayer, 'Label_finish')
            _.setVisible(labelMaxTips, true)



            -- 发送协议
            local sendData = lNetUpgradeGoddess.new()
            sendData.iSendNsId = self.tGoddessData.nsId
            sendData.iSendType = dataId
            lSend(sendData, self, false)
            self.tGoddessData.playerProgress = bit.bor(self.tGoddessData.playerProgress, 2)
            -- 播放特效
            table.foreach(self.aHeroItemIndex, function(i, index)
                self._pImgHeroBoxes[index]:removeNodeByTag(9989)
                local effect = DNDUiHelper:createCCBEffect('ui_npcns_zfyh.ccbi')
                if (effect ~= nil) then
                    effect = clscast(effect, 'CCNode')
                    effect:setTag(9989)
                    _.addNode(self._pImgHeroBoxes[index], effect)
                end
            end )
            -- 更新UI爱心值
            local num = tonumber(self._pLabLoveNumber:getStringValue())
            local blessingData = g_lglobal.getBlessingDataById(dataId)
            if (blessingData ~= nil) then
                num = num + blessingData.add_exp
                _.setText(self._pLabLoveNumber, num)
                self.tGoddessData['todayExp'] = num
            end
            self.tGoddessData['playerNum'] = self.tGoddessData['playerNum'] + 1
            _.setText(self._pLabBlessingNumber, self.tGoddessData['playerNum'])

            -- 修改本地数据
            g_lglobal.pMyGuildInfo:lSetGuildProsperous(blessingData.add_guild_prestige)
            g_lglobal.pMyGuildInfo:lSetMyPrestige(blessingData.add_my_prestige)
            g_lglobal.pMyGuildInfo:lUpdateGuildAtivity(blessingData.add_my_prestige)
            -- 贡献度

            -- 弹出祝福成功提示
            local shopItemId, num = g_lglobal.getBlessingPrize(dataId)
            if (shopItemId ~= nil) then
                self:showAcquireTip(shopItemId, num)
            end

        end
    end
end

function LDNDLayerGoddessBlessing:showAcquireTip(shopItemId, num)

    -- 特效对象
    local pGetBuyOKEffect = DNDSprite:create()
    -- 注册 购买物品图标对象
    local pGoodsIcon = CCNode:create()
    pGetBuyOKEffect:registerCCBNodeObject('imgIcon', pGoodsIcon)
    -- 注册获得数量文本数量
    local pGoodsNum = CCLabelTTF:create()
    pGetBuyOKEffect:registerCCBNodeObject('txtShu', pGoodsNum)
    -- 获取播放特效
    DNDUiHelper:createCCBEffect("UI_itme.ccbi", pGetBuyOKEffect)
    -- 设置图标对象
    local pIconNode = pGoodsIcon:getUserObject()
    if (pIconNode ~= nil) then
        local goodsIcon = DNDGoods:create(shopItemId, false)
        local fade = function()
            clscast(goodsIcon, 'DNDGoods'):fadeOut(0.4)
        end
        local pDelayTime = CCDelayTime:create(0.85)
        local pCallFunc = CCCallFunc:create(fade)
        local arr = CCArray:create()
        arr:addObject(pDelayTime)
        arr:addObject(pCallFunc)
        local pSequence = CCSequence:create(arr)
        clscast(pIconNode, 'CCNode'):runAction(pSequence)
        clscast(pIconNode, 'CCNode'):addChild(clscast(goodsIcon, 'CCNode'))
    end
    -- 设置数量
    local pGoodsNumNode = pGoodsNum:getUserObject()
    if (pGoodsNumNode ~= nil) then
        local str = string.format("x%d", num)
        clscast(pGoodsNumNode, 'CCLabelBMFont'):setString(str)
    end
    -- 注册特效播放完的操作
    -- pGetBuyOKEffect:registerEndHandler(lEndRoundCallback)
    pGetBuyOKEffect:setPosition(CCPoint(DNDUtil:GetWindowSizeInPixels().width * 0.5, DNDUtil:GetWindowSizeInPixels().height * 0.5))
    pGetBuyOKEffect:autoRemoveAnimation(true)
    self.lpUILayer:addChild(pGetBuyOKEffect)
end

function LDNDLayerGoddessBlessing:lcreateStarBar(num)
    if (num == nil or num == 0 or num > 5) then
        return nil
    end
    local pBg = self._pImgStarBgTpl:clone()
    local pListView = _.getListViewByName(pBg, 'ListViewStar')
    local pSize = pListView:getContentSize()
    local pSize2 = self._pPanelStarTpl:getContentSize()
    pSize.width = num * pSize2.width
    pListView:removeAllItems()
    for i = 1, num do
        local star = self._pPanelStarTpl:clone()
        _.setVisible(star, true)
        pListView:pushBackCustomItem(star)
    end
    pListView:setContentSize(pSize)
    _.setVisible(pBg, true)
    return pBg
end
-- endregion

function LDNDLayerGoddessBlessing:lRefMyGoodsNum()

    local count = { };
    table.insert(count, g_lglobal.tConstant.ITME_ID_MT);
    table.insert(count, g_lglobal.tConstant.ITME_ID_HS);
    table.insert(count, g_lglobal.tConstant.ITME_ID_ZS);
    table.insert(count, g_lglobal.tConstant.ITME_ID_LJ);
    table.insert(count, g_lglobal.tConstant.ITME_ID_LL);

    for i = 0, 5 do
        local str = "imgZiyuan" .. i;
        local item = _.getImageViewByName(self.pLayout, str);
        local var = _.getLabelAtlasByName(item, 'nlbZiyuan');
        if i ~= 0 then
            local num = g_lglobal:getAccount():getBagLastNumByItemId(count[i]);
            var:setStringValue(num);
        else
            var:setStringValue(g_lglobal:getAccount():getPlayer():getPlayerGold());
        end
    end
end