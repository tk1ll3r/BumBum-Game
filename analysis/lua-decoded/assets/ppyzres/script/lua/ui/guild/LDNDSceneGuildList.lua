--region LDNDSceneGuildList.lua
--Author : mw
--Date   : 2015/8/5
--公会列表
LDNDSceneGuildList = class("LDNDSceneGuildList", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_GUILDLIST), "CCNode"):getChildByTag(g_lglobal.SCENEID_GUILDLIST), "DNDScene");
end );

function LDNDSceneGuildList:lInit()
    self.iApplyCount  = 0
    self.tMsgUuid = {}
    return true
end

function LDNDSceneGuildList:lOnEnter()
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Gonghui_liebiao.json")
    lpUILayer:retain()
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(-DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(-DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else
        return false
    end

    self._pPanelCurrencyBox     = _.getPanelByName(lpLayer,'Panel_Huobi')  --货币栏
    self._pBtnBack      = _.getButtonByName(lpLayer, 'btnBack')             --返加
    self._pBtnApplyFor  = _.getButtonByName(lpLayer,'btnShenqing')          --申请列表
    self._pBtnRefresh   = _.getButtonByName(lpLayer,'btnShuaxin')           --刷新按钮
    self._pBtnFind      = _.getButtonByName(lpLayer,'btnChazhao')           --查找按钮
    self._pBtnCreate    = _.getButtonByName(lpLayer,'btnChuangjianGH')      --创建按钮
    self._pTextGuildId  = _.getTextFieldByName(lpLayer,'TextFieldGuildId')  --输入框
    self._pListViewGuild= _.getListViewByName(lpLayer,'ListView_GH_liebiao')--列表
    self._pImgListItem  = _.getImageViewByName(lpLayer,'imgListItemTpl')    --列表Item
    self._pLabelNoGuild = _.getLabelByName(lpLayer,'Label_NoGuild')
    self._pLabelNotFound= _.getLabelByName(lpLayer,'Label_NotFound')
    
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)
    self.lpUILayer = lpUILayer
    self:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildList)
    self.m_bLoading = false
    self:lGetData()
    if( self._pPanelCurrencyBox ~= nil) then
        local node = DNDPlayerMoney:create()
        node:fixPosition()
        node = clscast(node, 'CCNode')
         _.addNode(self._pPanelCurrencyBox, node)
    end


    _.bindEvent(self._pBtnBack, self:lOnBackBtnTouch())
    _.bindEvent( self._pBtnApplyFor, self:lOnApplyForBtnTouch())
    _.bindEvent( self._pBtnRefresh, self:lOnRefreshBtnTouch())
    _.bindEvent( self._pBtnFind, self:lOnFindBtnTouch())
    --已经加入公会或已经创建了公会不显示创建按钮
    if( g_lglobal:getAccount():getPlayer():getCommunityId() == 0 ) then
        _.bindEvent( self._pBtnCreate, self:lOnCreateBtnTouch())
    else
        _.setVisible2( self._pBtnCreate, false)
    end
    _.setVisible( self._pLabelNotFound,false )
    _.setVisible( self._pLabelNoGuild,false )

    --设置搜索输入框的最大长度
    if(self._pTextGuildId ~= nil )then
        self._pTextGuildId:setMaxLength(g_lglobal.tConfig.GUILIFINDINPUTMAXLENGTH)
        self._pTextGuildId:setMaxLengthEnabled(true)
        self._pTextGuildId:addEventListenerTextField( self:lOnTextField() )
    end

    self:lCheckHasNewTeach()
    local callback = function()
        self.iApplyCount = self.iApplyCount  - 1
        local pSysMsg = g_lglobal:getSysMsg()
        pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
        local params = pSysMsg:getParams()
        local guildId = params.iParamA
        local items = clscast(self._pListViewGuild:getItems(),'CCArray')
        for i = 1,items:count() do
            local item = clscast( items:objectAtIndex( i -1 ), 'ImageView')
            local guildId2 = item:getTag()
            if( item ~=nil and guildId2 == guildId ) then
                local node = _.getButtonByName(item,'btnShenqing')
                if( node ~= nil ) then
                    _.setTouchEnabled(node,true)
                    _.setVisible(node,true)
                end
            end
        end
    end
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_REMOVEGUILDAPPLY, callback));
end

