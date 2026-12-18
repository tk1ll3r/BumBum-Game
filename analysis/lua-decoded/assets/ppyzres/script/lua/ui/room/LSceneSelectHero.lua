-- region LSceneSelectHero.lua
-- Author : GS
-- Date   : 2015/8/7
LSceneSelectHero = class("LSceneSelectHero", function()
    return DNDScene:create(9999)
end
)

local m = LSceneSelectHero
m.pUILayer = nil
m.pItemTemplate = nil  -- 外装列表中的ITEM
m.pItmeTemplatePet = nil -- 宠物列表用的Item
m.pItemTemplateSpace = nil -- 空
m.pPanTempLast = nil
m.pPageView = nil  -- 外装列表
m.pPageViewPet = nil -- 宠物列表
m.pRightBtn = nil
m.pLiftBtn = nil
m.pFaceItemTemp = nil  -- 选中外装的头像框
m.pFaceItemPetTemp = nil -- 选择宠物的头像框
m.pFightPowerLabel = nil -- 战力文本
m.pCaptainContainer = nil -- 队长框

m.TAG_FIGHT_ITEM = -1
m.NAME_ITEM_DI = 'imgWaidi'
m.MAX_ITEM_SELECT = 3  -- 最多可以选择的外装数量
m.MAX_ITME_PET_SELECT = 3 -- 最多可以选择的宠物数量

m.PagItemNum = 12
m.iDataLen = 0 -- 外装数据长度
m.iPetDataLen = 0 -- 宠物数据长度
m.tData = { }  -- 外装数据
m.tPetData = { } -- 宠物数据
m.isLoad = { } --  是否加载外装
m.isLoadPet = { } -- 是否加在宠物
m.tPretendItems = { }   -- 出战外装ITEM    
m.tFightPetItems = { } -- 出战宠物ITEM

m.tItems = { }         -- 外装列表ITEM，被点击过就记录下来
m.tPetItems = { }      -- 宠物item

m.tTab = { }
m.isLoadPretendUI = false
m.isLoadPetUI = false

-- 宠物英雄 3个空位
m.tPretendItme = { }
m.tPetItme = { }
m.pPretendLockTem = nil
m.pPetLockTem = nil


function LSceneSelectHero:lInit()
    local pLNode = clscast(self, "CCNode")
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
    return false
end

-- 初始化ui
function LSceneSelectHero:lInitUI()
    self.pUILayer = TouchGroup:create()
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_Zhandui_Zhenxing.json")
    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout)
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
    end

    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(self.pUILayer)
    self.pLayout = pLayout

    self.pItemTemplate = self.pUILayer:getWidgetByName('item')
    self.pItmeTemplatePet = self.pUILayer:getWidgetByName('item2')
    self.pItemTemplateSpace = self.pUILayer:getWidgetByName('itemdi')
    self.pFaceItemPetTemp = self.pUILayer:getWidgetByName('Panel_pet')
    self.pFaceItemTemp = self.pUILayer:getWidgetByName('Panel_Touxiang')
    self.pFightPowerLabel = clscast(self.pUILayer:getWidgetByName('nlbZhanli'), 'LabelAtlas')
    self.pCaptainContainer = self.pUILayer:getWidgetByName('imgKuang02')
    self.pPretendLockTem = self.pUILayer:getWidgetByName('imgKuang_lock2')
    self.pPetLockTem = self.pUILayer:getWidgetByName('imgKuang_lock')

    self.isLoad = { }
    self.tData = { }
    self.pPanTempLast = self.pUILayer:getWidgetByName('Panel_Page')
    self.pPageView = self.pUILayer:getWidgetByName('pagetView')
    self.pPageViewPet = self.pUILayer:getWidgetByName('pagetView2')
    self.pPageView = clscast(self.pPageView, 'PageView')
    self.pPageViewPet = clscast(self.pPageViewPet, 'PageView')
    self.pRightBtn = self.pUILayer:getWidgetByName('btnZuojian')
    self.pLiftBtn = self.pUILayer:getWidgetByName('btnYoujian')

    local fightTotal = self.pUILayer:getWidgetByName('imgZhanlidi')
    fightTotal:setVisible(false)
end

function LSceneSelectHero:lOnEnter()
    local params = g_lglobal:getGotoSceneParams();
    if (params ~= nil) then
        self.iPvpType = params.paramA
        self.iRoomId = params.paramB
    end
    self:lInitUI()
    self:lTouchBtn()
    self:lInitAndData()
end

-- 初始化 和 确实数据
function LSceneSelectHero:lInitAndData()
    self.mUuId = 0
    self.tMsgUuid = { }

    local claPet = function()
        local claHero = function()
            g_lglobal.pSysMessge:unsubscribe(self.mUuId)
            self:lInitBtnRL()
            self:linitTabBtn()
            self:lInitFightPet()
            self:lInitFightHeros()
            self:lTabCheck(0)
        end

        g_lglobal.pSysMessge:unsubscribe(self.mUuId)
        local dressInfo = g_lglobal:getMyDressData()
        if (dressInfo ~= nil) then
            claHero()
        else
            -- 监听消息
            self.mUuId = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GETMYDRESSOK, claHero)
            table.insert(self.tMsgUuid, self.mUuId)
        end
    end

    -- 监听消息
    self.mUuId = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GETPETDATA, claPet)
    table.insert(self.tMsgUuid, self.mUuId)
    g_lglobal:getAccount():getPetData()
end

-- 初始化左右按钮
function LSceneSelectHero:lInitBtnRL()
    -- 右转换回调
    local onRightBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if (self.pPageView:isEnabled() == true) then
                local page = clscast(self.pPageView, 'PageView'):getCurPageIndex() + 1
                if (page >= self.iDataLen) then return end
                clscast(self.pPageView, 'PageView'):scrollToPage(page)
            else
                local page = clscast(self.pPageViewPet, 'PageView'):getCurPageIndex() + 1
                if (page >= self.iPetDataLen) then return end
                clscast(self.pPageViewPet, 'PageView'):scrollToPage(page)
            end
        end
    end
    -- 左装回调
    local onLeftBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if (self.pPageView:isEnabled() == true) then
                local page = clscast(self.pPageView, 'PageView'):getCurPageIndex() -1
                if (page < 0) then return end
                clscast(self.pPageView, 'PageView'):scrollToPage(page)
            else
                local page = clscast(self.pPageViewPet, 'PageView'):getCurPageIndex() -1
                if (page < 0) then return end
                clscast(self.pPageViewPet, 'PageView'):scrollToPage(page)
            end
        end
    end

    self.pRightBtn:addTouchEventListener(onRightBtn)
    self.pLiftBtn:addTouchEventListener(onLeftBtn)
