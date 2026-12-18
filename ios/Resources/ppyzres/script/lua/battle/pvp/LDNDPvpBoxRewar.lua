-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/10/9
-- 此文件由[BabeLua]插件自动生成

LDNDPvpBoxRewar = class("LDNDPvpBoxRewar", function()
    return DNDScene:create(999)
end )

local m = LDNDPvpBoxRewar
m.pUILayer = nil
m.pLayout = nil
m.iUpdateSchedule = 0
m.iOpenBoxNeedKey = 1
m.boxEffectTag = 888
m.pPanelNum = nil
m.iPrizeIndex = -1

m.tPrizeId = { }
m.tPrizeNum = { }
m.iGoodsKeyId = 20120

function LDNDPvpBoxRewar:lAddBoxRewar()
    local node = LDNDPvpBoxRewar.new()
    local pLNode = clscast(node, "CCNode")
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
    pLNode:setZOrder(1000)
end

function LDNDPvpBoxRewar:initUI()
    self.pUILayer = TouchGroup:create()
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_zhandou_kaixiang.json")
    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout)
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        self.pLayout = pLayout
    end
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(self.pUILayer)

    self.tItem = { }
    for i = 0, 3 do
        local str = 'imgFYdi' .. i
        local node = _.getImageViewByName(self.pLayout, str)
        table.insert(self.tItem, node)
    end

    local effectIcon = _.getImageViewByName(self.pLayout, 'effTitleChouJiang')
    effectIcon:setOpacity(0)
    local pWinEffect = DNDSprite:create()
    -- 注册节点
    local pNodeLeft = CCNode:create()
    pWinEffect:registerCCBNodeObject("imgTitle", pNodeLeft)
    -- 创建特效
    DNDUiHelper:createCCBEffect("UI_Jie_mubiao", pWinEffect)
    local pImgLeftNode = pNodeLeft:getUserObject()
    -- 图片文字：抽奖
    local pBMFont = LabelBMFont:create()
    pBMFont:setFntFile(UI_PATH_COCOUINEW .. "fnt/fntZhcn_03_title.fnt")
    pBMFont:setText(g_lglobal:getClientText("E_OPEN_BOK"))
    _.addChild(pImgLeftNode, pBMFont)
    effectIcon:addNode(clscast(pWinEffect, 'CCNode'))

    -- 当前钥匙数量
    local pTexTips = _.getLabelByName(self.pLayout, 'txtTips')
    self.pCurrKeyCount = _.getLabelAtlasByName(pTexTips, 'nlbShu')

    -- 倒计时
    self.pTexTips = _.getLabelAtlasByName(self.pLayout, 'countDown')
    pTexTips:setVisible(true)

    -- 退出按钮
    self.pQueBtn = _.getButtonByName(self.pLayout, 'btnQue')
    self.pQueBtn:setVisible(false)
    self.pQueBtn:setTouchEnabled(false)
    self.pQueBtn:addTouchEventListener(self:lOnBtn())

    self.pPanelNum = _.getPanelByName(self.pLayout, 'PanelNum')
end

function LDNDPvpBoxRewar:lBackBtn()
    local that = self
    that.countDown = 3
    self.pTexTips:setVisible(true)
    self.pTexTips:setStringValue(that.countDown)
    local run = function()
        that.countDown = that.countDown - 1
        that.pTexTips:setStringValue(that.countDown)
        if that.countDown <= 0 then
            if that.iUpdateSchedule > 0 then
                CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule)
                that.iUpdateSchedule = 0
                that.pQueBtn:setVisible(true)
                that.pQueBtn:setTouchEnabled(true)
                that.pTexTips:setVisible(false)
            end
            return
        end
    end
    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(run, 1, false)
end

function LDNDPvpBoxRewar:lInitBox()
    for k, v in pairs(self.tItem) do
        local icon = _.getImageViewByName(v, 'effBox')
        local keyCount = _.getLabelAtlasByName(v, 'nlbShu')
        keyCount:setStringValue(self.iOpenBoxNeedKey)
        icon:setTag(k)
        icon:addTouchEventListener(self:lOnBox())
        icon:setTouchEnabled(true)
        icon:setOpacity(0)
        icon:setPositionY(0)
        icon:setSize(CCSize(130, 130))

        local effect = DNDUiHelper:createCCBEffect('ui_baobox_4.ccbi')
        clscast(effect, 'CCNode'):setScale(1.2)
        effect:setTag(self.boxEffectTag)
        icon:addNode(clscast(effect, 'CCNode'))
        clscast(effect, 'DNDSprite'):runAnimationsForSequenceNamed(STATIC_CCBI_BOX_SEQ)
    end
end

function LDNDPvpBoxRewar:lInitData()
    local pOver = g_lglobal:getBattleGlobal():getSettlement()
    self.tPrizeId = pOver:getPrizesIds()
    self.tPrizeNum = pOver:getPrizesNum()
    self.iPrizeIndex = -1
