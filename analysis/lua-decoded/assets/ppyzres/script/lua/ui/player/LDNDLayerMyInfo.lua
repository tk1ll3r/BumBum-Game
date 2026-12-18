-- 玩家信息（新版）
-- 2015.4.1 wm
LDNDLayerMyInfo = class('LDNDLayerMyInfo', function()
    return DNDScene:create(999);
end )

m = LDNDLayerMyInfo;
m.isLoad = false;
m._pLabCupLevel = nil;
m._pLabCupIcon = nil;
m._pLabCupName = nil;
m.lpUILayer = nil;
m._bIsCreated = false;
m.pParent = nil;
m.pBtnChangeTeam = nil;
m.tMsgUuid = { };
m.isFirstShow = true;

-- 初始化函数
function LDNDLayerMyInfo:lInit()
    return false
end

function LDNDLayerMyInfo:lOnExit()
    if (self._pEquipmentInfo ~= nil) then
        clscast(self._pEquipmentInfo, "CCObject"):autorelease()
        self._pEquipmentInfo = nil;
    end
    self:removeNetEventListener(MAIN_FRIEND, FRIEND_CheckFriendInfoOk)
    self:removeNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetPlayerBodyEquipmentOk)
    self:removeNetEventListener(MAIN_PLAYER, PLAYER_TakeOnEquipmentOk)
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
end 

function LDNDLayerMyInfo:lOnEnter()
    self.lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_PlayerInfo2.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        -- lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        -- lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        self.lpUILayer:addWidget(lpLayer)
    else
        return;
    end
    local pNode = clscast(self, "CCNode");
    pNode:addChild(self.lpUILayer);
    -- 关闭按钮回调
    local onItemTouch = self:onItemTouch()
    -- 竞技场段位
    -- self._pLabCupLevel = clscast(self.lpUILayer:getWidgetByName('imgCurPVPcup_level'), 'ImageView')
    -- 竞技场段位等级图标
    self._pLabCupIcon = clscast(self.lpUILayer:getWidgetByName('imgCurPVPcup_icon'), 'ImageView')
    -- 竞技场段位图标
    self._pLabCupName = clscast(self.lpUILayer:getWidgetByName('fntCurCupName'), 'LabelBMFont')
    -- 竞技场段位名称
    -- self._pLabCupLevel:setVisible(false)
    self._pLabCupIcon:setVisible(false)
    self._pLabCupName:setVisible(false)
    -- 翅膀
    self._pImgWing = self.lpUILayer:getWidgetByName("img7Chibang")
    self._pImgWing:setTouchEnabled(true)
    self._pImgWing:addTouchEventListener(onItemTouch)
    self._pImgWing:setTag(-1)
    -- 勋章
    self._pImgMedal = self.lpUILayer:getWidgetByName("imgXunzhang")
    self._pImgMedal:setTouchEnabled(true)
    self._pImgMedal:addTouchEventListener(onItemTouch)
    self._pImgMedal:setTag(-1)
    -- 6个装备
    self._arrItems = { }
    for i = 1, 6 do
        self._arrItems[i] = self.lpUILayer:getWidgetByName("imgEquipItem" ..(i - 1))
        local item = clscast(self._arrItems[i], 'ImageView')
        item:setTag(-1)
        item:setTouchEnabled(true)
        item:addTouchEventListener(onItemTouch)
    end
    -- 初始化显示装备信息的层
    self._pEquipmentInfo = DNDEquipmentInfo:create()
    clscast(self._pEquipmentInfo, "CCObject"):retain()
    self._pEquipmentInfo:setMode(2)
    self._pEquipmentInfo:setIsMy(true)
    self._pEquipmentInfo:listenerBodyEquipment()
    self._pEquipmentInfo:setPlyaerId(g_lglobal:getAccount():getPlayer():getPlayerId());
    self._bIsCreated = false
    -- 调整队伍按钮
    self.pBtnChangeTeam = clscast(self.lpUILayer:getWidgetByName("btnAdjustHero"), "Button");
    if (self.pBtnChangeTeam ~= nil) then
        self.pBtnChangeTeam:setTouchEnabled(true);
        self.pBtnChangeTeam:addTouchEventListener(self:lOnBtnChangeTeamClick());
    end
    -- 监听调整队伍消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_UPDATA_TEAMS, self:lRefreshEquipmentInfo()));
    -- 监听协议
    self:AddNetEventListener(MAIN_FRIEND, FRIEND_CheckFriendInfoOk)
    self:AddNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetPlayerBodyEquipmentOk)
    self:AddNetEventListener(MAIN_PLAYER, PLAYER_TakeOnEquipmentOk)
    -- **clscast(self, 'CCNode'):addChild(self.lpUILayer)
    -- 发送协议
    self._lpUILayer = self.lpUILayer
    local pData = LNetCheckFriendInfo.new()
    pData.iPlayerId = g_lglobal:getAccount():getPlayer():getPlayerId();
    lSend(pData, self, true);

    -- 变NB
    local onBtn = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_MYGOTOSTRENGTHEN, nil)
        end
    end
    local pChangeNb = self.lpUILayer:getWidgetByName('btnBianqiang');
    pChangeNb:addTouchEventListener(onBtn);
    return false;
