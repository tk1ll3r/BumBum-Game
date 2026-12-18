-- region LDNDPvpBattleLoading.lua
-- Author : sheng
-- Date   : 2016/2/24
-- 进入战斗时的Loading界面

LDNDPvpBattleLoading = class("LDNDPvpBattleLoading", function()
    return DNDPvpBattleLoading:create()
end )

local m = LDNDPvpBattleLoading
m.pLayout = nil
m.iTeachStep = 0

function LDNDPvpBattleLoading:lOnEnter()
    self:AddNetEventListener(MAIN_BATTLE, BATTLE_SendCountryOk)
    self:AddNetEventListener(MAIN_ROOM, ROOM_QuitRoomOK)
    self:AddNetEventListener(MAIN_BATTLE, BATTLE_LoadingPlayerLose)
    g_lglobal:lSetIsloadingScene(true)
end

function LDNDPvpBattleLoading:lOnExit()
    if self:getNetStep() < 102 then
        local pScene = self:getPCurScene();
        if pScene ~= nil then
            _.addChild(self, pScene);
            _.setVisible(pScene, false);
        end
    end
    self:removeNetEventListener(MAIN_BATTLE, BATTLE_SendCountryOk);
    self:removeNetEventListener(MAIN_ROOM, ROOM_QuitRoomOK);
    self:removeNetEventListener(MAIN_BATTLE, BATTLE_LoadingPlayerLose);
    g_lglobal:lSetIsloadingScene(false)
end

function LDNDPvpBattleLoading:lOnNetRecv(buf)
    if buf.iMainType == MAIN_BATTLE then
        if buf.iSubType == BATTLE_SendCountryOk then
            self:lRecvCountryOk(buf)
        elseif buf.iSubType == BATTLE_LoadingPlayerLose then
            if buf.iCurrentPlayerId ~= g_lglobal:getAccount():getPlayer():getPlayerId() then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_BATTLE_PLAYERLOST"));
                local run = function()
                    self:lGoBack();
                end

                local pDelayTime = CCDelayTime:create(10);
                local pCallFunc = CCCallFunc:create(run);
                local arr = CCArray:create();
                arr:addObject(pDelayTime);
                arr:addObject(pCallFunc);
                local pSequence = CCSequence:create(arr);
                clscast(self, 'CCNode'):runAction(pSequence);
            end
        end
    elseif buf.iMainType == MAIN_ROOM then
        if buf.iSubType == ROOM_QuitRoomOK then
            if self:getNetStep() < 102 then
                local pScene = self:getPCurScene();
                if pScene ~= nil then
                    _.addChild(self, pScene);
                    _.setVisible(pScene, false);
                end
            end
            DNDPvpBattleLoading:onSelfLost(self, 0, 0, 0);
            -- g_lglobal:lGotoScene(g_lglobal.SCENEID_KINGPVP, nil);
        end
    end
end

function LDNDPvpBattleLoading:lRecvCountryOk(buf)
    local makePairOk = g_lglobal:getBattleGlobal():getMakePairOk()
    local vPlayerId = makePairOk:getPlayerId()
    local thePlayerId = g_lglobal:getAccount():getPlayer():getPlayerId()
    local playerId = 0
    local flag = ""
    local iServer = 0
    local iIntegral = 0
    -- 积分（胜点）
    local iLevel = 0
    -- 阶段等级
    local data = nil
    g_lglobal.tKingData = { }

    for i = 0, vPlayerId:size() -1 do
        local index = i + 1
        playerId = vPlayerId[i]
        flag = buf.tCountry[index]
        iServer = buf.tServer[index]
        iIntegral = buf.tIntegral[index]
        -- 缓存数据
        data = { }
        data.playerId = playerId
        data.iFlag = flag
        data.iServer = iServer
        data.iIntegral = iIntegral
        table.insert(g_lglobal.tKingData, data)

        -- 显示敌方的信息
        if playerId ~= thePlayerId then
            local hisTeamPanel = _.getImageViewByName(self.pLayout, "imgDuiwudi02_di")
            -- 国旗
            if nil ~= flag and "" ~= flag then
                local imgFlag = clscast(UIHelper:seekWidgetByName(hisTeamPanel, "imgCountry"), 'ImageView')
                imgFlag:loadTexture(UI_PATH_FLAG .. flag .. ".png")
            end
            -- 当前服务器
            local imgServer = clscast(UIHelper:seekWidgetByName(hisTeamPanel, "Label_FWQ"), 'Label')
            imgServer:setText(nil ~= iServer and "S" .. iServer or "")
            -- 阶段图标
            local imgRankIcon = clscast(UIHelper:seekWidgetByName(hisTeamPanel, "imgRankIcon"), 'ImageView')
            self:lShowRankIcon(imgRankIcon, iIntegral)
        end
    end

