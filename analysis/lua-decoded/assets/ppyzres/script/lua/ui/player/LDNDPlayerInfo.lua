-- 玩家信息（新版）
-- 2015.4.1 wm
LDNDPlayerInfo = class('LDNDPlayerInfo', function()
    -- return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_PLAYERINFONEW), "CCNode"):getChildByTag(g_lglobal.SCENEID_PLAYERINFONEW), "DNDScene");
    return DNDScene:create(999)
end )

m = LDNDPlayerInfo;
m.isLoad = false;
m._pLabCupLevel = nil;
m._pLabCupIcon = nil;
m._pLabCupName = nil;
m.lpUILayer = nil;

-- 初始化函数
function LDNDPlayerInfo:lInit()
    cclog("%s", "LDNDPlayerInfo:lInit")
    self._sceneParams = g_lglobal:getGotoSceneParams()
    self._userName = ''
    self._iCreateTitleTimes = 0
    self._pEquipmentInfo = DNDEquipmentInfo:create()
    clscast(self._pEquipmentInfo, "CCObject"):retain()
    self._pEquipmentInfo:listenerBodyEquipment()
    self._pEquipmentInfo:setMode(1)
    self._pEquipmentInfo:setIsMy(false)
    self._pEquipmentInfo:setPlyaerId(self._sceneParams.paramA);
    self._bIsCreated = false
    self:AddNetEventListener(MAIN_FRIEND, FRIEND_CheckFriendInfoOk)
    self:AddNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetPlayerBodyEquipmentOk)

    CCDirector:sharedDirector():getRunningScene():addChild(clscast(self, 'CCNode'), 500);
    return false
end

function LDNDPlayerInfo:lOnExit()
    cclog("%s", "LDNDPlayerInfo:lOnExit")
    if (self._pEquipmentInfo ~= nil) then
        clscast(self._pEquipmentInfo, "CCObject"):autorelease()
    end
    self:removeNetEventListener(MAIN_FRIEND, FRIEND_CheckFriendInfoOk)
    self:removeNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetPlayerBodyEquipmentOk)
    self._pEquipmentInfo = nil;
    g_lglobal:lSetIsLandHaveLayout(false);
end 

function LDNDPlayerInfo:lOnEnter()

    if (self.isLoad == true) then
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        return;
    end

    self.isLoad = true;

    cclog("%s", "LDNDPlayerInfo:lOnEnter")
    -- 关闭按钮回调
    local onCloseBtnTouch = self:onCloseBtnTouch()
    local onDelBtnTouch = self:onDelBtnTouch()
    local onAddBtnTouch = self:onAddBtnTouch()
    local onItemTouch = self:onItemTouch()
    self.lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Haoyougeren.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        self.lpUILayer:addWidget(lpLayer)
    end

    -------节点查找-------
    local lBtnClose = self.lpUILayer:getWidgetByName('btnBack')
    local lBtnChat = self.lpUILayer:getWidgetByName('btnLiaotian')
    lBtnChat:setVisible(false);
    -- 竞技场段位
    -- self._pLabCupLevel = clscast(self.lpUILayer:getWidgetByName('imgCurPVPcup_level'), 'ImageView')
    self._pLabCupIcon = clscast(self.lpUILayer:getWidgetByName('imgCurPVPcup_icon'), 'ImageView')
    self._pLabCupName = clscast(self.lpUILayer:getWidgetByName('fntCurCupName'), 'LabelBMFont')
    self._pImgWing = self.lpUILayer:getWidgetByName("img7Chibang")
    self._pImgMedal = self.lpUILayer:getWidgetByName("imgXunzhang")
    self._pBtnAdd = self.lpUILayer:getWidgetByName('btntianjia')
    self._pBtnDel = self.lpUILayer:getWidgetByName('btnshanchu')

    local iNowSceneId = g_lglobal:getNowSceneTag()
    if iNowSceneId == g_lglobal.SCENEID_BOSSMAPROOM or iNowSceneId == g_lglobal.SCENEID_PVP_ROOM then
        self._pBtnAdd:setScale(0);
        self._pBtnDel:setScale(0);
        self._pBtnAdd:setVisible(false);
        self._pBtnDel:setVisible(false);
    end

    -- self._pLabCupLevel:setVisible(false)
    self._pLabCupIcon:setVisible(false)
    self._pLabCupName:setVisible(false)
    self._pBtnDel:setVisible(false)

    self._arrItems = { }
    for i = 1, 6 do
        self._arrItems[i] = self.lpUILayer:getWidgetByName("imgItem" ..(i - 1))
        local item = clscast(self._arrItems[i], 'ImageView')
        item:setTag(-1)
        item:setTouchEnabled(true)
        item:addTouchEventListener(onItemTouch)
    end
    clscast(self._pBtnAdd, 'Button'):addTouchEventListener(onAddBtnTouch)
    clscast(self._pBtnDel, 'Button'):addTouchEventListener(onDelBtnTouch)
    clscast(self, 'CCNode'):addChild(self.lpUILayer)
    lBtnClose:setTouchEnabled(true)
    lBtnClose:addTouchEventListener(onCloseBtnTouch)

    self._pImgWing:setTouchEnabled(true)
    self._pImgWing:addTouchEventListener(onItemTouch)
    self._pImgWing:setTag(-1)
    self._pImgMedal:setTouchEnabled(true)
    self._pImgMedal:addTouchEventListener(onItemTouch)
    self._pImgMedal:setTag(-1)

    self._lpUILayer = self.lpUILayer
    local pData = LNetCheckFriendInfo.new()
    pData.iPlayerId = self._sceneParams.paramA
    lSend(pData, self, true);

    local pData2 = LNetGetBodyEquipment.new()
    pData2.iPlayerId = self._sceneParams.paramA
    lSend(pData2, self, true);

    local pImgInfoMain = self._lpUILayer:getWidgetByName("imgjuese01")
    clscast(pImgInfoMain, 'CCNode'):setOpacity(0);

    g_lglobal:lSetIsLandHaveLayout(true);