end

--[[
* 显示玩家的相关属性
]]--

function LDNDLayerMyInfo:lRefreshPlayerInfo()
    local lpUILayer = self._lpUILayer
    local lBarExp = lpUILayer:getWidgetByName('barSjjingyan')
    -- 经验条
    local lLabExp = lpUILayer:getWidgetByName('txtExp')
    -- 经验值
    local lLabJob = lpUILayer:getWidgetByName('txtZhiYeVal')
    -- 职业
    local lLabHp = lpUILayer:getWidgetByName('txtMyShenMingVal')
    -- 生命
    local lLabDef = lpUILayer:getWidgetByName('txtMyFangYuVal')
    -- 防御
    local lLabAtk = lpUILayer:getWidgetByName('txtMyGongJiVal')
    -- 攻击
    local lLabCrit = lpUILayer:getWidgetByName('txtMyBaoJiVal')
    -- 暴击
    local lLabCritRate = lpUILayer:getWidgetByName('txtMyXingYunVal')
    -- 幸运
    local lLabPower = lpUILayer:getWidgetByName('txtMyTiLiVal')
    -- 能量
    local lLabRankA = lpUILayer:getWidgetByName('txtPMZhanLiVal')
    -- 战力排名
    local lLabRankB = lpUILayer:getWidgetByName('txtPMJingJiVal')
    -- 竞技场排名
    local lImgVip = lpUILayer:getWidgetByName('imgFontvip')
    -- VIP等级
    local lImgJob = lpUILayer:getWidgetByName('imgZLdi')
    -- 角色Logo
    local lLabRoleFight = lpUILayer:getWidgetByName('nlbInfoZhanDouVal')
    -- 主角战力
    local lLabTeamFight = lpUILayer:getWidgetByName('nlbInfoPingfenVal')
    -- 队伍战力
    -- **local lLabRankNone = lpUILayer:getWidgetByName('txtDuanweiNone')



    local data = self._dataFriendInfo
    -- 经验值
    if (lLabExp ~= nil) then
        clscast(lLabExp, 'Label'):setText(data.iCurrentExp .. "/" .. data.iNeedExp)
    end
    -- 经验进度条
    if (lBarExp ~= nil) then
        local num = data.iCurrentExp / data.iNeedExp * 100
        if (num < 3) then num = 3 end
        clscast(lBarExp, 'LoadingBar'):setPercent(num)
    end
    -- 职业
    if (lLabJob ~= nil) then
        local txt = g_lglobal:getClientText("E_PLAYER_JOB_TYPE" .. data.bRole)
        clscast(lLabJob, 'Label'):setText(txt)
    end
    -- 生命，防御，攻击，暴击，幸运，能量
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
    -- 战力排名
    if (lLabRankA ~= nil) then
        clscast(lLabRankA, 'LabelAtlas'):setStringValue(data.iPvpRankNum)
    end
    -- 竞技场排名（段位排名）
    if (lLabRankB ~= nil) then
        clscast(lLabRankB, 'LabelAtlas'):setStringValue(data.iRank)
    end
    -- 竞技场段位等级、图标
    local pvpInfo = g_lglobal.lGetKingPhasesData(data.bPvpLevel)
    if pvpInfo ~= nil then
        -- self._pLabCupLevel:setVisible(true)
        self._pLabCupIcon:setVisible(true)
        self._pLabCupName:setVisible(true)

        -- self._pLabCupLevel:loadTexture(file, UI_TEX_TYPE_PLIST)
        self._pLabCupIcon:setOpacity(0)
        effect = DNDUiHelper:createCCBEffect(pvpInfo.icon);
        clscast(effect, 'CCNode'):setScale(0.23);
        self._pLabCupIcon:removeAllNodes();
        self._pLabCupIcon:addNode(clscast(effect, 'CCNode'));

        self._pLabCupName:setText(pvpInfo.name)
        if lLabRankNone ~= nil then lLabRankNone:setVisible(false) end
    else
        if lLabRankNone ~= nil then lLabRankNone:setVisible(true) end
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
    -- 角色logo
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
        -- **clscast(lImgJob, "ImageView"):loadTexture(str, UI_TEX_TYPE_PLIST)

    end
    -- 主角战力
    if (lLabRoleFight ~= nil) then
        local fighting = g_lglobal:getAccount():getPlayer():getPlayerFighting();
        clscast(lLabRoleFight, "LabelAtlas"):setStringValue(fighting);
    end
    -- 队伍战力
    self._pLabTeamFight = lLabTeamFight
    if (lLabTeamFight ~= nil) then
        clscast(lLabTeamFight, "LabelAtlas"):setStringValue(data.iFighting)
    end

    -- 同步战斗力
    g_lglobal:getAccount():getPlayer():setFighting(data.iFighting);