end

-- 初始化我方阵营
function LDNDPvpBattleLoading:lInitMyTeamUi()
    self.pLayout = clscast(self:getPLayout(), 'Layout')
    local myTeamPanel = _.getImageViewByName(self.pLayout, "imgDuiwudi01_me")
    local hisTeamPanel = _.getImageViewByName(self.pLayout, "imgDuiwudi02_di")
    hisTeamPanel:setVisible(false)

    local pAccount = g_lglobal:getAccount()
    -- AccountRoleActorLoginOk*
    local pAccountData = pAccount:getPlayer()
    -- 等级
    local myLevelLab = clscast(UIHelper:seekWidgetByName(myTeamPanel, "nlbLv"), 'LabelAtlas')
    local myLevel = pAccountData:getPlayerCurLevel()
    myLevelLab:setStringValue(tostring(myLevel))
    -- 名字
    local myNameLab = clscast(UIHelper:seekWidgetByName(myTeamPanel, "Label_GH"), 'Label')
    myNameLab:setText(pAccountData:getPlayerName())
    -- 公会名称
    local myGuildNameLab = clscast(UIHelper:seekWidgetByName(myTeamPanel, "Label_GH_name1"), 'Label')
    myGuildNameLab:setText(pAccountData:getGuildName())
    -- 阶段图标
    local imgRankIcon = clscast(UIHelper:seekWidgetByName(myTeamPanel, "imgRankIcon"), 'ImageView')
    self:lShowRankIcon(imgRankIcon, g_lglobal:lGetPvpWinDot())
    -- 国旗
    local imgFlag = clscast(UIHelper:seekWidgetByName(myTeamPanel, "imgCountry"), 'ImageView')
    imgFlag:loadTexture(UI_PATH_FLAG .. g_lglobal:lGetLoaclAreaCode() .. ".png")
    -- 当前服务器名称
    local imgServer = clscast(UIHelper:seekWidgetByName(myTeamPanel, "Label_FWQ"), 'Label')
    imgServer:setText("S" .. DNDUtil:getServerId())

    -- 头像
    local tPlayerIconBg = { }

    for i = 0, 2 do
        local pIcon = clscast(UIHelper:seekWidgetByName(myTeamPanel, "imgKuang" .. i), 'ImageView')
        table.insert(tPlayerIconBg, pIcon)
    end

    -- 头像模板
    local playerIconItemTmp = clscast(UIHelper:seekWidgetByName(myTeamPanel, "Panel_Touxiang"), 'Layout')
    playerIconItemTmp:setVisible(false)
    playerIconItemTmp:setScale(0)
    -- 获取外装字符串
    local tMyPretendIds = g_lglobal:lGetGuildFightTeamIds()
    local curSoltIndex = 0

    for i = 1, #tMyPretendIds do
        if curSoltIndex >= 3 then break end

        local pretendId = tMyPretendIds[i]

        if pretendId > 0 then
            -- ORIGINALGOODS*
            local pGoodsInfo = g_lglobal:getOriginalGoodsById(pretendId)
            -- DRESSDATASTRUCT*
            local pDressInfo = g_lglobal:getMyDressByItemId(pretendId)

            if nil ~= pGoodsInfo and nil ~= pDressInfo then
                local pIconTmp = clscast(playerIconItemTmp:clone(), 'Layout')
                pIconTmp:setVisible(true)
                pIconTmp:setScale(1)
                pIconTmp:setAnchorPoint(ccp(0.5, 0.5))
                _.setPosition(pIconTmp, ccp(0, 0))
                -- 头像框容器
                local pIconContainer = clscast(pIconTmp:getChildByName("imgTouxiang"), 'ImageView')
                pIconContainer:removeAllChildren()
                -- 外装头像
                local pGoodIcon = DNDGoods:create(pretendId, false)
                _.addNode(pIconContainer, pGoodIcon)
                -- 外装等级
                local pImgLevel = clscast(UIHelper:seekWidgetByName(pIconTmp, "nlbDengji"), 'LabelAtlas')
                pImgLevel:setStringValue(tostring(pDressInfo.level))
                -- 是否队长
                local pIsCaptain = clscast(UIHelper:seekWidgetByName(pIconTmp, "imgDuizhang"), 'ImageView')
                pIsCaptain:setVisible(i == 1)
                -- 星星
                local starNodeBg = clscast(UIHelper:seekWidgetByName(pIconTmp, "panelStarBg"), 'Layout')

                for j = 0, 4 do
                    local pStarNode = clscast(starNodeBg:getChildByName("imgStar" .. j), 'ImageView')
                    pStarNode:setVisible(j < pDressInfo.star)
                end

                starNodeBg:setPositionX(-((pDressInfo.star - 1) * 8.5))
                _.addChild(tPlayerIconBg[curSoltIndex + 1], pIconTmp)
                curSoltIndex = curSoltIndex + 1
            end

        elseif pretendId == 0 then
            local pIconTmp = clscast(playerIconItemTmp:clone(), 'Layout')
            pIconTmp:setVisible(true)
            pIconTmp:setScale(1)
            pIconTmp:setAnchorPoint(ccp(0.5, 0.5))
            _.setPosition(pIconTmp, ccp(0, 0))
            -- 头像框容器
            local pIconContainer = clscast(pIconTmp:getChildByName("imgTouxiang"), 'ImageView')
            pIconContainer:removeAllNodes()
            pIconContainer:loadTexture(g_lglobal:getAvatarFileNameById(pAccountData:getSuitHead(), pAccountData:getJobType()))
            -- 外装等级
            local pImgLevel = clscast(UIHelper:seekWidgetByName(pIconTmp, "nlbDengji"), 'LabelAtlas')
            pImgLevel:setStringValue(tostring(myLevel))
            -- 是否队长
            local pIsCaptain = clscast(UIHelper:seekWidgetByName(pIconTmp, "imgDuizhang"), 'ImageView')
            pIsCaptain:setVisible((i == 1))

            -- 星星
            local starNodeBg = clscast(UIHelper:seekWidgetByName(pIconTmp, "imgXingdi"), 'Layout')
            starNodeBg:setVisible(false)
            _.addChild(tPlayerIconBg[curSoltIndex + 1], pIconTmp)
            curSoltIndex = curSoltIndex + 1
        end

    end
    -- for

    -- 战斗力
    local myFightingLab = clscast(UIHelper:seekWidgetByName(myTeamPanel, "nlbZhanli"), 'LabelAtlas')
    -- 获取出战英雄战斗力
    local fightPowerVal = pAccountData:getFighting()
    myFightingLab:setStringValue(tostring(fightPowerVal))
    local piPeiTimePanel = _.getPanelByName(self.pLayout, "Panel_Wenzi")
    piPeiTimePanel:setVisible(true)
    local loadingPanel = _.getPanelByName(self.pLayout, "Panel_Loading")
    loadingPanel:setVisible(false)
    local openLeftPanelActoin = ActionManager:shareManager():getActionByName("UI_pvp_16tianti_pipei.json", "me_go")
    openLeftPanelActoin:play()
    -- 匹配动画节点
    local matchNodeImg = _.getImageViewByName(self.pLayout, "imgPipeiEffect")
    matchNodeImg:setOpacity(0)

    local pEffMatch = self:getMatchEffect()
    if nil == pEffMatch then
        pEffMatch = DNDSprite:create()
        pEffMatch:retain()
        self:setMatchEffect(pEffMatch)
    end

    for i = 0, 6 do
        local pNode = CCNode:create()
        pEffMatch:registerCCBNodeObject("palyerName" .. i + 1, pNode)
        local pNodeBg = CCNode:create()
        pEffMatch:registerCCBNodeObject("playerNameBg" .. i + 1, pNodeBg)
        self:setMatchPlayerNameByIndex(i, pNode)
        self:setMatchPlayerNameBgByIndex(i, pNodeBg)
    end

    DNDUiHelper:createCCBEffect("ui_gonghuizhan_pp.ccbi", pEffMatch)
    matchNodeImg:addNode(pEffMatch)
    pEffMatch:runAnimationsForSequenceNamed("a")
    self:nextGuide()
