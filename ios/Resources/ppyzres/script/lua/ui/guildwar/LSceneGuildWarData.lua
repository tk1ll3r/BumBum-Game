--region LSceneGuildWarData.lua
--Author : sheng
--Date   : 2016/3/8
--公会数据界面

LSceneGuildWarData = class("LSceneGuildWarData", function()
    return DNDScene:create(999)
end )

local m = LSceneGuildWarData
-- 请求数据中
m.isLoading = false
-- 当前tab index
m.iCurrTab = 1
-- 缓存是否请求数据
m.cacheDatas = {}

m.pLayout = nil
m.tCheckBox = nil
m.pImgEmpty = nil
-- 公会之间的排名
m.pGuildTitle = nil
m.pGuildList = nil
m.pGuildItem = nil
-- 公会成员之间的排名
m.pMemberTitle = nil
m.pMemberList = nil
m.pMemberItem = nil
m.pCurrJf = nil
m.pTopJf = nil

m.TAB_GUILD = 1
m.TAB_MEMBER = 2
-- 每页最多显示n条数据
m.MAX_COUNT_PAGE = 10


function LSceneGuildWarData:lInit()
    local pLNode = clscast(self, "CCNode")
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
    return false
end

function LSceneGuildWarData:lOnNetRecv(buf)
    if buf.iMainType == MAIN_QUALIFYING then
        if buf.iSubType == QUALIFYING_GetGuildBattleRankList then
            self.isLoading = false            
            self:lRecvGuildData(buf)
        end
    elseif buf.iMainType == MAIN_GUILD then
        if buf.iSubType == GUILD_GetGuildUserJfList then
            self.isLoading = false
            self:lRecvMemberData(buf)
        end
    end
end

function LSceneGuildWarData:lRequestGuildData(iPageNum)
    self.isLoading = true
    local pData = LNetGetGuildBattleRankListOk.new()
    pData.iPageNum = iPageNum
    lSend(pData, self, true)

end

function LSceneGuildWarData:lRequestMemberData(iPageNum)
    self.isLoading = true
    local pData = LNetGetGuildUserJfListOk.new()
    pData.iPageNum = iPageNum
    lSend(pData, self, true)
end

function LSceneGuildWarData:lRecvGuildData(data)
    if self.iCurrTab ~= self.TAB_GUILD then return end

    -- 缓存数据
    if nil == self.cacheDatas[self.TAB_GUILD] then
        self.cacheDatas[self.TAB_GUILD] = {
            iCurrPage = 1, 
            iPageCount = math.ceil(data.iTotalNum / self.MAX_COUNT_PAGE)
        }
        -- 清除旧数据
        self.pGuildList:removeAllItems()
    end

    if data.iTotalNum <= 0 then
        self.pImgEmpty:setVisible(true)
        return
    end
    self.pImgEmpty:setVisible(false)

    local iCurrPage = self.cacheDatas[self.TAB_GUILD].iCurrPage
    local iBeginRank = (iCurrPage - 1) * self.MAX_COUNT_PAGE
    local pItem = nil

    for i = 1, #data.tGuildName do
        pItem = clscast(self.pGuildItem:clone(), 'ImageView')
        pItem:setVisible(true)
        -- 排名
        local pPmLabel = clscast(pItem:getChildByName('nlbPaiming'), 'LabelAtlas')
        pPmLabel:setStringValue(tostring(iBeginRank + i))
        -- 公会名称
        local pNameLabel = clscast(pItem:getChildByName('Label_01'), 'Label')
        pNameLabel:setText(data.tGuildName[i])
        -- 国家旗帜
        local pImgFlag = clscast(pItem:getChildByName('imgFlag'), 'ImageView')
        pImgFlag:setVisible(false)
        -- 服务器名称
        local pSvLabel = clscast(pItem:getChildByName('Label_02'), 'Label')
        pSvLabel:setText("S" .. DNDUtil:getServerId())
        -- 成员数量
        local pMemberLabel = clscast(pItem:getChildByName('Label_03'), 'Label')
        pMemberLabel:setText(data.tGuildMember[i] .. "/" .. g_lglobal:lGetGuildMaxNumber(data.tGuildLevel[i]))
        -- 秘境积分
        local pMjLabel = clscast(pItem:getChildByName('nlbScore1'), 'LabelAtlas')
        pMjLabel:setStringValue(data.tJifen[i])
        -- 掠夺积分
        local pRobLabel = clscast(pItem:getChildByName('nlbScore2'), 'LabelAtlas')
        pRobLabel:setStringValue(data.tRobJifen[i])
        -- 总积分
        local pTotalLabel = clscast(pItem:getChildByName('nlbScoreAll'), 'LabelAtlas')
        pTotalLabel:setStringValue(tostring(data.tJifen[i] + data.tRobJifen[i]))

        self.pGuildList:pushBackCustomItem(pItem)
    end
