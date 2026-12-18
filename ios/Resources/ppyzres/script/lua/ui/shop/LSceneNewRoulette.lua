-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/10/8
-- 此文件由[BabeLua]插件自动生成

LSceneNewRoulette = class("LSceneNewRoulette", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.tSceneId.SCENEID_LUA_NEWROULETTEL), "CCNode"):getChildByTag(g_lglobal.tSceneId.SCENEID_LUA_NEWROULETTEL), "DNDScene")
end )

local m = LSceneNewRoulette
m.pUILayer = nil
m.pLayout = nil
m.iUpdateSchedule = 0
-- 彩票id
m.iLotteryId = 20042
-- 帮助说明类型
m.iHelpType = 25
-- 转盘速度系数
m.iRotateSpeed = 1
-- 0.01秒转的速度(度数)
m.iAngleSpeed = 3.6
-- 旋转的角度
m.iRotateAngle = 0

-- 状态
m.STATE_START = 1
m.STATE_QUICK = 2
m.STATE_SLOW = 3
m.STATE_FINISH = 4
m.STATE_END = 5
m.iCurrentState = 5

-- 旋转的时间
m.iRotateTime = 0
-- 旋转到的角度
m.iToRotateAngle = -1
-- 开始停止
m.isStartStop = false

-- 抽奖类型
m.iRouletteListType = 24
m.iRouletteType = { 24, 25 }
m.iCurrentRouletteType = 0

-- 抽奖是否成功
m.isRouletteOK = false

-- 抽奖物品索引
m.iGoodsIndex = 0

m.tShopItem = { }
m.tCount = { }

function LSceneNewRoulette:lInit()
    return true
end

function LSceneNewRoulette:lInitUI()
    self.pUILayer = TouchGroup:create()
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_zhuanpan_paideng.json")

    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout)
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        self.pLayout = pLayout
    end
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(self.pUILayer)

    self:AddNetEventListener(MAIN_DRAW, DRAW_GetItemListOk)
    self:AddNetEventListener(MAIN_DRAW, DRAW_DrawOk)
    self:AddNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk)
    self:AddNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetRoulettHeroChipOk)
    g_lglobal:addGetPetNetEvent()

    self.pBtnClose = _.getButtonByName(self.pLayout, 'btnBack')
    self.pBtnRouletteOne = _.getButtonByName(self.pLayout, 'btnShoot1')
    self.pBtnRouletteOneTen = _.getButtonByName(self.pLayout, 'btnShoot10')
    self.pBtnHelp = _.getButtonByName(self.pLayout, 'btnHelp')

    self.pLottery = _.getLabelAtlasByName(self.pLayout, 'labRouletteTickets')

    -- 闪灯
    self.pLight = _.getPanelByName(self.pLayout, 'Panel_caidengL')
    self.pLight:setVisible(false)

    -- 转盘
    self.pRouletrePanlen = _.getImageViewByName(self.pLayout, 'imgRouletteZP')

    -- 指针
    self.pImgPointer = _.getImageViewByName(self.pLayout, 'imgZhizhen')

    self.pActonZhiZhen = ActionManager:shareManager():getActionByName('UI_zhuanpan_paideng.json', 'zhizhen1')
    self.pActonCaiDeng = ActionManager:shareManager():getActionByName('UI_zhuanpan_paideng.json', 'caideng')

    self.pBtnRouletteOne:setBright(false)
    self.pBtnRouletteOneTen:setBright(false)
    self.pBtnRouletteOne:setTouchEnabled(false)
    self.pBtnRouletteOneTen:setTouchEnabled(false)
end

-- 添加货币栏
function LSceneNewRoulette:lAddMoney()
    local pMoney = self.pUILayer:getWidgetByName('panelPlayerMoney')
    if (pMoney ~= nil) then
        local node = DNDPlayerMoney:create()
        pMoney:addNode(clscast(node, 'CCNode'))
    end
end

-- 添加小女孩
function LSceneNewRoulette:lAddGirl()
    local effGirl = 'zui_npc002.ccbi'
    local effect = DNDUiHelper:createCCBEffect(effGirl)
    --  clscast(effect, 'CCNode'):setScale(0.5)
    local pGirl = _.getPanelByName(self.pLayout, 'g6_4')
    pGirl:addNode(clscast(effect, 'CCNode'))
end

-- 按钮事件绑定
function LSceneNewRoulette:lBtnBoundEvent()
    local close = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            if self.pLight:isVisible() == false or self.iRotateTime > 10 then
                g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil)
            end
        end
    end

    local help = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            local pGotoParams = DNDGotoSceneParams:create()
            pGotoParams:setParamA(self.iHelpType)
            g_lglobal:lGotoScene(g_lglobal.SCENEID_PKBOOSEXPLAIN, pGotoParams)
        end
    end

    local roulette = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            self:lStartRoulette(pSend:getTag())
        end
    end

    self.pBtnClose:addTouchEventListener(close)
    self.pBtnHelp:addTouchEventListener(help)
    self.pBtnRouletteOne:addTouchEventListener(roulette)
    self.pBtnRouletteOneTen:addTouchEventListener(roulette)
    self.pBtnRouletteOne:setTag(1)
    self.pBtnRouletteOneTen:setTag(2)
