-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/10/19
-- 此文件由[BabeLua]插件自动生成
-- LSceneNewPvp = class("LSceneNewPvp", function()
--    return clscast(clscast(DNDScene:scene(g_lglobal.tSceneId.SCENEID_LUA_NEW_PVP), "CCNode"):getChildByTag(g_lglobal.tSceneId.SCENEID_LUA_NEW_PVP), "DNDScene")
-- end )

LSceneNewPvp = class("LSceneNewPvp", function()
    return DNDScene:create()
end )

local m = LSceneNewPvp
m.pLayout = nil
m.tTagLevel = { 20, 30, 40, 50 } ----- 等级的规则是怎么样的 不清楚
m.playerLevel = 0 -- 玩家等级
m.tPageData = { }
m.currSelectLevel = 0
m.iSelectType = 0
m.currSelectPageIndex = 0

m.TAG_REFRESH = 0
m.TAG_NORMAL = 1
m.intoRoom = false

m.iBattleModeType = 0
m.iUpdateScheduleTime = 0

m.isKuafu = false

m.tMsgUuid = { }


function LSceneNewPvp:lInit()
    local pLNode = clscast(self, "CCNode")
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
    return false
    -- return true
end

function LSceneNewPvp:lInitUI()
    self.pUILayer = TouchGroup:create()
    local pLayout = nil
    if self.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_INDIS then
        pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_pvp_room_wu.json")
    else
        pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_pvp_room.json")
    end
    if (pLayout ~= nil) then
        self.pLayout = pLayout
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        self.pUILayer:addWidget(pLayout)
    end
    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(self.pUILayer)

    self.pRoomTemplate = _.getButtonByName(self.pLayout, 'btnFang')

    self.pCreateBtn = _.getButtonByName(self.pLayout, 'btnZhan')
    self.pQuickGameBtn = _.getButtonByName(self.pLayout, 'btnKuai')
    self.pBackBtn = _.getButtonByName(self.pLayout, 'btnBack')
    self.pCreateBtn:addTouchEventListener(self:lOnCreateRoom())
    self.pQuickGameBtn:addTouchEventListener(self:lOnQuickGame())
    self.pBackBtn:addTouchEventListener(self:lOnBackRoom())
    self.pLastTiem = _.getLabelBMFontByName(self.pLayout, 'fntShuTime')
    self.pFindBtn = _.getButtonByName(self.pLayout, 'Button_403_0')
    self.pFindBtn:addTouchEventListener(self:lOnFindBtn())
    self.pRefreshBtn = _.getButtonByName(self.pLayout, 'Button_shuaxin')
    self.pRefreshBtn:addTouchEventListener(self:lOnRefresh())
    self.pNotList = _.getPanelByName(self.pLayout, 'Panel_node')
    self.pNotList:setVisible(false)
    self.pHelpBtn = _.getButtonByName(self.pLayout, 'Button_403')
    self.pHelpBtn:addTouchEventListener(self:lOnHelpBtn())

    self.pBtnRight = _.getButtonByName(self.pLayout, 'btnScrollRight')
    self.pBtnLeft = _.getButtonByName(self.pLayout, 'btnScrollLeft')

    self.pPageView = _.getPageViewByName(self.pLayout, 'PagetView')
    self.pPageTempLate = _.getPanelByName(self.pLayout, 'PanelPage')

    self.playerLevel = g_lglobal:getAccount():getPlayer():getPlayerCurLevel()

    self.tPageData = { }
    self.intoRoom = false
    self.tTab = { }
    for i = 1, 4 do
        local str = 'chbMenu' .. i
        local node = _.getCheckBoxByName(self.pLayout, str)
        local fntZi = _.getLabelBMFontByName(node, 'fntZi')
        fntZi:setText(string.format(g_lglobal:getClientText('E_GROWUP_PROMPT_AB'), self.tTagLevel[i]))
        node:setSelectedState(false)
        node:addEventListenerCheckBox(self:lOnCheckBox())
        node:setTag(i)
        table.insert(self.tTab, node)
        node:setTouchEnabled(false)
        if self.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_INDIS then
            node:setScale(0)
        end
    end

    local x = 115
    local space = _.getPanelByName(self.pLayout, 'space')
    for i = 1, 4 do
        local node = space:clone()
        node:setName('item' .. i)
        node:setTag(-1)
        _.addChild(self.pPageTempLate, node)
        node:setPosition(ccp(x +(i - 1) * 227, 175))
    end

    self.pBtnRight:setVisible(false)
    self.pBtnLeft:setVisible(false)
    self.pBtnRight:setBright(false)
    self.pBtnLeft:setBright(false)
    self.pBtnRight:setTouchEnabled(false)
    self.pBtnLeft:setTouchEnabled(false)
    self.pBtnRight:addTouchEventListener(self:lOnRightBtn())
    self.pBtnLeft:addTouchEventListener(self:lOnLeftBtn())
    self.pPageView:addEventListenerPageView(self:lOnScrollPageView())

    self.iPlyaerId = g_lglobal:getAccount():getPlayer():getPlayerId()

end

function LSceneNewPvp:lOnEnter()
    self:AddNetEventListener(MAIN_ACCOUNT, ACCOUNT_KuafuSynOk)
    self:AddNetEventListener(MAIN_ROOM, ROOM_GetNewRoomList)
    self:AddNetEventListener(MAIN_ROOM, ROOM_SearchRoom)

    self:lSetBattleModeType()
    self:lInitUI()
    self:lSetEndTime()
    self:lIntoStrideSever()
    self:lMsgDispose()
