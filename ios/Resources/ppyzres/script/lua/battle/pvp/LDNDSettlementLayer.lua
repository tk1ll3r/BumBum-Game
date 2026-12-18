-- region LDNDSettlementLayer.lua
-- Author : sheng
-- Date   : 2016/2/24
-- 结算界面

LDNDSettlementLayer = class("LDNDSettlementLayer", function()
    return DNDSettlementLayer:create()
end )

local m = LDNDSettlementLayer
m.iUpdateSchedule = 0
m.pPanelListItemTpl = nil
m.iTeachStep = 0
m.tChat = { }

-- 结算数据整理
function LDNDSettlementLayer:lGetOverData()
    -- BATTLE_GameOver *
    local pOver = g_lglobal:getBattleGlobal():getSettlement()
    local vPlayerIds = pOver:getPlayerIds()
    local vIntergal = pOver:getIntergal()
    local intergalLen = vIntergal:size()
    local myPlayerId = g_lglobal:getAccount():getPlayer():getPlayerId()
    -- vector<BATTLEPROPINFO>
    local vBeHitGoods = g_lglobal:getBattleGlobal():getBeHitGoods()
    local beHitGoodLen = vBeHitGoods:size()
    -- vector<GAMEOVERPLAYERINFO>
    local tOverInfo = { }
    local goodsIndex = 0

    for i = 0, vPlayerIds:size() -1 do
        local item = { }
        item.coin = 0
        item.juanZhou = 0
        -- 卷轴
        item.zhaohuanShi = 0
        -- 召唤石
        item.ssjf = 0
        -- 赛事积分
        item.playerId = vPlayerIds[i]

        if vPlayerIds[i] == myPlayerId then
            item.playerLevel = pOver:getPlayerLevel()
        else
            item.playerLevel = 0
        end

        item.integral = intergalLen > i and vIntergal[i] or 0
        item.gold = 0
        item.diamond = 0
        item.nsStone = 0
        item.nsLove = 0
        item.guildCj = 0
        item.guildCoin = 0
        item.guildBoom = 0
        item.exp = 0
        item.kingPvpJP = 0
        item.winPoint = 0
        item.killer = pOver:getKillCount()[i]
        item.efficacious = pOver:getBeKilledCount()[i]

        for j = 0, beHitGoodLen - 1 do
            if vPlayerIds[i] == vBeHitGoods[j].id then
                if vBeHitGoods[j].type == DEF_TYPE_COIN then
                    item.gold = vBeHitGoods[j].itemNum
                elseif vBeHitGoods[j].type == DEF_TYPE_DIAMONDS then
                    item.diamond = vBeHitGoods[j].itemNum
                end
            end
        end

        -- 拥有物品类型数量
        local goodsTypeCount = pOver:getGoodsTypeCount()[i]
        local iStart = goodsIndex
        local iEnd = goodsIndex + goodsTypeCount

        local tShopItem = { }
        for m = iStart, iEnd - 1 do
            goodsIndex = goodsIndex + 1
            local goodsId = pOver:getGoodsId()[m]
            if goodsId == g_lglobal.tConstant.ITEM_ID_WINPOINT then
                item.winPoint = pOver:getGoodsCount()[m]
            else
                if tShopItem[goodsId] ~= nil then
                    tShopItem[goodsId] = tShopItem[goodsId] + pOver:getGoodsCount()[m]
                else
                    tShopItem[goodsId] = pOver:getGoodsCount()[m]
                end
            end
        end
        item.tShopItem = clone(tShopItem)
        table.insert(tOverInfo, item)
    end

    -- 排序
    local sort = function(itemA, itemB)
        return itemA.integral > itemB.integral
    end
    table.sort(tOverInfo, sort)

    return tOverInfo
end

-- 普通pvp 无差异 结算
function LDNDSettlementLayer:lNormalPvp()
    local isWin = self:getWin()
    local layer = clscast(self:getPUILayer(), 'TouchGroup')
    if (isWin == true) then
        local imgNode = layer:getWidgetByName('imgBaoxiang')
        imgNode:setVisible(false)
    end
    local plabelItem = layer:getWidgetByName('imgJiesuandi_0_0_0')
    local content = _.getLabelByName(plabelItem, 'txtzi0_1_1')
    content:setScale(0)
