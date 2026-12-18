-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/10/24
-- 此文件由[BabeLua]插件自动生成

LLayerCreateRoom = class("LLayerCreateRoom", function()
    return DNDScene:create(999)
end )

local m = LLayerCreateRoom
m.pLayout = nil
m.iSelectLevel = 0
m.iSelectType = 1
m.tModeInfo = { }
m.tMsgUuid = { }
m.iBattleModeType = 0

function LLayerCreateRoom:lAddCreateRoom(level, iBattleModeType)
    local node = LLayerCreateRoom.new()
    node.iSelectLevel = level
    node.iBattleModeType = iBattleModeType
    local pLNode = clscast(node, "CCNode")
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
end

function LLayerCreateRoom:lGetModeInfo(level, iType, modeType)
    local needLevel = level
    local battleMode = 0
    local player_num = 0

    if iType == 1 then
        -- 2 vs 2
        battleMode = 1
        player_num = 2
    elseif iType == 2 then
        -- 3p
        battleMode = 3
        player_num = 1
    elseif iType == 3 then
        -- 4p
        battleMode = 3
        player_num = 2
    end

    for k, v in pairs(g_lglobal.tViewPVPModel) do
        if v.battle_model == battleMode and v.need_level == needLevel and v.player_num == player_num and v.type == modeType then
            return v
        end
    end
    return { }
end

function LLayerCreateRoom:lInitUI()
    self.pUILayer = TouchGroup:create()
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_pvp_room_open.json")
    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout)
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        self.pLayout = pLayout
    end
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(self.pUILayer)

    self.pTextFieldName = _.getTextFieldByName(self.pLayout, 'createName')
    self.pTextFieldPassword = _.getTextFieldByName(self.pLayout, 'password')
    self.pTextFieldPasswordBg = _.getImageViewByName(self.pLayout, 'passwordBg')
    self.pIsUsePassWord = _.getCheckBoxByName(self.pLayout, 'usePassword')
    self.pClose = _.getButtonByName(self.pLayout, 'btnClose')
    self.pQueBtn = _.getButtonByName(self.pLayout, 'btnChuangjian_0')

    local pPanelMode = _.getLabelBMFontByName(self.pLayout, 'fntMoshi')
    self.tModePan = { }
    for i = 1, 3 do
        local str = 'imgPaizi' .. i
        local node = _.getImageViewByName(pPanelMode, str)
        local checkBox = _.getCheckBoxByName(node, 'chbGou')
        if i == 1 then
            checkBox:setSelectedState(true)
        else
            checkBox:setSelectedState(false)
        end
        checkBox:addEventListenerCheckBox(self:lOnCheckBox())
        checkBox:setTag(i)
        table.insert(self.tModePan, node)
    end

    local pMap = _.getLabelBMFontByName(self.pLayout, 'fntDitu')
    self.pMapPageView = _.getPageViewByName(pMap, 'PagetView')
    self.pPageTemplate = _.getPanelByName(pMap, 'Panel_item')
    self.pMapCode = _.getLabelByName(pMap, 'BitmapLabel')
    self.pMapRight = _.getButtonByName(pMap, 'bntAn02')
    self.pMapLeft = _.getButtonByName(pMap, 'bntAn01')

    self.pPageTemplate:setVisible(false)
    self.pTextFieldPassword:setScale(0)
    self.pTextFieldPasswordBg:setVisible(false)
    self.pIsUsePassWord:setSelectedState(false)
    self.pIsUsePassWord:addEventListenerCheckBox(self:lOnCheckBoxPassword())
    self.pTextFieldPassword:addEventListenerTextField(self:lOnTextField())
    self.pTextFieldName:addEventListenerTextField(self:lOnTextChange())
    self.pTextFieldPassword:setMaxLength(10)
    self.pTextFieldPassword:setMaxLengthEnabled(true)
    self.pMapRight:addTouchEventListener(self:lOnRightBtn())
    self.pMapLeft:addTouchEventListener(self:lOnLeftBtn())
    self.pMapPageView:addEventListenerPageView(self:lOnScrollPageView())

    self.pClose:addTouchEventListener(self:lOnClose())
    self.pQueBtn:addTouchEventListener(self:lOnCreateRoom())

    local roomName = string.format(g_lglobal:getClientText("E_ROOM_PLAYER_NAME"), g_lglobal:getAccount():getPlayer():getPlayerName())
    self.pTextFieldName:setText(roomName)
end

