LDNDLayerDressSkin = class("LDNDLayerDressSkin", function()
    return DNDScene:create(999);
end );

local m = LDNDLayerDressSkin;
m.pUILayer = nil;
m.iSlectHeroId = -1;
m.tSkinId ={};--该英雄对应的皮肤列表
m.tMySkin = {};--我拥有的皮肤列表
m.pTempSkin = nil; --皮肤item模板
m.pTempSkin2 = nil; --皮肤item2模板
m.pListViewSkin = nil; --皮肤列表
m.iCurrDressSkinId = -1; --当前穿上的皮肤
m.iCurrDressSkinUniqId = 0; --当前穿上皮肤的唯一ID
m.ITEM_TYPE_SKIN = 40;
m.bIsChange = false; --进入界面是否改变过皮肤
m.iHeroUniqId = 0;
m.iSkinUniqId = 0;
m.tScheduleUniqId = {};

function LDNDLayerDressSkin:lInit()
    local pLNode = clscast(self, "CCNode");
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    return false;
end
function LDNDLayerDressSkin:lOnExit()
    for k,v in pairs(self.tScheduleUniqId) do
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(v);
    end
    
end
function LDNDLayerDressSkin:lOnEnter()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_wai_pifu2.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        self.pUILayer:addWidget(pLayout)
    else
        return false;
    end
    local pNode = clscast(self,"CCNode");
    pNode:addChild(self.pUILayer);

    local params = g_lglobal:getGotoSceneParams();
    self.iSlectHeroId = params.paramA;
    for k,v in pairs(g_lglobal.tHeroSkin) do
        if (v.hero_item_id == self.iSlectHeroId) then
            table.insert(self.tSkinId, v.skin_item_id);
        end
    end
    --找到我拥有的的皮肤
    local tOverdueSkinId = {};
    local tOverdueSkinUniqId = {};
    local tHeroId = {};
    local pAccount = g_lglobal:getAccount();
    local bagInfo = pAccount:getBagBaseInfo();
    local bagLen = bagInfo.vItemId:size();
    local goodsLen = g_lglobal:getOriginalNum();
    for i=0, goodsLen-1 do
        local goods = g_lglobal:getOriginalGoodsIndex(i);
        if (goods ~= nil) then
            if (goods.type == self.ITEM_TYPE_SKIN) then
                for j = 0,bagLen-1 do
                    if (bagInfo.vItemId[j] == goods.id) then
                        local sysTime = g_lglobal.iSysTime;
                        if (bagInfo.vLastNum[j] > 0 and (bagInfo.vLastTimeMark[j] == -1 or bagInfo.vLastTimeMark[j] > sysTime)) then
                            table.insert(self.tMySkin, goods.id);
                        else
                            table.insert(tOverdueSkinId, bagInfo.vItemId[j]);
                            table.insert(tOverdueSkinUniqId, bagInfo.vUniqId[j]);
                        end
                        break;
                    end
                end
            elseif (goods.type == ITEM_TYPE_PRETEND) then
                table.insert(tHeroId, goods.id);
            end
        end
    end
    --删除过期的皮肤
    for k, v in pairs(tOverdueSkinUniqId) do
        pAccount:refreshBagItemByUniqId2(v, 0);
    end
    -- 删除了皮肤后，如果对应的英雄穿上了该皮肤，应该脱下
    for k, v in pairs(tOverdueSkinId) do
        for k1, v1 in pairs(tHeroId) do
            local dress = g_lglobal:getMyDressByItemId(v1);
            if (dress ~= nil and dress.iSkinId == v) then
                g_lglobal:updateDressSkin(dress.uniqId, 0);
                local tTeamIds = g_lglobal:lGetGuildFightTeamIds();
                local nowPretendId = tTeamIds[self:lGetCaptainIndex()];
                if (v1 == nowPretendId) then
                    local player = g_lglobal:getAccount():getPlayer();
                    player:setSkinId(0);
                    player:setAvatarId(nowPretendId);
                end
            end
        end
    end
    self:lInitUI();