end

-- 初始化一些切换按钮
function LSceneSelectHero:linitTabBtn()
    for i = 0, 1 do
        local str = 'chbHero' .. i
        local node = self.pUILayer:getWidgetByName(str)
        node = clscast(node, 'CheckBox')
        node:setTag(i)
        node:addEventListenerCheckBox(self:lOnCheckBox())
        table.insert(self.tTab, node)
        if (i == 0) then
            node:setSelectedState(true)
        end
    end

    for i = 0, 2 do
        local str1 = 'imgKuang0' .. i
        local str2 = 'imgKuang1' .. i
        local node1 = self.pUILayer:getWidgetByName(str1)
        local node2 = self.pUILayer:getWidgetByName(str2)
        table.insert(self.tPretendItme, node1)
        table.insert(self.tPetItme, node2)
    end
end

function LSceneSelectHero:lOnCheckBox()
    return function(pSend, iType)
        if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
            clscast(pSend, 'CheckBox'):setSelectedState(true)
            return
        end

        for k, v in pairs(self.tTab) do
            local node = clscast(v, 'CheckBox')
            local fntA = _.getLabelBMFontByName(node, 'imgHero')
            local fntB = _.getLabelBMFontByName(node, 'imgHero2')
            if node:getTag() == pSend:getTag() then
                fntB:setVisible(false)
                fntA:setVisible(true)
                node:setSelectedState(true)
            else
                fntB:setVisible(true)
                fntA:setVisible(false)
                node:setSelectedState(false)
            end
        end

        self:lTabCheck(pSend:getTag())
    end
end

function LSceneSelectHero:lTouchBtn()
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
        end
    end

    local onBtnOk = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local pretendId = { }
            local petId = { }
            local petLevel = { }
            for k, v in pairs(self.tPretendItems) do
                table.insert(pretendId, v:getTag())
            end

            for k, v in pairs(self.tFightPetItems) do
                if v:getTag() == -1 then
                    table.insert(petId, 0)
                else
                    table.insert(petId, v:getTag())
                end
            end

            for k, v in pairs(petId) do
                table.insert(petLevel, self:lGetPetLevel(v))
            end


            g_lglobal.tUndifPretendId = pretendId
            g_lglobal.tUndifPetId = petId
            g_lglobal.tUndifPetLevel = petLevel

            local params = clscast(g_lglobal.pSysMessge, 'DNDSysMessage'):getParamsTpl()
            params.iParamA = self.iPvpType
            params.iParamB = self.iRoomId
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SELECT_HERO, params)

            clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
        end
    end

    -- 关闭按钮
    local btnClose = self.pUILayer:getWidgetByName("btnClose")
    btnClose:addTouchEventListener(onBtnClose)
    -- 确定按钮
    self.pBtnOk = self.pUILayer:getWidgetByName('btnQueding')
    self.pBtnOk:addTouchEventListener(onBtnOk)
    self.pBtnOk:setTouchEnabled(false)
    self.pBtnOk:setBright(false)
end


function LSceneSelectHero:lTabCheck(iType)
    if iType == 0 then
        self:lLoadPagHero()
    else
        self:lLoadPagPetUI()
    end
    self:lTabItem(iType)
end

function LSceneSelectHero:lOnItemClickPet(pItemView, petUUId)

    -- 选中状态
    local pImage = pItemView:getChildByName(self.NAME_ITEM_DI)
    local pImgGou = pImage:getChildByName('imgGou')

    if pImgGou:isVisible() == true then
        DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_CLICK_BTN, 0)
        pImgGou:setVisible(false)
    else
        if self:lIsPetMaxSelectd() == true then return end
        DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_CLICK_BTN, 0)
        pImgGou:setVisible(true)
        -- 被选中后反馈一下
        local ainmation = DNDAnimation:create(clscast(pImage, 'CCNode'))
        ainmation:scaleByAndReverse(nil, 0.05, 1.06)
    end

    self:lUpdataFightPet(petUUId, pImgGou:isVisible(), nil)
end

function LSceneSelectHero:lOnItemClickHandler(pItemView, pretendId)
    -- 选中状态
    local pImage = pItemView:getChildByName(self.NAME_ITEM_DI)
    local pImgGou = pImage:getChildByName('imgGou')
    if pImgGou:isVisible() == true then
        DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_CLICK_BTN, 0)
        pImgGou:setVisible(false)
    else

        if self:lIsMaxSelected() == true then return end
        DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_CLICK_BTN, 0)
        pImgGou:setVisible(true)
        -- 被选中后反馈一下
        local ainmation = DNDAnimation:create(clscast(pImage, 'CCNode'))
        ainmation:scaleByAndReverse(nil, 0.05, 1.06)
    end
    self:lUpdateFightItem(pretendId, pImgGou:isVisible(), nil)
end

-- 判断是否选择达到上限
function LSceneSelectHero:lIsMaxSelected()
    local iCount = 0
    local len = #self.tPretendItems
    for i = 1, len do
        if self.tPretendItems[i]:getTag() >= 0 then iCount = iCount + 1 end
    end
    return iCount >= self.MAX_ITEM_SELECT
end

function LSceneSelectHero:lIsPetMaxSelectd()
    local iCount = 0
    local len = #self.tFightPetItems
    for i = 1, len do
        if self.tFightPetItems[i]:getTag() > 0 then iCount = iCount + 1 end
    end
    return iCount >= self.MAX_ITME_PET_SELECT
end