end

--[[
* 显示玩家的相关属性
]]--

function LDNDPlayerInfo:lrefreshPlayerInfo()
    local lpUILayer = self._lpUILayer
    local lLabPlayerId = lpUILayer:getWidgetByName('txtZhiYeVal_0')
    local lBarExp = lpUILayer:getWidgetByName('barSjjingyan')
    local lLabExp = lpUILayer:getWidgetByName('txtExp')
    local lLabJob = lpUILayer:getWidgetByName('txtZhiYeVal')
    local lLabHp = lpUILayer:getWidgetByName('txtMyShenMingVal')
    local lLabDef = lpUILayer:getWidgetByName('txtMyFangYuVal')
    local lLabAtk = lpUILayer:getWidgetByName('txtMyGongJiVal')
    local lLabCrit = lpUILayer:getWidgetByName('txtMyBaoJiVal')
    local lLabCritRate = lpUILayer:getWidgetByName('txtMyXingYunVal')
    local lLabPower = lpUILayer:getWidgetByName('txtMyTiLiVal')
    local lLabRankA = lpUILayer:getWidgetByName('txtPMZhanLiVal')
    -- 战斗力排名
    local lLabRankB = lpUILayer:getWidgetByName('txtPMJingJiVal')
    -- 竞技场排名
    local lImgVip = lpUILayer:getWidgetByName('imgFontvip_0')
    local lImgJob = lpUILayer:getWidgetByName('imgJlogo')
    local lLabFight = lpUILayer:getWidgetByName('txtPlayerFighting')
    -- 战力
    local lLabRankD = lpUILayer:getWidgetByName('txtPlayerInfoNum2')
    -- 总排名
    local lLabRankNone = lpUILayer:getWidgetByName('txtDuanweiNone')



    local data = self._dataFriendInfo

    if lLabPlayerId ~= nil then
        clscast(lLabPlayerId, 'Label'):setText(tostring(data.iPlayerId))
    end

    if (lLabExp ~= nil) then
        clscast(lLabExp, 'Label'):setText(data.iCurrentExp .. "/" .. data.iNeedExp)
    end

    if (lBarExp ~= nil) then
        local num = data.iCurrentExp / data.iNeedExp * 100
        if (num < 3) then num = 3 end
        clscast(lBarExp, 'LoadingBar'):setPercent(num)
    end

    if (lLabJob ~= nil) then
        local txt = g_lglobal:getClientText("E_PLAYER_JOB_TYPE" .. data.bRole)
        clscast(lLabJob, 'Label'):setText(txt)
    end

    if (lLabHp ~= nil) then
        clscast(lLabHp, 'LabelAtlas'):setStringValue(data.iHp)
    end
    if (lLabDef ~= nil) then
        clscast(lLabDef, 'LabelAtlas'):setStringValue(data.iDefend)
    end
    if (lLabAtk ~= nil) then
        clscast(lLabAtk, 'LabelAtlas'):setStringValue(data.iPlayerAttack)
    end
    if (lLabCrit ~= nil) then
        clscast(lLabCrit, 'LabelAtlas'):setStringValue(data.iCrit)
    end
    if (lLabCritRate ~= nil) then
        clscast(lLabCritRate, 'LabelAtlas'):setStringValue(data.iCritRate)
    end
    if (lLabPower ~= nil) then
        clscast(lLabPower, 'LabelAtlas'):setStringValue(100)
    end
    -- 战斗力排名
    if (lLabRankA ~= nil) then
        lLabRankA:setVisible(false)
        lpUILayer:getWidgetByName('txtPM_zhanli'):setVisible(false)
    end
    -- 竞技场排名（段位排名）
    if (lLabRankB ~= nil) then
        clscast(lLabRankB, 'LabelAtlas'):setStringValue(data.iRank)
    end
    -- 总排名
    if (lLabRankD ~= nil) then
        clscast(lLabRankD, 'LabelAtlas'):setStringValue(data.iRank)
    end

    -- 竞技场段位等级
    local pvpInfo = g_lglobal.lGetKingPhasesData(data.bPvpLevel)
    if pvpInfo ~= nil then
        -- self._pLabCupLevel:setVisible(true)
        self._pLabCupIcon:setVisible(true)
        self._pLabCupName:setVisible(true)

        -- self._pLabCupLevel:loadTexture(file, UI_TEX_TYPE_PLIST)
        self._pLabCupIcon:setOpacity(0)
        effect = DNDUiHelper:createCCBEffect(pvpInfo.icon);
        clscast(effect, 'CCNode'):setScale(0.22);
        self._pLabCupIcon:removeAllNodes();
        self._pLabCupIcon:addNode(clscast(effect, 'CCNode'));
        self._pLabCupName:setText(pvpInfo.name)
        if lLabRankNone ~= nil then lLabRankNone:setVisible(false) end
    else
        if lLabRankNone ~= nil then lLabRankNone:setVisible(true) end
    end

    if (data.bHasBeenFriend) then
        if (self._pBtnDel ~= nil) then
            local pBtn = clscast(self._pBtnDel, 'Button')
            pBtn:setVisible(true)
            pBtn:setTouchEnabled(true)
            pBtn:setTag(data.iPlayerId)
        end
    else
        if (self._pBtnAdd ~= nil) then
            local pBtn = clscast(self._pBtnAdd, 'Button')
            pBtn:setVisible(true)
            pBtn:setTouchEnabled(true)
            pBtn:setTag(data.iPlayerId)
        end
    end

    if (data.bVipLev > 0 and lImgVip ~= nil) then
        local str = "imgVip0" .. data.bVipLev .. ".png"
        if (data.bVipLev > 9) then
            str = 'imgVip' .. data.bVipLev .. ".png"
        end
        clscast(lImgVip, "ImageView"):setVisible(true)
        clscast(lImgVip, "ImageView"):loadTexture(str, UI_TEX_TYPE_PLIST)
    else
        clscast(lImgVip, "ImageView"):setVisible(false)
    end

    if (lImgJob ~= nil) then
        -- 1剑，2枪，0通用，3法师，4刺客
        local str = 'imgJlogo.png'
        if (data.bRole == 2) then
            str = 'imgQlogo.png'
        elseif (data.bRole == 3) then
            str = 'imgZlogo.png'
        elseif (data.bRole == 4) then
            str = 'imgBlogo.png'
        end
        clscast(lImgJob, "ImageView"):loadTexture(str, UI_TEX_TYPE_PLIST)

    end

    if (lLabFight ~= nil) then
        clscast(lLabFight, "LabelAtlas"):setStringValue(data.iFighting)
    end