end

-- 杀手榜结算
function LDNDSettlementLayer:lInitKillerSettlement()
    local layer = clscast(self:getPUILayer(), 'TouchGroup')
    local plabelItem = layer:getWidgetByName('imgJiesuandi_0_0_0')
    local rank = _.getLabelByName(plabelItem, 'txtzi0_0')
    local killer = _.getLabelByName(plabelItem, 'txtzi0_0_0')
    local content = _.getLabelByName(plabelItem, 'txtzi0_1_1')
    local dataBtn = layer:getWidgetByName('btnShuju')
    local tOverInfo = self:lGetOverData()
    local container = clscast(layer:getWidgetByName('Panel_dingwei'), 'Layout')
    local isWin = self:getWin()
    self.layer = container

    dataBtn:setVisible(false)
    dataBtn:setTouchEnabled(false)
    rank:setVisible(true)
    content:setVisible(false)
    killer:setText(g_lglobal:getClientText("E_KILLER"))
    killer:setVisible(true)

    -- 列表改造
    local listView = clscast(self:getPListView(), "ListView")
    listView:setBounceEnabled(true)

    if (isWin == true) then
        local imgNode = layer:getWidgetByName('imgBaoxiang')
        if g_lglobal:getBattleGlobal():getSettlement():getPrizesIds():size() > 0 then
            local eff = DNDUiHelper:createCCBEffect("ui_baobox_zhuan.ccbi")
            local labTimes = _.getLabelAtlasByName(imgNode, "imgItemdi")
            labTimes:setVisible(false)

            local onImgNodeTouch = function(pSend, iType)
                if (iType == TOUCH_EVENT_ENDED) then
                    local me = self
                    clscast(eff, 'DNDSprite'):runAnimationsForSequenceNamed('c')
                    local aniCallBack = function()
                        LDNDPvpBoxRewar:lAddBoxRewar()
                    end
                    local pos = container:convertToWorldSpace(ccp(3, 5))
                    pos = imgNode:convertToNodeSpace(pos)
                    local move = CCMoveTo:create(0.5, pos)
                    local pCallFunc = CCCallFunc:create(aniCallBack)
                    local arr = CCArray:create()
                    arr:addObject(move)
                    arr:addObject(pCallFunc)
                    local pSequence = CCSequence:create(arr)
                    clscast(me.eff, 'CCNode'):runAction(pSequence)
                end
            end

            self.eff = eff
            eff:setScale(0.8)
            _.setOpacity(imgNode, 0)
            imgNode:addNode(clscast(eff, 'CCNode'))
            _.bindEvent(imgNode, onImgNodeTouch)
            local btnQueDing = clscast(layer:getWidgetByName('btnQueDing'), 'Button')
            btnQueDing:addTouchEventListener(onImgNodeTouch)
        else
            imgNode:setVisible(false)
        end
    end

    self:lShowKillerPvp(tOverInfo)
end

