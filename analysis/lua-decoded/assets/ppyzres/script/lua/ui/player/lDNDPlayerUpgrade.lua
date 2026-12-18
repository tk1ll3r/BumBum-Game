-- region lDNDPlayerUpgrade.lua
-- Author : wm
-- Date   : 2015/4/29
-- 玩家升级
lDNDPlayerUpgrade = class('lDNDPlayerUpgrade', function()
    return DNDScene:create(g_lglobal.SCENEID_PLAYERUPGRADE)
end )

local m = lDNDPlayerUpgrade;
m.pLayout = nil;
m.m_heroAni = nil;
m.bIsClose = false;

function lDNDPlayerUpgrade:lInit()
    local pLNode = clscast(self, "CCNode")
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
    self.bIsClose = false;
    return false
end

function lDNDPlayerUpgrade:lOnExit()
    g_lglobal:setTouchLayerIsTouch(true);
end

function lDNDPlayerUpgrade:lOnEnter()

    g_lglobal:checkPlayerFightNude();

    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. 'UI_tishilan_shengji.json')
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        self.pLayout = lpLayer
        lpUILayer:addWidget(lpLayer)
    else
        return false
    end

    lpUILayer:setTouchPriority(-102);

    local pPanelTpl = lpUILayer:getWidgetByName('panelJuese')
    local loadingTxt = _.getLabelByName(pPanelTpl, 'Label_63');
    loadingTxt:setText(g_lglobal:getClientText("E_SYSTEM_LOADING"));

    local pImgWrap = lpUILayer:getWidgetByName('imgTishi')
    local pNlabClv = lpUILayer:getWidgetByName('nlbCurLevel')
    local pNlabNlv = lpUILayer:getWidgetByName('nlbNextLevel')
    local pLabHpA = lpUILayer:getWidgetByName('txtCurSheMing')
    local pLabHpB = lpUILayer:getWidgetByName('txtNextShengMing')
    local pLabAtkA = lpUILayer:getWidgetByName('txtCurGongJi')
    local pLabAtkB = lpUILayer:getWidgetByName('txtNextGongJi')
    local pLabdefA = lpUILayer:getWidgetByName('txtCurFangYu')
    local pLabdefB = lpUILayer:getWidgetByName('txtNextFangYu')
    local pImgEffB = lpUILayer:getWidgetByName('imgUishengjiB')
    local pImgEffC = lpUILayer:getWidgetByName('imgUishengjiC')
    local pBtnOk = lpUILayer:getWidgetByName('btnClose')
    local pImgIcon = lpUILayer:getWidgetByName('imgKaiqiicon')
    local pLabFnName = lpUILayer:getWidgetByName('LabFnName')    

    local pDNDAccount = g_lglobal:getAccount()
    local pSelfInfo = pDNDAccount:getPlayer()
    local curLv = pSelfInfo:getPlayerCurLevel()
    local jobType = pSelfInfo:getJobType()
    local curLvInfo = g_lglobal:getPlayerLevelInfo(curLv - 1, jobType)
    local nextLvInfo = g_lglobal:getPlayerLevelInfo(curLv, jobType)
    local pImgEffA = lpUILayer:getWidgetByName('imgUishengjiA')
    local pImgHero = lpUILayer:getWidgetByName('imgjuese01')
    -- 等级
    if (pNlabClv ~= nil) then
        clscast(pNlabClv, 'LabelAtlas'):setStringValue(curLv - 1)
    end
    if (pNlabNlv ~= nil) then
        clscast(pNlabNlv, 'LabelAtlas'):setStringValue(curLv)
    end

    -- 当前等级数据
    if (pLabHpA ~= nil and curLvInfo ~= nil) then
        clscast(pLabHpA, 'Label'):setText(curLvInfo.hp)
    end
    if (pLabAtkA ~= nil and curLvInfo ~= nil) then
        clscast(pLabAtkA, 'Label'):setText(curLvInfo.attack)
    end
    if (pLabdefA ~= nil and curLvInfo ~= nil) then
        clscast(pLabdefA, 'Label'):setText(curLvInfo.defend)
    end

    -- 下一等级数据
    if (pLabHpB ~= nil and nextLvInfo ~= nil) then
        clscast(pLabHpB, 'Label'):setText(nextLvInfo.hp)
    end
    if (pLabAtkB ~= nil and nextLvInfo ~= nil) then
        clscast(pLabAtkB, 'Label'):setText(nextLvInfo.attack)
    end

    if (pLabdefB ~= nil and nextLvInfo ~= nil) then
        clscast(pLabdefB, 'Label'):setText(nextLvInfo.defend)
    end

    if (pImgHero ~= nil) then
        pImgHero = clscast(pImgHero, 'CCNode')
        pImgHero:setOpacity(0)
    end

    -- 特效
    if (pImgEffB ~= nil) then
        pImgEffB = clscast(pImgEffB, 'ImageView')
        pImgEffB:setOpacity(0)
        local effectLevelB = DNDSprite:create()
        DNDUiHelper:createCCBEffect("UI_Shengji_B.ccbi", effectLevelB)
        pImgEffB:addNode(effectLevelB, 5)
    end
    if (pImgEffC ~= nil) then
        pImgEffC = clscast(pImgEffC, 'ImageView')
        local effectLevelC = DNDSprite:create()
        DNDUiHelper:createCCBEffect("UI_Shengji_C.ccbi", effectLevelC)
        effectLevelC:playRepeat()
        pImgEffC:setOpacity(0)
        pImgEffC:addNode(effectLevelC)
    end
    if (pImgEffA ~= nil) then
        pImgEffA = clscast(pImgEffA, 'ImageView')
        pImgEffA:setVisible(false)
    end

    if (pBtnOk ~= nil) then
        local onOkBtnTouch = self:onOkBtnTouch();
        clscast(pBtnOk, 'Button'):addTouchEventListener(onOkBtnTouch)
    end



    -- 开启预告
    if (g_lglobal.tViewPLA[curLv] ~= nil and g_lglobal.tViewPLA[curLv]['level_icon'] ~= '-1' and g_lglobal.tViewPLA[curLv]['level_content'] ~= '-1') then
        local str = g_lglobal.tViewPLA[curLv]['level_content']
        if (str ~= nil) then
            local temp = string.split(str, ',')
            if (table.length(temp) == 2) then
                -- 开启与即将开启
                local widgetName = ''
                if (temp[1] == '1') then
                    widgetName = 'PanelTipB'
                elseif (temp[1] == '0') then
                    widgetName = 'PanelTipA'
                end
                local pPanelTips = nil
                if (widgetName ~= '') then
                    pPanelTips = lpUILayer:getWidgetByName(widgetName)
                end

                if (pPanelTips ~= nil) then
                    pPanelTips:setVisible(true);
                end

                local sImageName = g_lglobal.tViewPLA[curLv]['level_icon'] .. '.png';

                -- 显示图标
                local strname = 'panelSjyouce';
                local pPanelIcon = lpUILayer:getWidgetByName(strname)
                if (pPanelIcon ~= nil) then

                    local pImage = pPanelIcon:getChildByName('imgYouce');
                    clscast(pImage, 'ImageView'):loadTexture(sImageName, UI_TEX_TYPE_PLIST);

                    if (temp[1] == '3') then
                        if (pTxt ~= nil) then pTxt:setVisible(false); end
                        local pLabel = pPanelIcon:getChildByName('LabFnName');
                        if (pLabel ~= nil) then pLabel:setVisible(true); end
                    else
                        local label = pPanelIcon:getChildByName('Label_2_0');
                        if (label ~= nil) and(label ~= nil) then
                            local str = temp[2];
                            str = string.gsub(str, '#', '');
                            local t = string.split(str, ';');
                            if (t[1] ~= nil) then
                                clscast(label, 'Label'):setText(t[1]);
                            end
                        end
                        pPanelIcon:setVisible(true)
                    end
                end

            end
        end
    end

    local buildHero = self:buildHero()
    local timer = 0.1;
    if (CCDirector:sharedDirector():isLowDev()) then
        timer = 1;
    end
    self:scheduleOnce(self, buildHero, timer)

    self._pImgWrap = pImgWrap
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(lpUILayer)
    self.lpUILayer = lpUILayer

    if (self._pImgWrap ~= nil) then
        local ainmation = DNDAnimation:create(clscast(self._pImgWrap, 'CCNode'))
        ainmation:easebackout()
    end

    -- 分享
    self:lFbShare(curLv, jobType)
    g_lglobal:setTouchLayerIsTouch(false);
