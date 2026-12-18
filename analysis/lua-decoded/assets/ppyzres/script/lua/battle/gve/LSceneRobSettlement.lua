--region LSceneRobSettlement.lua
--Author : sheng
--Date   : 2016/3/14
--公会掠夺战结算界面

LSceneRobSettlement = class("LSceneRobSettlement", function()
    return DNDScene:create(999)
end )

local m = LSceneRobSettlement
m.isWin = false
m.iCurrentSceneId = 0

m.pLayout = nil
m.pListStar = nil
-- 胜利特效的星星
m.tStarNodes = nil


function LSceneRobSettlement:lInit()
    self.iCurrentSceneId = g_lglobal.SCENEID_BOSSSETTLEMENT

    local pNode = clscast(self, "CCNode")
    pNode:setZOrder(999)
    CCDirector:sharedDirector():getRunningScene():addChild(pNode)
    return false
end

function LSceneRobSettlement:lOnEnter()
    local pUILayer = TouchGroup:create()
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_zhandou_jiesuan4_Tianti.json")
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

function LSceneRobSettlement:lOnExit()
    self.tStarNodes = nil
end

--初始化UI
function LSceneRobSettlement:lInitUI()
    -- 确定按钮
    local pBtnClose = _.getButtonByName(self.pLayout, "btnQueDing")
    _.bindEvent(pBtnClose, self:lOnBtnCloseClick())
    -- 数据按钮
    local pBtnShuju = _.getButtonByName(self.pLayout, "btnShuju")
--    _.bindEvent(pBtnShuju, self:lOnBtnShujuClick())
    pBtnShuju:setVisible(false)
    -- 星星说明列表
    self.pListStar = _.getListViewByName(self.pLayout, "ListView_star")
    -- 顶部胜利或失败
    local pEffTitle = _.getImageViewByName(self.pLayout, "effTitleOver")

    local pOver = g_lglobal:getBattleGlobal():getBossSettlement()
    -- 有星就算赢
    self.isWin = pOver:getStar() > 0

    -- 输赢特效名称
    local overName = ""
    -- 图片文字：战斗
    local pImgBattle = ImageView:create()
    pImgBattle:loadTexture("imgFontZD.png", UI_TEX_TYPE_PLIST)
    -- 图片文字：胜利或失败
    local pBMFont = LabelBMFont:create()
    pBMFont:setScale(1.35)

    if true == self.isWin then
        overName = "UI_Jie_win"
        -- 文字：战斗胜利
        pBMFont:setFntFile(UI_PATH_COCOUINEW .. "fnt/fntZhcn_03_title.fnt")
        pBMFont:setText(g_lglobal:getClientText("E_BATTLE_WIN"))

        self:lShowWin(pOver)
    else
        overName = "UI_Jie_lost"
        -- 文字：战斗失败
        pBMFont:setFntFile(UI_PATH_COCOUINEW .. "fnt/fntZhcn_01.fnt")
        pBMFont:setText(g_lglobal:getClientText("E_BATTLE_LOST"))

        self:lShowLose(pOver)
    end

    -- 输赢特效
    local pWinEffect = DNDSprite:create()
    -- 获取特效里的三颗星星
    local pStarNode1 = nil
    local pStarNode2 = nil
    local pStarNode3 = nil

    if true == self.isWin then
        pStarNode1 = CCNode:create()
        pStarNode2 = CCNode:create()
        pStarNode3 = CCNode:create()
        pWinEffect:registerCCBNodeObject("imgXing1", pStarNode1)
        pWinEffect:registerCCBNodeObject("imgXing2", pStarNode2)
        pWinEffect:registerCCBNodeObject("imgXing3", pStarNode3)

        self.tStarNodes = {}
        table.insert(self.tStarNodes, pStarNode1)
        table.insert(self.tStarNodes, pStarNode2)
        table.insert(self.tStarNodes, pStarNode3)
    end

    -- 注册节点
    local pNodeTitle = CCNode:create()
    pWinEffect:registerCCBNodeObject("imgTitle", pNodeTitle)
    -- 创建特效
    DNDUiHelper:createCCBEffect(overName, pWinEffect)
    -- 加入文字
    local pTxtNode = clscast(pNodeTitle:getUserObject(), 'CCNode')
    if nil ~= pTxtNode then 
        _.addChild(pTxtNode, pBMFont) 
    end
    -- 加入显示列表
    pEffTitle:loadTexture(UI_NORMAL_PATH .. "imgWjdiandi.png")
    pEffTitle:setOpacity(0)
    pEffTitle:addNode(pWinEffect)
    -- 星星显示
    self:lShowStars(pOver)
end