-- 天梯结算
function LDNDSettlementLayer:lInitKingPvpSettlement()
    -- 天梯事件
    g_lglobal:lSendPvpEvent()

    -- 天梯赛结算UI处理
    local isKingPvp = g_lglobal:getBattleGlobal():isKingPvp()
    if false == isKingPvp then return end

    local tmp = self:getPListView()
    self.pPanelListItemTpl = self:getPPanelListItemTpl()

    local tOverInfo = self:lGetOverData()
    self:lShowKingPvp(tOverInfo)
    local isWin = self:getWin()
    local layer = clscast(self:getPUILayer(), 'TouchGroup')
    local container = clscast(layer:getWidgetByName('Panel_dingwei'), 'Layout')
    self.layer = container
    if (isWin == true) then
        local imgNode = layer:getWidgetByName('imgBaoxiang')
        local eff = DNDUiHelper:createCCBEffect("ui_baobox_zhuan.ccbi")
        local labTimes = _.getLabelAtlasByName(imgNode, "nlbItem")


        local onImgNodeTouch = function(pSend, iType)
            if (iType == TOUCH_EVENT_ENDED) then
                self:nextGuide()
                local me = self
                clscast(eff, 'DNDSprite'):runAnimationsForSequenceNamed('c')
                local aniCallBack = function()
                    -- me:showRewardScene()
                    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_PVPLADDER_REFFLE)
                end
                local pos = container:convertToWorldSpace(ccp(3, 5))
                pos = imgNode:convertToNodeSpace(pos)
                local move = CCMoveTo:create(0.5, pos)
                local pCallFunc = CCCallFunc:create(aniCallBack)
                local arr = CCArray:create()
                arr:addObject(move)
                arr:addObject(pCallFunc)
                local pSequence = CCSequence:create(arr)

                clscast(me.eff, 'CCNode'):runAction(pSequence)
            end
        end
        local times = g_lglobal.tConfig.pvp_ladderWinTimes - g_lglobal.iPvpLadderWinTimes
        times = times < 0 and 0 or times
        labTimes:setStringValue(times)
        self.eff = eff

        eff:setScale(0.8)
        _.setOpacity(imgNode, 0)
        imgNode:addNode(clscast(eff, 'CCNode'))

        if (g_lglobal.iPvpLadderWinTimes < g_lglobal.tConfig.pvp_ladderWinTimes and eff ~= nil) then
            _.bindEvent(imgNode, onImgNodeTouch)
            local btnQueDing = clscast(layer:getWidgetByName('btnQueDing'), 'Button')
            btnQueDing:addTouchEventListener(onImgNodeTouch)
        else
            clscast(eff, 'DNDSprite'):runAnimationsForSequenceNamed('d')
        end
    end
    local nextGuide = function()
        self:nextGuide()
    end
    _.scheduleOnce(self, nextGuide, 1)
end

