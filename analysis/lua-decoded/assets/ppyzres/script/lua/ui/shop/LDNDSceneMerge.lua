-- region LDNDSceneMerge.lua
-- Author : wm
-- Date   : 2015/6/29
-- 合成与获得途径
LDNDSceneMerge = class("LDNDSceneMerge", function()
    return DNDScene:create(998)
end )
function LDNDSceneMerge:lInit()
    local gotoSceneParams = g_lglobal:getGotoSceneParams()
    self.findMapInfo = { }  --pve
    self.findMapInfo2 = { } --秘境
    self.bagItemTotal = 0
    -- 背包中某一个物品数量
    self.iShopItemId = gotoSceneParams.paramA
    -- 物品ID
    self.iInlayGoodsUid = gotoSceneParams.paramB
    -- 已经镶嵌好的物品的UUID
    self.iMinusGoddsNum = gotoSceneParams.paramC
    -- 合成额外减去的数量
    self.iMergeTotal = 1
    -- 合成1个
    self.iMode = gotoSceneParams.taskId
    -- 1:获得途径,nil表示合成
    self.iAction = 0;

    self.tMsgUuid = { }
    self.mUuId = 0

    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Hecheng.json")
    lpUILayer:retain()
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
        -- lpUILayer:setTouchPriority(-101)
    else
        return false
    end

    self._pImgTitleA = _.getImageViewByName(lpLayer, 'imgTxtHecheng')
    self._pImgTitleB = _.getImageViewByName(lpLayer, 'imgTxtHuode')
    self._pPanelMerge = _.getPanelByName(lpLayer, 'Panel_HeChengA')
    self._pPanelMerge2to1 = _.getPanelByName(lpLayer, 'Panel_HeChengA2to1')
    self._pPanelMerge3to1 = _.getPanelByName(lpLayer, 'Panel_HeChengA3to1')
    self._pPanelMergeHandle = _.getPanelByName(lpLayer, 'Panel_HeChengB')
    self._pPanelGoods = _.getPanelByName(lpLayer, 'PanelNext')
    self._pImgHe = _.getImageViewByName(lpLayer, 'Panel_HeList')
    -- 合成方式
    self._pImgHeBg = _.getImageViewByName(lpLayer, 'Panel_HeBG')
    -- 合成方式背景
    self._pPanelHeItemTplA = _.getPanelByName(lpLayer, 'PanelGoodsItemTpl')
    self._pImgHeItemB = _.getImageViewByName(lpLayer, 'imgJiantouTpl')
    -- 箭头
    self._pPanelFind = _.getPanelByName(lpLayer, 'Panel_FindMap')
    -- 获得列表
    self._pPanelFindItemTplA = _.getPanelByName(lpLayer, 'Panel_ListItem1')
    -- 关卡模板
    self._pListViewGoods = _.getListViewByName(lpLayer, 'ListViewGoods')
    -- 合成方式列表
    self._pPanelFindItemTplB = _.getPanelByName(lpLayer, 'Panel_ListItem2')
    -- PVP模板
    self._pBtnReduce = _.getButtonByName(self._pPanelMergeHandle, 'btnJian')
    -- 减少按钮
    self._pBtnAdd = _.getButtonByName(self._pPanelMergeHandle, 'btnJia')
    -- 增加按钮
    self._pBtnMax = _.getButtonByName(self._pPanelMergeHandle, 'btnMax')
    -- 最大按钮
    self._pBtnMerge = _.getButtonByName(self._pPanelMergeHandle, 'btnBbhecheng')
    -- 合成按钮
    self._pLabUseCount = _.getLabelByName(self._pPanelMergeHandle, 'labNlb')
    -- 使用数量
    self._pImgHandlerContainer = _.getLabelByName(self._pPanelMergeHandle, 'imgShuliang')
    -- 减少、增加、全部容器
    self._pListView = _.getListViewByName(self._pPanelFind, 'ListView_Get')
    self._pPanelDingwei = _.getPanelByName(lpLayer, 'Panel_dingwei')
    self._pPanelFindOpen = ActionManager:shareManager():getActionByName('UI_Hecheng.json', 'openmap');
    self._pPanelFindClose = ActionManager:shareManager():getActionByName('UI_Hecheng.json', 'closemap');



    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)
    self.lpLayer = lpLayer
    self.lpUILayer = lpUILayer
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)

    self:AddNetEventListener(MAIN_STRENGTHEN, STRENGTHEN_MergeOk)
    return false
end

function LDNDSceneMerge:lOnEnter()
    local pBtnClose = self.lpUILayer:getWidgetByName('btnClose')
    if (pBtnClose ~= nil) then
        local onCloseBtnTouch = self:onCloseBtnTouch()
        clscast(pBtnClose, 'Button'):addTouchEventListener(onCloseBtnTouch)
    end
    self:hideEl()
    if (self._pPanelDingwei ~= nil) then
        local ainmation = DNDAnimation:create(clscast(self._pPanelDingwei, 'CCNode'));
        ainmation:easebackout();
    end
    local onReduceBtnTouch = self:onReduceBtnTouch()
    local onAddBtnTouch = self:onAddBtnTouch()
    local onMaxBtnTouch = self:onMaxBtnTouch()
    local onMergeBtnTouch = self:onMergeBtnTouch()
    self:changeGoods(self.iShopItemId, true)
    -- 获得途径
    if (self.mergeData == nil or self.iMode == 1) then
        _.setVisible(self._pImgTitleB, true)
        -- 合成
    else
        _.setVisible(self._pImgTitleA, true)
        -- 如果是从镶嵌界面过来的就不显示合成数量，并禁用相关按钮 (wm 15.11.18)
        if (self.iInlayGoodsUid == 0 or self.iInlayGoodsUid == nil) then
            _.bindEvent(self._pBtnReduce, onReduceBtnTouch)
            _.bindEvent(self._pBtnAdd, onAddBtnTouch)
            _.bindEvent(self._pBtnMax, onMaxBtnTouch)
        end

        _.bindEvent(self._pBtnMerge, onMergeBtnTouch)
        _.setVisible(self._pImgHandlerContainer, true)
        if (self.iMode == 2 or self.iInlayGoodsUid > 0) then
            _.setVisible(self._pImgHandlerContainer, false)
        end
    end