function LSceneRobSettlement:lShowStars(pOver)
    local pRobData = g_lglobal.lGetRobPointCountingData(g_lglobal.iRealMapId)
    -- 显示星数 2:击败一名英雄；4:击败全部英雄；8:击败守护BOSS
    local iStar = pOver:getStar()
    -- 奖励ID
    local prizeId = 0
    local vPrizes = pOver:getGoodsIds()
    if nil ~= vPrizes and vPrizes:size() > 0 then
        prizeId = vPrizes[0]
    end

    local tHightlight = {}
    tHightlight[1] = bit.band(iStar, 2)
    tHightlight[2] = bit.band(iStar, 4)
    tHightlight[3] = bit.band(iStar, 8)
    -- 星星说明显示列表
    local pImgStar = nil
    local pImgItem = nil
    local pImgHightlight = nil
    local pNlbPercent = nil
    local isVisible = false
    local starCount = 0

    for i = 1, 3 do
        isVisible = tHightlight[i] ~= 0
        if true == isVisible then
            starCount = starCount + 1            
        end

        pImgStar = self.pListStar:getChildByName("imgStar" .. i)
        -- 高亮
        pImgHightlight = clscast(pImgStar:getChildByName("imgKuang"), 'ImageView')
        pImgHightlight:setVisible(isVisible)
        -- 奖品图标
        local pGoods = DNDGoods:create(prizeId)
        if nil ~= pGoods then
            pImgItem = clscast(pImgStar:getChildByName("imgItem"), 'ImageView')
            _.addNode(pImgItem, pGoods)
        end
        -- 获取奖励百分比
        nlbPercent = clscast(pImgStar:getChildByName("nlbPercent"), 'Label')
        nlbPercent:setText(pRobData["star" .. i .. "_reward_rate"] .. "%")

        if false == self.isWin then
            DNDUiHelper:addColorGray(clscast(pImgStar, 'ImageView'), true)
        else
            if tHightlight[i] == 0 then
                local imgStardi = clscast(pImgStar:getChildByName("imgStardi"), 'ImageView')
                DNDUiHelper:addColorGray(imgStardi:getVirtualRenderer(), true)
            end
        end
    end

    local pMusic = DNDAudioManager:shareAudio()
    -- 顶部星星的显示
    if nil ~= self.tStarNodes then
        for i = 1, #self.tStarNodes do
            if i > starCount then
                local pStarNode = clscast(self.tStarNodes[i], 'CCNode'):getUserObject()
                clscast(pStarNode, 'CCNode'):setVisible(false)
            else
                pMusic:PlaySound(DNDAudioManager.E_S_BATTLE_STAR)
            end
        end
    end
end

function LSceneRobSettlement:lShowWin(pOver)
    -- 掉落奖品
    local pListViewPrize = _.getListViewByName(self.pLayout, "ListViewPrizeA")
    local pItemTpl = _.getPanelByName(self.pLayout, "panelPrizeTpl")
    local vPrizes = pOver:getGoodsIds()
    local vPrizesNum = pOver:getGoodsNum()
    pListViewPrize:removeAllItems()

    for i = 0, vPrizes:size() - 1 do
        local id = vPrizes[i]
        local num = vPrizesNum[i]
        -- 数量为0的不显示
        if num > 0 then
            local pItem = clscast(pItemTpl:clone(), 'Layout')
            pItem:setVisible(true)
            local imgIcon  = clscast(pItem:getChildByName("imgIcon"), 'ImageView')
            local plabNum = clscast(pItem:getChildByName("labNum"), 'Label')
            imgIcon:setOpacity(0)
            pItem:setTag(i)
            pItem:setTouchEnabled(true)
            pItem:setVisible(true)
            plabNum:setText("x" .. num)
            local goods = DNDGoods:create(id)
            if nil ~= goods then
                _.addNode(imgIcon, goods, 3)
            end

            pListViewPrize:pushBackCustomItem(pItem)
            -- 道具和钻石数据采集 lzy
            g_lglobal:lLogItemNumChange(id, num, 0, "", self.iCurrentSceneId)
        end
    end

end

function LSceneRobSettlement:lShowLose(pOver)
    local pTxtNone = _.getLabelByName(self.pLayout, "txtNone")
    pTxtNone:setVisible(true)
end

function LSceneRobSettlement:lOnBtnCloseClick()
    return function(pSender, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        
        -- 退出战斗
        local pQuit = LNetPVEQuitBattle.new()
        pQuit.iBattleId = g_lglobal:getBattleGlobal():getBattleId()
        pQuit.iPlayerId = g_lglobal:getBattleGlobal():getMyHero():getPlayerId()
        lSend(pQuit, nil, false)
        -- 退出房间
        local pQuitRoom = LNetRoomQuitRoom.new()
        pQuitRoom.iRoomId = 0
        pQuitRoom.iOldSeat = 0
        lSend(pQuitRoom, nil, false)

        _.removeFromParentAndCleanup(self)
        g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_GULIDGVE, nil)
    end
end

function LSceneRobSettlement:lOnBtnShujuClick()
    return function(pSender, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        
        local panel = BossSettlementDataPanel:create()
        _.addChild(self, panel)
    end
end
--endregion