end

--[[
* 显示玩家及装备
]]--
function LDNDPlayerInfo:showPlayer()
    return function()
        -- 创建角色
        local pData = self._dataPlayerEquipmet
        local pDNDAccount = g_lglobal:getAccount()
        local info = pDNDAccount:getBuildHeroInfo()
        local iPretendId = pData.tItemId[g_lglobal:getEquipPositionByType(g_lglobal.tConstant['ITEM_TYPE_PRETEND'])]
        local iSkinId = pData.tSkinId[1];
        local iWingId = pData.tItemId[g_lglobal:getEquipPositionByType(g_lglobal.tConstant['ITEM_TYPE_WING'])]
        local iHeadId = pData.tItemId[g_lglobal:getEquipPositionByType(g_lglobal.tConstant['ITEM_TYPE_HEAD'])]
        local iFace = pData.tItemId[g_lglobal:getEquipPositionByType(g_lglobal.tConstant['ITEM_TYPE_FACE'])]
        local iBody = pData.tItemId[g_lglobal:getEquipPositionByType(g_lglobal.tConstant['ITEM_TYPE_BODY'])]
        local iWeapon = pData.tItemId[g_lglobal:getEquipPositionByType(g_lglobal.tConstant['ITEM_TYPE_WEAPON'])]

        info.randEffect:clear();
        info.accessories:clear()
        info.accessories:push_back(iHeadId)
        info.accessories:push_back(iFace)
        info.accessories:push_back(iBody)
        info.accessories:push_back(iWeapon)
        info.accessories:push_back(iPretendId)
        info.accessories:push_back(iWingId)
        info.isWearPretend = iPretendId > 0;
        info.name = ""
        info.sex = pData.bSex
        info.role = pData.bJobType
        info.pretendId = iPretendId;
        info.zhLevel = pData.tBattleSpiritsLv[pData.captainIndex];
        info.skinId = iSkinId;

        if g_lglobal:lGetWingIsFly(iWingId) == true then
            info.mode = DEF_HERO_MODE_E;
            info.hasWing = true;
        else
            info.mode = DEF_HERO_MODE_A;
            info.hasWing = false;
        end

        local accessories = info.accessories
        local pHero = DNDHero:BuildHero(info);

        if info.hasWing then
            pHero:setAnimation(DNDHero.DEF_FLY_NORMAL);
        else
            pHero:setAnimation(DNDHero.DEF_STANDING);
        end

        clscast(pHero, 'DNDSprite'):playRepeat();

        local pImgInfoMain = self._lpUILayer:getWidgetByName("imgjuese01")
        clscast(pHero, 'CCNode'):setScale(1.6)
        clscast(pImgInfoMain, 'CCNode'):addNode(clscast(pHero, 'CCNode'))
        -- 英雄点击层
        local pHeroLayer = self._lpUILayer:getWidgetByName('Panel_HeroTouch');
        local onHeroLayerTouch = function(pSend, iType)
            if (iType ~= PAGEVIEW_EVENT_TURNING or pHero == nil) then return; end
            pHero:showPose()
        end
        if (pHeroLayer ~= nil) then
            pHeroLayer = clscast(pHeroLayer, 'Layout')
            _.bindEvent(pHeroLayer, onHeroLayerTouch)
        end


        -- 装备图标
        local arrItems = self._arrItems
        table.foreach(pData.tItemId, function(i, v)
            local index = 0;

            if (i == 1) then
                index = 5
            elseif (i == 2) then
                index = 2
            elseif (i == 3) then
                index = 4
            elseif (i == 8) then
                index = 3
            elseif (i == 5) then
                index = 1
            elseif (i == 4) then
                index = 6
            end

            if (index ~= 0) then
                local item = clscast(arrItems[index], 'ImageView')
                local pImg = clscast(item:getChildByName('Image_15'), 'ImageView')
                local pATxt = clscast(item:getChildByName('txtLevelNum'), 'LabelAtlas')
                local pGoods = DNDGoods:create(pData.tItemId[i], false)
                pImg:setVisible(false)
                pATxt:setVisible(false)
                if (pGoods ~= nil) then
                    item:setTag(pData.tItemId[i])
                    item:addNode(clscast(pGoods, 'CCNode'));
                    pATxt:setStringValue(pData.tStarLevel[i])
                    pATxt:setVisible(true)

                    -- 炼化到满的属性
                    if (self:hasFullLHAttr(i)) then
                        pGoods:showEff(true)
                        -- 炼化过
                    elseif (self:hasLHAttr(i)) then
                        pGoods:showEff()
                    end
                else
                    item:setTag(-1)
                end
            end
        end )
        -- 战队英雄
        local pTeamIcon = { };
        for i = 1, 3 do
            pTeamIcon[i] = clscast(self.lpUILayer:getWidgetByName(string.format("imgHero%d", i)), 'ImageView');
            local pZhujue = clscast(UIHelper:seekWidgetByName(pTeamIcon[i], "imgZhujue"), "ImageView");
            pZhujue:setVisible(false);
            pTeamIcon[i]:setTag(-1);
            pTeamIcon[i]:setTouchEnabled(true);
            pTeamIcon[i]:addTouchEventListener(self:onItemTouch());
        end
        local iTeamLen = table.getn(pData.tTeamId);
        local curSlotIndex = 1;
        for i = 1, iTeamLen do
            if (curSlotIndex > 3) then
                return;
            end
            local pretendId = pData.tTeamId[i];
            if (pretendId == 0) then
                local iHeadId = pData.tItemId[g_lglobal:getEquipPositionByType(g_lglobal.tConstant['ITEM_TYPE_HEAD'])]
                local pHeroIcon = DNDUiHelper:CreateHeroHeadImage(iHeadId, pData.bJobType);
                local pZhujue = clscast(UIHelper:seekWidgetByName(pTeamIcon[curSlotIndex], "imgZhujue"), "ImageView");
                pZhujue:setVisible(true);
                pTeamIcon[curSlotIndex]:addNode(pHeroIcon);
                pTeamIcon[curSlotIndex]:setTouchEnabled(false);
                curSlotIndex = curSlotIndex + 1;
            elseif (pretendId > 0) then
                local pGoodsInfo = g_lglobal:getOriginalGoodsById(pretendId);
                if (pGoodsInfo ~= nil) then
                    local pGoodIcon = DNDGoods:createPretendGoods(pretendId, pData.tTeamStar[i], false);
                    pTeamIcon[curSlotIndex]:addNode(clscast(pGoodIcon, "CCNode"));
                    pTeamIcon[curSlotIndex]:setTag(pretendId);
                    curSlotIndex = curSlotIndex + 1;
                end
            elseif (pretendId == -1) then
                curSlotIndex = curSlotIndex + 1;
            end
        end


        -- 勋章
        position = g_lglobal:getEquipPositionByType(g_lglobal.tConstant['ITEM_TYPE_MEDAL'])
        itemId = pData.tItemId[position]
        if (self._pImgMedal ~= nil) then
            local pImg = clscast(self._pImgMedal, "ImageView")
            pImg:setTag(-1)
            if (itemId > 0) then
                pImg:setTag(itemId)
                local pGoods = DNDGoods:create(itemId, false)
                pImg:addNode(clscast(pGoods, 'CCNode'))
            end
        end

        -- 翅膀
        position = g_lglobal:getEquipPositionByType(g_lglobal.tConstant['ITEM_TYPE_WING'])
        itemId = pData.tItemId[position]
        if (self._pImgWing ~= nil) then
            local pImg = clscast(self._pImgWing, "ImageView")
            pImg:setTag(-1)
            if (itemId > 0) then
                pImg:setTag(itemId)
                local pGoods = DNDGoods:create(itemId, false)
                pImg:addNode(clscast(pGoods, 'CCNode'));
            end
        end
        -- 战队宠物
        local pPetIcon = { };
        for i = 1, 3 do
            pPetIcon[i] = clscast(self.lpUILayer:getWidgetByName(string.format("img6Chongwu%d", i)), 'ImageView');
            pPetIcon[i]:setTouchEnabled(true);
            pPetIcon[i]:setTag(-1);
            pPetIcon[i]:addTouchEventListener(self:onItemTouch());
        end
        local iPetLen = table.getn(pData.tPetId);
        for i = 1, iPetLen do
            if (i > 3) then
                return;
            end
            if (pPetIcon[i] ~= nil) then
                itemId = pData.tPetId[i];
                if (itemId > 0) then
                    pPetIcon[i]:setTag(itemId);
                    local node = DNDGoods:createPetGoods(itemId, pData.tPetLv[i], false);
                    pPetIcon[i]:addNode(clscast(node, "CCNode"));
                end
            end
        end


    end