end
function LDNDLayerDressSkin:lInitUI()
    --皮肤列表
    self.pListViewSkin = clscast(self.pUILayer:getWidgetByName("ListSkin"),"ListView");
    if (self.pListViewSkin ~= nil) then
        self.pListViewSkin:removeAllItems();
    end
    --皮肤item模板
    self.pTempSkin = clscast(self.pUILayer:getWidgetByName("panelSkin00"),"Layout");
    if (self.pTempSkin ~= nil) then
        self.pTempSkin:setScale(0);
    end
    self.pTempSkin2 = clscast(self.pUILayer:getWidgetByName("panelSkin01"),"Layout");
    if (self.pTempSkin2 ~= nil) then
        self.pTempSkin2:setScale(0);
    end
    --返回按钮
    local pBtnBack = clscast(self.pUILayer:getWidgetByName("btnClose"),"Button");
    if (pBtnBack ~= nil) then
        pBtnBack:setTouchEnabled(true);
        pBtnBack:addTouchEventListener(self:lOnBtnBackClick());
    end
    --**
    --“穿上”按钮,“购买”按钮,“脱下”按钮
    self.pBtnDress = clscast(self.pUILayer:getWidgetByName("btnDressSkin"),"Button");
    self.pBtnbuy = clscast(self.pUILayer:getWidgetByName("btnBuySkin"),"Button");
    self.pBtnTakeOff = clscast(self.pUILayer:getWidgetByName("btnTakeOff"),"Button");
    if (self.pBtnDress ~= nil and self.pBtnbuy ~= nil and self.pBtnTakeOff ~= nil) then
        self.pBtnDress:setScale(0);
        self.pBtnDress:setTouchEnabled(true);
        self.pBtnDress:addTouchEventListener(self:lOnBtnDressClick())
        self.pBtnbuy:setVisible(true);
        self.pBtnbuy:setScale(0);
        self.pBtnbuy:setTouchEnabled(true);
        self.pBtnbuy:addTouchEventListener(self:lOnBtnBuyClick())
        self.pBtnTakeOff:setVisible(true);
        self.pBtnTakeOff:setScale(0);
        self.pBtnTakeOff:setTouchEnabled(true);
        self.pBtnTakeOff:addTouchEventListener(self:lOnBtnTakeOffClick())
    end

    self:lCreateSkinList();
end
function LDNDLayerDressSkin:lOnBtnBackClick()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        if (self.iCurrDressSkinUniqId == self.iSkinUniqId) then --没有改变外装
            clscast(self,"CCNode"):removeFromParentAndCleanup(true);
            return;
        end
        if (self.bIsChange == true) then
            --发送协议
            local pData = LNetPlayerTakeOnEequipment.new();
            pData.iItemMainType = self.ITEM_TYPE_SKIN;
            pData.shopItemId = self.iHeroUniqId;
            if (self.iCurrDressSkinUniqId == 0 and self.iSkinUniqId ~= 0) then --穿上皮肤(无皮肤->穿上皮肤）
                pData.iItemId = self.iSkinUniqId;
                pData.bIsDress = true;
            elseif (self.iCurrDressSkinUniqId ~= 0 and self.iSkinUniqId == 0) then --脱掉皮肤，显示本体（穿上皮肤->无皮肤）
                pData.iItemId = self.iCurrDressSkinUniqId
                pData.bIsDress = false;
            elseif (self.iCurrDressSkinUniqId ~= 0 and self.iSkinUniqId ~= 0) then --更换皮肤（穿上皮肤A->穿上皮肤B）
                pData.iItemId = self.iSkinUniqId
                pData.bIsDress = true;
            end
            lSend(pData, self, false);
            --更改主场景皮肤和头像显示
            skinId = self.iCurrDressSkinId;
            local tTeamIds = g_lglobal:lGetGuildFightTeamIds();
            local nowPretendId = tTeamIds[self:lGetCaptainIndex()];
            if (self.iSlectHeroId == nowPretendId) then
                local player = g_lglobal:getAccount():getPlayer();
                player:setSkinId(skinId);
                --g_lglobal:updateDressSkin(self.iHeroUniqId, skinId);
                if (skinId ~= 0) then
                    player:setAvatarId(skinId);--**需要配置view_c_c_f.json
                else
                    player:setAvatarId(nowPretendId);
                end
            else
                --g_lglobal:updateDressSkin(self.iHeroUniqId, skinId);
            end
        end
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_HERODRESSSKIN);
        clscast(self,"CCNode"):removeFromParentAndCleanup(true);
    end