end

-- 初始化敌方阵营
function LDNDPvpBattleLoading:lInitEnemyUi()
    local hisTeamPanel = _.getImageViewByName(self.pLayout, "imgDuiwudi02_di")
    hisTeamPanel:setVisible(true)
    local piPeiTimePanel = _.getPanelByName(self.pLayout, "Panel_Wenzi")
    piPeiTimePanel:setVisible(false)
    local loadingPanel = _.getPanelByName(self.pLayout, "Panel_Loading")
    loadingPanel:setVisible(true)

    local btnCancel = self:getPBtnCancel()
    if nil ~= btnCancel then
        _.setTouchEnabled(clscast(btnCancel, 'Widget'), false)
    end

    -- 头像模板
    local playerIconItemTmp = clscast(UIHelper:seekWidgetByName(hisTeamPanel, "Panel_Touxiang"), 'Layout')
    playerIconItemTmp:setVisible(false)
    playerIconItemTmp:setScale(0)
    -- 等级
    local playerLevle = clscast(UIHelper:seekWidgetByName(hisTeamPanel, "nlbLv"), 'LabelAtlas')
    -- 名称
    local playerNameLab = clscast(UIHelper:seekWidgetByName(hisTeamPanel, "Label_GH"), 'Label')
    -- 公会名称
    local guildNameLab = clscast(UIHelper:seekWidgetByName(hisTeamPanel, "Label_GH_name1"), 'Label')
    -- 战斗力
    local fightingLab = clscast(UIHelper:seekWidgetByName(hisTeamPanel, "nlbZhanli"), 'LabelAtlas')

    local openRightPanelActoin = ActionManager:shareManager():getActionByName("UI_pvp_16tianti_pipei.json", "di_go")
    openRightPanelActoin:play()
    -- 头像
    local tPlayerIconBg = { }

    for i = 0, 2 do
        local pIcon = clscast(UIHelper:seekWidgetByName(hisTeamPanel, "imgKuang0" ..(2 - i)), 'ImageView')
        table.insert(tPlayerIconBg, pIcon)
    end

    local makePairOk = g_lglobal:getBattleGlobal():getMakePairOk()
    local vPlayerId = makePairOk:getPlayerId()
    local vPlayerLv = makePairOk:getPlayerLevel()
    local vJob = makePairOk:getJobTypes()
    local vFaceId = makePairOk:getAvatarIds()

    local pretendNum = makePairOk:getPretendNum()
    local vPretendId = makePairOk:getPretendId()
    local vPretendLv = makePairOk:getPretendLevel()
    local vPretendStar = makePairOk:getPretendStar()
    local pretendIndex = 0
    local othenPlayerLevel = 0
    local othenPretendNum = 0
    local job = 1
    local faceId = 0
    local captainIndex = 0
    local thePlayerId = g_lglobal:getAccount():getPlayer():getPlayerId()

    for i = 0, vPlayerId:size() -1 do
        if vPlayerId[i] == thePlayerId then
            pretendIndex = pretendIndex + pretendNum[i]
        else
            othenPretendNum = pretendNum[i]
            othenPlayerLevel = vPlayerLv[i]
            job = vJob[i]
            faceId = vFaceId[i]
            captainIndex = i
            break
        end
    end

    playerLevle:setStringValue(tostring(makePairOk:getPlayerLevel()[captainIndex]))
    playerNameLab:setText(makePairOk:getPlayerName()[captainIndex])
    guildNameLab:setText(makePairOk:getGuildName()[captainIndex])
    fightingLab:setStringValue(tostring(makePairOk:getFighting()[captainIndex]))
    local curSoltIndex = 0
    local tMyPretendIds = { }
    local tPretendLevels = { }
    local tStar = { }

    for i = pretendIndex, pretendIndex + othenPretendNum - 1 do
        table.insert(tMyPretendIds, vPretendId[i])
        table.insert(tPretendLevels, vPretendLv[i])
        table.insert(tStar, vPretendStar[i])
    end

    for i = 1, #tMyPretendIds do
        if curSoltIndex >= 3 then break end

        local pretendId = tMyPretendIds[i]

        if pretendId > 0 then
            -- ORIGINALGOODS*
            local pGoodsInfo = g_lglobal:getOriginalGoodsById(pretendId)

            if nil ~= pGoodsInfo then
                local pIconTmp = clscast(playerIconItemTmp:clone(), "Layout")
                pIconTmp:setVisible(true)
                pIconTmp:setScale(1)
                pIconTmp:setAnchorPoint(ccp(0.5, 0.5))
                _.setPosition(pIconTmp, ccp(0, 0))
                -- 头像框容器
                local pIconContainer = clscast(pIconTmp:getChildByName("imgTouxiang"), "ImageView")
                pIconContainer:removeAllChildren()
                -- 外装头像
                local pGoodIcon = DNDGoods:create(pretendId, false)
                _.addNode(pIconContainer, pGoodIcon)
                -- 外装等级
                local pImgLevel = clscast(UIHelper:seekWidgetByName(pIconTmp, "nlbDengji"), "LabelAtlas")
                pImgLevel:setStringValue(tostring(tPretendLevels[i]))
                -- 是否队长
                local pIsCaptain = clscast(UIHelper:seekWidgetByName(pIconTmp, "imgDuizhang"), "ImageView")
                pIsCaptain:setVisible(i == 1)
                -- 星星
                local starNodeBg = clscast(UIHelper:seekWidgetByName(pIconTmp, "panelStarBg"), "Layout")

                for j = 0, 4 do
                    local pStarNode = clscast(starNodeBg:getChildByName("imgStar" .. j), "ImageView")
                    pStarNode:setVisible(j < tStar[i])
                end

                starNodeBg:setPositionX(-((tStar[i] -1) * 8.5))
                _.addChild(tPlayerIconBg[curSoltIndex + 1], pIconTmp)
                curSoltIndex = curSoltIndex + 1
            end

        elseif pretendId == 0 then
            local pIconTmp = clscast(playerIconItemTmp:clone(), "Layout")
            pIconTmp:setVisible(true)
            pIconTmp:setScale(1)
            pIconTmp:setAnchorPoint(ccp(0.5, 0.5))
            _.setPosition(pIconTmp, ccp(0, 0))
            -- 头像框容器
            local pIconContainer = clscast(pIconTmp:getChildByName("imgTouxiang"), "ImageView")
            pIconContainer:removeAllNodes()
            pIconContainer:loadTexture(g_lglobal:getAvatarFileNameById(faceId, job))
            -- 外装等级
            local pImgLevel = clscast(UIHelper:seekWidgetByName(pIconTmp, "nlbDengji"), "LabelAtlas")
            pImgLevel:setStringValue(tostring(othenPlayerLevel))
            -- 是否队长
            local pIsCaptain = clscast(UIHelper:seekWidgetByName(pIconTmp, "imgDuizhang"), "ImageView")
            pIsCaptain:setVisible(i == 1)
            -- 星星
            local starNodeBg = clscast(UIHelper:seekWidgetByName(pIconTmp, "imgXingdi"), "Layout")
            starNodeBg:setVisible(false)
            _.addChild(tPlayerIconBg[curSoltIndex + 1], pIconTmp)
            curSoltIndex = curSoltIndex + 1
        end

    end