end

function LSceneNewPvp:lChangeName()
    if self.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_INDIS then
        local image = _.getImageViewByName(self.pLayout, 'imgPvptaitou')
        local pPvpName = _.getLabelBMFontByName(image, 'fntJJC')
        pPvpName:setText(g_lglobal:getClientText("E_UNDIF_PVP"))
    end
end

function LSceneNewPvp:lSetBattleModeType()
    local params = g_lglobal:getGotoSceneParams()
    if (params ~= nil) then
        self.iBattleModeType = params.paramB
        if params.taskId == -101 then
            self.isKuafu = false
        else
            self.isKuafu = true
        end
    end

    if self.iBattleModeType ~= g_lglobal.tConstant.PVP_MODE_TYPE_INDIS and self.iBattleModeType ~= g_lglobal.tConstant.PVP_MODE_TYPE_KILLER then
        self.iBattleModeType = g_lglobal.tConstant.PVP_MODE_TYPE_KILLER
    end
    g_lglobal.tConfig.sceneModel = 0
    g_lglobal:getPlanConfig().sceneModel = 0

    if self.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER then
        self.tTagLevel = { 20, 30, 40, 50 }
    else
        self.tTagLevel = { 1, 1, 1, 1 }
    end
end

-- 进入跨服
function LSceneNewPvp:lIntoStrideSever()
    if self.isKuafu == false then self:lKuafuOk() return end
    self.pCreateBtn:setBright(false)
    self.pQuickGameBtn:setBright(false)
    self.pCreateBtn:setTouchEnabled(false)
    self.pQuickGameBtn:setTouchEnabled(false)
    self.pFindBtn:setBright(false)
    self.pFindBtn:setTouchEnabled(false)
    self.pRefreshBtn:setBright(false)
    self.pRefreshBtn:setTouchEnabled(false)
    local pData = LNetPvpKuafuSyn.new()
    if self.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_INDIS then
        pData.iType = 1
    end
    lSend(pData, self, true)
end

-- 退出跨服
function LSceneNewPvp:lExitStrideSever()
    local pData = LNetRoomQuitRoom.new()
    lSend(pData, self, true)
end

-- 初始化 第一次页面
function LSceneNewPvp:lInitFirstPageView()
    local a = 1
    if self.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER then
        local playerLevel = g_lglobal:getAccount():getPlayer():getPlayerCurLevel()
        for k, v in pairs(self.tTagLevel) do
            if playerLevel >= v then
                a = k
            else
                break
            end
        end
    end

    if self.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER then
        local sKey = "NEW_PVP_TAG_" .. self.iPlyaerId
        local tag = DNDUiHelper:getIntegerForKey(sKey, 0)
        if tag > 0 and tag <= a then
            self:lOnCheckBox()(self.tTab[tag], CHECKBOX_STATE_EVENT_SELECTED)
            return
        end
    end

    self:lOnCheckBox()(self.tTab[a], CHECKBOX_STATE_EVENT_SELECTED)
end

-- 切换模式
function LSceneNewPvp:lGetSwicthMode(iType)
    self.currSelectLevel = self.tTagLevel[iType]
    self.pPageView:removeAllPages()
    self.iSelectType = iType
    self.currSelectPageIndex = 0

    if self.tPageData[iType] ~= nil and #self.tPageData[iType].tRoomId > 0 then
        self:lLocalLoadPage(iType, 2)
    end
    self:lCheckData()
end

-- 刷新左右按钮
function LSceneNewPvp:lRefreshShowBtn()
    local pageViewCount = self.pPageView:getPages():count()
    local page = self.pPageView:getCurPageIndex()
    if page == 0 then
        self.pBtnLeft:setBright(false)
        self.pBtnLeft:setTouchEnabled(false)
        self.pBtnLeft:setVisible(false)
    else
        self.pBtnLeft:setBright(true)
        self.pBtnLeft:setTouchEnabled(true)
        self.pBtnLeft:setVisible(true)
    end

    if page ==(pageViewCount - 1) then
        self.pBtnRight:setBright(false)
        self.pBtnRight:setTouchEnabled(false)
        self.pBtnRight:setVisible(false)
    else
        self.pBtnRight:setBright(true)
        self.pBtnRight:setTouchEnabled(true)
        self.pBtnRight:setVisible(true)
    end
end

-- 点击右
function LSceneNewPvp:lOnRightBtn()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        local page = self.pPageView:getCurPageIndex()
        page = page + 1
        self.pPageView:scrollToPage(page)
    end
end

-- 点击左
function LSceneNewPvp:lOnLeftBtn()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        local page = self.pPageView:getCurPageIndex()
        page = page - 1
        self.pPageView:scrollToPage(page)
    end
end

-- 点击切换按钮
function LSceneNewPvp:lOnCheckBox()
    return function(pSend, iType)
        if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
            clscast(pSend, 'CheckBox'):setSelectedState(true)
            return
        end

        if self.playerLevel < self.tTagLevel[pSend:getTag()] and pSend:getTag() > 1 then
            clscast(pSend, 'CheckBox'):setSelectedState(false)
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_ROOM_LEVEL"))
            return
        end

        clscast(pSend, 'CheckBox'):setSelectedState(true)
        local tag = pSend:getTag()
        for k, v in pairs(self.tTab) do
            if v:getTag() ~= tag then
                v:setSelectedState(false)
            end
        end

        if self.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER then
            local sKey = "NEW_PVP_TAG_" .. self.iPlyaerId
            DNDUiHelper:setIntegerForKey(sKey, tag)
        end

        self:lGetSwicthMode(tag)
    end