end
--构造皮肤列表
function LDNDLayerDressSkin:lCreateSkinList()
    self.pListViewSkin:removeAllItems();
    --原始形象
    local skinItem = self:lCreateSkinItem(0);
    self.pListViewSkin:pushBackCustomItem(skinItem);
    --皮肤形象
    for k,v in pairs(self.tSkinId) do
        local skinItem = self:lCreateSkinItem(v);
        self.pListViewSkin:pushBackCustomItem(skinItem);
    end
    --“期待”item
    local skinItem2 = self.pTempSkin2:clone();
    skinItem2:setScale(1);
    self.pListViewSkin:pushBackCustomItem(skinItem2);
end
--创建皮肤列表项
function LDNDLayerDressSkin:lCreateSkinItem(skinId)
    local skinItem = self.pTempSkin:clone();
    skinItem:setScale(1);
    skinItem:setTag(skinId);
    local pretendId = self.iSlectHeroId
    local dressData = g_lglobal:getMyDressByItemId(pretendId);
    --如果拥有对应的英雄和皮肤，则可以点击，否则不可以点击
    if (dressData ~= nil and (self:lIsHaveSkin(skinId) or skinId == 0)) then
        skinItem:setTouchEnabled(true);
        skinItem:addTouchEventListener(self:lOnBtnDressClick());
    else
        skinItem:setTouchEnabled(false);
    end
    --皮肤动画
    local pImgHero = clscast(UIHelper:seekWidgetByName(skinItem, "imgHeroAnimation00"), "ImageView");
    if (pImgHero ~= nil) then
        pImgHero:setOpacity(0);
        local heroAnimation = clscast(DNDHero:BuildHero(self:buildSkinData(pretendId, skinId)), "CCNode");
        if (heroAnimation ~= nil) then
            heroAnimation:setScale(1.5);
            pImgHero:addNode(heroAnimation, 100, 8888);
        end
    end
    --名字
    local pLabelName = clscast(UIHelper:seekWidgetByName(skinItem, "txtSkinName"), "Label");
    if (pLabelName ~= nil) then
        if (skinId ~= 0) then
            local skinInfo = g_lglobal:getOriginalGoodsById(skinId);
            pLabelName:setText(skinInfo.name);
        else
            local dressInfo = g_lglobal:getOriginalGoodsById(pretendId);
            pLabelName:setText(dressInfo.name);
        end
    end
    --属性
    local pLabelAttribute = clscast(UIHelper:seekWidgetByName(skinItem, "nlbShuxing"), "Label");
    if (pLabelAttribute ~= nil) then
        local attribute = self:getAttribute(skinId);
        pLabelAttribute:setText(attribute);
    end
    --过期时间
    local bIsHave = false; --状态标志
    local pLabelTime = clscast(UIHelper:seekWidgetByName(skinItem, "txtRemainTime"), "Label");
    if (pLabelTime ~= nil) then
        pLabelTime:setText("");
        for k,v in pairs(self.tMySkin) do
            if (v == skinId) then --已经获得该皮肤
                bIsHave = true;
                local bagInfo = g_lglobal:getAccount():getBagBaseInfo();
                local len = bagInfo.vItemId:size();
                for i = 0,len-1 do
                    if (skinId == bagInfo.vItemId[i]) then
                        local sysTime = g_lglobal.iSysTime;
                        local remainTime = bagInfo.vLastTimeMark[i] - sysTime;
                        if (bagInfo.vLastTimeMark[i] == -1) then --永久
                            pLabelTime:setText(g_lglobal:getClientText("E_ROULETT_HERO_TIME_FOREVER"));
                        elseif(remainTime > 0) then --未过期
                            --pLabelTime:setText(string.format(g_lglobal:getClientText("E_EXCHANGE_ITEM_LIMIT_DAY"),math.ceil(remainTime/86400)));
                            self:lCountDown(pLabelTime, remainTime)
                        elseif(remainTime <= 0) then --已过期
                            bIsHave = false;
                        end
                    end
                end
                break;
            end
        end
        if (bIsHave == false) then
            pLabelTime:setText("");
        end
        if (skinId == 0 and dressData ~= nil) then
            pLabelTime:setText(g_lglobal:getClientText("E_ROULETT_HERO_TIME_FOREVER"));
        end
    end
    --“穿戴中，已获得，去购买” 加上 “未获得对应的英雄”四种状态
    local pImgHave = clscast(UIHelper:seekWidgetByName(skinItem, "imgYHD"), "ImageView");
    local pImgDress = clscast(UIHelper:seekWidgetByName(skinItem, "imgCDZ"), "ImageView");
    local pBtnbuy = clscast(UIHelper:seekWidgetByName(skinItem, "btnGoToBuySkin"), "Button");
    local pImgNoHero = clscast(UIHelper:seekWidgetByName(skinItem, "imgDontHaveHero"), "ImageView");
    if (pImgHave ~= nil and pImgDress ~=nil and pBtnbuy ~= nil) then
        pImgDress:setScale(0);
        pImgHave:setScale(0);
        pBtnbuy:setScale(0);
        pBtnbuy:setTag(skinId);
        pBtnbuy:addTouchEventListener(self:lOnBtnBuyClick());
        pImgNoHero:setScale(0);
        if (dressData ~= nil) then --拥有该英雄
            if (bIsHave == false and skinId ~= 0) then --未获得该皮肤
                if g_lglobal.tSDKConfig.SDK_MODE == 'VN' then
                    pBtnbuy:setScale(0);
                    pImgHave:setScale(1);
                    local pFntTxt = _.getLabelBMFontByName(pImgHave, 'fntAlreadyHave')
                    pFntTxt:setText(g_lglobal:getClientText("E_SKIN_DONTHAVE"))
                else
                    pBtnbuy:setScale(1);
                end
            elseif (dressData.iSkinId == skinId) then --拥有该皮肤，并且已经穿上了
                pImgDress:setScale(1);
                self.iCurrDressSkinId = skinId;
                self.iCurrDressSkinUniqId = g_lglobal:getBagGoodsUniqIdByItemId(skinId);
            else
                pImgHave:setScale(1);
            end
        else --未获得对应的英雄
            pImgNoHero:setScale(1);
        end
    end
    return skinItem;