end

-- 刷新奖卷
function LSceneNewRoulette:lRefreshLottery(isAnimation)
    local val = g_lglobal:getAccount():getBagLastNumByItemId(self.iLotteryId)
    if isAnimation == true then
        local delayTime = CCDelayTime:create(0.2)
        local breakScaleto1 = CCScaleTo:create(0.16, 1.4)
        local breakScaleto2 = CCScaleTo:create(0.2, 1)

        local arr = CCArray:create()
        arr:addObject(delayTime)
        arr:addObject(breakScaleto1)
        arr:addObject(breakScaleto2)
        local pSequence = CCSequence:create(arr)
        clscast(self.pLottery, 'CCNode'):runAction(pSequence)

        self.pLottery:setStringValue(val)
    else
        self.pLottery:setStringValue(val)
    end
end

-- 状态
-- m.STATE_START = 1
-- m.STATE_QUICK = 2
-- m.STATE_SLOW = 3
-- m.STATE_FINISH = 4
-- m.STATE_END = 5
-- m.iCurrentState = 5
-- 定时器
function LSceneNewRoulette:lUpdate()
    if self.iCurrentState ~= self.STATE_END then
        if self.iCurrentState == self.STATE_START then
            if self.iRotateTime > 0 then
                self.iCurrentState = self.STATE_QUICK
            end
        elseif self.iCurrentState == self.STATE_QUICK then
            if self.iRotateSpeed < 2.6 then
                self.iRotateTime = 0
                self.iRotateSpeed = self.iRotateSpeed + 0.2
            elseif self.iRotateTime > 1.5 then
                self.iCurrentState = self.STATE_SLOW
            end
        elseif self.iCurrentState == self.STATE_SLOW then
            if self.iRotateSpeed > 1 then
                self.iRotateSpeed = self.iRotateSpeed - 0.1
            else
                if self.isRouletteOK == true then
                    self.iToRotateAngle = -1
                    self.isStartStop = false
                    self.iCurrentState = self.STATE_FINISH
                end
            end
        elseif self.iCurrentState == self.STATE_FINISH then
            if self.iToRotateAngle == -1 then
                self.iToRotateAngle = self:lGetGoodsAngle()
            else
                if self.isStartStop == false then
                    local r = self.iToRotateAngle
                    if self.iRotateAngle > r then r = r + 360 end
                    if (r - self.iRotateAngle) >= 90 and(r - self.iRotateAngle) <=(90 + self.iAngleSpeed * 2) then
                        self.isStartStop = true
                    end
                else
                    self.pActonZhiZhen:setUnitTime(0.8)
                    local rotateto = CCRotateTo:create(3, self.iToRotateAngle)
                    local easeInOut = CCEaseSineOut:create(rotateto)
                    local fun = function()
                        self:lEndRoulette()
                    end
                    local pCallFunc = CCCallFunc:create(fun)
                    local arr = CCArray:create()
                    arr:addObject(easeInOut)
                    arr:addObject(pCallFunc)
                    local pSequence = CCSequence:create(arr)
                    clscast(self.pRouletrePanlen, 'CCNode'):runAction(pSequence)
                    self.iCurrentState = self.STATE_END
                end
            end
        end

        self.iRotateTime = self.iRotateTime + 0.01
        self.iRotateAngle = self.iRotateAngle + self.iAngleSpeed * self.iRotateSpeed
        self.iRotateAngle = self.iRotateAngle % 360
        self.pRouletrePanlen:setRotation(self.iRotateAngle)
    end
end

-- 运行定时器
function LSceneNewRoulette:lRunUpdate()
    local that = self
    local run = function()
        that:lUpdate()
    end
    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(run, 0.01, false)
end