end

-- 点击创建房间
function LSceneNewPvp:lOnCreateRoom()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end

        -- 1, 2 期 不显示房间
        local openType = g_lglobal.tSDKConfig.SDK_PVP_OPEN_TYPE
        if openType == 1 or openType == 2 then
            if self:lIsGotoSelectHero(0, 2) == true then
                return
            end
            self:lSendCreateRoom()
            self:lDelay()
        else
            LLayerCreateRoom:lAddCreateRoom(self.currSelectLevel, self.iBattleModeType)
        end
    end
end

function LSceneNewPvp:lSendCreateRoom()
    local pData = LNetQuickGame.new()
    pData.isCrateRoom = true
    pData.battleModeId = self:lGetBattleModeId()
    pData.isOpenCpu = true

    if self.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER then
        pData.isPvp = true
    else
        pData.isPvp = false
        pData.tPretendId = g_lglobal.tUndifPretendId
        pData.tPetId = g_lglobal.tUndifPetId
        pData.tPetLevel = g_lglobal.tUndifPetLevel
    end

    lSend(pData, self, true)
end

-- 查找房间
function LSceneNewPvp:lOnFindBtn()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        self:lShowFindRoom()
    end
end

-- 刷新按钮
function LSceneNewPvp:lOnRefresh()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        self:lCheckData()

        self.pRefreshBtn:setTouchEnabled(false)
        self.pRefreshBtn:setBright(false)

        local run = function()
            self.pRefreshBtn:setBright(true)
            self.pRefreshBtn:setTouchEnabled(true)
        end

        self.pRefreshBtn:stopAllActions()
        _.scheduleOnce(self.pRefreshBtn, run, 1)

    end
end

-- 点击快速游戏
function LSceneNewPvp:lOnQuickGame()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end

        if self:lIsGotoSelectHero(0, 3) == true then
            return
        end

        self:lSendQuickGame()

        self:lDelay()
    end
end

function LSceneNewPvp:lSendQuickGame()
    local pData = LNetQuickGame.new()
    pData.isCrateRoom = false
    pData.battleModeId = self:lGetBattleModeId()
    pData.isOpenCpu = true

    if self.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER then
        pData.isPvp = true
    else
        pData.isPvp = false
        pData.tPretendId = g_lglobal.tUndifPretendId
        pData.tPetId = g_lglobal.tUndifPetId
        pData.tPetLevel = g_lglobal.tUndifPetLevel
    end

    lSend(pData, self, true)
end

-- 保护网络延时
function LSceneNewPvp:lDelay()
    self.pCreateBtn:setTouchEnabled(false)
    self.pQuickGameBtn:setTouchEnabled(false)
    self.pCreateBtn:setBright(false)
    self.pQuickGameBtn:setBright(false)
    self.pFindBtn:setTouchEnabled(false)
    self.pFindBtn:setBright(false)
    self.pRefreshBtn:setTouchEnabled(false)
    self.pRefreshBtn:setBright(false)
    self.intoRoom = true

    local run = function()
        self.pFindBtn:setTouchEnabled(true)
        self.pFindBtn:setBright(true)
        self.pCreateBtn:setTouchEnabled(true)
        self.pQuickGameBtn:setTouchEnabled(true)
        self.pCreateBtn:setBright(true)
        self.pQuickGameBtn:setBright(true)
        self.pRefreshBtn:setBright(true)
        self.pRefreshBtn:setTouchEnabled(true)
        self.intoRoom = false
    end
    self.pCreateBtn:stopAllActions()
    _.scheduleOnce(self.pCreateBtn, run, 3)
end

-- 根据当前等级 获取 battle mode id
function LSceneNewPvp:lGetBattleModeId()
    for k, v in pairs(g_lglobal.tViewPVPModel) do
        if v.need_level == self.currSelectLevel and v.type == self.iBattleModeType then
            return v.id
        end
    end
    return 0
end

-- 点击退出
function LSceneNewPvp:lOnBackRoom()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        self:lExitStrideSever()
        g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil)
    end
end

-- 本地生成列表
function LSceneNewPvp:lLocalLoadPage(iType, pageNum)
    local len = #self.tPageData[iType].tRoomId
    local newPageCount = math.ceil(len / 4)
    local indexCount = 0
    local pageIndex = 1
    local pageViewCount = self.pPageView:getPages():count()
    if pageViewCount > 0 then
        pageIndex = pageViewCount + 1
    end
    for i = pageIndex, newPageCount do
        local n = i * 4 - 3
        local tData = self:lGetDefaultData()
        for k = n, n + 3 do
            if k > len then break end
            table.insert(tData.tRoomId, self.tPageData[iType].tRoomId[k])
            table.insert(tData.tModeId, self.tPageData[iType].tModeId[k])
            table.insert(tData.tIsBatte, self.tPageData[iType].tIsBatte[k])
            table.insert(tData.tNumber, self.tPageData[iType].tNumber[k])
            table.insert(tData.tRoomName, self.tPageData[iType].tRoomName[k])
            table.insert(tData.tPwd, self.tPageData[iType].tPwd[k])
            table.insert(tData.tMapId, self.tPageData[iType].tMapId[k])
        end
        local pageItem = self.pPageTempLate:clone()
        self:lInitPage(tData, pageItem)
        pageItem:setTag(self.TAG_NORMAL)
        self.pPageView:addPage(clscast(pageItem, 'Layout'))
        indexCount = indexCount + 1
        -- 这个索引只运行两次
        if indexCount >= pageNum then break end
    end