end

function LDNDPvpBoxRewar:lOnEnter()
    self:AddNetEventListener(MAIN_ROOM, ROOM_QuitRoomOK)
    self:initUI()
    self:lBackBtn()
    self:lInitBox()
    self:lInitData()
    self:lRefreshLottery(false)
end

function LDNDPvpBoxRewar:lOnNetRecv(buf)
    if buf.iMainType == MAIN_ROOM then
        if buf.iSubType == ROOM_QuitRoomOK then
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setTaskId(-101)
            g_lglobal:lGotoScene(g_lglobal.SCENEID_PVP, pGotoParams)
        end
    end
end

function LDNDPvpBoxRewar:lOnExit()
    self:removeNetEventListener(MAIN_ROOM, ROOM_QuitRoomOK)
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule)
        self.iUpdateSchedule = 0
    end
end

function LDNDPvpBoxRewar:lOnBox()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        local var = g_lglobal:getAccount():getBagLastNumByItemId(self.iGoodsKeyId)
        if var >= self.iOpenBoxNeedKey then
            g_lglobal:getAccount():refreshBagItemByItemId(self.iGoodsKeyId, self.iOpenBoxNeedKey * -1)
            self:lRefreshLottery(true)
        else
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_OPEN_BOK"))
            return
        end

        self:lRefreshLottery(true)

        pSend:setTouchEnabled(false)
        self.iPrizeIndex = self.iPrizeIndex + 1
        local effect = pSend:getNodeByTag(self.boxEffectTag)
        clscast(effect, 'DNDSprite'):runAnimationsForSequenceNamed(OPEN_PROCESS_CCBI_BOX_SEQ)
        local endFun = function()
            clscast(effect, 'DNDSprite'):runAnimationsForSequenceNamed(OPEN_CCBI_BOX_SEQ)
            effect:registerEndHandler( function() end)
        end
        effect:registerEndHandler(endFun)

        local pOpenBoxEffect = DNDSprite:create()
        local skillIconNode = CCNode:create()
        pOpenBoxEffect:registerCCBNodeObject("imgIcon", skillIconNode)
        DNDUiHelper:createCCBEffect("UI_choujiang.ccbi", pOpenBoxEffect)
        pOpenBoxEffect:setPositionY(20)
        pOpenBoxEffect:setPositionX(5)

        -- 奖品图标
        local iconNode = skillIconNode:getUserObject()
        local goodsIcon = DNDGoods:create(self.tPrizeId[self.iPrizeIndex]);
        local pPanelNum = self.pPanelNum:clone()
        local num = _.getLabelByName(pPanelNum, 'txtshu'):setText('x' .. self.tPrizeNum[self.iPrizeIndex])
        clscast(goodsIcon, 'CCNode'):setScale(0.8)
        clscast(goodsIcon, 'CCNode'):addChild(clscast(pPanelNum, 'CCNode'))
        clscast(iconNode, 'CCNode'):addChild(clscast(goodsIcon, 'CCNode'))

        pPanelNum:setPositionY(-35)
        pPanelNum:setPositionX(-18)

        clscast(pSend, 'CCNode'):addNode(clscast(pOpenBoxEffect, 'CCNode'))

        -- 钥匙
        --        local keyIcon = _.getImageViewByName(self.tItem[pSend:getTag()], 'imgYaoshi')
        --        local keyNum = _.getLabelAtlasByName(self.tItem[pSend:getTag()], 'nlbShu')
        --        keyIcon:setVisible(false)
        --        keyNum:setVisible(false)

        self:lSendRewarData()
    end
end

function LDNDPvpBoxRewar:lSendRewarData()
    local pData = LNetBossmapRrward.new()
    lSend(pData, self, false)
end

function LDNDPvpBoxRewar:lOnBtn()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        local pData = LNetPVPBackToRoom.new()
        lSend(pData, self, false)
    end
end

-- 刷新key
function LDNDPvpBoxRewar:lRefreshLottery(isAnimation)
    local val = g_lglobal:getAccount():getBagLastNumByItemId(self.iGoodsKeyId)
    if isAnimation == true then
        local delayTime = CCDelayTime:create(0.2)
        local breakScaleto1 = CCScaleTo:create(0.16, 1.4)
        local breakScaleto2 = CCScaleTo:create(0.2, 1)

        local arr = CCArray:create()
        arr:addObject(delayTime)
        arr:addObject(breakScaleto1)
        arr:addObject(breakScaleto2)
        local pSequence = CCSequence:create(arr)
        clscast(self.pCurrKeyCount, 'CCNode'):runAction(pSequence)

        self.pCurrKeyCount:setStringValue(val)
    else
        self.pCurrKeyCount:setStringValue(val)
    end
end


-- endregion