-- 转动转盘
function LSceneNewRoulette:lStartRoulette(iType)

    self.pBtnRouletteOne:setBright(false)
    self.pBtnRouletteOneTen:setBright(false)
    self.pBtnRouletteOne:setTouchEnabled(false)
    self.pBtnRouletteOneTen:setTouchEnabled(false)

    local val = g_lglobal:getAccount():getBagLastNumByItemId(self.iLotteryId)
    local count = 1
    if iType == 1 then
        count = 1
    else
        count = 10
    end
    if val >= count then
        g_lglobal:getAccount():refreshBagItemByItemId(self.iLotteryId, count * -1)
        self:lRefreshLottery(true)
    else
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_PAI_DENG_NOT"));
        self.pBtnRouletteOne:setBright(true)
        self.pBtnRouletteOneTen:setBright(true)
        self.pBtnRouletteOne:setTouchEnabled(true)
        self.pBtnRouletteOneTen:setTouchEnabled(true)
        return;
    end

    self.iCurrentState = self.STATE_START
    self.isRouletteOK = false
    self.iRotateTime = 0
    self.iRotateSpeed = 1
    self.pActonZhiZhen:play()
    self.pActonCaiDeng:play()
    self.pLight:setVisible(true)
    self.pActonZhiZhen:setUnitTime(0.1)
    self.iCurrentRouletteType = iType

    local pData = LNetDraw.new()
    pData.iType = self.iRouletteType[iType]
    lSend(pData, self, false)
end

-- 转盘停止
function LSceneNewRoulette:lEndRoulette()
    self.pBtnRouletteOne:setBright(true)
    self.pBtnRouletteOneTen:setBright(true)
    self.pBtnRouletteOne:setTouchEnabled(true)
    self.pBtnRouletteOneTen:setTouchEnabled(true)
    self.pActonZhiZhen:stop()
    self.pActonCaiDeng:stop()
    self.pLight:setVisible(false)
    self.pImgPointer:setRotation(0)
    self.pActonZhiZhen:setUnitTime(0.1)
    self.iRotateTime = 0

    local data = { }
    data.mode = self.iCurrentRouletteType
    data.tShopItem = self.tShopItem
    data.tCount = self.tCount
    data.pParent = self
    LLayerItmePanel:lAddItmesPanel(data)
end

-- 获取抽奖物品数据
function LSceneNewRoulette:lGetRouleeteData()
    local pData = LNetDrawGetItemList.new()
    pData.iType = self.iRouletteListType
    lSend(pData, self, true)
end

-- 获取抽奖物品所在角度
function LSceneNewRoulette:lGetGoodsAngle()
    return 360 - self.iGoodsIndex * 30
end

function LSceneNewRoulette:lInitRouletteItemList(buf)
    local tItems = { }
    for i = 0, 11 do
        local str = 'imgJiangpin' .. i
        local node = _.getImageViewByName(self.pRouletrePanlen, str)
        table.insert(tItems, node)
    end

    for k, v in pairs(buf.tItemId) do
        local node = tItems[k]
        local icon = _.getImageViewByName(node, 'imgIbai')
        local num = _.getLabelAtlasByName(node, 'labNum')
        local goodsIcon = DNDGoods:create(v)
        icon:addNode(clscast(goodsIcon, 'CCNode'))
    end

    self.pBtnRouletteOne:setBright(true)
    self.pBtnRouletteOneTen:setBright(true)
    self.pBtnRouletteOne:setTouchEnabled(true)
    self.pBtnRouletteOneTen:setTouchEnabled(true)
end

-- 抽奖返回成功
function LSceneNewRoulette:lDrawOk(buf)
    local index = 0;
    self.isRouletteOK = true

    if self.iCurrentRouletteType == 1 then
        index = buf.tDrawIndex[1]
    else
        index = buf.tDrawIndex[10]
    end

    if index == nil then return end

    self.iGoodsIndex = index
    self.tShopItem = buf.tItemsId
    self.tCount = buf.tItemsNum
end

function LSceneNewRoulette:lOnEnter()
    self:lInitUI()
    self:lBtnBoundEvent()
    self:lAddMoney()
    self:lAddGirl()
    self:lRefreshLottery(false)
    self:lRunUpdate()
    self:lGetRouleeteData()
end

function LSceneNewRoulette:lOnNetRecv(buf)
    if buf.iMainType == MAIN_DRAW then
        if buf.iSubType == DRAW_GetItemListOk then
            self:lInitRouletteItemList(buf)
        elseif buf.iSubType == DRAW_DrawOk then
            self:lDrawOk(buf);
        end
    elseif (buf.iMainType == MAIN_TRATE) then
        if (buf.iSubType == TRATE_BuyPretendOk) then
            -- 添加一个外装数据
            g_lglobal:addDress(buf.iShopItemId, buf.iLevel, buf.iPretendId, buf.leftTime, buf.toolsItemNum, 0, buf.iStar, buf.iQuailty);
        end
    else
        g_lglobal:lOnReceiveInviteCallback(buf);
    end
end

function LSceneNewRoulette:lOnExit()
    self:removeNetEventListener(MAIN_DRAW, DRAW_GetItemListOk)
    self:removeNetEventListener(MAIN_DRAW, DRAW_DrawOk)
    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk)
    self:removeNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetRoulettHeroChipOk)
    g_lglobal:removeGetPetNetEvent()
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule)
    end
end

LSceneList[g_lglobal.tSceneId.SCENEID_LUA_NEWROULETTEL] = LSceneNewRoulette
-- endregion