end

-- 获取默认的数据
function LSceneNewPvp:lGetDefaultData()
    local tData = { }
    tData.tRoomId = { }
    tData.tModeId = { }
    tData.tIsBatte = { }
    tData.tNumber = { }
    tData.tRoomName = { }
    tData.tPwd = { }
    tData.tMapId = { }
    return tData
end

-- 添加 新数据
function LSceneNewPvp:lAddPageData(buf)
    -- 之前的房间数
    local beforeRoomNum = 0
    if self.tPageData[buf.iType] == nil then
        self.tPageData[buf.iType] = self:lGetDefaultData()
    else
        beforeRoomNum = #self.tPageData[buf.iType].tRoomId
    end

    for k, v in pairs(buf.tRoomId) do
        table.insert(self.tPageData[buf.iType].tRoomId, buf.tRoomId[k])
        table.insert(self.tPageData[buf.iType].tModeId, buf.tModeId[k])
        table.insert(self.tPageData[buf.iType].tIsBatte, buf.tIsBatte[k])
        table.insert(self.tPageData[buf.iType].tNumber, buf.tNumber[k])
        table.insert(self.tPageData[buf.iType].tRoomName, buf.tRoomName[k])
        table.insert(self.tPageData[buf.iType].tPwd, buf.tPwd[k])
        table.insert(self.tPageData[buf.iType].tMapId, buf.tMapId[k])
    end

    if buf.iType ~= self.iSelectType then return end

    local pageViewCount = self.pPageView:getPages():count()
    local len = #self.tPageData[buf.iType].tRoomId
    local begorePageCount = math.floor(beforeRoomNum / 4)
    local newPageCount = math.ceil(len / 4)
    local pageIndex = pageViewCount
    local indexCount = 0

    if pageViewCount == begorePageCount then
        -- 说明 页面里有房间已经填满
        pageIndex = pageIndex + 1
    end

    for i = pageIndex, newPageCount do
        local n = i * 4 - 3
        local tData = self:lGetDefaultData()
        for k = n, n + 3 do
            if k > len then break end
            table.insert(tData.tRoomId, self.tPageData[buf.iType].tRoomId[k])
            table.insert(tData.tModeId, self.tPageData[buf.iType].tModeId[k])
            table.insert(tData.tIsBatte, self.tPageData[buf.iType].tIsBatte[k])
            table.insert(tData.tNumber, self.tPageData[buf.iType].tNumber[k])
            table.insert(tData.tRoomName, self.tPageData[buf.iType].tRoomName[k])
            table.insert(tData.tPwd, self.tPageData[buf.iType].tPwd[k])
            table.insert(tData.tMapId, self.tPageData[buf.iType].tMapId[k])
        end
        if i == pageViewCount then
            local pageItem = self.pPageView:getPage(pageViewCount - 1)
            self:lInitPage(tData, pageItem)
            indexCount = indexCount + 1
        else
            local pageItem = self.pPageTempLate:clone()
            self:lInitPage(tData, pageItem)
            pageItem:setTag(self.TAG_NORMAL)
            self.pPageView:addPage(clscast(pageItem, 'Layout'))
            indexCount = indexCount + 1
        end
        -- 这个索引只运行两次
        if indexCount >= 2 then break end
    end
end

-- 刷新数据
function LSceneNewPvp:lRefreshPageData(buf)
    self:lRefreshPageDataChild(buf)
    if buf.iType ~= self.iSelectType then return end

    if #buf.tDeleteRoomId > 0 then
        for k, v in pairs(buf.tDeleteRoomId) do
            local index = -1
            for a, b in pairs(self.tPageData[buf.iType].tRoomId) do
                if v == b then
                    index = a
                    break
                end
            end
            if index ~= -1 then
                table.remove(self.tPageData[buf.iType].tRoomId, index)
                table.remove(self.tPageData[buf.iType].tModeId, index)
                table.remove(self.tPageData[buf.iType].tIsBatte, index)
                table.remove(self.tPageData[buf.iType].tNumber, index)
                table.remove(self.tPageData[buf.iType].tRoomName, index)
                table.remove(self.tPageData[buf.iType].tPwd, index)
                table.remove(self.tPageData[buf.iType].tMapId, index)
            end
        end
        local len = #self.tPageData[buf.iType].tRoomId
        local pageViewCount = self.pPageView:getPages():count()
        local iCurPageIndex = self.pPageView:getCurPageIndex()
        local pageCount = math.ceil(len / 4)
        if pageCount < pageViewCount then
            if (pageViewCount - 1) == iCurPageIndex and iCurPageIndex > 0 then
                self.pPageView:moveToPage(iCurPageIndex - 1)
            end
            self.pPageView:removePageAtIndex(pageViewCount - 1)
            self:lRefreshShowBtn()
        end
        if self.pPageView:getPages():count() > 0 then
            self:lRefreshPage(buf.iType)
            -- 如果出现删除数据，其它页面也要刷新
            self:lRefreshPageItem()
        end
    else
        if #buf.tRoomId > 0 then
            local n = 0
            for k, v in pairs(self.tPageData[buf.iType].tRoomId) do
                if buf.tRoomId[1] == v then
                    n = k
                    break
                end
            end
            local pageCount = math.ceil(n / 4)
            if (pageCount - 1) == self.pPageView:getCurPageIndex() then
                self:lRefreshPage(buf.iType)
            else
                if pageCount > 0 then
                    local pageItem = self.pPageView:getPage(pageCount - 1)
                    pageItem:setTag(self.TAG_REFRESH)
                end
            end
        end
    end