-- 滑动列表
function LLayerCreateRoom:lOnScrollPageView()
    return function(pSend, iType)
        if (iType ~= PAGEVIEW_EVENT_TURNING) then return end
        self:lRefreshShowBtn()
        local iCurrPageIndex = self.pMapPageView:getCurPageIndex()
        local tag = self.pMapPageView:getPage(iCurrPageIndex):getTag()
        local mapInfo = g_lglobal:getMapInfoById(tag)
        if mapInfo == nil then
            self.pMapCode:setText(g_lglobal:getClientText('RANDOMMAP'))
        else
            self.pMapCode:setText(mapInfo.name)
        end
    end
end

-- 点击右
function LLayerCreateRoom:lOnRightBtn()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        local page = self.pMapPageView:getCurPageIndex()
        page = page + 1
        self.pMapPageView:scrollToPage(page)
    end
end

-- 点击左
function LLayerCreateRoom:lOnLeftBtn()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        local page = self.pMapPageView:getCurPageIndex()
        page = page - 1
        self.pMapPageView:scrollToPage(page)
    end
end

-- 刷新左右按钮
function LLayerCreateRoom:lRefreshShowBtn()
    local pageViewCount = self.pMapPageView:getPages():count()
    local page = self.pMapPageView:getCurPageIndex()
    if page == 0 then
        self.pMapLeft:setBright(false)
        self.pMapLeft:setTouchEnabled(false)
    else
        self.pMapLeft:setBright(true)
        self.pMapLeft:setTouchEnabled(true)
    end

    if page ==(pageViewCount - 1) then
        self.pMapRight:setBright(false)
        self.pMapRight:setTouchEnabled(false)
    else
        self.pMapRight:setBright(true)
        self.pMapRight:setTouchEnabled(true)
    end
end


-- 选择的模式
function LLayerCreateRoom:lOnCheckBox()
    return function(pSend, iType)
        if (iType ~= CHECKBOX_STATE_EVENT_SELECTED) then
            clscast(pSend, 'CheckBox'):setSelectedState(true)
            return
        end

        local tag = pSend:getTag()
        self.iSelectType = tag

        for k, v in pairs(self.tModePan) do
            local checkbox = _.getCheckBoxByName(v, 'chbGou')
            if checkbox:getTag() ~= tag then
                checkbox:setSelectedState(false)
            end
        end

        self.tModeInfo = self:lGetModeInfo(self.iSelectLevel, tag, self.iBattleModeType)
        self:lInitMap()
        self:lRefreshShowBtn()
    end
end

-- 是否使用密码
function LLayerCreateRoom:lOnCheckBoxPassword()
    return function(pSend, iType)
        if (iType == CHECKBOX_STATE_EVENT_SELECTED) then
            self.pTextFieldPassword:setScale(1)
            self.pTextFieldPasswordBg:setVisible(true)
            self.pIsUsePassWord:setSelectedState(true)
        else
            self.pTextFieldPassword:setScale(0)
            self.pTextFieldPasswordBg:setVisible(false)
            self.pIsUsePassWord:setSelectedState(false)
        end
    end
end

-- 创建房间
function LLayerCreateRoom:lOnCreateRoom()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return end
        local password = ''
        local roomName = self.pTextFieldName:getStringValue()
        local modeId = self:lGetModeId()
        local mapId = self:lGetMapId()

        roomName = string.trim(roomName)
        if roomName == '' then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_ROOMNAME_SPACE"))
            return
        end

        if self.pIsUsePassWord:getSelectedState() == true then
            local val = self.pTextFieldPassword:getStringValue()
            val = string.trim(val)
            if val == '' then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_PASSWORD_SPACE"))
                return
            end
            password = val
        end

        if password == '' then password = '-1' end

        self.sRoomName = roomName
        self.sPassWord = password
        self.iModeId = modeId
        self.iMapId = mapId

        local pGotoParams = DNDGotoSceneParams:create()
        pGotoParams:setParamA(4)
        pGotoParams:setParamC(-102)
        if self.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER then
            -- 多人pvp
            g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, pGotoParams)
        else
            -- 无差异
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_SELECTHERO_NOT, pGotoParams)
        end
    end
end

-- 获取 mode id
function LLayerCreateRoom:lGetModeId()
    return self.tModeInfo.id
end

-- 获取 map id
function LLayerCreateRoom:lGetMapId()
    local iCurrPageIndex = self.pMapPageView:getCurPageIndex()
    local tag = self.pMapPageView:getPage(iCurrPageIndex):getTag()
    return tag