end

--[[
* 显示玩家装备
]]--
function LDNDLayerMyInfo:lShowEquipment()
    return function()
        self.isLoad = true;
        local pData = self._dataPlayerEquipmet
        -- 如果第一次已经加载了装备、翅膀、勋章，在调整队伍后收到的协议就不需要再重新显示了
        if (self.isFirstShow == true) then
            self.isFirstShow = false;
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
                    local pATxt = clscast(item:getChildByName('alabStar'), 'LabelAtlas')
                    local pGoods = DNDGoods:create(pData.tItemId[i], false);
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
        end

        -- 勋章
        position = g_lglobal:getEquipPositionByType(g_lglobal.tConstant['ITEM_TYPE_MEDAL'])
        itemId = pData.tItemId[position]
        if (self._pImgMedal ~= nil) then
            local pImg = clscast(self._pImgMedal, "ImageView")
            pImg:removeAllNodes();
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
            pImg:removeAllNodes();
            pImg:setTag(-1)
            if (itemId > 0) then
                pImg:setTag(itemId)
                local pGoods = DNDGoods:create(itemId, false)
                pImg:addNode(clscast(pGoods, 'CCNode'));
            end
        end

        -- 战队英雄
        local pTeamIcon = { };
        for i = 1, 3 do
            pTeamIcon[i] = clscast(self.lpUILayer:getWidgetByName(string.format("imgHero%d", i)), 'ImageView');
            local pZhujue = clscast(UIHelper:seekWidgetByName(pTeamIcon[i], "imgZhujue"), "ImageView");
            pZhujue:setVisible(false);
            pTeamIcon[i]:setTag(-1);
            pTeamIcon[i]:removeNodeByTag(9999);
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
                pHeroIcon:setTag(9999);
                local pZhujue = clscast(UIHelper:seekWidgetByName(pTeamIcon[curSlotIndex], "imgZhujue"), "ImageView");
                if (pZhujue ~= nil) then
                    pZhujue:setVisible(true);
                end
                pTeamIcon[curSlotIndex]:addNode(pHeroIcon);
                pTeamIcon[curSlotIndex]:setTouchEnabled(false);
                curSlotIndex = curSlotIndex + 1;
            elseif (pretendId > 0) then

                local pGoodsInfo = g_lglobal:getOriginalGoodsById(pretendId);
                if (pGoodsInfo ~= nil) then
                    local pGoodIcon = clscast(DNDGoods:createPretendGoods(pretendId, pData.tTeamStar[i], false), "CCNode");
                    if (pGoodIcon ~= nil) then
                        pGoodIcon:setTag(9999);
                        pTeamIcon[curSlotIndex]:addNode(pGoodIcon);
                        pTeamIcon[curSlotIndex]:setTag(pretendId);
                    end
                end
                curSlotIndex = curSlotIndex + 1;
            elseif (pretendId == -1) then
                curSlotIndex = curSlotIndex + 1;
            end
        end
        -- 战队宠物
        local pPetIcon = { };
        for i = 1, 3 do
            pPetIcon[i] = clscast(self.lpUILayer:getWidgetByName(string.format("img6Chongwu%d", i)), 'ImageView');
            pPetIcon[i]:setTouchEnabled(true);
            pPetIcon[i]:setTag(-1);
            pPetIcon[i]:removeNodeByTag(9999);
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
                    local node = clscast(DNDGoods:createPetGoods(itemId, pData.tPetLv[i], false), "CCNode");
                    if (node ~= nil) then
                        node:setTag(9999);
                        pPetIcon[i]:addNode(node);
                    end
                end
            end
        end
        -- 公会名称
        local lLabGuild = clscast(self.lpUILayer:getWidgetByName('txtGonghuiVal'), "Label");
        if lLabGuild ~= nil then
            local strGuildName = "";
            if pData.sGuildName ~= "" then
                strGuildName = pData.sGuildName
            else
                strGuildName = g_lglobal:getClientText('E_NONE')
            end
            lLabGuild:setText(strGuildName)
        end
    end