end

-- 刷新数据
function LSceneNewPvp:lRefreshPageDataChild(buf)
    for k, v in pairs(buf.tRoomId) do
        for a, b in pairs(self.tPageData[buf.iType].tRoomId) do
            if b == v then
                self.tPageData[buf.iType].tIsBatte[a] = buf.tIsBatte[k]
                self.tPageData[buf.iType].tNumber[a] = buf.tNumber[k]
                break
            end
        end
    end
end

-- 刷新数据 
function LSceneNewPvp:lRefreshPageItem()
    local pageViewCount = self.pPageView:getPages():count()
    if pageViewCount <= 0 then return end
    local iCurPageIndex = self.pPageView:getCurPageIndex()
    for i = 0, pageViewCount - 1 do
        if i ~= iCurPageIndex then
            local pageItem = self.pPageView:getPage(i)
            pageItem:setTag(self.TAG_REFRESH)
        end
    end
end

-- 刷新页面
function LSceneNewPvp:lRefreshPage(iType)
    local iCurPageIndex = self.pPageView:getCurPageIndex()
    local n = iCurPageIndex * 4 + 1
    local tData = self:lGetDefaultData()
    local len = #self.tPageData[iType].tRoomId
    for k = n, n + 3 do
        if k > len then break end
        table.insert(tData.tRoomId, self.tPageData[iType].tRoomId[k])
        table.insert(tData.tModeId, self.tPageData[iType].tModeId[k])
        table.insert(tData.tIsBatte, self.tPageData[iType].tIsBatte[k])
        table.insert(tData.tNumber, self.tPageData[iType].tNumber[k])
        table.insert(tData.tRoomName, self.tPageData[iType].tRoomName[k])
        table.insert(tData.tPwd, self.tPageData[iType].tPwd[k])
        table.insert(tData.tMapId, self.tPageData[iType].tMapId[k])
    end
    local pageItem = self.pPageView:getPage(iCurPageIndex)
    self:lInitPage(tData, pageItem)
end

-- 初始化 page
function LSceneNewPvp:lInitPage(buf, page)
    local len = #buf.tRoomId
    for k = 1, 4 do
        local node = _.getPanelByName(page, 'item' .. k)
        if k > len then
            node:setScale(0)
            node:setVisible(false)
        else
            local tData = { }
            if buf.tRoomId[k] > 0 then
                tData.roomId = buf.tRoomId[k]
                tData.modeId = buf.tModeId[k]
                if buf.tIsBatte[k] == 0 then
                    tData.isBatte = false
                else
                    tData.isBatte = true
                end
                tData.number = buf.tNumber[k]
                tData.roomName = buf.tRoomName[k]
                tData.pwd = buf.tPwd[k]
                tData.mapId = buf.tMapId[k]
                local roomInfo = g_lglobal.lGetHallRoomInfoById(tData.modeId)
                tData.battleMode = roomInfo.battle_model
                tData.playerNum = roomInfo.player_num

                if node:getTag() == -1 then
                    local item = self:lCreateItem(tData)
                    _.addChild(node, item)
                    item:setPosition(ccp(0, 0))
                else
                    local item = _.getButtonByName(node, 'btnFang')
                    self:lRefreshItem(item, tData)
                end
                node:setTag(tData.roomId)
                node:setScale(1)
                node:setVisible(true)
            else
                node:setTag(-1)
                node:setScale(0)
                node:setVisible(false)
            end
        end
    end
end

-- 创建item
function LSceneNewPvp:lCreateItem(data)
    local item = self.pRoomTemplate:clone()
    item:addTouchEventListener(self:lOnRoomItem())
    self:lRefreshItem(item, data)
    return item
end


-- 刷新item
function LSceneNewPvp:lRefreshItem(item, data)
    local pId = _.getLabelAtlasByName(item, 'nlbShuId')
    local pName = _.getLabelByName(item, 'txtMing')
    local lock = _.getImageViewByName(item, 'imgSuo')

    local dz = _.getPanelByName(item, 'PanelDz')
    local hz = _.getPanelByName(item, 'PanelHZ')
    local hz4 = _.getPanelByName(item, 'PanelHZ4')
    local imageDz = _.getImageViewByName(item, 'imgPaiziDZ')
    local imageHz = _.getImageViewByName(item, 'imgPaiziHz')
    local pZhang = _.getLabelBMFontByName(item, 'fntZhan')
    local imageDis = _.getImageViewByName(item, 'imgDise')

    dz:setVisible(false)
    hz:setVisible(false)
    hz4:setVisible(false)
    imageDz:setVisible(false)
    imageHz:setVisible(false)
    pZhang:setVisible(false)
    imageDis:setVisible(false)

    local pRen = _.getPanelByName(item, 'fntRen')
    local currNumFnt = _.getLabelBMFontByName(item, 'fntshu01')
    local maxNumFnt = _.getLabelBMFontByName(item, 'fntshu03')
    local mapImage = _.getImageViewByName(item, 'imgDitu')

    pId:setStringValue(data.roomId)
    item:setTag(data.roomId)
    pName:setText(data.roomName)
    currNumFnt:setText(data.number)

    if data.pwd == '-1' then
        lock:setVisible(false)
    else
        lock:setVisible(true)
    end

    if data.battleMode == 1 then
        dz:setVisible(true)
        maxNumFnt:setText(4)
    elseif data.battleMode == 3 then
        if data.playerNum == 1 then
            hz:setVisible(true)
            maxNumFnt:setText(3)
        else
            hz4:setVisible(true)
            maxNumFnt:setText(4)
        end
    end

    if data.isBatte == true then
        pZhang:setVisible(true)
        imageDis:setVisible(true)
    else
        if data.battleMode == 3 then
            imageHz:setVisible(true)
        else
            imageDz:setVisible(true)
        end
    end

    if data.mapId ~= nil then
        local mapInfo = g_lglobal:getMapInfoById(data.mapId)
        if mapInfo then
            local path = UI_NORMAL_PATH .. 'ditu/small/' .. mapInfo.mapCode .. '.jpg'
            mapImage:loadTexture(path)
        end
    end