-- 判断是否已经添加了外装
function LSceneSelectHero:lHasPretendId(pretendId)
    local len = #self.tPretendItems
    for i = 1, len do
        if pretendId == self.tPretendItems[i]:getTag() then return true end
    end
    return false
end


-- 初始化出战英雄
function LSceneSelectHero:lInitFightHeros()
    local tTeamIds = { - 1, - 1, - 1 }
    local pItem = nil
    local pImgCaptain = nil
    -- 队长标签
    for i = 1, 3 do
        if (i <= self.MAX_ITEM_SELECT) then
            pItem = self:lCreateFightItem(i)
            table.insert(self.tPretendItems, pItem)
            -- 初始显示已选择的外装
            local pretendId = tonumber(tTeamIds[i])
            if nil ~= pretendId and pretendId >= 0 then
                self:lUpdateFightItem(pretendId, true, i)
            else
                if (self.tFightPetItems[i]) then
                    self:lIsBright(self.tFightPetItems[i], false)
                end
            end
        end
        local node = clscast(self.tPretendItme[i], 'CCNode')
        node:addChild(pItem)
    end
end

-- 初始化出战宠物
function LSceneSelectHero:lInitFightPet()
    local tTeamIds = { - 1, - 1, - 1 }
    local pItem = nil
    local pImgCaptain = nil
    for i = 1, 3 do
        if (i <= self.MAX_ITME_PET_SELECT) then
            pItem = self:lCreateFightItemPet(i)
            table.insert(self.tFightPetItems, pItem)
            -- 初始显示宠物
            if (tTeamIds[i] > 0) then
                self:lUpdataFightPet(tTeamIds[i], true, i)
            end
        end
        local node = clscast(self.tPetItme[i], 'CCNode')
        node:addChild(pItem)
    end
end


function LSceneSelectHero:lCreateFightItem(index)
    local pItem = self.pFaceItemTemp:clone()
    pItem:setTag(self.TAG_FIGHT_ITEM)

    -- 点击item回调
    local onClickItem = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return end
        DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_CLICK_BTN, 0)
        self:lUpdateFightItem(pItem:getTag(), false, nil)
    end

    pItem:setVisible(false)
    pImgCaptain = pItem:getChildByName('imgDuizhang')
    pImgCaptain:setVisible(index == 1)
    pItem:getChildByName('imgStar0'):setVisible(false)
    pItem:setPosition(CCPoint(0, 0))
    pItem:setTouchEnabled(false)
    pItem:addTouchEventListener(onClickItem)

    return pItem
end

function LSceneSelectHero:lCreateFightItemPet(index)
    local pItem = self.pFaceItemPetTemp:clone()
    pItem:setTag(self.TAG_FIGHT_ITEM)
    -- 点击item回调
    local onClickItem = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return end
        DNDAudioManager:shareAudio():PlaySound(DNDAudioManager.E_S_CLICK_BTN, 0)
        self:lUpdataFightPet(pItem:getTag(), false, nil)
    end

    pItem:setVisible(false)
    pItem:setPosition(CCPoint(0, 0))
    pItem:setTouchEnabled(false)
    pItem:addTouchEventListener(onClickItem)
    return pItem
end

function LSceneSelectHero:lRefFightItem()
    local tTeamIds = { }
    for k, v in pairs(tTeamIds) do
        -- 外装列表显示处理
        local lenList = #self.tItems
        for n = 1, lenList do
            local pListItem = self.tItems[n]
            if pListItem:getTag() == v then
                -- 选中状态更新
                local pImage = pListItem:getChildByName(self.NAME_ITEM_DI)
                local pImgGou = pImage:getChildByName('imgGou')
                pImgGou:setVisible(true)
            end
        end
    end
end

function LSceneSelectHero:lRefFightPetItem()
    local tTeamIds = { }
    for k, v in pairs(tTeamIds) do
        -- 外装列表显示处理
        local lenList = #self.tPetItems
        for n = 1, lenList do
            local pListItem = self.tPetItems[n]
            if pListItem:getTag() == v then
                -- 选中状态更新
                local pImage = pListItem:getChildByName(self.NAME_ITEM_DI)
                local pImgGou = pImage:getChildByName('imgGou')
                pImgGou:setVisible(true)
            end
        end
    end
end

function LSceneSelectHero:lUpdataFightPet(petUUid, isSelect, position)

    local data = self:lGetPetDataByUuid(petUUid)

    if (data == nil) then return end

    local pItem = nil
    local pos = 1

    if (position == nil) then
        local lenItems = #self.tFightPetItems
        for i = 1, lenItems do
            pItem = self.tFightPetItems[i]
            pos = i
            -- 找一个空位置
            if isSelect == true and pItem:getTag() == self.TAG_FIGHT_ITEM then
                break
                -- 找指定的位置
            elseif isSelect == false and pItem:getTag() == petUUid then
                break
            end
        end
    else
        pos = position
        pItem = self.tFightPetItems[position]
    end

    -- 显示相关数据信息
    if nil ~= pItem then
        if true == isSelect then
            pItem:setTag(petUUid)
            pItem:setVisible(true)

            -- 头像
            local pIcon = _.getImageViewByName(pItem, 'imgCWlock')
            pIcon:loadTexture(UI_PATH_EQUIP .. data.icon)
            if (isSelect == true) then
                if (self.tPretendItems[pos]) then
                    if (self.tPretendItems[pos]:getTag() == self.TAG_FIGHT_ITEM) then
                        DNDUiHelper:addColorGray(clscast(pIcon, "ImageView"):getVirtualRenderer())
                    end
                end
            end

            -- 等级
            local pLevel = _.getLabelAtlasByName(pItem, 'nlbCWdengji')
            pLevel:setStringValue(data.pet_level)

            -- 星星
            local imagStar = _.getImageViewByName(pItem, 'imgStarBg')
            imagStar:setVisible(false)

            -- 交互
            local ainmation = DNDAnimation:create(clscast(pItem, 'CCNode'))
            ainmation:easebackout()

            -- 框
            local pKuang = _.getImageViewByName(pItem, 'imgPetkuang')
            self:lSetPetItemBorderColor(pKuang, data.star)
        else
            pItem:setTag(self.TAG_FIGHT_ITEM)
            pItem:setVisible(false)
        end

        -- 外装列表显示处理
        local lenList = #self.tPetItems
        for n = 1, lenList do
            local pListItem = self.tPetItems[n]
            if pListItem:getTag() == petUUid then
                -- 选中状态更新
                local pImage = pListItem:getChildByName(self.NAME_ITEM_DI)
                local pImgGou = pImage:getChildByName('imgGou')
                pImgGou:setVisible(isSelect)
                break
            end
        end

        -- 开启或关闭点击事件
        pItem:setTouchEnabled(isSelect)
    end