end


--[[
* 检测是否有练化到满级的属性
*
* @method hasFullLHAttr
* @param {int} 索引编号
* @return {bool}
* @create M.Wang 15/4/3
]]--

function LDNDPlayerInfo:hasFullLHAttr(index)
    local pData = self._dataPlayerEquipmet;
    if (pData ~= nil) then
        local hp = pData.tLHAddHp[index];
        if (hp > 0) then
            local maxVal = g_lglobal:getMaxTransmuteVal(pData.tItemId[index], 0);

            if (hp >= maxVal) then
                return true
            end
        end

        local defend = pData.tLHAddDefend[index];

        if (defend > 0) then
            local maxVal = g_lglobal:getMaxTransmuteVal(pData.tItemId[index], 1);

            if (defend >= maxVal) then
                return true
            end
        end

        local atk = pData.tLHAddAtk[index];

        if (atk > 0) then
            local maxVal = g_lglobal:getMaxTransmuteVal(pData.tItemId[index], 2);

            if (atk >= maxVal) then
                return true
            end
        end

        local crit = pData.tLHAddCrit[index];

        if (crit > 0) then
            local maxVal = g_lglobal:getMaxTransmuteVal(pData.tItemId[index], 3);

            if (crit >= maxVal) then
                return true
            end
        end

        local critRate = pData.tLHAddCritRate[index];

        if (critRate > 0) then
            local maxVal = g_lglobal:getMaxTransmuteVal(pData.tItemId[index], 4);

            if (critRate >= maxVal) then
                return true
            end
        end
    end
    return false