end

-- 点击itme
function LSceneNewPvp:lOnRoomItem()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end

        if self.leftTime <= 0 then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_PVP_TIME_END"))
            return
        end

        if self.intoRoom == true then
            return
        end

        local roomId = pSend:getTag()

        local pwd = self:lGetRoomPassword(roomId)
        if pwd == '-1' then
            self:lIntoRoom(roomId)
        else
            self:lShowPwd(roomId, pwd)
        end
        self:lDelay()
    end
end

-- 获取 房间密码
function LSceneNewPvp:lGetRoomPassword(roomId)
    for k, v in pairs(self.tPageData[self.iSelectType].tRoomId) do
        if v == roomId then
            return self.tPageData[self.iSelectType].tPwd[k]
        end
    end

    return '-1'
end

-- 进入房间
function LSceneNewPvp:lIntoRoom(roomId)
    if self.leftTime <= 0 then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_PVP_TIME_END"))
        return
    end

    if self:lIsGotoSelectHero(roomId, 1) == true then
        return
    end

    self:lSendIntoRoom(roomId)
end

-- 发送进入roomId
function LSceneNewPvp:lSendIntoRoom(roomId)
    pData = LNetEnterRoom.new()
    pData.roomId = roomId
    pData.roomSeatId = -1
    pData.iType = 0

    if self.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER then
        pData.isPvp = true
    else
        pData.isPvp = false
        pData.tPretendId = g_lglobal.tUndifPretendId
        pData.tPetId = g_lglobal.tUndifPetId
        pData.tPetLevel = g_lglobal.tUndifPetLevel
    end

    lSend(pData, self, false)
end

-- 获取最大的房间id
function LSceneNewPvp:lGetMaxRoomId(iType)
    local result = 0

    if self.tPageData[iType] == nil then
        return result
    end

    for k, v in pairs(self.tPageData[iType].tRoomId) do
        if v > result then result = v end
    end
    return result
end

-- 获取当前页的房间id 数组
function LSceneNewPvp:lGetPageRoomIdTable()
    local page = self.pPageView:getCurPageIndex()
    local pageItem = self.pPageView:getPage(page)
    local tResult = { }
    for k = 1, 4 do
        local node = _.getPanelByName(pageItem, 'item' .. k)
        if node:isVisible() == true then
            table.insert(tResult, tag)
        end
    end
    return tResult
end

-- 校验数据
function LSceneNewPvp:lCheckData()
    local pageViewCount = self.pPageView:getPages():count()
    local pData = LNetNewGetRoomList.new()
    if pageViewCount > 0 then
        pData.tRoomId = self:lGetPageRoomIdTable()
        pData.iMaxRoomId = self:lGetMaxRoomId(self.iSelectType)
        pData.iModeId = self:lGetBattleModeId()
    else
        pData.tRoomId = { }
        pData.iMaxRoomId = 0
        pData.iModeId = self:lGetBattleModeId()
    end
    lSend(pData, self, false)
end

-- 看看是否可以加载新的页面
function LSceneNewPvp:lCheckPage()
    local pageViewCount = self.pPageView:getPages():count()
    local iCurPageIndex = self.pPageView:getCurPageIndex()
    if (pageViewCount - 1) == iCurPageIndex then
        local len = #self.tPageData[self.iSelectType].tRoomId
        local pageCount = math.ceil(len / 4)
        if pageCount > pageViewCount then
            self:lLocalLoadPage(self.iSelectType, 1)
        end
    end
end

-- 检查是否重新刷新页面
function LSceneNewPvp:lCheckIsRefreshPage()
    local iCurPageIndex = self.pPageView:getCurPageIndex()
    local pageItem = self.pPageView:getPage(iCurPageIndex)
    if pageItem:getTag() == self.TAG_REFRESH then
        self:lRefreshPage(self.iSelectType)
        pageItem:setTag(self.TAG_NORMAL)
    end
end

-- 滑动列表
function LSceneNewPvp:lOnScrollPageView()
    return function(pSend, iType)
        if (iType ~= PAGEVIEW_EVENT_TURNING) then return end
        local iCurPageIndex = self.pPageView:getCurPageIndex()
        if self.currSelectPageIndex == iCurPageIndex then
            return
        end
        self.currSelectPageIndex = iCurPageIndex
        self:lCheckIsRefreshPage()
        self:lCheckData()
        self:lCheckPage()
        self:lRefreshShowBtn()
    end