end

function LSceneSelectHero:lIsBright(pItem, isBright)

    -- 头像
    local pIcon = _.getImageViewByName(pItem, 'imgCWlock')
    -- 框
    local pKuang = _.getImageViewByName(pItem, 'imgPetkuang')


    if isBright == false then
        DNDUiHelper:addColorGray(clscast(pIcon, "ImageView"):getVirtualRenderer())
        DNDUiHelper:addColorGray(clscast(pKuang, "ImageView"):getVirtualRenderer())
    else
        DNDUiHelper:removeColorGray(clscast(pIcon, "ImageView"):getVirtualRenderer())
        DNDUiHelper:removeColorGray(clscast(pKuang, "ImageView"):getVirtualRenderer())
    end
    -- 星
    for i = 1, 5 do
        local str = 'imgXing' .. i
        local node = _.getImageViewByName(pItem, str)
        if (isBright == false) then
            DNDUiHelper:addColorGray(clscast(node, "ImageView"):getVirtualRenderer())
        else
            DNDUiHelper:removeColorGray(clscast(node, "ImageView"):getVirtualRenderer())
        end
    end
end


function LSceneSelectHero:lUpdateFightItem(pretendId, isSelect, position)

    -- 如果选择的外装已经存在，就不作处理
    if isSelect and self:lHasPretendId(pretendId) == true then return end

    local goods = g_lglobal:getOriginalGoodsById(pretendId)
    if (goods == nil) then return end

    local pItem = nil
    local pos = 1
    if (position == nil) then
        local lenItems = #self.tPretendItems
        for i = 1, lenItems do
            pos = i
            pItem = self.tPretendItems[i]
            -- 找一个空位置
            if isSelect == true and pItem:getTag() == self.TAG_FIGHT_ITEM then
                break
                -- 找指定的位置
            elseif isSelect == false and pItem:getTag() == pretendId then
                break
            end
        end
    else
        pos = position
        pItem = self.tPretendItems[position]
    end

    if (self.tFightPetItems[pos]) then
        self:lIsBright(self.tFightPetItems[pos], isSelect)
    end

    -- 显示相关数据信息
    if nil ~= pItem then
        -- 头像框容器
        local pIconContainer = pItem:getChildByName('imgTouxiang')
        pIconContainer:removeAllNodes()
        -- 星星容器
        local pStarContainer = pItem:getChildByName('imgXingdi')
        pStarContainer:removeAllChildren()
        pStarContainer:setVisible(false)
        pStarContainer:removeAllNodes()

        if true == isSelect then
            pItem:setTag(pretendId)
            pItem:setVisible(true)

            -- 外装头像
            local pGoodIcon = DNDGoods:create(pretendId, false)
            pIconContainer:addNode(clscast(pGoodIcon, 'CCNode'))

            -- 交互
            local ainmation = DNDAnimation:create(clscast(pItem, 'CCNode'))
            ainmation:easebackout()

            -- 外装等级
            local pImgLevel = _.getImageViewByName(pItem, 'imgDengjidi')
            _.getLabelAtlasByName(pImgLevel, 'nlbDengji'):setStringValue(g_lglobal.lGetSelectHeroInfo(pretendId).hero_level)

            -- 星星
            local starNode = pItem:getChildByName('imgStar0')
            starNode:setVisible(false)

            -- 战斗力
            local pZhanDou = _.getImageViewByName(pItem, 'imgZhanli')
            pZhanDou:setVisible(false)
        else
            pItem:setTag(self.TAG_FIGHT_ITEM)
            pItem:setVisible(false)
        end

        -- 外装列表显示处理
        local lenList = #self.tItems
        for n = 1, lenList do
            local pListItem = self.tItems[n]
            if pListItem:getTag() == pretendId then
                -- 选中状态更新
                local pImage = pListItem:getChildByName(self.NAME_ITEM_DI)
                local pImgGou = pImage:getChildByName('imgGou')
                pImgGou:setVisible(isSelect)
                break
            end
        end

        -- 开启或关闭点击事件
        pItem:setTouchEnabled(isSelect)
    end

    self:lRefreshBtnOk()
end

-- 加载外装
function LSceneSelectHero:lLoadPagHero()
    self.pPageView:setEnabled(true)
    self.pPageViewPet:setEnabled(false)
    self.pPageView:setScale(1)
    self.pPageViewPet:setScale(0)

    if self.isLoadPretendUI == false then
        self.tData = self:lFindBDYData()
        local len = #self.tData
        self.iDataLen = len
        local pageCount = math.ceil(len / self.PagItemNum)
        if pageCount == 0 then pageCount = 1 end

        for i = 1, pageCount do
            local node = self.pPanTempLast:clone()
            node:setTag(999)
            self.pPageView:addPage(clscast(node, 'Layout'))
            table.insert(self.isLoad, false)
        end

        -- 当前页
        local nowPage = 1
        local onEquipPageChange = function(pSend, iType)
            if (iType ~= PAGEVIEW_EVENT_TURNING) then return end
            local pageView = clscast(self.pPageView, 'PageView')
            local couPageIndex = pageView:getCurPageIndex()
            if (couPageIndex ~= self.iPage) then
                self:lLoadPageA(couPageIndex + 1, 0)
                self:lIsShowBtn(couPageIndex, 0)
            end
        end
        clscast(self.pPageView, 'PageView'):addEventListenerPageView(onEquipPageChange)

        self:lLoadPageAnima(nowPage)
        clscast(self.pPageView, 'PageView'):moveToPage(nowPage - 1)
        self.isLoadPretendUI = true
        self.pPageViewPet:setEnabled(false)
    else
        local pageView = clscast(self.pPageView, 'PageView')
        local couPageIndex = pageView:getCurPageIndex()
        self:lIsShowBtn(couPageIndex, 0)
    end