end

--[[
* 检测是否练化过
*
* @method hasLHAttr
* @param {int} 索引编号
* @return {bool}
* @create M.Wang 15/01/27
]]
function LDNDPlayerInfo:hasLHAttr(index)
    local pData = self._dataPlayerEquipmet;
    if (pData ~= nil) then

        local hp = pData.tLHAddHp[index];

        if (hp > 0) then return true end

        local defend = pData.tLHAddDefend[index];

        if (defend > 0) then return true end

        local atk = pData.tLHAddAtk[index];

        if (atk > 0) then return true end

        local crit = pData.tLHAddCrit[index];

        if (crit > 0) then return true end

        local critRate = pData.tLHAddCritRate[index];

        if (critRate > 0) then return true end

    end
    return false
end

--[[
* 创建玩家TITLE
]]--

function LDNDPlayerInfo:createPlayerTitle()
    self._iCreateTitleTimes = self._iCreateTitleTimes + 1;
    if (self._iCreateTitleTimes ~= 2) then return end
    local lImgTemp = self._lpUILayer:getWidgetByName('img9minglan')
    lImgTemp:setVisible(false);
    local lLabGuildName = clscast(self._lpUILayer:getWidgetByName('infolabel2'), 'Label')
    local level = self._dataFriendInfo.bLevel
    local name = self._dataFriendInfo.sPlayerName
    local medalLevel = self._dataPlayerEquipmet.bMedalLevel
    local pTitle = DNDPlayerTitle:create(level, 0, medalLevel, name)

    if (lImgTemp ~= nil) then
        local pParent = clscast(lImgTemp, 'ImageView'):getParent()
        pTitle:setScale(1.4)
        pTitle:setPosition(lImgTemp:getPosition())
        clscast(pParent, 'Widget'):addNode(pTitle, 99)
    end

    -- 公会名称
    if lLabGuildName ~= nil then
        local strGuildName = "";
        if self._dataPlayerEquipmet.sGuildName ~= "" then
            strGuildName = self._dataPlayerEquipmet.sGuildName
        else
            strGuildName = g_lglobal:getClientText('E_NONE')
        end
        lLabGuildName:setText(strGuildName)
    end