end

-- 显示阶段图标
function LDNDPvpBattleLoading:lShowRankIcon(imgRankIcon, iIntegral)
    if nil ~= imgRankIcon then
        if nil == iIntegral then iIntegral = 0 end
        local iLevel = g_lglobal.lGetKingPhasesLevel(iIntegral)
        local data = g_lglobal.lGetKingPhasesData(iLevel)

        if nil ~= data then
            imgRankIcon:setVisible(true)
            -- 显示图标
            imgRankIcon:setOpacity(0);
            local effInfo = g_lglobal.lGetKingPvpDataByLevel(iLevel);
            if effInfo then
                local effect = DNDUiHelper:createCCBEffect(effInfo.eff_normal);
                clscast(effect, 'CCNode'):setScale(0.5);
                imgRankIcon:removeAllNodes();
                imgRankIcon:addNode(clscast(effect, 'CCNode'));
            end
            -- 显示阶段名称
            local pFnt = _.getLabelBMFontByName(imgRankIcon, "fntZZ")
            pFnt:setText(data.name)
            -- 显示胜点
            local pNlb = _.getLabelAtlasByName(imgRankIcon, "nlbWinP")
            pNlb:setStringValue(tostring(iIntegral))
        else
            imgRankIcon:setVisible(false)
        end
    end
