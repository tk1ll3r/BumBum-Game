--region DNDLayerPvpLadderRank.lua
--Author : wm
--Date   : 2016/2/24
--天梯战阶
DNDLayerPvpLadderRank = class("DNDLayerPvpLadderRank", function()
    return DNDScene:create()
end )
local m = DNDLayerPvpLadderRank
-- 消息列表
m.tMsgUuid = {}
m.timer = ''
m.win = 0
m.loser = 0
m.iIntegral = 0
m.tModeData= { };
m.tItmes = { };


function DNDLayerPvpLadderRank:lInit(timer,win,loser,iIntegral)
    self.timer = timer
    self.win = win
    self.loser = loser
    self.iIntegral = iIntegral

    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_pvp_19tianti3_rank.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(-DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(-DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else
        return
    end
    self._pUILayer          = lpUILayer
    self._pLayer            = lpLayer
    self._pBtnClose         = _.getButtonByName(lpLayer,'btnBack')
    self._pLabelSeason      = _.getLabelByName(lpLayer, 'LabelSeason')
    self._pNlbWinVal        = _.getLabelAtlasByName(lpLayer, 'nlbWinVal')
    self._pNlbLostVal       = _.getLabelAtlasByName(lpLayer, 'nlbLostVal')
    self._pNlbAllVal        = _.getLabelAtlasByName(lpLayer, 'nlbAllVal')
    self._pPanelRankTplA    = _.getPanelByName(lpLayer,'PanelMyRankTpl')
    self._pPanelRankTplB    = _.getPanelByName(lpLayer,'Panel_RankEmptyTpl')
    self._pListViewWinLost  = _.getListViewByName(lpLayer,'ListView_WinLost')
    self._pBtnHelp          = _.getButtonByName(lpLayer, 'btnHelp')
    self._pImgCountry       = _.getImageViewByName(lpLayer,'imgCountry')

    for i = 1, 8 do
        local str = 'Panel_Rank' .. i;
        local node = _.getPanelByName(lpLayer, str);
        table.insert(self.tItmes, node);
    end

    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)
    self.lpUILayer = lpUILayer
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
    return false
end

function DNDLayerPvpLadderRank:lOnEnter()
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgTTskill.plist");
    self:lGetModeData();
    _.bindEvent(self._pBtnClose, self:close() )
    _.bindEvent(self._pBtnHelp, self:lHelp() )
    --local data = LNetGuildMapInfo:new()
    --data.sMapId = self.mapId
    --lSend(data, self, true)

    local pMoney = self._pUILayer:getWidgetByName('PanelHuobi')
    if (pMoney ~= nil) then
        local node = DNDPlayerMoney:create()
        node:setMode(0)
        pMoney:addNode(clscast(node, 'CCNode'))
    end
    
    local lv = g_lglobal.lGetKingPhasesLevel(self.iIntegral)
    self:lFillData(self.timer,self.win,self.loser, lv)
    self._pImgCountry:loadTexture(UI_PATH_FLAG .. g_lglobal:lGetLoaclAreaCode() .. '.png')

end

function DNDLayerPvpLadderRank:lGetModeData()
    local data = g_lglobal.lGetPrizeData('pvp_element');
    local t = string.split(data.param_val, ';');
    self.tModeData = { };
    for k , v in pairs(t) do
        local d = string.split(v, '#');
        local n = { };
        n.level = d[1];
        n.icon = d[2];
        n.name = d[3];
        n.content = d[4];
        table.insert(self.tModeData,n);
    end
end

function DNDLayerPvpLadderRank:lGetNodeDataByLevel(level)
    for k , v in pairs(self.tModeData) do
        if tonumber(v.level) == level then
            return v;
        end
    end
    return nil;
end

function DNDLayerPvpLadderRank:lOnExit()
end

function DNDLayerPvpLadderRank:lOnNetRecv(buf)
end

function DNDLayerPvpLadderRank:lHelp()
    return function(pSend, iType) 
        if (iType == TOUCH_EVENT_ENDED) then
            local pGotoParams = DNDGotoSceneParams:create()
            pGotoParams:setParamA(10)
            g_lglobal:lGotoScene(g_lglobal.SCENEID_PKBOOSEXPLAIN, pGotoParams)
        end
    end
end

function DNDLayerPvpLadderRank:lFillData( time, win, loser, lv )
    _.setText(self._pLabelSeason, time )
    _.setStringValue(self._pNlbWinVal, win)
    _.setStringValue(self._pNlbLostVal, loser)
    --当前等级
    local currentLv = math.floor( lv / 3)
    if( lv % 3 == 0 and currentLv > 0) then
        currentLv =currentLv - 1
    end
    local listItem =  self.tItmes[currentLv + 1] --self._pListView_Rank:getItem( currentLv )
    local imgSelected = _.getImageViewByName(listItem, 'imgBG2select')
    _.setVisible(imgSelected, true)

    --填充空白块
    for i = 1, currentLv do
        local node = self._pPanelRankTplB:clone()
        self._pListViewWinLost:pushBackCustomItem( node )
    end

    if currentLv < 7 then
        local currentLv2 = lv % 3
        if(currentLv2 == 0 ) then currentLv2 = 3  end
        local node = clscast(self._pPanelRankTplA:clone(), 'Layout')
        local lvNode = _.getImageViewByName(node, 'imgLv'..currentLv2 )
        _.setVisible(lvNode, true)
        self._pListViewWinLost:pushBackCustomItem( node )
    else
        local node = self._pPanelRankTplB:clone()
        self._pListViewWinLost:pushBackCustomItem( node )
    end

    local lvInteral = g_lglobal.lGetPvpLadderAllIntegral()
    for i = 1, #lvInteral do
        local listItem = self.tItmes[i] --self._pListView_Rank:getItem( i-1 )
        local positionEl = _.getImageViewByName(listItem,'imgTTicon')
        _.setOpacity(positionEl, 0)
        if( i >1 ) then            
            if( listItem ~= nil )  then
                listItem = clscast(listItem, 'Layout')    
                local fnt = _.getLabelBMFontByName(listItem, 'fntScore')
                _.setText( fnt, lvInteral[i-1] .. '+')
            end            
        end
        i = i * 3 - 2
        local effData = g_lglobal.lGetKingPvpDataByLevel( i )
        if( effData ~= nil and effData['eff_normal'] ~= nil) then
            local eff =  DNDUiHelper:createCCBEffect(effData.eff_normal)
            if( eff ~= nil ) then
                eff = clscast(eff, 'CCNode')
                eff:setScale(0.4)
                positionEl:addNode( eff )
            end
        end

        local pMode = _.getImageViewByName(listItem, 'imgNewMode')
        local modeData = self:lGetNodeDataByLevel(i)
        if modeData == nil then
            pMode:setVisible(false);
        else
            pMode:setVisible(true);
            local content = _.getLabelByName(pMode, 'Label_mode');
            content:setText(modeData.name);  
            local phat = modeData.icon .. '.png'
            pMode:loadTexture(phat, UI_TEX_TYPE_PLIST);
            pMode:setTag(i);
            local onBtn = function(pSend, iType)
                if iType == TOUCH_EVENT_ENDED then
                    self:lShowTitle(pSend:getTag());
                end
            end
            pMode:setTouchEnabled(true);
            pMode:addTouchEventListener(onBtn);
        end
       
    end
end

function DNDLayerPvpLadderRank:lShowTitle(level)
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_pvp_23help_Saishi.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(-DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(-DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else
        return
    end

    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)

    local onClose = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            lpUILayer:removeFromParentAndCleanup(true);
        end
    end

    local pClose = _.getButtonByName(lpLayer, 'btnClose');
    pClose:addTouchEventListener(onClose);


    local modeData = self:lGetNodeDataByLevel(level)
    local pMode = _.getImageViewByName(lpLayer, 'imgNewMode')
    local phat = modeData.icon .. '.png'
    pMode:loadTexture(phat, UI_TEX_TYPE_PLIST);

    local pNameFnt = _.getLabelBMFontByName(lpLayer, 'fntSSName')
    pNameFnt:setVisible(false)
    local pName = _.getLabelByName(lpLayer, 'txtSSName')
    pName:setText(modeData.name);
    pName:setVisible(true)

    local content = _.getPanelByName(lpLayer, 'content')
    
    
    local params = { };
    params.text = modeData.content;
    params.dimensions = CCSize(429, 173);
    local panlen = RichLabel:create(params);
    content:addChild(panlen);
    
end

--关闭按钮回调
--删除自己
function DNDLayerPvpLadderRank:close()
    return function( )
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end
--endregion