end

-- 加载宠物
function LSceneSelectHero:lLoadPagPetUI()
    self.pPageView:setEnabled(false)
    self.pPageViewPet:setEnabled(true)
    self.pPageView:setScale(0)
    self.pPageViewPet:setScale(1)

    if self.isLoadPetUI == false then
        self.tPetData = self:lGetPetData()
        local len = #self.tPetData
        self.iPetDataLen = len
        local pageCount = math.ceil(len / self.PagItemNum)
        if pageCount == 0 then pageCount = 1 end

        for i = 1, pageCount do
            local node = self.pPanTempLast:clone()
            node:setTag(999)
            self.pPageViewPet:addPage(clscast(node, 'Layout'))
            table.insert(self.isLoadPet, false)
        end
        -- 当前页
        local nowPage = 1
        local onEquipPageChange = function(pSend, iType)
            if (iType ~= PAGEVIEW_EVENT_TURNING) then return end
            local pageView = clscast(self.pPageViewPet, 'PageView')
            local couPageIndex = pageView:getCurPageIndex()
            if (couPageIndex ~= self.iPage) then
                self:lLoadPageA(couPageIndex + 1, 1)
                self:lIsShowBtn(couPageIndex, 1)
            end
        end
        clscast(self.pPageViewPet, 'PageView'):addEventListenerPageView(onEquipPageChange)
        self.isLoadPetUI = true
        clscast(self.pPageViewPet, 'PageView'):moveToPage(nowPage - 1)
    else
        local pageView = clscast(self.pPageViewPet, 'PageView')
        local couPageIndex = pageView:getCurPageIndex()
        self:lIsShowBtn(couPageIndex, 1)
    end
end

function LSceneSelectHero:lLoadPageAnima(page)
    self.isLoad[page] = true
    local pageLayer = clscast(self.pPageView:getPage(page - 1), 'Layout')
    local x = 126
    local y = 192

    local n =(page - 1) * self.PagItemNum + 1
    local len = n + self.PagItemNum - 1
    local length = self.iDataLen
    local k = 1
    for i = n, len do
        local item = nil
        if (i > length) then
            item = self:lCreateSpace(self.tPetData[i])
        else
            item = self:lCreateItem(self.tData[i], i)
        end
        pageLayer:addChild(item)
        item = clscast(item, 'CCNode')
        local a = k % 2
        local b = math.ceil(k / 2)
        if (k == 1) or(k == 4) or(k == 5) or(k == 8) or(k == 9) or(k == 12) then
            self:lPlayAnima(item, false)
        else
            self:lPlayAnima(item, true)
        end
        item:setPosition(CCPoint(x *(b - 1) + 2, y * a - 4))
        k = k + 1
    end
end

function LSceneSelectHero:lPlayAnima(item, isDelay)
    item:setVisible(false)
    local run = function()
        local ainmation = DNDAnimation:create(clscast(item:getChildByName(self.NAME_ITEM_DI), 'CCNode'))
        item:setVisible(true)
        ainmation:easebackout()
    end

    local pDelayTime = nil
    if (isDelay == true) then
        pDelayTime = CCDelayTime:create(0.25)
        local pCallFunc = CCCallFunc:create(run)
        local arr = CCArray:create()
        arr:addObject(pDelayTime)
        arr:addObject(pCallFunc)
        local pSequence = CCSequence:create(arr)
        clscast(self, 'CCNode'):runAction(pSequence)
    else
        run()
    end
end

function LSceneSelectHero:lLoadPageA(page, iType)

    if (iType == 0) then
        if (self.isLoad[page] == false) then
            self:lLoadPageB(page)
        end

        if (self.isLoad[page + 1] == false) then
            self:lLoadPageB(page + 1)
        end

        if (self.isLoad[page - 1] == false) then
            self:lLoadPageB(page - 1)
        end
    else
        if (self.isLoadPet[page] == false) then
            self:lLoadPagePet(page)
        end

        if (self.isLoadPet[page + 1] == false) then
            self:lLoadPagePet(page + 1)
        end

        if (self.isLoadPet[page - 1] == false) then
            self:lLoadPagePet(page - 1)
        end
    end

end

function LSceneSelectHero:lLoadPagePet(page)
    self.isLoadPet[page] = true
    local run = function()
        local pageLayer = clscast(self.pPageViewPet:getPage(page - 1), 'Layout')
        if (pageLayer == nil) then
            return
        end
        local x = 126
        local y = 192

        local n =(page - 1) * self.PagItemNum + 1
        local len = n + self.PagItemNum - 1
        local length = self.iPetDataLen
        local k = 1
        for i = n, len do
            local item = nil
            if (i > length) then
                item = self:lCreateSpace(self.tPetData[i])
            else
                item = self:lCreateItemPet(self.tPetData[i])
            end
            _.addChild(pageLayer, item)
            item = clscast(item, 'CCNode')
            local a = k % 2
            local b = math.ceil(k / 2)
            item:setPosition(CCPoint(x *(b - 1) + 2, y * a - 4))
            k = k + 1
        end
        self:lRefFightPetItem()

    end
    local pDelayTime = CCDelayTime:create(0.25)
    local pCallFunc = CCCallFunc:create(run)
    local arr = CCArray:create()
    arr:addObject(pDelayTime)
    arr:addObject(pCallFunc)
    local pSequence = CCSequence:create(arr)
    clscast(self, 'CCNode'):runAction(pSequence)
end