end

function LSceneGuildWarData:lRecvMemberData(data)
    if self.iCurrTab ~= self.TAB_MEMBER then return end

    -- 缓存数据
    if nil == self.cacheDatas[self.TAB_MEMBER] then
        self.cacheDatas[self.TAB_MEMBER] = {
            iCurrPage = 1, 
            iPageCount = math.ceil(data.iTotalNum / self.MAX_COUNT_PAGE)
        }

        -- 清除旧数据
        self.pMemberList:removeAllItems()
    end
   
    -- 当前秘境积分
    local total = data.iCurJf + data.iTopJf
    self.pCurrJf:setStringValue(total)

    if data.iTotalNum <= 0 then
        self.pImgEmpty:setVisible(true)
        return
    end
    self.pImgEmpty:setVisible(false)

    local iCurrPage = self.cacheDatas[self.TAB_MEMBER].iCurrPage
    local iBeginRank = (iCurrPage - 1) * self.MAX_COUNT_PAGE
    local pItem = nil

    for i = 1, #data.playerName do
        pItem = clscast(self.pMemberItem:clone(), 'ImageView')
        pItem:setVisible(true)
        -- 排名
        local pPmLabel = clscast(pItem:getChildByName('nlbMC'), 'LabelAtlas')
        pPmLabel:setStringValue(tostring(iBeginRank + i))
        -- 玩家名称
        local pNameLabel = clscast(pItem:getChildByName('Label_GHName'), 'Label')
        pNameLabel:setText(data.playerName[i])
        -- 玩家等级
        local pLvLabel = clscast(pItem:getChildByName('nlbLV'), 'LabelAtlas')
        pLvLabel:setStringValue(data.playerLevel[i])
        -- 玩家头像
        local pFaceImg = clscast(pItem:getChildByName('imgPlayerIcon'), 'ImageView')
        local path = g_lglobal:getAvatarFileNameById(data.tFace[i], 1)
        pFaceImg:loadTexture(path)
        -- 秘境积分
        local pMjLabel = clscast(pItem:getChildByName('nlbFBJF'), 'LabelAtlas')
        pMjLabel:setStringValue(data.tJifen[i])
        -- 驻守战力
        local pZsLabel = clscast(pItem:getChildByName('nlbZhuZL'), 'Label')
        pZsLabel:setText(data.tFighting[i])
        -- 掠夺积分
        local pRobLabel = clscast(pItem:getChildByName('nlbSnatch'), 'LabelAtlas')
        pRobLabel:setStringValue(data.tRobJifen[i])
        -- 掠夺胜利
        local pWinLabel = clscast(pItem:getChildByName('nlbSnatchTimes'), 'Label')
        pWinLabel:setText(data.tWinTimes[i])
        -- 总积分
        local pTotalLabel = clscast(pItem:getChildByName('nlbMainScore'), 'LabelAtlas')
        pTotalLabel:setStringValue(tostring(data.tJifen[i] + data.tRobJifen[i]))
        
        self.pMemberList:pushBackCustomItem(pItem)
    end
end

function LSceneGuildWarData:lOnEnter()
    self.cacheDatas = {}

    local pUILayer = TouchGroup:create()
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_GongHuiZhan_5GuildDate.json")
    if nil ~= pLayout then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        pUILayer:addWidget(pLayout)
        self.pLayout = pLayout
    else
        return false
    end
    _.addChild(self, pUILayer)
    
    self:lInitUI()
end