function LDNDSettlementLayer:lShowKingPvp(tOverInfo)
    local pItemLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_zhandou_jiesuan_Tianti_item.json")
    local pPanelListItemTmp = clscast(pItemLayout:getChildByName("panelListItem"), "Layout")
    local layerUI = clscast(self:getPUILayer(), 'TouchGroup')
    local pPanelListItemTmpPaoPao = clscast(layerUI:getWidgetByName("imgTalk"), "Layout")

    local pBattleGlobal = g_lglobal:getBattleGlobal()
    local makePairOk = pBattleGlobal:getMakePairOk()
    local pAccount = g_lglobal:getAccount()
    local pAccountData = pAccount:getPlayer()
    local pHero = nil
    local pImgAvatar = nil
    local isMe = false
    local pOver = pBattleGlobal:getSettlement()
    local camp = pOver:getWinCamp()
    local vPlayerIds = makePairOk:getPlayerId()
    local playerLen = vPlayerIds:size()
    local vFaceId = makePairOk:getAvatarIds()
    local pretendNum = makePairOk:getPretendNum()
    local vPretendIds = makePairOk:getPretendId()
    local tItems = { }
    local isWin = false
    self.tChat = { }
    local isAI = false
    local isAIWin = false

    for k, v in pairs(tOverInfo) do
        pHero = clscast(pBattleGlobal:getPlayerCharaById(v.playerId), 'DNDHero')

        if nil ~= pHero then
            isMe = g_lglobal:lIsMe(v.playerId)
            local pItem = clscast(pPanelListItemTmp:clone(), 'Layout')
            local pLabWin = clscast(pItem:getChildByName("FntWin"), 'LabelBMFont')
            local pLabLost = clscast(pItem:getChildByName("FntLost"), 'LabelBMFont')
            local pNamePanel = clscast(pItem:getChildByName("panelName"), 'Layout')
            local pImgBg = clscast(pItem:getChildByName("imgXuanzhongziji"), 'ImageView')
            local pListView = _.getListViewByName(pItem, 'ListView_item')
            local pPaneItem = _.getPanelByName(pItem, 'paneItem')
            local chat = clscast(pPanelListItemTmpPaoPao:clone(), 'Layout')
            chat:setVisible(false)

            pPaneItem:setVisible(false)
            local fullIcon = _.getLabelByName(pPaneItem, 'txtTips')
            fullIcon:setVisible(false)

            -- 输赢显示
            isWin =(pHero:getCamp() == camp)
            pLabWin:setVisible(isWin)
            pLabLost:setVisible(false == isWin)
            local isFull = false

            if pHero:getCtrlType() == DEF_WB_CTRL_AI then
                chat:setTag(0)
                isAI = true
                isAIWin = isWin
            else
                chat:setTag(pHero:getPlayerId())
            end

            -- 玩家勋章等级
            local medalLevel = g_lglobal:getAdvancedLevelById(pHero:getMedalId())
            local pPlayerTitle = DNDPlayerTitle:create(pHero:getLevel(), isMe and 1 or 2, medalLevel, pHero:getPlayerName())
            _.addNode(pNamePanel, pPlayerTitle)
            --  战队头像
            local pretendIndex = 0
            local othenPretendNum = 0
            local faceId = 0

            for j = 0, playerLen - 1 do
                if vPlayerIds[j] ~= v.playerId then
                    pretendIndex = pretendIndex + pretendNum[j]
                else
                    othenPretendNum = pretendNum[j]
                    faceId = vFaceId[j]
                    break
                end
            end

            for n = 0, 2 do
                local path = "imgAvatar" .. n
                pImgAvatar = clscast(pItem:getChildByName(path), 'ImageView')

                if n < othenPretendNum then
                    if vPretendIds[pretendIndex + n] > 0 then
                        self:lShowAvatar(pImgAvatar, vPretendIds[pretendIndex + n])
                    else
                        self:lShowAvatar(pImgAvatar, faceId)
                    end
                else
                    pImgAvatar:setVisible(false)
                end
            end

            -- 胜点
            if nil ~= v.winPoint then
                local pPanelSD = clscast(pItem:getChildByName("Panel_SD"), 'Layout')
                pPanelSD:setVisible(true)
                -- 获取原来的胜点
                local iPoint = 0
                for k0, v0 in pairs(g_lglobal.tKingData) do
                    if v0.playerId == v.playerId then
                        iPoint = v0.iIntegral
                        break
                    end
                end
                local pMyPoint = clscast(UIHelper:seekWidgetByName(pItem, "labSDVal"), 'Label')
                pMyPoint:setText(tostring(iPoint))
                -- 当前局获得的胜点
                local pUpPoint = clscast(UIHelper:seekWidgetByName(pItem, "labSDValUp"), 'Label')
                local pDownPoint = clscast(UIHelper:seekWidgetByName(pItem, "labSDValDown"), 'Label')
                pUpPoint:setVisible(false)
                pDownPoint:setVisible(false)
                if v.winPoint >= 0 then
                    pUpPoint:setVisible(true)
                    pUpPoint:setText("(+" .. v.winPoint .. ")")
                else
                    pDownPoint:setVisible(true)
                    pDownPoint:setText("(" .. v.winPoint .. ")")
                end
            end

            _.setVisible(pItem, true)

            if pAccountData:getPlayerId() ~= v.playerId then
                _.setVisible(pImgBg, false)
            end

            for a, b in pairs(v.tShopItem) do
                local node = pPaneItem:clone()
                node:setVisible(true)
                local icon = _.getImageViewByName(node, 'imgKuang')
                local num = _.getLabelAtlasByName(node, 'nlb')
                num:setStringValue(b)
                local goodsIcon = DNDGoods:create(a)
                if goodsIcon then
                    icon:setOpacity(0)
                    clscast(goodsIcon, 'CCNode'):setScale(0.65)
                    icon:addNode(clscast(goodsIcon, 'CCNode'))
                end
                pListView:pushBackCustomItem(node)
            end
            table.insert(tItems, pItem)
            table.insert(self.tChat, chat)
        end
        -- if pHero
    end
    -- for


    local pList = clscast(self:getPListView(), "ListView")
    if nil ~= pList then
        pList:removeAllItems()
        for k, v in pairs(tItems) do
            pList:pushBackCustomItem(v)
        end
    end

    local pListPar = layerUI:getWidgetByName("imgJiesuandi_0_0_0")
    pListPar = clscast(pListPar, 'ImageView')

    n = 86
    for k, v in pairs(self.tChat) do
        local node = clscast(v, 'CCNode')
        pListPar:addChild(node, 10)
        node:setPosition(CCPoint(-136, n))
        n = n - 122
    end

    self:lInitChat(isAI, isAIWin)