end
-- 跨服成功
function LSceneNewPvp:lKuafuOk()
    self.pCreateBtn:setBright(true)
    self.pQuickGameBtn:setBright(true)
    self.pCreateBtn:setTouchEnabled(true)
    self.pQuickGameBtn:setTouchEnabled(true)
    self.pFindBtn:setTouchEnabled(true)
    self.pFindBtn:setBright(true)
    self.pRefreshBtn:setTouchEnabled(true)
    self.pRefreshBtn:setBright(true)
    for k, v in pairs(self.tTab) do
        v:setTouchEnabled(true)
    end
    self:lInitFirstPageView()
end

function LSceneNewPvp:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_ACCOUNT) then
        if (buf.iSubType == ACCOUNT_KuafuSynOk) then
            -- 跨服成功
            self:lKuafuOk()
        end
    elseif buf.iMainType == MAIN_ROOM then
        if buf.iSubType == ROOM_GetNewRoomList then
            buf.iType = self:lGetRoomType(buf)
            if buf.iType ~= 0 then
                if #buf.tRoomId > 0 or #buf.tDeleteRoomId > 0 then
                    if self:lIsAddData(buf) == true then
                        self:lAddPageData(buf)
                        self:lRefreshShowBtn()
                    else
                        self:lRefreshPageData(buf)
                    end
                end
            end

            if self.pPageView:getPages():count() > 0 then
                self:lIsShowNotList(false)
            else
                self:lIsShowNotList(true)
            end
        elseif buf.iSubType == ROOM_SearchRoom then
            if buf.sPwd == '-1' then
                self:lIntoRoom(buf.iRoomId)
            else
                self:lShowPwd(buf.iRoomId, buf.sPwd)
            end
        end
    end
end

function LSceneNewPvp:lIsAddData(buf)
    local maxId = self:lGetMaxRoomId(buf.iType)
    local var = 0
    if #buf.tRoomId > 0 then var = buf.tRoomId[1] end
    if var > maxId then
        return true
    end
    return false
end

-- 获取当前选择的类型
function LSceneNewPvp:lGetRoomType(buf)
    if #buf.tModeId <= 0 and #buf.tDeleteRoomId <= 0 then return 0 end
    local level = 0
    local modeId = 0
    if #buf.tModeId > 0 then
        modeId = buf.tModeId[1]
    else
        for k, v in pairs(self.tPageData) do
            for a, b in pairs(v.tRoomId) do
                if b == buf.tDeleteRoomId[1] then
                    modeId = v.tModeId[a]
                    break
                end
            end
            if modeId > 0 then break end
        end
    end

    for k, v in pairs(g_lglobal.tViewPVPModel) do
        if v.id == modeId then
            level = v.need_level
            break
        end
    end

    for k, v in pairs(self.tTagLevel) do
        if v == level then
            return k
        end
    end

    return 0
end

function LSceneNewPvp:lSetEndTime()
    if self.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER then
        local time = g_lglobal.iSysTime
        local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
        local isOpen = false
        local pvpEndTime = 0
        local iTotalTime = 0
        local tTimeTabl = string.split(g_lglobal.tSDKConfig.SDK_PVP_TIME, ';')
        for k, v in pairs(tTimeTabl) do
            local timeStr = string.split(v, '-')
            if #timeStr > 0 then
                local tStart = timeStr[1]
                local tEnd = timeStr[2]
                local tS = string.split(tStart, ':')
                local tE = string.split(tEnd, ':')
                local iTimeS = tonumber(tS[1]) * 3600 + tonumber(tS[2]) * 60
                local iTimeE = tonumber(tE[1]) * 3600 + tonumber(tE[2]) * 60

                if iNowDayTime >= iTimeS and iNowDayTime <= iTimeE and pvpEndTime == 0 then
                    isOpen = true
                    pvpEndTime = iTimeE
                end

                iTotalTime =(iTimeE - iTimeS) + iTotalTime
            end
        end

        if iTotalTime == 86400 then
            local pPanel = _.getImageViewByName(self.pLayout, 'img9Wj')
            local pFntTime = _.getLabelBMFontByName(pPanel, 'fntZiTime')
            local pLabeAtlTime = _.getLabelAtlasByName(pPanel, 'fntShuTime')
            if pFntTime then
                pFntTime:setVisible(false)
            end
            pLabeAtlTime:setVisible(false)
            return
        end

        if isOpen == true then
            self:lTime(pvpEndTime - iNowDayTime)
        else
            self:lTime(0)
        end
    else
        self:lTime(g_lglobal.iUndifPvpLeftTime - g_lglobal.iSysTime)
    end
end

-- 时间
function LSceneNewPvp:lTime(time)
    self.leftTime = time + 1
    self.pLastTiem:setVisible(true)
    local t = 24 * 3600
    if (time / t) >= 1 then
        local n = math.floor(time / t)
        local str = string.format(g_lglobal:getClientText("E_END_DAY"), n)
        self.pLastTiem:setText(str)
    elseif (time / 3600) >= 1 then
        local n = math.floor(time / 3600)
        local str = string.format(g_lglobal:getClientText("E_END_HOUR"), n)
        self.pLastTiem:setText(str)
    else
        local that = self
        local run = function()
            that:lRefTime()
        end
        that:lRefTime()
        self.iUpdateScheduleTime = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(run, 1, false)
        self.pLastTiem:setColor(ccc3(255, 0, 15))
    end