end

-- 网络回调
function LDNDSceneMerge:lOnNetRecv(buf)
    if buf.iMainType == MAIN_STRENGTHEN and buf.iSubType == STRENGTHEN_MergeOk then
        local iSourceId = buf.iSourceId[1]
        local iSourceNum = buf.iSourceNum[1]
        local iTargetUniqId = buf.iTargetUniqId[1]
        local iTargetId = buf.iTargetId[1]
        local iTargetNum = buf.iTargetNum[1]
        local pDNDAccount = g_lglobal:getAccount();
        -- 修改背包数据
        -- g_lglobal:getAccount():refreshBagItemByItemId(self.mergeData.source_id, self.mergeData.need_num * self.iMergeTotal * -1)
        -- 重设碎片的数量
        pDNDAccount:refreshBagItemByUniqId2(iSourceId, iSourceNum)
        cclog("lua:lOnNetRecv")
        -- 检查合成物品是否达到上限，达上限合成物品通过邮件发送
        local originalGoods = g_lglobal:getOriginalGoodsById(self.mergeData.target_id)
        local pDNDAccount = g_lglobal:getAccount()
        local targetOiginalGoodsCount = pDNDAccount:getBagLastNumByItemId(self.mergeData.target_id)
        if (originalGoods ~= nil and originalGoods.max_item_num <= targetOiginalGoodsCount) then
            DNDUiHelper:showMessage(string.format(g_lglobal:getClientText("E_TXTTPL_2"), originalGoods.name, originalGoods.max_item_num))
        else
            -- 合成成功直接添加到背包中
            if (iTargetUniqId ~= nil) then
                -- 添加物品或设置物品数量
                pDNDAccount:refreshBagItemByUniqId2(iTargetUniqId, iTargetNum)
                -- 合成成功提示
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_STRENGTHEN_MERGET_SUCESS"))
                -- 合成成功直接添加到背包中
            else
                iTargetUniqId = 0
                iTargetId = 0
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_STRENGTHEN_MERGET_SUCESS2"))
            end
        end
        -- 镶嵌中的合成需要派发事件
        if (self.iInlayGoodsUid ~= nil and self.iInlayGoodsUid ~= 0) then
            local pSysMsg = g_lglobal:getSysMsg()
            pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
            local params = pSysMsg:getParamsTpl()
            params.iParamA = self.mergeData.target_id
            params.iParamB = self.iInlayGoodsUid
            pSysMsg:publish(g_lglobal.tConstant.MSG_COMPOSITEOK, params)
        end

        -- 派发合成成功事件
        local pSysMsg = g_lglobal:getSysMsg()
        pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
        local params = pSysMsg:getParamsTpl()
        params.iParamA = iSourceId
        params.iParamB = iTargetId
        params.iParamC = iTargetUniqId
        pSysMsg:publish(g_lglobal.tConstant.MSG_MERGEOK, params)




        local quit = self:quit()
        self:scheduleOnce(self, quit, 0.3)
        -- clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
    return true
end

-- 初始化一些合成需要的数据
function LDNDSceneMerge:initMergeData()
    -- 合成后的物品
    self.mergedGoods = g_lglobal:getOriginalGoodsById(self.mergeData.target_id)
    -- 合成前的物品
    self.mergeGoods = g_lglobal:getOriginalGoodsById(self.mergeData.source_id)
    local pDNDAccount = g_lglobal:getAccount()
    local bagItemTotal = pDNDAccount:getBagLastNumByItemId(self.mergeData.source_id) - self.iMinusGoddsNum;
    if (bagItemTotal > 0) then
        self.bagItemTotal = bagItemTotal
    else
        self.bagItemTotal = 0
    end

    -- 如果是已镶嵌的，需要算上已镶嵌的这一件
    if (self.iInlayGoodsUid > 0) then
        self.bagItemTotal = self.bagItemTotal + 1
    end

    self.iMergeTotal = 1
end

-- 获得途径
function LDNDSceneMerge:initGetAway()
    _.setVisible(self._pPanelGoods, true)

    local data = self.getAwayData

    if (data ~= nil) then
        local node = DNDGoods:create(data.recoEquipId, false)
        local recoGoods = g_lglobal:getOriginalGoodsById(data.recoEquipId)


        if (node == nil or recoGoods == nil) then
            cclog(" LDNDSceneMerge:lOnEnter：推荐装备数据异常")
            return
        end

        -- 图标
        self._pPanelGoods:addNode(clscast(node, 'CCNode'), 3)
        -- 名称
        local pNeedName = _.getLabelByName(self._pPanelGoods, 'label_NeedName')
        if (pNeedName) then
            pNeedName:setText(recoGoods.name)
        end
        -- 描述
        local pDesc = _.getLabelByName(self._pPanelGoods, 'Label_desc')
        if (pDesc) then
            pDesc:setText(recoGoods.item_desc)
        end
        -- 物品现在拥有数量
        local pLableHaveNumber = _.getLabelByName(self._pPanelGoods, 'txtYongyou')
        if (pLableHaveNumber ~= nil) then
            local number = g_lglobal:getAccount():getBagLastNumByItemId(data.recoEquipId)
            local tpl = pLableHaveNumber:getStringValue()
            tpl = string.format(tpl, number)
            pLableHaveNumber:setText(tpl)
        end
    end
end