end

function LDNDSettlementLayer:lInitChat(isAI, isAIWin)
    local pNode = clscast(self, 'CCNode')
    local pChat = LSceneFace.new()
    pChat.iMode = DEF_MAP_TYPE_NORMAL
    pNode:addChild(clscast(pChat, 'CCNode'), DEF_TAG_HUD_CHAT)

    pChat:lSetIsSettlementLayer(true)
    pChat:lSetIsAI(isAI)

    for k, v in pairs(self.tChat) do
        pChat:lAddPaoPao(v)
    end

    if isAI == true then
        pChat:lShowAIDelayed(isAIWin)
    end

    if g_lglobal:lGetBattleGlobal().pBattleChat ~= nil then
        g_lglobal:lGetBattleGlobal().pBattleChat:lHideBtn()
    end
end

-- 显示头像
function LDNDSettlementLayer:lShowAvatar(pImgAvatar, iAvatarId)
    local avatarName = ""

    if iAvatarId <= 4 then
        avatarName = g_lglobal:getAvatarFileNameById(0, iAvatarId)
    else
        avatarName = g_lglobal:getAvatarFileNameById(iAvatarId, 1)
    end

    pImgAvatar:loadTexture(avatarName)
end

function LDNDSettlementLayer:needGuide()
    local result = false
    if (g_lglobal:getIsNewMustTeach() and g_lglobal:getOptionsTeachStep() == 1 and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP) then
        result = true
    end

    return result
end

function LDNDSettlementLayer:nextGuide()
    if (self:needGuide() == false) then return end

    if (self.m_teachVector == nil) then
        local m_teachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
        m_teachVector = clscast(m_teachVector, 'DNDSprite')
        m_teachVector:playRepeat()
        m_teachVector:setTag(9999)
        self.m_teachVector = m_teachVector
        self.layer:addNode(m_teachVector, 9999)
        self.m_teachVector:setScale(0.8)
        _.setVisible(self.m_teachVector, false)
    end

    -- _.setTouchEnabled(self.pStartBtn, false)
    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP) then
        if (self:getWin() ~= true) then
            g_lglobal:setTeachOver(g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP)
            return
        end
        if (self.iTeachStep == 0) then
            local node = _.getImageViewByName(self.layer, 'imgBaoxiang')
            local p = node:getWorldPosition()
            p = self.layer:convertToNodeSpace(p)
            self.m_teachVector:setPosition(p)
            _.setVisible(self.m_teachVector, true)
            self.iTeachStep = self.iTeachStep + 1
        elseif (self.iTeachStep == 1) then
            _.setVisible(self.m_teachVector, false)
            g_lglobal:setTeachOver(g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP)
            g_lglobal:setOptionsTeachStep(2)
            g_lglobal:setNewTeachStep(g_lglobal.DEF_NEWTEACH_GUIDE_PVP_DRAW)
        end
    end

end