end
--获取皮肤属性
function LDNDLayerDressSkin:getAttribute(skinId)
    local strAttribute = "";
    if (skinId == 0) then
        strAttribute = g_lglobal:getClientText("E_FRIENDINFO_NEW_NOTITLE")
        return strAttribute;
    end
    local skinInfo = g_lglobal:getOriginalGoodsById(skinId);
    local skinAttribute = g_lglobal:getEquipmentAttrInfo(skinInfo.advanced_level, skinInfo.type, skinInfo.quality, 0); --第四个参数role皮肤统一配为0
    if (skinAttribute.hp > 0) then
        strAttribute = strAttribute..g_lglobal:getClientText("E_INLAYATTRLAB_HP").."+"..skinAttribute.hp.." ";
    end
    if (skinAttribute.defend > 0) then
        strAttribute = strAttribute..g_lglobal:getClientText("E_INLAYATTRLAB_DEFEND").."+"..skinAttribute.defend.." ";
    end
    if (skinAttribute.attack > 0) then
        strAttribute = strAttribute..g_lglobal:getClientText("E_INLAYATTRLAB_ATTACK").."+"..skinAttribute.attack.." ";
    end
    if (skinAttribute.crit > 0) then
        strAttribute = strAttribute..g_lglobal:getClientText("E_INLAYATTRLAB_CRIT").."+"..skinAttribute.crit.." ";
    end
    if (skinAttribute.crit_rate > 0) then
        strAttribute = strAttribute..g_lglobal:getClientText("E_INLAYATTRLAB_CRITRATE").."+"..skinAttribute.crit_rate.." ";
    end
    if (strAttribute == "") then
        strAttribute = g_lglobal:getClientText("E_FRIENDINFO_NEW_NOTITLE")
    end
    return strAttribute;
end
function LDNDLayerDressSkin:buildSkinData(pretendId, skinId)
    local pDNDAccount = g_lglobal:getAccount();
    local info = pDNDAccount:getBuildHeroInfo();
    info.accessories:push_back(pretendId);
    if (pretendId > 0) then
        info.isWearPretend = true;
    else
        info.isWearPretend = false;
    end
    local player = pDNDAccount:getPlayer();
    info.randEffect:clear();
    info.pretendId = pretendId;
    info.skinId = skinId;
    info.zhLevel = player:getBattleSpiritsLv();
    info.hasWing = false;

    return info;