--初始化UI
function LSceneGuildWarData:lInitUI()
    --关闭按钮
    local pBtnClose = _.getButtonByName(self.pLayout, "btnClose")
    _.bindEvent(pBtnClose, self:lOnBtnCloseClick())
    -- 空数据时显示
    self.pImgEmpty = _.getImageViewByName(self.pLayout, 'skill_yanwu')
    self.pImgEmpty:loadTexture(UI_PATH_HEAD .. "guide/skill_yanwu.png")
    
    ------------------- 公会排行 -------------------
    self.pGuildTitle = _.getPanelByName(self.pLayout, 'Panel_zhankuang1')
    self.pGuildList = _.getListViewByName(self.pLayout, 'listview1')
    self.pGuildItem = _.getImageViewByName(self.pLayout, 'imgItem1')
    self.pGuildItem:setVisible(false)

    self.pGuildList:addEventListenerScrollView(self:onScrollView())
    -- 服务器
    local pFenzuLabel = clscast(UIHelper:seekWidgetByName(self.pGuildTitle, 'Label_Fenzu'), 'Label')
    pFenzuLabel:setText("S" .. DNDUtil:getServerId())
    -- 难度
    local pNanduLabel = clscast(UIHelper:seekWidgetByName(self.pGuildTitle, 'Label_Nandu'), 'Label')
    local strNandu1 = g_lglobal:getClientText("E_GUILDBATTLE_DIFFICULT1")
    local strNanduMax = g_lglobal:getClientText("E_GUILDBATTLE_DIFFICULT" .. LSceneGuildWarHall.MAX_DIFFICULT_LEVEL)
    pNanduLabel:setText(strNandu1 .. "-" .. strNanduMax)
    -- 秘境时间
    local pMjLabel = clscast(UIHelper:seekWidgetByName(self.pGuildTitle, 'Label_Time1'), 'Label')
    -- 抢夺战时间
    local pRobLabel = clscast(UIHelper:seekWidgetByName(self.pGuildTitle, 'Label_Time2'), 'Label')

    local bufRoomInfo = g_lglobal.lGetHallRoomInfoById(g_lglobal.tConstant.GUILD_ROOM_ID)
    if nil ~= bufRoomInfo then
        local strMj = self:getFormatDays(pMjLabel:getStringValue(), bufRoomInfo.double_day, bufRoomInfo.double_time)
        pMjLabel:setText(strMj)
        local strRob = self:getFormatDays(pRobLabel:getStringValue(), bufRoomInfo.double_day, bufRoomInfo.double_time)
        pRobLabel:setText(strRob)
    end

    ------------------- 成员排行 -------------------
    self.pMemberTitle = _.getPanelByName(self.pLayout, 'Panel_zhankuang2')
    self.pMemberList = _.getListViewByName(self.pLayout, 'listview2')
    self.pMemberItem = _.getImageViewByName(self.pLayout, 'imgItem2')
    self.pMemberItem:setVisible(false)

    self.pMemberList:addEventListenerScrollView(self:onScrollView())
    -- 公会信息
    local pGuildInfo = g_lglobal.pMyGuildInfo
    -- 公会名称
    local pGuildName = clscast(UIHelper:seekWidgetByName(self.pMemberTitle, 'Label_GHname1'), 'Label')
    pGuildName:setText(pGuildInfo.sGuildName)
    -- 公会等级
    local pGuildLevel = clscast(UIHelper:seekWidgetByName(self.pMemberTitle, 'fntLV'), 'LabelAtlas')
    pGuildLevel:setStringValue(tostring(pGuildInfo.iGuildLevel))
    -- 公会国旗
    local pGuildFlag = clscast(UIHelper:seekWidgetByName(self.pMemberTitle, 'imgFlag'), 'ImageView')
    pGuildFlag:setVisible(false)
    -- 公会ID
    local pGuildId = clscast(UIHelper:seekWidgetByName(self.pMemberTitle, 'Label_Fenzu_0_1'), 'Label')
    pGuildId:setText(pGuildInfo.iGuildId)
    -- 服务器
    local pServer = clscast(UIHelper:seekWidgetByName(self.pMemberTitle, 'Label_Fenzu_0'), 'Label')
    pServer:setText("S" .. DNDUtil:getServerId())
    -- 成员数量
    local pMemberCount = clscast(UIHelper:seekWidgetByName(self.pMemberTitle, 'Label_Fenzu_0_2'), 'Label')
    pMemberCount:setText(pGuildInfo.iGuidPresonNum .. "/" .. g_lglobal:lGetGuildMaxNumber(pGuildInfo.iGuildLevel))
    -- 总功勋
    self.pCurrJf = clscast(UIHelper:seekWidgetByName(self.pMemberTitle, 'nlbJF'), 'LabelAtlas')
    -- 秘境最高积分
    --self.pTopJf = clscast(UIHelper:seekWidgetByName(self.pMemberTitle, 'nlbWin'), 'LabelAtlas')

    --CheckBox
    self.tCheckBox = {}
    local pCheckBox = nil
    for i = 1,2 do
        pCheckBox = _.getCheckBoxByName(self.pLayout, 'CheckBox' .. i)
        pCheckBox:setTag(i)
        pCheckBox:setTouchEnabled(true)
        pCheckBox:addEventListenerCheckBox(self:lOnCheckBoxClick())
        table.insert(self.tCheckBox, pCheckBox)
    end
    self:lSelectTab(1)