end

-- 获取 mapid table
function LLayerCreateRoom:lGetMapIdTable()
    local mapId = { }
    local tId = string.split(self.tModeInfo.map_ids, ',')
    local len = #tId
    local n = 2
    for i = 2, len, 2 do
        table.insert(mapId, tonumber(tId[i]))
    end
    return mapId
end

-- 初始化地图
function LLayerCreateRoom:lInitMap()
    local mapId = self:lGetMapIdTable()
    local pageItemDefault = self.pPageTemplate:clone()
    pageItemDefault:setVisible(true)
    pageItemDefault:setTag(-1)
    self.pMapPageView:removeAllPages()
    self.pMapPageView:addPage(clscast(pageItemDefault, 'Layout'))
    self.pMapCode:setText(g_lglobal:getClientText('RANDOMMAP'))

    for k, v in pairs(mapId) do
        local mapInfo = g_lglobal:getMapInfoById(v)
        if mapInfo then
            local pageItem = self.pPageTemplate:clone()
            local mapIcon = _.getImageViewByName(pageItem, 'imgDitu')
            local path = UI_NORMAL_PATH .. 'ditu/small/' .. mapInfo.mapCode .. '.jpg'
            mapIcon:loadTexture(path)
            pageItem:setTag(v)
            pageItem:setVisible(true)
            self.pMapPageView:addPage(clscast(pageItem, 'Layout'))
        end
    end
end

-- 关闭
function LLayerCreateRoom:lOnClose()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end

function LLayerCreateRoom:lAnima()
    local pPanel = _.getPanelByName(self.pLayout, 'img9Wj2')
    local ainmation = DNDAnimation:create(clscast(pPanel, 'CCNode'))
    ainmation:easebackout()
end

function LLayerCreateRoom:lOnEnter()
    self:lInitUI()
    self:lAnima()
    self:lOnCheckBox()(_.getCheckBoxByName(self.tModePan[1], 'chbGou'), CHECKBOX_STATE_EVENT_SELECTED)
    self:lMsgDispose()
end

-- 监听宣言输入事件
function LLayerCreateRoom:lOnTextField()
    return function(pSender, eventType)
        if (eventType == TEXTFIELD_EVENT_INSERT_TEXT or eventType == TEXTFIELD_EVENT_DELETE_BACKWARD) then
            local stringValue =(clscast(pSender, 'TextField'):getStringValue());
            stringValue = string.trim(stringValue)
            stringValue = string.gsub(stringValue, "%.", "")
            stringValue = string.gsub(stringValue, "-", "")
            stringValue = string.gsub(stringValue, "%s", "")
            stringValue = string.gsub(stringValue, "%p", "")
            stringValue = string.gsub(stringValue, "%c", "")
            if (tonumber(stringValue) == 0) then
                stringValue = ''
            else
                local str = stringValue
                str = string.gsub(str, "%a", "")
                str = string.gsub(str, "%d", "")
                if str ~= '' then
                    stringValue = ''
                end
            end
            _.setText(pSender, stringValue)
        end
    end
end

function LLayerCreateRoom:lOnTextChange()
    return function(pSend, iType)
        if (iType == TEXTFIELD_EVENT_INSERT_TEXT) or(iType == TEXTFIELD_EVENT_DELETE_BACKWARD) then
            local str =(clscast(pSend, 'TextField'):getStringValue());
            str = DNDUiHelper:getLimitedTextCount(str, 16);
            clscast(pSend, 'TextField'):setText(str);
        end
    end
end

function LLayerCreateRoom:lMsgDispose()
    local that = self
    local callback = function()
        local pData = LNetCreateRoom.new()
        pData.sRoomName = that.sRoomName
        pData.sPassWord = that.sPassWord
        pData.iModeId = that.iModeId
        pData.iMapId = that.iMapId

        if that.iBattleModeType == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER then
            pData.isPvp = true
        else
            pData.isPvp = false
            pData.tPretendId = g_lglobal.tUndifPretendId
            pData.tPetId = g_lglobal.tUndifPetId
            pData.tPetLevel = g_lglobal.tUndifPetLevel
        end

        that.pQueBtn:setTouchEnabled(false)
        that.pQueBtn:setBright(false)
        lSend(pData, that, true)
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_SELECT_HERO, callback))
end

function LLayerCreateRoom:lOnNetRecv(buf)

end

function LLayerCreateRoom:lOnExit()
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = { }
end

-- endregion