function LDNDSceneGuildList:lOnExit()
    self:removeNetEventListener(MAIN_GUILD, GUILD_GetGuildList)
      -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
end

function LDNDSceneGuildList:lGetData( guildId )
    if( self.m_bLoading ) then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_SYSTEM_LOADING"))
        return
    end
    self.m_bLoading = true
    local sendData = lNetGuildList.new()
    if( guildId ~= nil )then
        sendData.iSeGuildId = guildId
    end
    lSend(sendData, self, true)
end

function LDNDSceneGuildList:lOnNetRecv(buf)
    --成功获取公会列表
    if buf.iMainType == MAIN_GUILD  and buf.iSubType == GUILD_GetGuildList then
        local guildIds    = buf.aReGuildIds   
        local guildNames  = buf.aReGuildNames 
        local guildOwners = buf.aReGuildOwners
        local guildLevels = buf.aReGuildLevels
        local guildNums   = buf.aReGuildNums
        local states      = buf.aReStates
        local dataset = {}
        table.foreach( guildIds, function( i, id ) 
            local data = {}
            data.id = id
            data.name = guildNames[i]
            data.owner = guildOwners[i]
            data.level = guildLevels[i]
            data.num = guildNums[i]
            data.state = states[i]
            table.insert( dataset, data )
        end)

        self:lAppendChildsToListView(dataset)
        self.iApplyCount  = buf.iApplyCount
        self.m_bLoading = false
    end
end

function LDNDSceneGuildList:lAppendChildsToListView( dataset )

    if( dataset == nil or type(dataset) ~= 'table' or self._pListViewGuild == nil ) then 
        return
    end
    if( table.length(dataset) > 0) then
        _.setVisible(self._pLabelNoGuild, false)
    end
    if( table.length(dataset) == 0 and self.bIsFind == true) then
        _.setVisible( self._pLabelNotFound,true )
    else
        _.setVisible( self._pLabelNotFound,false )
    end
    self._pListViewGuild:removeAllItems()

    table.foreach( dataset, function(i,data) 
        local item = self:lcreateListItem( data )
        if( item ~= nil ) then
            self._pListViewGuild:pushBackCustomItem( item )
        end
    end)

end

--创建列表ITEM
function LDNDSceneGuildList:lcreateListItem( data )
    if( self._pImgListItem == nil  or data == nil) then
        return nil
    end

    local item = clscast(self._pImgListItem, 'CCNode')
    item = item:clone()
    
    local btnView = _.getButtonByName(item,'btnChakan')
    local btnApplyFor = _.getButtonByName(item,'btnShenqing')
    local labID = _.getLabelByName(item,'Label_guildId')
    local labName = _.getLabelByName(item,'Label_GHname')
    local labName2 = _.getLabelByName(item,'Label_HZname')
    local labLevel = _.getLabelByName(item,'Label_GHdengji')
    local labnumber = _.getLabelByName(item,'Label_GHrenshu')

    _.setTag( item, data.id )
    _.setTag( btnView, data.id )
    _.setTag( btnApplyFor, data.id )
    _.bindEvent( btnView, self:lOnViewBtnTouch() )
    if( data.state == true ) then
        _.bindEvent( btnApplyFor, self:lOnApplyForBtn2Touch())
    else
        _.setTouchEnabled(btnApplyFor, false)
        _.setVisible(btnApplyFor, false)
    end

    _.setText( labID, data.id )
    _.setText( labName, data.name )
    _.setText( labName2, data.owner )
    _.setText( labLevel, data.level )
    local maxMember = g_lglobal.tGuildLevelMap[ data.level]
    _.setText( labnumber, data.num ..'/'.. maxMember.max_member )

    return item
end

--返回按钮回调
function LDNDSceneGuildList:lOnBackBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil)
        end
    end
end