end

-- ***********************************UI事件*******************************
--[[
* 关闭窗口回调
]]--
function LDNDPlayerInfo:onCloseBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            -- g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil)
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        end
    end
end
--[[
* 添加好友回调
]]--
function LDNDPlayerInfo:onAddBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local pDNDAccount = g_lglobal:getAccount();
            if (g_lglobal.tConfig['maxFriendCount'] <= pDNDAccount:getFriendNum()) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_FRIEND_LIMIT"));
                return;
            end

            local btn = clscast(pSender, "Button")
            local playerId = btn:getTag()
            local close = self:close()
            btn:setTouchEnabled(false)
            btn:setVisible(false)

            local pData = LNetAddFriend:new()
            local sene = CCDirector:sharedDirector():getRunningScene();
            local secenTag = sene:getTag();
            if (secenTag ~= g_lglobal.SCENEID_FRIENDFRAME) then
                pData.iAct = 2;
            end
            pData.iPlayerId = playerId
            lSend(pData, self, true);

            DNDUiHelper:showMessage(g_lglobal:getClientText("E_G_NOTIFY_FRIEND_ADDSUCCESS"));
            LDNDPlayerInfo:scheduleOnce(self, close, 0.3)
            cclog("onAddBtnTouch")

            local pSysMsg = g_lglobal:getSysMsg()
            pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
            local params = pSysMsg:getParamsTpl()
            params.iParamA = g_lglobal.tConstant.MSG_ADDFRIEND;
            params.iParamB = playerId;
            pSysMsg:publish(g_lglobal.tConstant.MSG_ADDFRIEND, params);
        end
    end