end
-- 调整完队伍后，需要重新向服务器申请数据刷新装备信息
function LDNDLayerMyInfo:lRefreshEquipmentInfo()
    return function()
        local delayFun = function()
            self._pEquipmentInfo:listenerBodyEquipment();
            local pData = LNetGetBodyEquipment.new()
            pData.iPlayerId = g_lglobal:getAccount():getPlayer():getPlayerId();
            lSend(pData, self, true);
            self._bIsCreated = false;
        end
        self:scheduleOnce(self, delayFun, 0.5)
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

function LDNDLayerMyInfo:hasFullLHAttr(index)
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
function LDNDLayerMyInfo:hasLHAttr(index)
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

-- ***********************************UI事件*******************************
-- 装备点击回调
function LDNDLayerMyInfo:onItemTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local tagId = clscast(pSender, 'CCNode'):getTag()
            if (tagId == -1) then return end
            local child = clscast(self._pEquipmentInfo, 'CCNode')
            if (self.pParent ~= nil) then
                clscast(self.pParent, 'CCNode'):addChild(child)
            end
            -- 区分左右戒指
            if (clscast(pSender, 'ImageView'):getName() == "imgEquipItem5") then
                self._pEquipmentInfo:rankingEquiInfo(tagId, true);
            else
                self._pEquipmentInfo:rankingEquiInfo(tagId);
            end
        end
    end
end

function LDNDLayerMyInfo:scheduleOnce(node, callback, delay)
    local arr = CCArray:create()
    local delay = CCDelayTime:create(delay)
    local callfunc = CCCallFunc:create(callback)
    arr:addObject(delay)
    arr:addObject(callfunc)
    local sequence = CCSequence:create(arr);
    clscast(node, "CCNode"):runAction(sequence)
    return action
end
-- 调整队伍点击回调
function LDNDLayerMyInfo:lOnBtnChangeTeamClick()
    return function(pSender, eventType)
        if (eventType ~= TOUCH_EVENT_ENDED) then return; end
        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setTaskId(1);
        pGotoParams:setParamC(1);
        g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, pGotoParams);
    end
end
-- ***********************************网络*********************************
--[[
* 网络回调
]]--
function LDNDLayerMyInfo:lOnNetRecv(buf)
    if buf.iMainType == MAIN_FRIEND then
        if buf.iSubType == FRIEND_CheckFriendInfoOk then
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
            self:lRefreshPlayerInfo()
        end
    elseif buf.iMainType == MAIN_PLAYER and buf.iSubType == PLAYER_TakeOnEquipmentOk then
        -- 战队战力
        if (self._pLabTeamFight ~= nil) then
            clscast(self._pLabTeamFight, "LabelAtlas"):setStringValue(buf.iFighting);
        end

    elseif buf.iMainType == MAIN_PLAYER then
        if (buf.iSubType == PLAYER_GetPlayerBodyEquipmentOk and self._bIsCreated == false) then
            self._bIsCreated = true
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
            data.tBattleSpiritsLv = buf.tBattleSpiritsLv;
            for k, v in pairs(buf.tTeamId) do
                -- 队长索引
                if (v ~= -1) then
                    data.captainIndex = k;
                    break;
                end
            end
            -- 延迟显示装备
            self._dataPlayerEquipmet = data
            local shofunc = self:lShowEquipment()
            self:scheduleOnce(self, shofunc, 0.25);
        end
    end
end


function LDNDLayerMyInfo:lRefModeAndWing()

    if self.isLoad == false then return; end

    local isHave = false;
    -- 勋章
    local pImgM = clscast(self._pImgMedal, "ImageView")
    if (g_lglobal:getAccount():getPlayer():getSuitMedalId() > 0) and pImgM:getTag() ~= g_lglobal:getAccount():getPlayer():getSuitMedalId() then
        isHave = true;
    end

    if (g_lglobal:getAccount():getPlayer():getSuitMedalId() <= 0) and pImgM:getTag() ~= g_lglobal:getAccount():getPlayer():getSuitMedalId() and pImgM:getTag() ~= -1 then
        isHave = true;
    end

    -- 翅膀
    local pImgW = clscast(self._pImgWing, "ImageView")

    if (g_lglobal:getAccount():getPlayer():getSuitWing() > 0) and pImgW:getTag() ~= g_lglobal:getAccount():getPlayer():getSuitWing() then
        isHave = true;
    end

    if (g_lglobal:getAccount():getPlayer():getSuitWing() <= 0) and pImgW:getTag() ~= g_lglobal:getAccount():getPlayer():getSuitWing() and pImgW:getTag() ~= -1 then
        isHave = true;
    end

    if isHave == true then
        local pData = LNetGetBodyEquipment.new()
        pData.iPlayerId = g_lglobal:getAccount():getPlayer():getPlayerId();
        self._bIsCreated = false;
        lSend(pData, self, true);
    end
end
-- endregion