-- 重置获得列表()
function LDNDSceneMerge:resetGetAwayList2()
    local data = self.getAwayData

    if (data == nil) then
        cclog("获得途径数据异常...")
        return
    end

    local pLabTips = _.getLabelByName(self._pPanelFind, 'Label_Tips')
    _.setText(pLabTips, '')
    _.setVisible(pLabTips)
    if (self._pListView == nil) then return end
    local pListView = self._pListView
    pListView:removeAllItems()
    if (data.sceneIds ~= '0') then
        -- 获得列表[pvp\抽奖]
        if (data.mapIds == '0') then
            local arrSceneIds = string.split(data.sceneIds, ',')
            table.foreach(arrSceneIds, function(i, id)
                local itemTpl = _.getPanelByName(self.lpLayer, 'Panel_ListItem' .. id)
                if (itemTpl) then
                    local item = itemTpl:clone()
                    item:setTag(id)
                    item:setVisible(true)
                    local onFindItemTouch = self:onFindItemTouch2()
                    _.bindEvent(item, onFindItemTouch)
                    pListView:pushBackCustomItem(item)
                end
            end )
            -- 去秘境
        else
            self.findMapInfo2 = { }
            local arrMapIds = string.split(data.mapIds, ',')
            local sceneid = tonumber(data.sceneIds)
            local itemTpl = _.getPanelByName(self.lpLayer, 'Panel_ListItem' .. data.sceneIds)
            table.foreach(arrMapIds, function(i, id)
                table.insert(self.findMapInfo2, { mapId = id, sceneId = sceneid })
                local mapInfo = g_lglobal:getMapInfoById(id)
                if (mapInfo == nil) then
                    return
                end
                if (tonumber(data.sceneIds) == g_lglobal.SCENEID_COPY and itemTpl ~= nil) then
                    local item = itemTpl:clone()
                    local pLabMapAlias = _.getLabelByName(item, 'lab_Item_A')
                    if (pLabMapAlias ~= nil) then
                        local str = pLabMapAlias:getStringValue()
                        str = string.format(str, mapInfo.name)
                        cclog("tpl:%s, name:%s", str, mapInfo.name)
                        pLabMapAlias:setText(str)
                    end
                    item:setTag(i)
                    item:setVisible(true)
                    local onFindItemTouch = self:onFindItemTouch3()
                    _.bindEvent(item, onFindItemTouch)
                    pListView:pushBackCustomItem(item)
                end
            end )


        end
    else
        -- 获得列表[pve\关卡]
        self.findMapInfo = { }
        local arrMapIds = string.split(data.mapIds, ',')
        local arrDifficulty = string.split(data.difficulty, ',')
        table.foreach(arrMapIds, function(i, id)
            local difficulty = g_lglobal.tConstant.DIFFICULTYNORMAL
            if (arrDifficulty[i]) then
                difficulty = arrDifficulty[i]
            end

            table.insert(self.findMapInfo, { mapId = id, difficulty = tonumber(difficulty) })
        end )

        table.foreach(self.findMapInfo, function(i, data)

            local mapInfo = g_lglobal:getMapInfoById(data.mapId)
            if (mapInfo == nil) then
                return
            end

            local item = self._pPanelFindItemTplA:clone()
            local pLabMapAlias = _.getLabelByName(item, 'lab_Item_A')
            local pLabFontPT = _.getLabelBMFontByName(item, 'fntPT')
            local pLabFontJY = _.getLabelBMFontByName(item, 'fntJY')
            local pImgMapIcon = _.getImageViewByName(item, 'Image_mapIcon')
            local pLabLeftTimes = _.getLabelByName(item, 'labLeftTimes')

            if (pLabMapAlias ~= nil) then
                pLabMapAlias:setText(mapInfo.name)
            end

            if (pLabFontPT) then
                pLabFontPT:setVisible(false)
            end

            if (pLabFontJY) then
                pLabFontJY:setVisible(false)
            end

            local leftTimes = g_lglobal:getPveEcsLeftTime(data.mapId)

            if (pLabLeftTimes) then
                if (leftTimes == 0) then
                    pLabLeftTimes:setColor(g_lglobal.tConstant.COLOR_RED)
                end

                local str = pLabLeftTimes:getStringValue()
                str = string.format(str, leftTimes)
                pLabLeftTimes:setText(str)
            end

            if (data.difficulty == g_lglobal.tConstant.DIFFICULTYHARD) then
                if (pImgMapIcon) then
                    pImgMapIcon:loadTexture("btnZda.png", UI_TEX_TYPE_PLIST)
                end
                _.setVisible(pLabFontJY, true)
            elseif (data.difficulty == g_lglobal.tConstant.DIFFICULTYNORMAL) then
                _.setVisible(pLabFontPT, true)
                _.setVisible(pLabLeftTimes, false)
            end

            local onFindItemTouch = self:onFindItemTouch()
            item:setVisible(true)
            item:setTag(i)
            item:setTouchEnabled(true)
            item:addTouchEventListener(onFindItemTouch)
            pListView:pushBackCustomItem(item)
        end )
    end


    if (pListView:getItems():count() == 0 and pLabTips ~= nil and self.getAwayData.desc ~= '') then
        pLabTips:setText(self.getAwayData.desc)
        pLabTips:setVisible(true)
    end


    --[[if( self.iAction == 0 or self.iAction == 2) then
            self.iAction = 1
            _.setVisible(self._pPanelFind, true)
            self._pPanelFindOpen:play()
        end]]
    if (self.isPanelFindOpened == nil or self.isPanelFindOpened == false) then
        self.isPanelFindOpened = true
        _.setVisible(self._pPanelFind, true)
        self._pPanelFindOpen:play()
    end
end