end
--[[
* 删除好友回调
]]--
function LDNDPlayerInfo:onDelBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local btn = clscast(pSender, "Button")
            local playerId = btn:getTag()
            local close = self:close()
            btn:setTouchEnabled(false)
            btn:setVisible(false)

            local pData = LNetDeleteFriend:new()
            pData.iPlayerId = playerId
            lSend(pData, self, true);


            local sene = CCDirector:sharedDirector():getRunningScene();
            local secenTag = sene:getTag();
            if (secenTag ~= g_lglobal.SCENEID_FRIENDFRAME) then
                local pDNDAccount = g_lglobal:getAccount();
                pDNDAccount:removeFriendData(playerId);
            end

            DNDUiHelper:showMessage(g_lglobal:getClientText("E_G_NOTIFY_FRIEND_DELETESUCCESS"));
            LDNDPlayerInfo:scheduleOnce(self, close, 0.3)

            local pSysMsg = g_lglobal:getSysMsg()
            pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
            local params = pSysMsg:getParamsTpl()
            params.iParamA = g_lglobal.tConstant.MSG_REMOVEFRIEND;
            params.iParamB = playerId;
            pSysMsg:publish(g_lglobal.tConstant.MSG_REMOVEFRIEND, params);
        end
    end
end

-- 装备点击回调
function LDNDPlayerInfo:onItemTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local tagId = clscast(pSender, 'CCNode'):getTag()
            if (tagId == -1) then return end
            local child = clscast(self._pEquipmentInfo, 'CCNode')
            clscast(self, 'CCNode'):addChild(child)
            -- 区分左右戒指
            if (clscast(pSender, 'ImageView'):getName() == "imgItem5") then
                self._pEquipmentInfo:rankingEquiInfo(tagId, true);
            else
                self._pEquipmentInfo:rankingEquiInfo(tagId);
            end
        end
    end
end

function LDNDPlayerInfo:close()
    return function()
        -- g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil)
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end
end

function LDNDPlayerInfo:scheduleOnce(node, callback, delay)
    local arr = CCArray:create()
    local delay = CCDelayTime:create(delay)
    local callfunc = CCCallFunc:create(callback)
    arr:addObject(delay)
    arr:addObject(callfunc)
    local sequence = CCSequence:create(arr);
    clscast(node, "CCNode"):runAction(sequence)
    return action