function LSceneSelectHero:lLoadPageB(page)
    self.isLoad[page] = true
    local run = function()
        local pageLayer = clscast(self.pPageView:getPage(page - 1), 'Layout')
        if (pageLayer == nil) then
            return
        end
        local x = 126
        local y = 192

        local n =(page - 1) * self.PagItemNum + 1
        local len = n + self.PagItemNum - 1
        local length = self.iDataLen
        local k = 1
        for i = n, len do
            local item = nil
            if (i > length) then
                item = self:lCreateSpace(self.tPetData[i])
            else
                item = self:lCreateItem(self.tData[i], i)
            end
            _.addChild(pageLayer, item)
            item = clscast(item, 'CCNode')
            local a = k % 2
            local b = math.ceil(k / 2)
            item:setPosition(CCPoint(x *(b - 1) + 2, y * a - 4))
            k = k + 1
        end
        self:lRefFightItem()
    end

    local pDelayTime = CCDelayTime:create(0.55)
    local pCallFunc = CCCallFunc:create(run)
    local arr = CCArray:create()
    arr:addObject(pDelayTime)
    arr:addObject(pCallFunc)
    local pSequence = CCSequence:create(arr)
    clscast(self, 'CCNode'):runAction(pSequence)
end

-- 判断时候显示 左右按钮
function LSceneSelectHero:lIsShowBtn(page, iType)
    if (page == 0) then
        self.pLiftBtn:setEnabled(false)
    else
        self.pLiftBtn:setEnabled(true)
    end
    if (iType == 0) then
        local len = math.ceil(self.iDataLen / self.PagItemNum) -1
        if (page >= len) then
            self.pRightBtn:setEnabled(false)
        else
            self.pRightBtn:setEnabled(true)
        end
    else
        local len = math.ceil(self.iPetDataLen / self.PagItemNum) -1
        if (page >= len) then
            self.pRightBtn:setEnabled(false)
        else
            self.pRightBtn:setEnabled(true)
        end
    end
end

function LSceneSelectHero:lCreateSpace()
    local item = self.pItemTemplateSpace:clone()
    item:setScale(0.85)
    return item
end

function LSceneSelectHero:lCreateItemPet(tData)
    local item = self.pItmeTemplatePet:clone()
    table.insert(self.tPetItems, item)
    -- 设置tag,用于查找相应的item
    item:setTag(tData.pet_id)
    item:setScale(0.85)

    local pImage = item:getChildByName(self.NAME_ITEM_DI)
    local pGou = pImage:getChildByName('imgGou')
    pGou:setVisible(false)
    -- 宠物框
    local kuang = _.getImageViewByName(item, 'imgPetkuang')
    self:lSetPetItemBorderColor(kuang, tData.star)
    local imagStar = _.getImageViewByName(item, 'imgStarBg')
    imagStar:setVisible(false)

    -- 头像
    local pIcon = _.getImageViewByName(pImage, 'imgWaix')
    pIcon:loadTexture(UI_PATH_EQUIP .. tData.icon)

    -- 助战
    local pZZ = _.getImageViewByName(item, 'imgDuizhang')
    pZZ:setVisible(false)


    local levle = _.getLabelAtlasByName(kuang, 'nlbCWdengji')
    levle:setStringValue(tData.pet_level)

    -- 技能
    local pSkillIcon = _.getImageViewByName(pImage, 'imgBDJNkuang2')
    local skillId = 0
    local skillNode = nil

    if (tData.skillId2 > 0) then
        skillId = tData.skillId2
        skillNode = DNDSkillIcon:create(skillId, tData.star, true)
        clscast(skillNode, 'CCNode'):setScale(0.9)
        pSkillIcon:addNode(clscast(skillNode, 'CCNode'))
        pSkillIcon:setTouchEnabled(true)
        if (tData.star < 4) then
            skillNode:setBright(false)
        end
        pSkillIcon:setVisible(true)
        if tData.tryMode == 3 then
            skillNode:setBright(false)
        end
    else
        pSkillIcon:setVisible(false)
        local pBg = _.getImageViewByName(pImage, 'imgCWdi')
        local pNot = _.getImageViewByName(pImage, 'not')
        pBg:setOpacity(100)
        pNot:setVisible(true)
    end

    -- item 回调
    local onItem = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return end
        self:lOnItemClickPet(item, tData.pet_id)
    end

    item:addTouchEventListener(onItem)
    item:setTouchEnabled(true)

    if (tData.tryMode == 3) then
        DNDUiHelper:addColorGray(clscast(kuang, "ImageView"):getVirtualRenderer())
        DNDUiHelper:addColorGray(clscast(pIcon, "ImageView"):getVirtualRenderer())
        _.getImageViewByName(item, 'imgSuo'):setVisible(true)
        _.getImageViewByName(item, 'imgHeidi'):setVisible(true)


        local onLockItem = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return end
            if tData.is_free == 1 then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_SELECT_PET_LOCK"), 2)
            elseif tData.is_free == 0 then
                local str = string.format(g_lglobal:getClientText("E_SELECT_PET_LOCK_LEVEL"), tonumber(tData.param))
                DNDUiHelper:showMessage(str, 2)
            end
        end
        item:addTouchEventListener(onLockItem)

    elseif (tData.tryMode == 1) then
        _.getImageViewByName(item, 'imgXianmian'):setVisible(true)
    end

    return item
end