function LDNDSceneMerge:resetGetAwayList()
    local data = self.getAwayData

    if (data == nil) then
        cclog("获得途径数据异常...")
        return
    end

    local pLabTips = _.getLabelByName(self._pPanelFind, 'Label_Tips')
    _.setText(pLabTips, '')
    _.setVisible(pLabTips)
    if (self._pListView == nil) then return end
    pListView = self._pListView    
    local items = {}
    local me = self
    self.findMapInfo = { }  --pve
    self.findMapInfo2 = { } --秘境
    pListView:removeAllItems()
    function createPveIcon( mapIds, difficulty)    
        local arrMapIds = string.split(mapIds, ',')
        local arrDifficulty = string.split(difficulty, ',')
        table.foreach(arrMapIds, function(i, id)
            local difficulty = g_lglobal.tConstant.DIFFICULTYNORMAL
            if (arrDifficulty[i]) then
                difficulty = arrDifficulty[i]
            end

            table.insert(me.findMapInfo, { mapId = id, difficulty = tonumber(difficulty) })
        end )

        table.foreach(me.findMapInfo, function(i, data)

            local mapInfo = g_lglobal:getMapInfoById(data.mapId)
            if (mapInfo == nil) then
                return
            end

            local item = me._pPanelFindItemTplA:clone()
            local pLabMapAlias = _.getLabelByName(item, 'lab_Item_A')
            local pLabFontPT = _.getLabelBMFontByName(item, 'fntPT')
            local pLabFontJY = _.getLabelBMFontByName(item, 'fntJY')
            local pImgMapIcon = _.getImageViewByName(item, 'Image_mapIcon')
            local pLabLeftTimes = _.getLabelByName(item, 'labLeftTimes')

            if (pLabMapAlias ~= nil) then
                pLabMapAlias:setText(mapInfo.name)
            end

            if (pLabFontPT) then
                pLabFontPT:setVisible(false)
            end

            if (pLabFontJY) then
                pLabFontJY:setVisible(false)
            end

            local leftTimes = g_lglobal:getPveEcsLeftTime(data.mapId)

            if (pLabLeftTimes) then
                if (leftTimes == 0) then
                    pLabLeftTimes:setColor(g_lglobal.tConstant.COLOR_RED)
                end

                local str = pLabLeftTimes:getStringValue()
                str = string.format(str, leftTimes)
                pLabLeftTimes:setText(str)
            end

            if (data.difficulty == g_lglobal.tConstant.DIFFICULTYHARD) then
                if (pImgMapIcon) then
                    pImgMapIcon:loadTexture("imgTJ_pvejy.png", UI_TEX_TYPE_PLIST)
                end
                _.setVisible(pLabFontJY, true)
            elseif (data.difficulty == g_lglobal.tConstant.DIFFICULTYNORMAL) then
                _.setVisible(pLabFontPT, true)
                _.setVisible(pLabLeftTimes, false)
            end

            local onFindItemTouch = me:onFindItemTouch()
            item:setVisible(true)
            item:setTag(i)
            item:setTouchEnabled(true)
            item:addTouchEventListener(onFindItemTouch)
            --pListView:pushBackCustomItem(item)
            table.insert(items, item)
        end )
    end    
    function createGveIcon(mapIds, sceneId)
        local arrMapIds = string.split(mapIds, ',')
        sceneid = tonumber(sceneId)
        local recoMateInfo = g_lglobal.getRecoMetaBySceneId(sceneId)
        if (recoMateInfo ~= nil) then
            table.foreach(arrMapIds, function(i, id)
                table.insert(me.findMapInfo2, { mapId = id, sceneId = sceneid })
                local mapInfo = g_lglobal:getMapInfoById(id)
                if (mapInfo == nil) then
                    return
                end
                local str = string.format(recoMateInfo.title, mapInfo.name)
                local item = me:lCreateGetWayItem(recoMateInfo.icon_name, str)
                item:setTag(i)
                item:setVisible(true)
                local onFindItemTouch = me:onFindItemTouch3()
                _.bindEvent(item, onFindItemTouch)
                --pListView:pushBackCustomItem(item)
                table.insert(items, item)
            end )
        end
    end
    function createPvpIcon( sceneid, difficulty)
        local arrDifficulty = string.split(difficulty, ',')
        table.foreach(arrDifficulty, function(i, difficulty)
            local recoMateInfo = g_lglobal.getRecoMetaBySceneId(sceneid, tonumber(difficulty))
            if (recoMateInfo ~= nil) then
                local item = me:lCreateGetWayItem(recoMateInfo.icon_name, recoMateInfo.title)
                item:setTag(g_lglobal.SCENEID_PVP)
                item:setVisible(true)
                local onFindItemTouch = me:onFindItemTouch2()
                _.bindEvent(item, onFindItemTouch)
                --pListView:pushBackCustomItem(item)
                table.insert(items, item)
            end
        end )
    end
    function createOtherIcon(sceneids)
        sceneids = string.split(sceneids, ',')
        table.foreach(sceneids, function(i, id)
            local recoMateInfo = g_lglobal.getRecoMetaBySceneId( tonumber(id) )
            if (recoMateInfo ~= nil) then
                local item = me:lCreateGetWayItem(recoMateInfo.icon_name, recoMateInfo.title)
                item:setTag(id)
                item:setVisible(true)
                local onFindItemTouch = me:onFindItemTouch2()
                _.bindEvent(item, onFindItemTouch)
                --pListView:pushBackCustomItem(item)
                table.insert(items, item)
            end
        end )
    end

    function createIcons(sceneid, mapIds, difficulty, data)
        -- pve
        if (sceneid == g_lglobal.SCENEID_PVE) then
            createPveIcon(mapIds,difficulty)
         -- 秘境
        elseif (sceneid == g_lglobal.SCENEID_COPY) then
            createGveIcon(mapIds,sceneid)
        -- PVP 可以指定特定图标
        elseif (sceneid == g_lglobal.tSceneId.SCENEID_LUA_PVPENTRANCE) then
            createPvpIcon(sceneid, difficulty)
         -- 其它场景
        elseif( sceneid ~= nil ) then 
            createOtherIcon(tostring(sceneid))
        elseif (data ~=nil and data.sceneIds ~= nil) then
            
            if( string.find( data.sceneIds, ';') ~= nil ) then
                --多组模式:idA;idB;idC;idE;idF (mapid,sceneid,difficulty)
                local arrSceneIds = string.split(data.sceneIds, ';')
                local arrMapIds = string.split(data.mapIds,';')
                local arrDifficulty = string.split(data.difficulty,';')
                if( table.length(arrSceneIds) ==  table.length(arrMapIds)  and table.length(arrSceneIds) == table.length(arrDifficulty) ) then
                    table.foreach( arrSceneIds, function(i, sceneid )
                        sceneid = tonumber(sceneid)
                        createIcons( sceneid, arrMapIds[i], arrDifficulty[i])
                    end)
                else 
                    cclog('多组模式数据错误')
                end
            else 
                --单组模式:idA,idB,idC,idE,idF
                createOtherIcon(data.sceneIds)
            end
        end
    end
    local sceneId = tonumber(data.sceneIds)
    createIcons(sceneId, data.mapIds, data.difficulty, data)

    
    if (table.length(items) ~= 0 ) then  
         table.foreach( items, function(i, item)
            pListView:pushBackCustomItem(item)
         end)
    -- 文字提示
    elseif( pLabTips ~= nil and self.getAwayData.desc ~= '') then
        pLabTips:setText(self.getAwayData.desc)
        pLabTips:setVisible(true)
    end

    if (self.isPanelFindOpened == nil or self.isPanelFindOpened == false) then
        self.isPanelFindOpened = true
        _.setVisible(self._pPanelFind, true)
        self._pPanelFindOpen:play()
    end

