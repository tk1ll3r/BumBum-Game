--region LSceneBattleHelp.lua
--Author : sheng
--Date   : 2016/3/10
--PVP战斗模式说明帮助

LSceneBattleHelp = class("LSceneBattleHelp", function()
    return DNDScene:create(999)
end )

local m = LSceneBattleHelp
-- 对战
m.pItemVSTmp = nil
-- 混战
m.pItemNPTmp = nil
-- 赛事场
m.pItemTOTmp = nil


function LSceneBattleHelp:lInit()
    local pLNode = clscast(self, "CCNode")
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
    return false
end

function LSceneBattleHelp:lOnEnter()
    local pUILayer = TouchGroup:create()
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_PVP_05gamelist.json")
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
function LSceneBattleHelp:lInitUI()
    --关闭按钮
    local pBtnClose = _.getButtonByName(self.pLayout, "btnClose")
    _.bindEvent(pBtnClose, self:lOnBtnCloseClick())
    -- 列表面板
    local pListView = _.getListViewByName(self.pLayout, 'ListView_mode')
    local pListViewItemTmp = _.getListViewByName(self.pLayout, 'ListView_Item')
    -- 对战
    self.pItemVSTmp = _.getImageViewByName(self.pLayout, 'imgMode_2v2')
    -- 混战
    self.pItemNPTmp = _.getImageViewByName(self.pLayout, 'imgMode_4p')
    -- 赛事场
    self.pItemTOTmp = _.getImageViewByName(self.pLayout, 'imgMode_wind')

    local tList = {}

    for k, v in pairs(g_lglobal.tViewPVPModel) do
        -- 公会战和天梯赛不算在这里
        if v.id ~= g_lglobal.tConstant.PVP_M_GUILD and 
           v.id ~= g_lglobal.tConstant.PVP_M_KING and
           v.id ~= g_lglobal.tConstant.PVP_M_GUILD_PT then
            local day = tonumber(string.split(v.open_day, ',')[1])
            if day > 0 and day < 8 then
                v.openDay = day
                table.insert(tList, v)
            end
        end
    end

    -- 每横向4个item
    local iBaseCount = 4
    local tListViewItem = {}
    local count = math.ceil(#tList / iBaseCount)
    for i = 1, count do
        table.insert(tListViewItem, clscast(pListViewItemTmp:clone(), 'ListView'))
    end

    for k, v in pairs(tList) do
        local pWindItem = nil
        -- 模式
        local iBattleMode = v.battle_model
        -- 是否赛事
        local isMatch = v.is_match

        if isMatch == 0 then
            if iBattleMode == 1 then
                pWindItem = self.pItemVSTmp:clone()

            elseif iBattleMode == 3 then
                if v.player_num == 1 then
                    pWindItem = self.pItemNPTmp:clone()
                else
                    pWindItem = self.pItemVSTmp:clone()
                end
            end
        else
            pWindItem = self.pItemTOTmp:clone()
            -- 对战模式：混战or对战
            local pMode0 = clscast(UIHelper:seekWidgetByName(pWindItem, "txtmode_0"), "Label")
            local pMode1 = clscast(UIHelper:seekWidgetByName(pWindItem, "txtmode_1"), "Label")
            -- 对战
            pMode0:setVisible(iBattleMode == 1)
            -- 混战
            pMode1:setVisible(iBattleMode ~= 1)
            -- 赛事图标
            local matchIcon = clscast(UIHelper:seekWidgetByName(pWindItem, "imgPVPFeng"), "ImageView")
            matchIcon:loadTexture(UI_PATH_ICON .. v.icon1 .. ".png")
        end
        -- 显示开放时间
        local pOpenDay = clscast(UIHelper:seekWidgetByName(pWindItem, "fntDay"), "LabelBMFont")
        local strOpen = string.format(g_lglobal:getClientText("E_EXERCISE_TPL1"), g_lglobal:lParseWeekNumber(v.openDay))
        pOpenDay:setText(strOpen)
        -- 竞技名称
        local pvpName = clscast(UIHelper:seekWidgetByName(pWindItem, "fntMode"), "LabelBMFont")
        pvpName:setText(v.icon2)

        local index = math.ceil(k / iBaseCount)
        tListViewItem[index]:pushBackCustomItem(pWindItem)
    end

    -- 加入全局的listView
    for k, v in pairs(tListViewItem) do
        pListView:pushBackCustomItem(v)
    end
end

function LSceneBattleHelp:lOnBtnCloseClick()
    return function(pSender, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        _.removeFromParentAndCleanup(self)
    end
end

function LSceneBattleHelp:lSortItem()

    
end
--endregion