function LDNDSettlementLayer:lShowKillerPvp(tOverInfo)
    local pItemLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_zhandou_jiesuan_PVP_jishaitem.json")
    local pPanelListItemTmp = clscast(pItemLayout:getChildByName("panelListItem"), "Layout")
    local layerUI = clscast(self:getPUILayer(), 'TouchGroup')

    local pBattleGlobal = g_lglobal:getBattleGlobal()
    local makePairOk = pBattleGlobal:getMakePairOk()
    local pAccount = g_lglobal:getAccount()
    local pAccountData = pAccount:getPlayer()
    local pHero = nil
    local pImgAvatar = nil
    local isMe = false
    local pOver = pBattleGlobal:getSettlement()
    local camp = pOver:getWinCamp()
    local vPlayerIds = makePairOk:getPlayerId()
    local playerLen = vPlayerIds:size()
    local vFaceId = makePairOk:getAvatarIds()
    local pretendNum = makePairOk:getPretendNum()
    local vPretendIds = makePairOk:getPretendId()
    local tItems = { }
    local isWin = false

    for k, v in pairs(tOverInfo) do
        pHero = clscast(pBattleGlobal:getPlayerCharaById(v.playerId), 'DNDHero')

        if nil ~= pHero then
            isMe = g_lglobal:lIsMe(v.playerId)
            local pItem = clscast(pPanelListItemTmp:clone(), 'Layout')
            local pLabWin = clscast(pItem:getChildByName("FntWin"), 'LabelBMFont')
            local pLabLost = clscast(pItem:getChildByName("FntLost"), 'LabelBMFont')
            local pLabName = _.getLabelByName(pItem, 'labName')
            local pImgBg = clscast(pItem:getChildByName("imgXuanzhongziji"), 'ImageView')
            local pListView = _.getListViewByName(pItem, 'ListView_item')
            local pPaneItem = _.getPanelByName(pItem, 'paneItem')
            local pNameText = _.getLabelByName(pItem, 'labOrder')
            local fullIcon = _.getLabelByName(pPaneItem, 'txtTips')

            local killer = _.getLabelAtlasByName(pItem, 'nlbShuJS')
            local killerRe = _.getPanelByName(pItem, 'panelJifen')
            local isSHowKillerRr = true

            local openType = g_lglobal.tSDKConfig.SDK_PVP_OPEN_TYPE
            if openType == 1 or openType == 3 then
                -- 1，3 期 不显示 杀手榜
                isSHowKillerRr = false
            end

            _.setVisible(pItem, true)
            pPaneItem:setVisible(false)
            fullIcon:setVisible(false)

            -- 输赢显示
            isWin =(pHero:getCamp() == camp)
            pLabWin:setVisible(isWin)
            pLabLost:setVisible(false == isWin)
            -- 玩家勋章等级
            pLabName:setText(pHero:getPlayerName())
            -- 名次
            pNameText:setText(k)

            --  战队头像
            local pretendIndex = 0
            local othenPretendNum = 0
            local faceId = 0
            for j = 0, playerLen - 1 do
                if vPlayerIds[j] ~= v.playerId then
                    pretendIndex = pretendIndex + pretendNum[j]
                else
                    othenPretendNum = pretendNum[j]
                    faceId = vFaceId[j]
                    break
                end
            end

            for n = 0, 2 do
                local path = "imgAvatar" .. n
                pImgAvatar = _.getImageViewByName(pItem, path)

                if n < othenPretendNum then
                    if vPretendIds[pretendIndex + n] > 0 then
                        self:lShowAvatar(pImgAvatar, vPretendIds[pretendIndex + n])
                    else
                        self:lShowAvatar(pImgAvatar, faceId)
                    end
                else
                    pImgAvatar:setVisible(false)
                end
            end


            if isSHowKillerRr == true then
                -- 击杀
                killer:setStringValue(v.efficacious)
                -- 有效击杀
                local killerNum = v.killer - v.efficacious
                if killerNum > 0 then
                    local pJs = _.getLabelBMFontByName(killerRe, 'fntJJJF_JS')
                    pJs:setText(killerNum)
                else
                    killerRe:setVisible(false)
                end
            else
                -- 击杀
                killer:setStringValue(v.killer)
                killerRe:setVisible(false)
            end

            if pAccountData:getPlayerId() ~= v.playerId then
                _.setVisible(pImgBg, false)
            end

            for a, b in pairs(v.tShopItem) do
                local node = pPaneItem:clone()
                node:setVisible(true)
                local icon = _.getImageViewByName(node, 'imgKuang')
                local num = _.getLabelAtlasByName(node, 'nlb')
                num:setStringValue(b)
                local goodsIcon = DNDGoods:create(a)
                if goodsIcon then
                    icon:setOpacity(0)
                    clscast(goodsIcon, 'CCNode'):setScale(0.65)
                    icon:addNode(clscast(goodsIcon, 'CCNode'))
                end
                pListView:pushBackCustomItem(node)
            end
            table.insert(tItems, pItem)
        end
        -- if pHero
    end
    -- for


    local pList = clscast(self:getPListView(), "ListView")
    if nil ~= pList then
        pList:removeAllItems()
        for k, v in pairs(tItems) do
            pList:pushBackCustomItem(v)
        end
    end
end

function LDNDSettlementLayer:lOkButtonClick(node, eventType)
    if (TOUCH_EVENT_ENDED == eventType) then
        g_lglobal:setTeachOver(g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP)
    end

    return -444444444
end

-- endregion