end

function LDNDSceneMerge:lCreateGetWayItem(iconName, text)
    local item = self._pPanelFindItemTplB:clone();
    local icon = _.getImageViewByName(item, 'Image_mapIcon')
    local txt = _.getLabelByName(item, 'lab_Item_A')
    if (icon ~= nil) then
        icon:loadTexture(iconName, UI_TEX_TYPE_PLIST)
    end
    _.setText(txt, text)

    return item
end

-- 合成1to1
function LDNDSceneMerge:initOneToOne()
    self.iMergeNeedGold = 0
    _.setVisible2(self._pPanelMerge, true)
    _.setVisible(self._pPanelMergeHandle, true)
    -- 数据异常时直接返回
    if (self.mergedGoods == nil or self.mergeData == nil or self.mergeGoods == nil) then
        return
    end
    self:initBtsState()

    local pLabName = _.getLabelByName(self._pPanelMerge, 'labNextName')
    -- 名称
    local pLabNeedA = _.getLabelByName(self._pPanelMerge, 'labNeedNumA')
    -- 拥有数量
    local pLabNeedB = _.getLabelByName(self._pPanelMerge, 'labNeedNumB')
    -- 需要数量
    local pImgGold = _.getImageViewByName(self._pPanelMergeHandle, 'imgJinbi')
    -- 金币图标
    local pLabNeedGold = _.getLabelAtlasByName(self._pPanelMergeHandle, 'nlbjinbi')
    -- 需要金币数量
    local pImgA = _.getImageViewByName(self._pPanelMerge, 'imgtuteng')
    -- 合成后的物品图标
    local pImgB = _.getImageViewByName(self._pPanelMerge, 'imgTuteng2')
    -- 合成需要的物品图标

    _.setText(pLabName, self.mergedGoods.name)

    local needNum = self.bagItemTotal
    _.setText(pLabNeedA, needNum)
    _.setText(pLabNeedB, string.format("/%d", self.mergeData.need_num))
    _.setStringValue(pLabNeedGold, tostring(self.mergeData.gold))
    if (self.iInlayGoodsUid > 0) then
        if (self.inLayInfogold ~= nil) then
            _.setStringValue(pLabNeedGold, tostring(self.inLayInfogold))
            if (needNum >= self.mergeData.need_num) then
                _.setColor(pLabNeedA, g_lglobal.tConstant.COLOR_GREEN)
            end
        else
            _.setVisible( { pLabNeedGold, pImgGold }, false)
        end
    else
        if (self.mergeData.gold == 0) then
            _.setVisible( { pLabNeedGold, pImgGold }, false)
        end

        if (needNum >= self.mergeData.need_num) then
            _.setColor(pLabNeedA, g_lglobal.tConstant.COLOR_GREEN)
        end
    end

    local goodsA = DNDGoods:create(self.mergeData.target_id)
    local goodsB = DNDGoods:create(self.mergeData.source_id, false)
    _.removeAllNodes(pImgA)
    _.removeAllNodes(pImgB)
    _.addNode(pImgA, goodsA)
    _.addNode(pImgB, goodsB)
    _.setScale(goodsA, 0.65)
    _.setScale(goodsB, 0.75)
    _.setTag(pImgB, self.mergeData.source_id)
    _.bindEvent(pImgB, self:onGoodsBTouch())

    _.setText(self._pLabUseCount, tostring(self.iMergeTotal))
    -- if( self.iAction == 1) then
    -- self.iAction = 2
    -- _.setVisible(self._pPanelFind, true)
    -- self._pPanelFindClose:play()
    -- end
end

-- 合成2to1
function LDNDSceneMerge:initTwoToOne()
    -- TODO
end

-- 合成3to1
function LDNDSceneMerge:initThreeToOne()
    -- TODO
end

-- 切换物品
function LDNDSceneMerge:changeGoods(shopItemId, flag)
    if (flag == true) then
        self.mergeData = g_lglobal:getMergeGoodsBySourceId(shopItemId)
    else
        self.mergeData = g_lglobal:getMergeGoodsByTargetId(shopItemId)
    end
    self.getAwayData = g_lglobal:getRecoEquipByShopId(shopItemId)
    -- 获得途径数据
    if (self.mergeData == nil or self.iMode == 1) then
        _.setVisible2(self._pPanelMerge)
        _.setVisible2(self._pPanelMerge2to1)
        _.setVisible2(self._pPanelMerge3to1)
        _.setVisible(self._pPanelMergeHandle)
        _.setTouchEnabled( { self._pBtnReduce, self._pBtnAdd, self._pBtnMax, self._pBtnMerge }, false)
        self:initGetAway()
        self:resetGetAwayList()
    else
        _.setVisible(self._pPanelGoods)
        if (self.getAwayData == nil) then
            _.setVisible(self._pPanelFind)
            self.isPanelFindOpened = false
        end
        _.setTouchEnabled( { self._pBtnReduce, self._pBtnAdd, self._pBtnMax, self._pBtnMerge }, true)
        -- 清空FIND列表
        if (self._pListView ~= nil) then
            self._pListView:removeAllItems()
        end

        -- 如果是从镶嵌功能过来的，那么合成所需要的金币使用镶嵌需要的金币（wm 15.11.18）
        if (self.iInlayGoodsUid > 0) then
            local inLayInfo = g_lglobal:getInLayInfo(self.mergeData.target_id)
            if (inLayInfo ~= nil) then
                self.inLayInfogold = inLayInfo.mount_gold
            end
        end

        self:initMergeData()
        self:initOneToOne()
        self:resetGetAwayList()
    end
end