end

function LSceneNewPvp:lRefTime()
    self.leftTime = self.leftTime - 1
    if (self.leftTime < 0) then self.leftTime = 0 end
    local str = string.format("%02d:%02d", math.floor(self.leftTime / 60), self.leftTime % 60)
    self.pLastTiem:setText(str)
    if (self.leftTime == 0) then
        if self.iUpdateScheduleTime > 0 then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateScheduleTime)
            self.iUpdateScheduleTime = 0
        end
        self:lEndPvp()
    end
end

function LSceneNewPvp:lEndPvp()
    self.pCreateBtn:stopAllActions()
    self.pRefreshBtn:stopAllActions()
    self.pCreateBtn:setTouchEnabled(false)
    self.pQuickGameBtn:setTouchEnabled(false)
    self.pCreateBtn:setBright(false)
    self.pQuickGameBtn:setBright(false)
    self.pFindBtn:setTouchEnabled(false)
    self.pFindBtn:setBright(false)
    self.pRefreshBtn:setTouchEnabled(false)
    self.pRefreshBtn:setBright(false)
    self.intoRoom = true
end

function LSceneNewPvp:lOnExit()
    self:removeNetEventListener(MAIN_ACCOUNT, ACCOUNT_KuafuSynOk)
    self:removeNetEventListener(MAIN_ROOM, ROOM_GetNewRoomList)
    self:removeNetEventListener(MAIN_ROOM, ROOM_SearchRoom)

    if self.iUpdateScheduleTime > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateScheduleTime)
        self.iUpdateScheduleTime = 0
    end

    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = { }
end

function LSceneNewPvp:lIsShowNotList(isShow)
    if isShow == true then
        self.pNotList:setVisible(true)
        local node = _.getImageViewByName(self.pNotList, 'imgYin')
        node:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png")
    else
        self.pNotList:setVisible(false)
    end
end

function LSceneNewPvp:lOnHelpBtn()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        local pGotoParams = DNDGotoSceneParams:create()
        if self.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_INDIS then
            pGotoParams:setParamA(27)
        else
            pGotoParams:setParamA(26)
        end
        g_lglobal:lGotoScene(g_lglobal.SCENEID_PKBOOSEXPLAIN, pGotoParams)
    end
end

-- 密码
function LSceneNewPvp:lShowPwd(RoomId, pwd)
    local fun = function(msg)
        msg = string.trim(msg)
        if msg == '' then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_PASSWORD_SPACE"))
            return false
        end
        if msg ~= pwd then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_PASSWORD_ERROR"))
            return false
        end

        self:lIntoRoom(RoomId)
        return true
    end
    self:lAddLayoutTitle('UI_pvp_room_add.json', fun)
end

-- 房间
function LSceneNewPvp:lShowFindRoom()
    local fun = function(msg)
        msg = string.trim(msg)
        if msg == '' then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_ROOMID_SPACE"))
            return false
        end

        local val = tonumber(msg)
        if (type(val) == 'number') then
            local pData = LNetFindRoom.new()
            pData.iRoomId = val
            lSend(pData, self, false)
            self:lDelay()
        else
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_ROOMID_ERROR"))
            return false
        end
        return true
    end
    self:lAddLayoutTitle('UI_pvp_room_add_0.json', fun)
end

function LSceneNewPvp:lAddLayoutTitle(uiName, callback)
    local pUILayer = TouchGroup:create()
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/" .. uiName)
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        pUILayer:addWidget(pLayout)
    end
    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(pUILayer)

    local closeBtn = _.getButtonByName(pLayout, 'btnClose')
    local querBtn = _.getButtonByName(pLayout, 'btnChuangjian')
    local password = _.getTextFieldByName(pLayout, 'password')

    local onClose = function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        pUILayer:removeFromParentAndCleanup(true)
    end

    local onOk = function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        local strMsg = password:getStringValue()
        if callback(strMsg) == false then
            password:setText('')
        else
            pUILayer:removeFromParentAndCleanup(true)
        end
    end

    closeBtn:addTouchEventListener(onClose)
    querBtn:addTouchEventListener(onOk)
end

-- 是否跳到选英雄的的界面
-- @ roomId = 0
-- @ iType = 1进入房间 2创建房间 3 快速进入
function LSceneNewPvp:lIsGotoSelectHero(roomId, iType)
    local pGotoParams = DNDGotoSceneParams:create()
    pGotoParams:setParamA(iType)
    pGotoParams:setParamB(roomId)
    pGotoParams:setParamC(-102)
    if self.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER then
        -- 多人pvp
        g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, pGotoParams)
        return true
    else
        -- 无差异
        g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_SELECTHERO_NOT, pGotoParams)
        return true
    end
    return false
end

-- 消息处理
function LSceneNewPvp:lMsgDispose()
    local callback = function()
        local pSysMsg = g_lglobal:getSysMsg()
        pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
        local params = pSysMsg:getParams()
        local iType = params.iParamA
        local roomId = params.iParamB

        if iType == 1 then
            self:lSendIntoRoom(roomId)
        elseif iType == 2 then
            self:lSendCreateRoom()
        elseif iType == 3 then
            self:lSendQuickGame()
        end
        self:lDelay()
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SELECT_HERO, callback))

end

LSceneList[g_lglobal.tSceneId.SCENEID_LUA_NEW_PVP] = LSceneNewPvp 


-- endregion