function LSceneSelectHero:lCreateItem(tData, index)
    local item = self.pItemTemplate:clone()
    local goods = g_lglobal:getOriginalGoodsById(tData.hero_id)
    if (goods == nil) then return item end
    table.insert(self.tItems, item)

    -- 设置tag,用于查找相应的item
    item:setTag(tData.hero_id)
    item:setScale(0.85)

    local pImage = item:getChildByName(self.NAME_ITEM_DI)
    local pGou = pImage:getChildByName('imgGou')
    pGou:setVisible(false)

    -- 主角
    local pMy = item:getChildByName('imgDuizhang')
    pMy:setVisible(false)

    -- 外装
    local pBDYIcon = pImage:getChildByName('imgWaix')
    clscast(pBDYIcon, 'ImageView'):loadTexture(UI_PATH_ICON .. goods.icon)
    pBDYIcon:setVisible(true)

    -- item 回调
    local onItem = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return end
        self:lOnItemClickHandler(item, goods.id)
    end
    pBDYIcon:addTouchEventListener(onItem)
    pBDYIcon:setTouchEnabled(true)


    -- 道具购买
    local pBtn = item:getChildByName('btnBuyitem')
    pBtn:setVisible(false)
    pBtn:setTouchEnabled(false)

    -- 道具
    local pPropIcon = pImage:getChildByName('imgT_R')
    pPropIcon:setTouchEnabled(true)
    local pKuang = pImage:getChildByName('imgBDJNkuang2')
    clscast(pKuang, 'ImageView'):loadTexture(UI_PATH_HUD .. "imgBDJNkuang2" .. ".png")
    pKuang:setVisible(true)
    clscast(pPropIcon, 'ImageView'):setOpacity(0)
    clscast(pPropIcon, 'ImageView'):removeAllNodes()

    -- 道具 技能
    local level = tData.hero_level
    local dressIcon = DNDSkillIcon:create(goods.addition_skill_id, level, true)
    if (dressIcon ~= nil) then
        dressIcon:hideSkillBorder(true)
        clscast(pPropIcon, 'CCNode'):addNode(clscast(dressIcon, 'CCNode'), 1, 888)

        if tData.tryMode == 3 then
            dressIcon:setBright(false)
            DNDUiHelper:addColorGray(clscast(pKuang, "ImageView"):getVirtualRenderer())
        end
    end
    pPropIcon:setVisible(true)

    -- 数量
    local pNumImage = item:getChildByName('img9Cw')
    pNumImage:setVisible(false)

    -- 等级
    local pImagLv = item:getChildByName('imgLv')
    local pLv = pImagLv:getChildByName('nlbShu')
    clscast(pLv, 'LabelAtlas'):setStringValue(level)

    -- 资质
    local ImagZz = pImage:getChildByName('Image_ZZ')
    ImagZz:setVisible(false)

    -- 战斗力
    local pZhanDou = _.getImageViewByName(pImage, 'imgZhanli_0')
    pZhanDou:setVisible(false)

    -- 星星
    local parentNode = item:getChildByName('starparent')
    local starNode = item:getChildByName('imgStar1')
    parentNode:setVisible(false)
    starNode:setVisible(false)
    --  self:lRefStraNum(goods.id, parentNode, starNode)

    if (tData.tryMode == 3) then
        DNDUiHelper:addColorGray(clscast(pBDYIcon, "ImageView"):getVirtualRenderer())
        pImagLv:setVisible(false)
        _.getImageViewByName(item, 'imgSuo'):setVisible(true)
        _.getImageViewByName(item, 'imgHeidi'):setVisible(true)

        local onLockItem = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return end
            if tData.is_free == 1 then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_SELECT_HERO_LOCK"), 2)
            elseif tData.is_free == 0 then
                local param = string.split(tData.param, ',')
                local str = string.format(g_lglobal:getClientText("E_SELECT_HERO_LOCK_LEVEL"), tonumber(param[1]), tonumber(param[2]))
                DNDUiHelper:showMessage(str, 2)
            end
        end
        pBDYIcon:addTouchEventListener(onLockItem)
    elseif (tData.tryMode == 1) then
        _.getImageViewByName(item, 'imgXianmian'):setVisible(true)
    end

    return item
end

-- 刷新英雄的星星
function LSceneSelectHero:lRefStraNum(pretendId, parentNode, starNode)
    local imgParentStars = clscast(parentNode, 'ImageView')
    imgParentStars:removeAllNodes()
    local imagStar = clscast(starNode, 'ImageView')
    imagStar:setVisible(true)
    if (pretendId <= 0) then
        imgParentStars:setVisible(false)
        imagStar:setVisible(false)
        return
    end

    local star = 0

    local dress = g_lglobal:getMyDressByItemId(pretendId)

    if (dress ~= nil) then
        star = dress.star
        if (dress.leftTime > 0) then
            imagStar:loadTexture(UI_NORMAL_PATH .. 'imgXing4.png')
        end
    end

    local width = starNode:getSize().width
    local tPostX = { }

    if (star == 1) or(star == 3) or(star == 5) then
        table.insert(tPostX, 0)
        if (star >= 3) then
            table.insert(tPostX, 0 - width)
            table.insert(tPostX, 0 + width)
        end
        if (star >= 5) then
            table.insert(tPostX, 0 - width * 2)
            table.insert(tPostX, 0 + width * 2)
        end
    elseif (star == 2) or(star == 4) then
        table.insert(tPostX, 0 + width * 0.5)
        table.insert(tPostX, 0 - width * 0.5)
        if (star >= 4) then
            table.insert(tPostX, 0 + width * 1.5)
            table.insert(tPostX, 0 - width * 1.5)
        end
    end

    for k, v in pairs(tPostX) do
        local node = imagStar:clone()
        node = clscast(node, 'CCNode')
        imgParentStars:addChild(node)
        node:setPosition(CCPoint(v, 0))
    end

    imagStar:setVisible(false)
    if (star == 0) then imgParentStars:setVisible(false) end
end

function LSceneSelectHero:lSetPetItemBorderColor(node, star)
    node = clscast(node, 'CCNode')
    if (star == 1) then
        node:setColor(ccc3(112, 255, 19))
    elseif (star == 2) then
        node:setColor(ccc3(46, 149, 255))
    elseif (star == 3) then
        node:setColor(ccc3(170, 46, 255))
    elseif (star == 4) then
        node:setColor(ccc3(255, 146, 46))
    elseif (star == 5) then
        node:setColor(ccc3(255, 33, 20))
    end
end