-- 刷新左侧物品列表
function LDNDSceneMerge:refreshGoodsList(shopItemId)
    local arrGoodsIds = { }
    if (shopItemId == self.iShopItemId) then
        local mergeData = g_lglobal:getMergeGoodsBySourceId(shopItemId)
        table.insert(arrGoodsIds, mergeData.target_id)
        table.insert(arrGoodsIds, mergeData.source_id)
    else
        arrGoodsIds = self:getGoodsIdTree(shopItemId)
    end

    local len = table.length(arrGoodsIds)

    if (self._pListViewGoods ~= nil and self._pPanelHeItemTplA ~= nil and self._pImgHeItemB ~= nil) then
        self._pListViewGoods:removeAllItems()
        table.foreach(arrGoodsIds, function(k, v)
            local pItemA = self._pPanelHeItemTplA:clone()
            local pGoods = DNDGoods:create(v, false)
            local postionPoint = _.getImageViewByName(pItemA, 'imgItemPoint')
            local currentImgKuang = _.getImageViewByName(pItemA, 'imgKuang')
            local currentImgKuang2 = _.getImageViewByName(pItemA, 'Image_31')
            local currentImgKuang3 = _.getImageViewByName(pItemA, 'Image_31_0')
            local onGoodsTouch = self:onGoodsTouch()

            -- 选中框
            if (v ~= shopItemId) then
                _.setVisible( { currentImgKuang, currentImgKuang2, currentImgKuang3 })
            end

            if (pGoods ~= nil) then
                pGoods = clscast(pGoods, 'CCNode')
                pItemA:addNode(pGoods)
                pItemA:setTag(v)
                pGoods:setPosition(postionPoint:getPosition())
                self._pListViewGoods:pushBackCustomItem(pItemA)

                if (k < len) then
                    local pItemB = self._pImgHeItemB:clone()
                    self._pListViewGoods:pushBackCustomItem(pItemB)
                end
                _.bindEvent(pItemA, onGoodsTouch)
            end
        end )
        self._pListViewGoods:refreshView()
        self._pListViewGoods:scrollToBottom(0.15, true)
    end
end

-- 向上递归取出合成物品ID，直到合成物的source_id 等于self.iShopItemId为止
function LDNDSceneMerge:getGoodsIdTree(shopItemId, result, mergeSourceData)
    if (result == nil or type(result) ~= 'table') then result = { } end
    if (mergeSourceData == nil) then
        mergeSourceData = g_lglobal:getMergeGoodsBySourceId(self.iShopItemId)
    end

    if (mergeSourceData.target_id == shopItemId) then
        if (result == nil) then
            table.insert(result, 1, mergeSourceData.source_id)
        end
        table.insert(result, 1, mergeSourceData.target_id)
    else
        local mergeData = g_lglobal:getMergeGoodsBySourceId(shopItemId)
        if (mergeData ~= nil) then
            table.insert(result, 1, mergeData.source_id)
            self:getGoodsIdTree(mergeData.target_id, result, mergeSourceData)
        end
    end

    return result
end

-- 左侧物品点击
function LDNDSceneMerge:onGoodsTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            pSender = clscast(pSender, 'Layout')
            local shopItemId = pSender:getTag()
            cclog(shopItemId)
            local mergeData = g_lglobal:getMergeGoodsByTargetId(shopItemId)
            local mergeSourceData = g_lglobal:getMergeGoodsBySourceId(self.iShopItemId)
            local currentImgKuang = _.getImageViewByName(pSender, 'imgKuang')
            if (currentImgKuang ~= nil and currentImgKuang:isVisible()) then
                return
            end

            self:changeGoods(shopItemId)
            self:refreshGoodsList(shopItemId)
        end
    end
end

-- 关闭按钮点击
function LDNDSceneMerge:onCloseBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_RECCLOSE);
        end
    end
end
function LDNDSceneMerge:quit()
    return function()
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end

-- 关卡图标点击
function LDNDSceneMerge:onFindItemTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            pSender = clscast(pSender, 'CCNode')
            local index = pSender:getTag()
            local mapid = tonumber(self.findMapInfo[index].mapId)
            local difficulty = self.findMapInfo[index].difficulty
            local progress = g_lglobal:getAccount():getPveProgress(difficulty)
            local okMapId = g_lglobal:getMapIdByProgress(progress)
            local sceneID = g_lglobal.SCENEID_PVE
            if (difficulty == g_lglobal.tConstant.DIFFICULTYHARD) then
                sceneID = g_lglobal.SCENEID_PVE_ECS
            end

            local progressMax = g_lglobal.tConfig.limitPvePro * 10
            -- 每章10关

            -- 判断通关
            if (progress <= progressMax) then
                -- 关卡未开启
                if (mapid > okMapId + 1) then
                    DNDUiHelper:showMessage(g_lglobal:getClientText("E_PET_CLOSE_LEVEL"))
                    return
                end
            end

            local pGotoParams = DNDGotoSceneParams:create()
            pGotoParams:setTaskId(0)
            pGotoParams:setParamA(mapid)
            pGotoParams:setParamB(difficulty)

            if (sceneID ~= g_lglobal:getNowSceneTag()) then
                if g_lglobal:getNowSceneTag() == g_lglobal.SCENEID_SMITHY then
                    if g_lglobal.tRecordStreng.itemId > 0 then
                        pGotoParams:setBackParamA(g_lglobal.tRecordStreng.itemId);
                        --强化
                        if g_lglobal.tRecordStreng.index == 0 or g_lglobal.tRecordStreng.index == 1 then 
                            pGotoParams:setBackTaskId(-1000);
                        --镶嵌
                        elseif g_lglobal.tRecordStreng.index == 2 then
                            pGotoParams:setBackTaskId(-998);
                        --炼化
                        elseif g_lglobal.tRecordStreng.index == 3 then
                            pGotoParams:setBackTaskId(-999);
                        end
                    end
                end
                pGotoParams:setBackSceneId(g_lglobal:getNowSceneTag());
            end

            g_lglobal:lGotoScene(sceneID, pGotoParams)
        end
    end
end

