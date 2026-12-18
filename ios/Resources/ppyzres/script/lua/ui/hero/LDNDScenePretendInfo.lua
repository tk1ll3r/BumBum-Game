--region LDNDScenePretendInfo.lua
--Author : 外装信息
--Date   : 2015/4/28
LDNDScenePretendInfo = class('LDNDScenePretendInfo', function()
    return DNDScene:create(999)
end )

local m = LDNDScenePretendInfo;

m.iPertendId = 0;

m.lpUILayer = nil;
m.pHeroInfoPanel = nil;
m.pCloseBtn = nil;


function LDNDScenePretendInfo:lSetPertendId(pertendId)
    self.iPertendId = pertendId;
end

function LDNDScenePretendInfo:lInit()
    if self.pUILayer ~= nil then
        clscast(self, "CCNode"):removeFromParentAndCleanup(true);
        return;
    end

    self.tMsgUuid = {};
    local lpUILayer = TouchGroup:create();
    self.lpUILayer = lpUILayer;
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. 'UI_wai_zhuye_info.json')
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else 
        return false
    end

    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)

    self.lpUILayer = lpUILayer

    local pBtnClose = self.lpUILayer:getWidgetByName('btnClose')
    if (pBtnClose ~= nil) then
        self.pCloseBtn = pBtnClose;
--        local onCloseBtnTouch = self:lOnCloseBtnTouch();
--        clscast(pBtnClose, 'Button'):addTouchEventListener(onCloseBtnTouch)
    end

    self.pHeroInfoPanel = self.lpUILayer:getWidgetByName('imgXiangxi');

    return false
end


-- 刷新英雄的属性
function LDNDScenePretendInfo:lRefHeroArtt(pretendId)
    local tAttr = { 0, 0, 0, 0, 0 }; --英雄属性
    local tZhAttr = { 0, 0, 0, 0, 0 }; --战魂属性
    local tMyAttr = { 0, 0, 0, 0, 0 }; --本体属性
    local ratio = 1;
    local goods = g_lglobal:getOriginalGoodsById(pretendId);
    local dress = g_lglobal:getMyDressByItemId(pretendId);
    local allPertendRate = 0; --总属性转化
    local pQuery = clscast(g_lglobal:getQuery(), 'DNDQuery');

    if (goods ~= nil) and (dress ~= nil) then
        --获取英雄属性
        local heroInfo = pQuery:heroBaseProperties(goods.id);
        if (heroInfo ~= nil) then
            tAttr[1] = heroInfo.hp;
            tAttr[2] = heroInfo.defend;
            tAttr[3] = heroInfo.attack;
            tAttr[4] = heroInfo.crit;
            tAttr[5] = heroInfo.crit_rate;
        end

        --战魂属性
        local zhLevel = g_lglobal:getDressZhLevel(goods.id);
        if zhLevel < 0 then
            zhLevel = 0;
        end
        local zhInfo = g_lglobal:getZhInfoByPretnedIdAndLevel(goods.id, zhLevel);
        if zhInfo ~= nil then
            --获取战魂id
            local zhGoodsInfo = g_lglobal:getOriginalGoodsById(zhInfo.iZhId);
            if zhGoodsInfo ~= nil then
                local curAttrInfo = g_lglobal:getEquipmentAttrInfo2(zhLevel, zhGoodsInfo.type, zhGoodsInfo.quality);
                if curAttrInfo ~= nil then
                    tZhAttr[1] = curAttrInfo.hp;
                    tZhAttr[2] = curAttrInfo.defend;
                    tZhAttr[3] = curAttrInfo.attack;
                    tZhAttr[4] = curAttrInfo.crit;
                    tZhAttr[5] = curAttrInfo.crit_rate;
                end
            end
        end
    end

    --本体属性
    if goods ~= nil then
        local heroData = pQuery:getPlayerConvAttrByPretendId(goods.id);
        if heroData ~= nil then
            tMyAttr[1] = heroData.hp;
            tMyAttr[2] = heroData.defend;
            tMyAttr[3] = heroData.attack;
            tMyAttr[4] = heroData.crit;
            tMyAttr[5] = heroData.crit_rate;
        end
    end

    for k, v in pairs(tAttr) do
        local str = 'txtFightAttr' .. k;
        local attrLab = _.getLabelByName(self.pHeroInfoPanel, str);
        if (attrLab ~= nil) then