end

function lDNDPlayerUpgrade:onOkBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self:close()
        end
    end
end

function lDNDPlayerUpgrade:close()
    if self.bIsClose == true then
        return;
    end
    self.bIsClose = true;
    clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    local pSysMsg = g_lglobal:getSysMsg()
    pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
    pSysMsg:publish(g_lglobal.tConstant.MSG_PLAYERUPGRADECLOSE)
end

function lDNDPlayerUpgrade:buildHero()
    return function()
        -- 创建角色
        local pImgHero = self.lpUILayer:getWidgetByName('imgjuese01')
        local pPanelTpl = self.lpUILayer:getWidgetByName('panelJuese')

        local pImgEffA = self.lpUILayer:getWidgetByName('imgUishengjiA')
        if (pImgHero ~= nil) then
            local pDNDAccount = g_lglobal:getAccount()
            local pSelfInfo = pDNDAccount:getPlayer()
            local info = pDNDAccount:getBuildHeroInfo()
            info.accessories:clear()
            info.accessories:push_back(pSelfInfo:getSuitHead())
            info.accessories:push_back(pSelfInfo:getSuitFace())
            info.accessories:push_back(pSelfInfo:getSuitBody())
            info.accessories:push_back(pSelfInfo:getSuitWeapon())
            info.accessories:push_back(pSelfInfo:getSuitWing())
            info.accessories:push_back(pSelfInfo:getSuitPretend())
            info.isWearPretend = pSelfInfo:getSuitPretend() > 0
            info.name = pSelfInfo:getPlayerName()
            info.mode = 1
            info.sex = pSelfInfo:getPlayerSex()
            info.role = pSelfInfo:getJobType()
            info.level = pSelfInfo:getPlayerCurLevel()
            info.pretendId = pSelfInfo:getSuitPretend();
            info.zhLevel = pSelfInfo:getBattleSpiritsLv();
            info.skinId = pSelfInfo:getSkinId();

            self.m_heroAni = clscast(DNDHero:BuildHero(info), 'DNDHero')
            clscast(self.m_heroAni, 'CCNode'):setScale(1.7)
            self.m_heroAni:setAnimation(DNDHero.DEF_POSE)

            local updateAction = function()
                self.m_heroAni:setAnimation(self.m_heroAni.DEF_STANDING);
                clscast(self.m_heroAni, 'DNDSprite'):playRepeat();
            end

            clscast(self.m_heroAni, 'DNDSprite'):registerEndHandler(updateAction);

            pImgHero:addNode(clscast(self.m_heroAni, 'CCNode'))

            if (pPanelTpl ~= nil) then
                clscast(pPanelTpl, 'Widget'):setVisible(false)
            end
            if (pImgEffA ~= nil) then
                pImgEffA = clscast(pImgEffA, 'ImageView')
                pImgEffA:setVisible(true)
                local effectLevelA = DNDSprite:create()
                DNDUiHelper:createCCBEffect("UI_Shengji_A.ccbi", effectLevelA)
                pImgEffA:setOpacity(0)
                pImgEffA:addNode(effectLevelA)
            end

        end
    end