-- 场景图标点击
function LDNDSceneMerge:onFindItemTouch2()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("onFindItemTouch2")
            pSender = clscast(pSender, 'CCNode')
            local sceneId = pSender:getTag()

            if sceneId == g_lglobal.tSceneId.SCENEID_LUA_SKILL_PVP then
                local playerLevle = g_lglobal:getAccount():getPlayer():getPlayerCurLevel()
                if (playerLevle < g_lglobal.tConfig.limitNewPvpLevel) then
                    local str = string.format(g_lglobal:getClientText("E_PVP_OPEN_LEVEL"), g_lglobal.tConfig.limitNewPvpLevel)
                    DNDUiHelper:showMessage(str)
                    return
                end

                local time = g_lglobal.iSysTime
                local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
                local isOpen = false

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
                        if iNowDayTime >= iTimeS and iNowDayTime <= iTimeE then
                            isOpen = true
                            break
                        end
                    end
                end

                local that = self
                local fun = function()
                    g_lglobal.pSysMessge:unsubscribe(that.mUuId);
                    g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_SKILL_PVP, nil)
                end

                if self.mUuId > 0 then
                    g_lglobal.pSysMessge:unsubscribe(self.mUuId)
                end

                if isOpen == true then
                    -- 监听消息
                    self.mUuId = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GETPETDATA, fun);
                    table.insert(self.tMsgUuid, self.mUuId);
                    g_lglobal:getAccount():getPetData();
                else
                    -- 1, 3 期
                    local openType = g_lglobal.tSDKConfig.SDK_PVP_OPEN_TYPE
                    if openType == 1 or openType == 3 then
                        local str = string.format(g_lglobal:getClientText("E_PVP_OPEN_TIME"), g_lglobal.tSDKConfig.SDK_PVP_TIME)
                        DNDUiHelper:showMessage(str)
                    else
                        local pGotoParams = DNDGotoSceneParams:create()
                        pGotoParams:setParamC(-1001)
                        g_lglobal:lGotoScene(g_lglobal.SCENEID_RANKINGS, pGotoParams)
                    end
                end
                return 
            end

            local pPlayer = g_lglobal:getAccount():getPlayer()
            local level = pPlayer:getPlayerCurLevel()
            local pDNDAccount = g_lglobal:getAccount()
            local pveProgress = pDNDAccount:getPveProgress(1)
            local unlockProgress = g_lglobal.tConfig.limitRoulette
            -- 抽奖：没有达到pve关卡进度时弹提示信息
            if (sceneId == g_lglobal.SCENEID_ROULETTE and pveProgress < unlockProgress) then
                local msgTpl = g_lglobal:getClientText("E_ROULETTE_NEED_LEVEL")
                local mapChapter =(unlockProgress - 1) / 10 + 1
                local mapLevel = unlockProgress % 10

                if (mapLevel == 0) then
                    mapLevel = 10
                end
                msgTpl = string.format(msgTpl, mapChapter, mapLevel)

                DNDUiHelper:showMessage(msgTpl)
                return
            elseif (sceneId == g_lglobal.SCENEID_PVP and level < g_lglobal.tConfig.limitPvpLevel_oneVSone) then
                DNDUiHelper:showMessage(string.format(g_lglobal:getClientText("E_PVP_NEED_LEVEL"), g_lglobal.tConfig.limitPvpLevel_oneVSone))
                return
            end

            local pGotoParams = DNDGotoSceneParams:create()

            if (sceneId ~= g_lglobal:getNowSceneTag()) then
                 if g_lglobal:getNowSceneTag() == g_lglobal.SCENEID_SMITHY then
                    if g_lglobal.tRecordStreng.itemId > 0 then
                        pGotoParams:setBackParamA(g_lglobal.tRecordStreng.itemId);
                        --强化
                        if g_lglobal.tRecordStreng.index == 0 or g_lglobal.tRecordStreng.index == 1 then 
                            pGotoParams:setBackTaskId(-1000);
                        --镶嵌
                        elseif g_lglobal.tRecordStreng.index == 2 then
                            pGotoParams:setBackTaskId(-998);
                        --炼化
                        elseif g_lglobal.tRecordStreng.index == 3 then
                            pGotoParams:setBackTaskId(-999);
                        end
                    end
                end
                pGotoParams:setBackSceneId(g_lglobal:getNowSceneTag());
            end

            pGotoParams:setTaskId(-1)
            pGotoParams:setParamA(sceneId)
            g_lglobal:lGotoScene(sceneId, pGotoParams)
        end
    end
end

-- 副本（秘境）
function LDNDSceneMerge:onFindItemTouch3()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            -- 已经在后台等待，系统自动引导到等待的副本中
            if (g_lglobal.partyTable.partyNum > 0) and(g_lglobal.pParty ~= nil) then
                g_lglobal.pParty:lEnterPartyIs();
                return;
            end

            pSender = clscast(pSender, 'CCNode')
            local index = pSender:getTag()
            local mapid = self.findMapInfo2[index].mapId
            local sceneId = self.findMapInfo2[index].sceneId
            local mapInfo = g_lglobal:getMapInfoById(mapid)

            if (mapInfo == nil) then
                return
            end

            -- 等级判断
            local playerLevel = g_lglobal:getAccount():getPlayer():getPlayerCurLevel()
            if (playerLevel < mapInfo.level) then
                DNDUiHelper:showMessage(string.format(g_lglobal:getClientText("E_NEED_LEVEL"), mapInfo.level));
                return
            end

            local pGotoParams = DNDGotoSceneParams:create()
            pGotoParams:setTaskId(-1)
            pGotoParams:setParamA(mapid)

            if (sceneId ~= g_lglobal:getNowSceneTag()) then
                if g_lglobal:getNowSceneTag() == g_lglobal.SCENEID_SMITHY then
                    if g_lglobal.tRecordStreng.itemId > 0 then
                        pGotoParams:setBackParamA(g_lglobal.tRecordStreng.itemId);
                        --强化
                        if g_lglobal.tRecordStreng.index == 0 or g_lglobal.tRecordStreng.index == 1 then 
                            pGotoParams:setBackTaskId(-1000);
                        --镶嵌
                        elseif g_lglobal.tRecordStreng.index == 2 then
                            pGotoParams:setBackTaskId(-998);
                        --炼化
                        elseif g_lglobal.tRecordStreng.index == 3 then
                            pGotoParams:setBackTaskId(-999);
                        end
                    end
                end
                pGotoParams:setBackSceneId(g_lglobal:getNowSceneTag());
            end

            g_lglobal:lGotoScene(sceneId, pGotoParams)
        end
    end
end

-- 减少按钮点击
function LDNDSceneMerge:onReduceBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("onReduceBtnTouch")
            if (self.iMergeTotal > 1) then
                self.iMergeTotal = self.iMergeTotal - 1
                _.setText(self._pLabUseCount, tostring(self.iMergeTotal))

                if (self.iMergeTotal == 1) then
                    _.setTouchEnabled(self._pBtnReduce, false)
                    _.setTouchEnabled( { self._pBtnMax, self._pBtnAdd }, true)
                else
                    _.setTouchEnabled( { self._pBtnMax, self._pBtnReduce, self._pBtnAdd }, true)
                end
                self:refreshGoldNum()
            end
        end
    end