end
function LDNDLayerDressSkin:lOnBtnDressClick()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local skinId = clscast(pSend, "ImageView"):getTag();
        if (self.iCurrDressSkinId == skinId) then
            return;
        end
        --将改变皮肤标志设为true
        self.bIsChange = true;
        --保存英雄唯一ID和皮肤唯一ID
        local iSkinUniqId = g_lglobal:getBagGoodsUniqIdByItemId(skinId);
        local pretendInfo = g_lglobal:getMyDressByItemId(self.iSlectHeroId);
        local iPretendUniqId = 0;
        if (pretendInfo ~= nil) then
            iPretendUniqId = pretendInfo.uniqId;
        end
        if (iSkinUniqId == nil) then
            iSkinUniqId = 0;
        end
        self.iHeroUniqId = iPretendUniqId;
        self.iSkinUniqId = iSkinUniqId;
        g_lglobal:updateDressSkin(self.iHeroUniqId, skinId);
        --同一时间同一英雄只能有一个皮肤是穿上的
        local pItemArray = self.pListViewSkin:getItems();
        local skinNum = pItemArray:count()
        for i = 0, skinNum - 2 do --**最后一个item项无作用
            local pListItem = clscast(self.pListViewSkin:getItem(i), "Layout");
            local pImgHave = clscast(UIHelper:seekWidgetByName(pListItem, "imgYHD"), "Button");
            local pImgDress = clscast(UIHelper:seekWidgetByName(pListItem, "imgCDZ"), "ImageView");
            if (pImgHave ~= nil and pImgDress ~= nil) then
                if (pListItem:getTag() ~= skinId and (self:lIsHaveSkin(pListItem:getTag()) or pListItem:getTag() == 0)) then
                    pImgHave:setScale(1);
                    pImgDress:setScale(0);
                elseif (pListItem:getTag() == skinId) then
                    pImgHave:setScale(0);
                    pImgDress:setScale(1);
                else
                    --什么都不做
                end
            end
        end
        --当前选中的皮肤ID
        self.iCurrDressSkinId = skinId;
    end
end
function LDNDLayerDressSkin:lGetCaptainIndex()
    local tTeamIds = g_lglobal:lGetGuildFightTeamIds();

    for k, v in pairs(tTeamIds) do
        if (v ~= -1) then
            return k;
        end
    end

    return 1;
end
--购买按钮点击回调
function LDNDLayerDressSkin:lOnBtnBuyClick()
    return function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setParamA(self.iSlectHeroId);
        pGotoParams:setBackSceneId(g_lglobal.SCENEID_HERODRESS);
        pGotoParams:setBackParamA(self.iSlectHeroId);
        pGotoParams:setBackParamC(1);
        g_lglobal:lGotoScene(g_lglobal.SCENEID_MALL, pGotoParams);
    end
end
--判断玩家是否拥有该皮肤
function LDNDLayerDressSkin:lIsHaveSkin(skinId)
    for k,v in pairs(self.tMySkin) do
        if (v == skinId) then
            return true;
        end
    end
    return false;
end
--倒计时
function LDNDLayerDressSkin:lCountDown(pLabeTime, remainTime)
    if (remainTime <=0) then
        pLabeTime:setText("00:00:00");
    elseif(remainTime >86400) then --大于一天，“xx天xx小时”格式
        local  str1 = string.format("%d",math.floor(remainTime/86400))..g_lglobal:getClientText("E_TXTTPL_3")..string.format("%d",math.floor((remainTime%86400)/3600))..g_lglobal:getClientText("E_TXTTPL_4");
        pLabeTime:setText(str1);
    elseif(remainTime > 0 and remainTime <= 86400) then --小于一天，“xx:xx:xx”格式
        local countFunc = function ()
            if (pLabeTime == nil) then
                return;
            end
            if (remainTime <= 0) then
                pLabeTime:setText("00:00:00");
            else
                local hour = math.floor(remainTime/3600);
                local minute = math.floor((remainTime%3600)/60);
                local second = remainTime%60;
                local str2 = hour..":"..minute..":"..second;
                pLabeTime:setText(str2);
                remainTime = remainTime -1;
            end
        end
        --[[
        要在合适的时候调用:
        for k,v in pairs(self.tScheduleUniqId) do
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(v);
        end
        --]]
        table.insert(self.tScheduleUniqId, CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(countFunc, 1, false));
    end
end

LSceneList[g_lglobal.SCENEID_DRESSSKIN] = LDNDLayerDressSkin;