end

function LDNDPvpBattleLoading:lGoBack()
    local pData = LNetRoomQuitRoom.new()
    pData.iRoomId = 0;
    pData.iOldSeat = 0;
    lSend(pData, self, false);
end

-- 是否需要引导
-- mw 16.04.19
function LDNDPvpBattleLoading:lNeedGuide()
    local result = false
    local teaching = g_lglobal:getIsNewMustTeach()
    local stepA = g_lglobal:getOptionsTeachStep()
    local stepB = g_lglobal:getNewTeachStep()
    if (teaching == 1 and stepA == 1 and stepB == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP) then
        result = true
    end
    return result
end
function LDNDPvpBattleLoading:nextGuide()
    if (self:lNeedGuide() == false) then return end
    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP) then
        if (self.iTeachStep == 0) then
            local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer")
            local lTeachCallBack = function()
                cclog("lTeachCallBack")
            end
            local pCallFunc = CCCallFunc:create(lTeachCallBack);
            local isShow = teachLayer:showTeachConversation(g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP, 5, pCallFunc)
            if (isShow) then
                clscast(self, "CCNode"):addChild(teachLayer)
            end
        elseif (self.iTeachStep == 1) then
            g_lglobal:setTeachOver(g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP)
        end
    end
end
function LDNDPvpBattleLoading:lOnBtnCancelTouch(node, eventType)
    if (TOUCH_EVENT_ENDED == eventType) then
        self.iTeachStep = 1
        self:nextGuide()
    end

    return -444444444
end
-- endregion