end

-- 增加按钮点击
function LDNDSceneMerge:onAddBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("onAddBtnTouch")
            local max = math.floor(self.bagItemTotal / self.mergeData.need_num)
            if (self.iMergeTotal < max and self.iMergeTotal < g_lglobal.tConfig.mergeMax) then
                self.iMergeTotal = self.iMergeTotal + 1
                _.setText(self._pLabUseCount, tostring(self.iMergeTotal))
                if (max <= self.iMergeTotal or self.iMergeTotal >= g_lglobal.tConfig.mergeMax) then
                    _.setTouchEnabled( { self._pBtnMax, self._pBtnAdd }, false)
                    _.setTouchEnabled(self._pBtnReduce, true)

                else
                    _.setTouchEnabled( { self._pBtnMax, self._pBtnReduce, self._pBtnAdd }, true)
                end

                self:refreshGoldNum()
            end
        end
    end
end

-- 最大按钮点击
function LDNDSceneMerge:onMaxBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("onMaxBtnTouch")
            local max = math.floor(self.bagItemTotal / self.mergeData.need_num)
            if (max < 1) then
                return
            end
            if (max > g_lglobal.tConfig.mergeMax) then
                max = g_lglobal.tConfig.mergeMax
            end
            self.iMergeTotal = max
            _.setText(self._pLabUseCount, tostring(max))
            _.setTouchEnabled( { self._pBtnMax, self._pBtnAdd }, false)
            if (self.iMergeTotal > 1) then
                _.setTouchEnabled(self._pBtnReduce, true)
            end
            self:refreshGoldNum()
        end
    end
end

-- 合成按钮点击
function LDNDSceneMerge:onMergeBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local needGold = self.iMergeTotal * self.mergeData.gold
            local pPlayer = g_lglobal:getAccount():getPlayer()
            -- 数量不足
            if (self.bagItemTotal < self.mergeData.need_num) then
                DNDUiHelper:showMessage(string.format(g_lglobal:getClientText("E_TXTTPL_10"), self.mergeGoods.name))
                return
            end

            -- 金币不足
            if (pPlayer:getPlayerGold() < needGold or(self.iInlayGoodsUid ~= nil and self.inLayInfogold ~= nil and pPlayer:getPlayerGold() < self.inLayInfogold)) then
                g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_NOGOLD)
                return
            end

            clscast(pSender, 'Button'):setTouchEnabled(false);
            -- 发送协议
            local iSourceUniqId = g_lglobal:getBagGoodsUniqIdByItemId(self.mergeData.source_id)
            -- 更新背包数据
            g_lglobal:getAccount():refreshBagItemByItemId(self.mergeData.source_id, self.mergeData.need_num * -1 * self.iMergeTotal);
            local pData = LNetMerge.new()
            pData.iSourceUniqId = { iSourceUniqId };
            pData.iTargetId = { self.mergeData.target_id };
            pData.iInlayGoodsUniqId = 0
            pData.iMergeCount = self.iMergeTotal
            if (self.iInlayGoodsUid ~= nil or self.iInlayGoodsUid ~= 0) then
                pData.iInlayGoodsUniqId = self.iInlayGoodsUid
            end
            lSend(pData, self, true)
        end
    end
end


-- 合成前的物品图标点击
function LDNDSceneMerge:onGoodsBTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            cclog("onGoodsBTouch")
            -- 如果是从镶嵌界面过来的则不能查看
            if (self.iInlayGoodsUid > 0) then
                return
            end

            pSender = clscast(pSender, 'CCNode')
            _.setVisible(self._pImgHe, true)
            _.setVisible(self._pImgHeBg, true)

            local tagId = pSender:getTag()
            self:changeGoods(tagId)
            self:refreshGoodsList(tagId)
        end
    end
end

function LDNDSceneMerge:initBtsState()

    local max = math.floor(self.bagItemTotal / self.mergeData.need_num)
    if (self.iMergeTotal == max) then
        _.setTouchEnabled( { self._pBtnMax, self._pBtnReduce, self._pBtnAdd }, false)
    elseif (self.iMergeTotal == 1 and max <= 1) then
        _.setTouchEnabled( { self._pBtnMax, self._pBtnReduce, self._pBtnAdd }, false)
    elseif (self.iMergeTotal == 1 and max > 1) then
        _.setTouchEnabled(self._pBtnReduce, false)
    end
end

function LDNDSceneMerge:hideEl()
    _.setVisible(self._pPanelMerge)
    _.setVisible(self._pPanelMerge2to1)
    _.setVisible(self._pPanelMerge3to1)
    _.setVisible(self._pPanelMergeHandle)
    _.setVisible(self._pPanelGoods)
    _.setVisible( { self._pImgHe, self._pImgHeBg })
    _.setVisible(self._pPanelFind)
    _.setVisible(self._pPanelFindItemTplA)
    _.setVisible(self._pImgTitleA)
    _.setVisible(self._pImgTitleB)
end

function LDNDSceneMerge:lOnExit()
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = { };

    self:removeNetEventListener(MAIN_STRENGTHEN, STRENGTHEN_MergeOk)
    CC_SAFE_RELEASE(self.lpUILayer)
end

function LDNDSceneMerge:scheduleOnce(node, callback, delay)
    local arr = CCArray:create()
    local delay = CCDelayTime:create(delay)
    local callfunc = CCCallFunc:create(callback)
    arr:addObject(delay)
    arr:addObject(callfunc)
    local sequence = CCSequence:create(arr);
    clscast(node, "CCNode"):runAction(sequence)
    return action
end

function LDNDSceneMerge:refreshGoldNum()
    local pLabNeedGold = _.getLabelAtlasByName(self._pPanelMergeHandle, 'nlbjinbi')
    -- 需要金币数量
    _.setStringValue(pLabNeedGold, tostring(self.mergeData.gold * self.iMergeTotal))
end

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_MERGE] = LDNDSceneMerge
-- endregion