--            local font = attrLab:getChildByName('fntShengming');
--            font = clscast(font, 'LabelBMFont');
--            local add = attrLab:getChildByName('imgJia');
--            add = clscast(add, 'ImageView');
            local num = clscast(attrLab:getChildByName('txtPretnedAttr'), 'Label');
            local val = tAttr[k];

            if (val > 0) then
                num:setText('+' .. val);
            else
                num:setText('+0');
            end

            --战魂加成
            local zhValueLab = clscast(attrLab:getChildByName('txtZhAttr'), 'Label');
            local zhVal = tZhAttr[k];
            if (zhVal > 0) then
                zhValueLab:setText('+' .. zhVal);
            else
                zhValueLab:setText('+0');
            end

            --本体加成
            local myValueLab = clscast(attrLab:getChildByName('txtHeroAttr'), 'Label');
            local myVal = tMyAttr[k];
            if (myVal > 0) then
                myValueLab:setText(myVal);
            else
                myValueLab:setText('0');
            end

        end
    end

    --读取资质
    if goods ~= nil then

        --详细面板资质
        local infoQualImg = _.getImageViewByName(self.pHeroInfoPanel, 'imgZiZhiRank');
        if dress ~= nil then
            local iconName = g_lglobal:lGetQualificationByLevel(dress.iQuailty);
            infoQualImg:loadTexture(iconName, UI_TEX_TYPE_PLIST);
            infoQualImg:setVisible(true);
            --获取资质系数
            local zizhiInfo = pQuery:getMyHeroZiZhiById(goods.id);

            --资质属性
            local tQualLab = {};
            local allQualVal = 0; --总资质
            for i=0, 5 do
                tQualLab[i] = _.getLabelByName(self.pHeroInfoPanel, 'txtZiZhiVal' .. i);
            end

            local addHp =  zizhiInfo.hp;
            local addAttack =  zizhiInfo.attack;
            local addDefend =  zizhiInfo.defend;
            local addCrit =  zizhiInfo.crit;
            local addCritRate =  zizhiInfo.crit_rate;

            allQualVal = allQualVal + addHp;
            allQualVal = allQualVal + addAttack;
            allQualVal = allQualVal + addDefend;
            allQualVal = allQualVal + addCrit;
            allQualVal = allQualVal + addCritRate;

            tQualLab[0]:setText('(' .. allQualVal .. ')');
            tQualLab[1]:setText(addHp);
            tQualLab[2]:setText(addAttack);
            tQualLab[3]:setText(addDefend);
            tQualLab[4]:setText(addCrit);
            tQualLab[5]:setText(addCritRate);

        else
            infoQualImg:setVisible(false);
        end

    end

    if (goods ~= nil) and (dress ~= nil) then
        --星级转化率
        local pAttr = g_lglobal:getUpdateStarData(dress.star,goods.quality,goods.type);
        --转化率
        local starRate = 0;
        if pAttr ~= nil then
            starRate = pAttr.hp / 100;
        end

        allPertendRate = allPertendRate + starRate;

        --详细面板星级转化lab
        local infoStarRateLab = _.getLabelByName(self.pHeroInfoPanel, 'Label_ZHVal1');
        infoStarRateLab:setText(starRate .. '%');

        --转化描述文本
        local infoStarsTipLab = _.getLabelByName(self.pHeroInfoPanel, 'Label_ZHStars');
        local pretendStarTipStr = string.format(g_lglobal:getClientText("E_PRETEND_STAR_RATE"), dress.star);
        infoStarsTipLab:setText(pretendStarTipStr);


        --战魂属性转化比例
        local infoZhRateLab = _.getLabelByName(self.pHeroInfoPanel, 'txtZHRateValue');
        local zhLevel = g_lglobal:getDressZhLevel(goods.id);
        if zhLevel < 0 then
            zhLevel = 0;
        end
        local zhInfo = g_lglobal:getZhInfoByPretnedIdAndLevel(goods.id, zhLevel);
        if zhInfo ~= nil then
            infoZhRateLab:setText((zhInfo.iAttrRate / 100) .. '%');

            allPertendRate = allPertendRate + (zhInfo.iAttrRate / 100);
        end
        --转化描述文本
        local infoZhTipLab = _.getLabelByName(self.pHeroInfoPanel, 'txtZHJieDuan');
        local pretendZhTipStr = string.format(g_lglobal:getClientText("E_PRETEND_ADAMWAR_RATE"), zhLevel - 1); --显示等级减一
        infoZhTipLab:setText(pretendZhTipStr);

        --总属性转化
        local allPertendRateLab = _.getLabelByName(self.pHeroInfoPanel, 'Label_ZHVal0');
        allPertendRateLab:setText(allPertendRate .. '%');

    end

end

--关闭按钮点击
function LDNDScenePretendInfo:lOnCloseBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if( self.animation ) then
                self.animation:hide()
            end
            self:lScheduleOnce(self, self:close(), 0.1)
        end
    end
end

function LDNDScenePretendInfo:lScheduleOnce(node, callback, delay)
    local arr = CCArray:create()
    local delay = CCDelayTime:create(delay)
    local callfunc = CCCallFunc:create(callback)
    arr:addObject(delay)
    arr:addObject(callfunc)
    local sequence = CCSequence:create(arr)
    clscast(node, "CCNode"):runAction(sequence)
    return action
end

--删除自己
function LDNDScenePretendInfo:close()
    return function( )
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end

function LDNDScenePretendInfo:lOnExit()
    if( self.animation ~= nil ) then
        self.animation:autorelease()
    end
end

function LDNDScenePretendInfo:lOnEnter()

    self:lInit();

    _.bindEvent(self.pCloseBtn, self:lOnCloseBtnTouch() );

    --打开动画
    local pImg9 = self.lpUILayer:getWidgetByName('atrrPanel')
    local ainmation = DNDAnimation:create(clscast(pImg9, 'CCNode'))
    ainmation:easebackout()
    self.animation = ainmation
    self.animation:retain()

    self:lRefHeroArtt(self.iPertendId);

end

function LDNDScenePretendInfo:lOnNetRecv(buf)

end

----------------------------UI回调--------------------------------


--LSceneList[g_lglobal.SCENEID_PER] = LDNDScenePretendInfo
--endregion