-- 宠物 和 英雄 层级交换
function LSceneSelectHero:lTabItem(iType)
    if (iType == 1) then
        for i = 1, 3 do
            local node = clscast(self.tPretendItme[i], 'CCNode')
            local node2 = clscast(self.tPetItme[i], 'CCNode')
            node:setZOrder(0)
            node:setOpacity(200)
            node2:setZOrder(2)
            node2:setOpacity(255)
            local ainmation = DNDAnimation:create(clscast(node2, 'CCNode'))
            ainmation:easebackout()
        end
        for k, v in pairs(self.tPretendItems) do
            if (v:getTag() ~= self.TAG_FIGHT_ITEM) then
                v:setTouchEnabled(false)
            end
        end
        for k, v in pairs(self.tFightPetItems) do
            if (v:getTag() ~= self.TAG_FIGHT_ITEM) then
                v:setTouchEnabled(true)
            end
        end
    else
        for i = 1, 3 do
            local node = clscast(self.tPretendItme[i], 'CCNode')
            local node2 = clscast(self.tPetItme[i], 'CCNode')
            node:setZOrder(2)
            node:setOpacity(255)
            node2:setZOrder(0)
            node2:setOpacity(200)
            local ainmation = DNDAnimation:create(clscast(node, 'CCNode'))
            ainmation:easebackout()
        end

        for k, v in pairs(self.tPretendItems) do
            if (v:getTag() ~= self.TAG_FIGHT_ITEM) then
                v:setTouchEnabled(true)
            end
        end
        for k, v in pairs(self.tFightPetItems) do
            if (v:getTag() ~= self.TAG_FIGHT_ITEM) then
                v:setTouchEnabled(false)
            end
        end
    end
end

-- 找到外装的数据
function LSceneSelectHero:lFindBDYData()
    -- 条件
    local t0 = { }
    -- 当前拥有
    local t1 = { }
    -- 免费
    local t2 = { }
    -- 剩下的
    local t = { }

    for k, v in pairs(g_lglobal.tSelectHeroData) do
        local isHave = true
        local a = v
        a.tryMode = 2

        if v.is_free == 2 then
            a.tryMode = 1
            table.insert(t2, a)
        elseif v.is_free == 1 then
            local dress = g_lglobal:getMyDressByItemId(v.hero_id)
            if dress then
                table.insert(t1, a)
            else
                isHave = false
            end
        elseif v.is_free == 0 then
            local dress = g_lglobal:getMyDressByItemId(v.hero_id)
            local param = string.split(v.param, ',')
            if dress and dress.star >= tonumber(param[1]) and dress.level >= tonumber(param[2]) then
                table.insert(t1, a)
            else
                isHave = false
            end
        end

        if isHave == false then
            a.tryMode = 3
            table.insert(t, a)
        end
    end

    for k, v in pairs(t1) do
        table.insert(t2, v)
    end

    for k, v in pairs(t0) do
        table.insert(t2, v)
    end

    for k, v in pairs(t) do
        table.insert(t2, v)
    end

    return t2
end

-- 找到宠物的数据
function LSceneSelectHero:lGetPetData()

    local petData = g_lglobal:getAccount():getPetBaseInfo()
    local vItemId = petData.vPetShopId
    local vItLevel = petData.vPetLevel

    local tIcon = { }
    local tLevel = { }
    local itemLen = vItemId:size()
    for i = 0, itemLen - 1 do
        local goods = g_lglobal:getOriginalGoodsById(vItemId[i])
        table.insert(tIcon, goods.icon)
        table.insert(tLevel, vItLevel[i])
    end

    -- 有这个宠物
    local isHaveIcon = function(petId)
        local icon = g_lglobal:getOriginalGoodsById(petId).icon
        for k, v in pairs(tIcon) do
            if v == icon then
                return true
            end
        end
        return false
    end

    -- 有满足条件的宠物
    local isHaveIconAndLevel = function(petId, petLevel)
        local icon = g_lglobal:getOriginalGoodsById(petId).icon
        for k, v in pairs(tIcon) do
            if v == icon and tLevel[k] >= petLevel then
                return true
            end
        end
        return false
    end

    -- 条件
    local t0 = { }
    -- 当前拥有
    local t1 = { }
    -- 免费
    local t2 = { }
    -- 剩下的
    local t = { }

    for k, v in pairs(g_lglobal.tSelectPetData) do
        local isHave = true
        local a = v
        a.tryMode = 2

        local goods = g_lglobal:getOriginalGoodsById(v.pet_id)
        local equInfo = g_lglobal:getEquipmentAttrInfo(v.pet_level, goods.type, goods.quality, goods.role)
        a.star = equInfo.advanced_level + equInfo.quality
        a.icon = goods.icon
        a.skillId1 = goods.addition_skill_id
        a.skillId2 = goods.addition_skill_id2

        if v.is_free == 2 then
            a.tryMode = 1
            table.insert(t2, a)
        elseif v.is_free == 1 then
            if isHaveIcon(v.pet_id) == true then
                table.insert(t1, a)
            else
                isHave = false
            end
        elseif v.is_free == 0 then

            if isHaveIconAndLevel(v.pet_id, v.pet_level) == true then
                table.insert(t1, a)
            else
                isHave = false
            end
        end

        if isHave == false then
            a.tryMode = 3
            table.insert(t, a)
        end
    end

    for k, v in pairs(t1) do
        table.insert(t2, v)
    end

    for k, v in pairs(t0) do
        table.insert(t2, v)
    end

    for k, v in pairs(t) do
        table.insert(t2, v)
    end

    return t2
end

function LSceneSelectHero:lGetPetLevel(petId)
    if petId <= 0 then return 0 end
    for k, v in pairs(g_lglobal.tSelectPetData) do
        if v.pet_id == petId then
            return v.pet_level
        end
    end
    return 0
end

function LSceneSelectHero:lGetPetDataByUuid(petId)
    for k, v in pairs(self.tPetData) do
        if v.pet_id == petId then
            return v
        end
    end
end

function LSceneSelectHero:lRefreshBtnOk()
    local lenItems = #self.tPretendItems
    local isHave = false
    for i = 1, lenItems do
        local pItem = self.tPretendItems[i]
        if pItem:getTag() ~= self.TAG_FIGHT_ITEM then
            isHave = true
            break
        end
    end

    self.pBtnOk:setTouchEnabled(isHave)
    self.pBtnOk:setBright(isHave)
end

function LSceneSelectHero:lOnNetRecv(buf)

end


function LSceneSelectHero:lOnExit()
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = { }
end





LSceneList[g_lglobal.tSceneId.SCENEID_LUA_SELECTHERO_NOT] = LSceneSelectHero

-- endregion