end
-- ***********************************网络*********************************
--[[
* 网络回调
]]--
function LDNDPlayerInfo:lOnNetRecv(buf)
    if buf.iMainType == MAIN_FRIEND then
        if buf.iSubType == FRIEND_CheckFriendInfoOk then
            -- self:removeNetEventListener(MAIN_FRIEND, FRIEND_CheckFriendInfoOk)
            local data = { }
            data.iPlayerId = buf.iPlayerId
            data.sPlayerName = buf.sPlayerName
            data.bLevel = buf.bLevel
            data.iCurrentExp = buf.iCurrentExp
            data.iNeedExp = buf.iNeedExp
            data.bVipLev = buf.bVipLev
            data.iPlayerAttack = buf.iPlayerAttack
            data.iHp = buf.iHp
            data.iDefend = buf.iDefend
            data.bHasBeenFriend = buf.bHasBeenFriend
            data.bIsOnline = buf.bIsOnline
            data.iCrit = buf.iCrit
            data.iCritRate = buf.iCritRate
            data.iFighting = buf.iFighting
            data.bRole = buf.bRole
            data.iPvpRankNum = buf.iPvpRankNum
            data.bPvpLevel = buf.bPvpLevel
            data.iRank = buf.iRank

            self._dataFriendInfo = data
            self:lrefreshPlayerInfo()
            self:createPlayerTitle()
        end
    elseif buf.iMainType == MAIN_PLAYER then
        if (buf.iSubType == PLAYER_GetPlayerBodyEquipmentOk and self._bIsCreated == false) then
            self._bIsCreated = true
            -- self:removeNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetPlayerBodyEquipmentOk)
            -- cclog("aaaaaaaaaaaaaaaaaaaaaaaaaaaa")
            local data = { }
            data.tItemId = buf.tItemId
            data.tProficiency = buf.tProficiency
            data.tHasExpired = buf.tHasExpired
            data.tSkillId = buf.tSkillId
            data.tStarLevel = buf.tStarLevel
            data.tUniqId = buf.tUniqId
            data.bSex = buf.bSex
            data.bJobType = buf.bJobType
            data.bAllowMobaiCount = buf.bAllowMobaiCount
            data.bWingLevel = buf.bWingLevel
            data.bPretendLevel = buf.bPretendLevel
            data.bMedalLevel = buf.bMedalLevel
            data.bPlayerLevel = buf.bPlayerLevel
            data.iPlayerFight = buf.iPlayerFight
            data.tHpStoneId = buf.tHpStoneId
            data.tDefendStoneId = buf.tDefendStoneId
            data.tAttackStoneId = buf.tAttackStoneId
            data.tCritStoneId = buf.tCritStoneId
            data.tCritRateStoneId = buf.tCritRateStoneId
            data.tLHAddHp = buf.tLHAddHp
            data.tLHAddDefend = buf.tLHAddDefend
            data.tLHAddAtk = buf.tLHAddAtk
            data.tLHAddCrit = buf.tLHAddCrit
            data.tLHAddCritRate = buf.tLHAddCritRate
            data.tLHExAddHp = buf.tLHExAddHp
            data.tLHExAddDefend = buf.tLHExAddDefend
            data.tLHAExAddAtk = buf.tLHAExAddAtk
            data.tLHExAddCrit = buf.tLHExAddCrit
            data.tLHExAddCritRate = buf.tLHExAddCritRate
            data.iPretendHp = buf.iPretendHp
            data.iPretendDefend = buf.iPretendDefend
            data.iPretendAttack = buf.iPretendAttack
            data.iPretendCrit = buf.iPretendCrit
            data.iPretendCritRate = buf.iPretendCritRate
            data.tPetId = buf.tPetId
            data.tPetLv = buf.tPetLv
            data.bVipLv = buf.bVipLv
            data.sGuildName = buf.sGuildName
            data.iPretendStar = buf.iPretendStar;

            data.tTeamId = buf.tTeamId;
            data.tTeamStar = buf.tTeamStar;
            data.tSkinId = buf.tSkinId;

            -- 我这里 只读 战魂等级 和 外装
            data.tTeamId = buf.tTeamId;
            data.tBattleSpiritsLv = buf.tBattleSpiritsLv;
            for k, v in pairs(buf.tTeamId) do
                -- 队长索引
                if (v ~= -1) then
                    data.captainIndex = k;
                    break;
                end
            end

            if (data.tTeamId[data.captainIndex] ~= nil) then
                if (data.tTeamId[data.captainIndex] > 0) then
                    local iHeadId = data.tTeamId[data.captainIndex];
                    if (data.tSkinId[data.captainIndex] > 0) then
                        iHeadId = data.tSkinId[data.captainIndex];
                    end
                    -- 跟新好友数据
                    g_lglobal:getAccount():updateMyFriendInfo(self._sceneParams.paramA, buf.bVipLv, buf.iPlayerFight, buf.bPlayerLevel, iHeadId);
                else
                    local iHeadId = data.tItemId[g_lglobal:getEquipPositionByType(g_lglobal.tConstant['ITEM_TYPE_HEAD'])]
                    if (iHeadId <= 0) then iHeadId = data.bJobType; end
                    g_lglobal:getAccount():updateMyFriendInfo(self._sceneParams.paramA, buf.bVipLv, buf.iPlayerFight, buf.bPlayerLevel, iHeadId);
                end
            end


            self._dataPlayerEquipmet = data
            local shofunc = self:showPlayer()
            self:scheduleOnce(self, shofunc, 0.25)

            self:createPlayerTitle()
        end
    end
end

LSceneList[g_lglobal.SCENEID_PLAYERINFONEW] = LDNDPlayerInfo;
-- endregion