end

function lDNDPlayerUpgrade:scheduleOnce(node, callback, delay)
    -- 等级达到强制下载上限
    local iLimit = nil ~= g_lglobal.tSDKConfig.SDK_SHOW_DOWNLOAD and g_lglobal.tSDKConfig.SDK_SHOW_DOWNLOAD or 0
    if iLimit > 0 and g_lglobal:getAccount():getPlayer():getPlayerCurLevel() >= iLimit then
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_DOWNLOAD_UPDATEFORCE)
    end

    local arr = CCArray:create()
    local delay = CCDelayTime:create(delay)
    local callfunc = CCCallFunc:create(callback)
    arr:addObject(delay)
    arr:addObject(callfunc)
    local sequence = CCSequence:create(arr);
    clscast(node, "CCNode"):runAction(sequence)
    return action
end

function lDNDPlayerUpgrade:lFbShare(iLevel, jobType)
    -- 分享按钮
    local pImgFbshare = _.getImageViewByName(self.pLayout, 'imgFbshare')
    pImgFbshare:setVisible(false)

    if iLevel % 5 == 0 then
        --触发升级分享事件 类型1: 调用即分享
        local iMainType = g_lglobal.tConstant.FB_MAINTYPE_DJ
        local iSubType = jobType * 100 + math.ceil(iLevel / 5)
        local targetVal = g_lglobal.tConstant.FB_VAL_ALWAYSHARE
        local shareType = g_lglobal.tConstant.FB_SHARE_TYPE_1
        g_lglobal:lCheckShowSdkShare(iMainType, iSubType, targetVal, shareType, pImgFbshare)
    end
end

LSceneList[g_lglobal.SCENEID_PLAYERUPGRADE] = lDNDPlayerUpgrade


-- endregion