--申请列表按钮回调
function LDNDSceneGuildList:lOnApplyForBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then            
            local layer = LDNDLayerApplyFor.new()
            layer:lInit()
        end
    end
end

--刷新按钮回调
function LDNDSceneGuildList:lOnRefreshBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            _.setTouchEnabled(self._pBtnRefresh,false)
            self.iWaitTime = g_lglobal.tConfig.GUILISTREFRESHWAITTIME
            self.iUpdateSchedule =  CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(self:lRefreshWaitTime(),1,false)  
            self:lGetData()
        end
    end
end

--更新等待时间
function LDNDSceneGuildList:lRefreshWaitTime()
    return function() 
        if(self.iWaitTime == nil or self.iWaitTime == 0) then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
            _.setTouchEnabled(self._pBtnRefresh,true )
            return
        end 
    end
end

--查找按钮回调
function LDNDSceneGuildList:lOnFindBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local val = self._pTextGuildId:getStringValue()
            val = string.trim(val)
            if( val == '') then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_TXTTPL_16"))
                return
            end
            val = tonumber(val)

            if( type(val) == 'number') then
                self.bIsFind = true
                self:lGetData(val)
            else
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_G_NOTIFY_COMMUNITY_IDISNOTDIGITAL"))
            end
        end
    end
end

--创建公会按钮回调
function LDNDSceneGuildList:lOnCreateBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self._pTextGuildId, 'Widget'):setFocused(false)
            local layer = LDNDLayerCreateGuild.new()
            layer:lInit()
        end
    end
end

--查看公会按钮回调
function LDNDSceneGuildList:lOnViewBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
        end
    end
end

--申请按钮回调
function LDNDSceneGuildList:lOnApplyForBtn2Touch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if(self.iApplyCount >= g_lglobal.tConfig.GUILDAPPLYMAX) then
                DNDUiHelper:showMessage(string.format(g_lglobal:getClientText("E_TXTTPL_25"), g_lglobal.tConfig.GUILDAPPLYMAX))
                return
            end
            self.iApplyCount = self.iApplyCount + 1

            local node =  clscast( pSender,'Button')
            local guildId = node:getTag()
            local sendData = lNetApplyJoinGuild.new()
            sendData.iSeGuildId = guildId
            _.setTouchEnabled(node,false)
            _.setVisible(node,false)
            lSend( sendData, self, false)
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_G_NOTIFY_SEND_SUCESS"))
        end
    end
end

-- 监听宣言输入事件
 function LDNDSceneGuildList:lOnTextField()
    return function(pSender, eventType)
        if (eventType == TEXTFIELD_EVENT_INSERT_TEXT or eventType == TEXTFIELD_EVENT_DELETE_BACKWARD) then
            local stringValue = self._pTextGuildId:getStringValue()
            stringValue = string.trim(stringValue)
            stringValue = string.gsub(stringValue,"%.","")
            stringValue = string.gsub(stringValue,"-","")
            stringValue = string.gsub(stringValue,"%a","")
            stringValue = string.gsub(stringValue,"%s","")
            stringValue = string.gsub(stringValue,"%p","")
            stringValue = string.gsub(stringValue,"%c","")
            if( tonumber(stringValue) == 0 ) then
                stringValue = ''
            end  
            _.setText(self._pTextGuildId, stringValue)
        end
    end
 end

 --检测新手教学
function LDNDSceneGuildList:lCheckHasNewTeach()
    local lTeachCallBack = function()      
        g_lglobal:setOptionsTeachStep(1);
        self.iTeachSetp = 0;
    end

    local pCallFunc = CCCallFunc:create(lTeachCallBack);

    if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_GUILD and g_lglobal:getOptionsTeachStep() == 2) then
        local teachLayer = clscast(DNDConversationLayer:create(), "DNDConversationLayer");
        teachLayer:showTeachConversation(g_lglobal.DEF_NEWTEACH_GUIDE_GUILD, 3, pCallFunc);
        clscast(self, "CCNode"):addChild(teachLayer);
    end
end

LSceneList[g_lglobal.SCENEID_GUILDLIST] = LDNDSceneGuildList;
--endregion