end

function LSceneGuildWarData:lOnBtnCloseClick()
    return function(pSender, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        _.removeFromParentAndCleanup(self)
    end
end

--CheckBox点击回调
function LSceneGuildWarData:lOnCheckBoxClick()
    return function(pSend, iType)
        local pCheckBox = clscast(pSend, "CheckBox")
        if iType ~= CHECKBOX_STATE_EVENT_SELECTED then
            pCheckBox:setSelectedState(true)
            return
        end

        self:lSelectTab(pCheckBox:getTag())
    end
end

function LSceneGuildWarData:lSelectTab(index)
    self.iCurrTab = index

    local pCheckBox = nil
    for i = 1, #self.tCheckBox do
        pCheckBox = self.tCheckBox[i]

        if i == index then
            pCheckBox:setSelectedState(true)
            pCheckBox:getChildByName("fntChb01"):setVisible(true)
            pCheckBox:getChildByName("fntChb02"):setVisible(false)
        else
            pCheckBox:setSelectedState(false)
            pCheckBox:getChildByName("fntChb01"):setVisible(false)
            pCheckBox:getChildByName("fntChb02"):setVisible(true)
        end
    end

    if index == self.TAB_GUILD then
        if nil == self.cacheDatas[index] then
            self:lRequestGuildData(1)
        end

        self.pGuildTitle:setVisible(true)
        self.pGuildList:setVisible(true)
        self.pGuildList:setScale(1)

        self.pMemberTitle:setVisible(false)
        self.pMemberList:setVisible(false)
        self.pMemberList:setScale(0)

    elseif index == self.TAB_MEMBER then
        if nil == self.cacheDatas[index] then
            self:lRequestMemberData(1)
        end

        self.pGuildTitle:setVisible(false)
        self.pGuildList:setVisible(false)
        self.pGuildList:setScale(0)

        self.pMemberTitle:setVisible(true)
        self.pMemberList:setVisible(true)
        self.pMemberList:setScale(1)
    end

    if nil ~= self.cacheDatas[index] then
        self.pImgEmpty:setVisible(self.cacheDatas[index].iPageCount <= 0)
    end
end

--列表滚动事件
function LSceneGuildWarData:onScrollView()
    return function(pSender, eventType)
        if eventType ~= SCROLLVIEW_EVENT_BOUNCE_BOTTOM then return end

        local index = self.iCurrTab
        local pageInfo = self.cacheDatas[index]
        if nil == pageInfo then return end

        local hasNextPage = true
        if pageInfo.iPageCount > 0 and pageInfo.iCurrPage >= pageInfo.iPageCount then
            hasNextPage = false
        end

        if true == hasNextPage and false == self.isLoading then
            pageInfo.iCurrPage = pageInfo.iCurrPage + 1
            self.isLoading = true

            if index == 1 then
                self:lRequestGuildData(pageInfo.iCurrPage)
            elseif index == 2 then
                self:lRequestMemberData(pageInfo.iCurrPage)
            end
        end
    end
end

-- 获取开启时间
function LSceneGuildWarData:getFormatDays(str, strDay, strTime)
    local tStrDay = string.split(strDay, ',')
    local len = #tStrDay

    if len == 1 then
        str = g_lglobal:getClientText("E_HALL_MATCH_OPENDAY_TIP")
        str = string.format(str, g_lglobal:lParseWeekNumber(tStrDay[1]) .. strTime)
    else
        local s1 = ""
        local s2 = ""

        for k, v in pairs(tStrDay) do
            if k == 1 then
                s1 = g_lglobal:lParseWeekNumber(tonumber(v))
            elseif k == len then
                s2 = g_lglobal:lParseWeekNumber(tonumber(v))
            end
        end

        str = string.format(str, s1, s2, strTime)
    end

    return str
end
--endregion
