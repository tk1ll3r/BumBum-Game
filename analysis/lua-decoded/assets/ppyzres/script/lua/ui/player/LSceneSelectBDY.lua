-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/3/3
-- 此文件由[BabeLua]插件自动生成
LSceneSelectBDY = class("LSceneSelectBDY", function()
    return DNDScene:create();
end )

local m = LSceneSelectBDY;
m.pUILayer = nil;
m.pSelectImage = nil;
m.pZBImage = nil;
m.pTrialImage = nil;
m.pItemTemplate = nil;
m.iTeachStep = 0;

-- 左右按钮
m.pLiftBtn = nil;
m.pRightBtn = nil;
m.iSelectPage = -1;

-- 装备的索引
m.iZBIndex = 0;
m.isZB = false;

-- 选中的item
m.pSelectItem = nil;
m.pHeroImgae = nil;
m.pBDYname = nil;
m.pShadow = nil;

-- 特效
m.effect = nil;
-- 是否播放动画
m.isPlayAnima = false;

m.pSkillCent = true;
m.isFirstTimeBuildHero = true;

ITEM_TYPE_PRETEND = 18;

-- 选中特效
m.pXZEffect = nil;

m.isLowDev = true;

-- 声音id
m.musicId = 0;

-- 试用的外装
m.trialPretend = { };

-- 外装数据
m.tPretendData = { };
m.isExercise = false;
m.trialPretenId = 0;
m.nowDot = nil;
m.originX = 0;
m.pageNum = 4;

-- isLoad
m.tIsLoad = { };

-- 技能等级
m.iSkillOpenLeve = 2;

m.tMsgUuid = { };


function LSceneSelectBDY:lInit()
    -- 监听购买成功的协议
    -- self:AddNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);
    self:AddNetEventListener(MAIN_TRATE, TRATE_BuyItemsOk)

    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_waizhuangbei.json");
    self.pUILayer:retain();
    if (pLayout ~= nil) then
        self._Layout = pLayout;
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    -- 动画
    self:lAnimotion();
    return false;
end

function LSceneSelectBDY:lOnEnter()
    g_lglobal:lOnSceneEnter(g_lglobal.SCENEID_SELECT_BDY);
    self.musicId = 0;
    self:lChuangGuangAndCloseBtn();

    self.trialPretend = { };
    local params = g_lglobal:getGotoSceneParams();
    if (params ~= nil) then
        if (params.paramC > 0) then
            local mapInfo = g_lglobal:getMapInfoById(params.paramC);
            if (mapInfo ~= nil) then
                local len = mapInfo.vTrialPretend:size();
                for i = 0, len - 1 do
                    table.insert(self.trialPretend, mapInfo.vTrialPretend[i]);
                end
            end
        end
    end

    -- 判断是否是低端机
    self.isLowDev = CCDirector:sharedDirector():isLowDev();
    self:lAddMoney();

    local run = function()
        self:lFindBDYData();
        self:lInitListe();
    end

    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_ALLBAGDATA, run));
    g_lglobal:getAccount():getBagData();

end

function LSceneSelectBDY:lAddMoney()
    local pMoney = self.pUILayer:getWidgetByName('money');
    if (pMoney ~= nil) then
        local node = DNDPlayerMoney:create();
        node:setMode(3);
        pMoney:addNode(clscast(node, 'CCNode'));
    end
end

-- 判断其父类
function LSceneSelectBDY:lParentTypeAndParentClass()

    local sene = CCDirector:sharedDirector():getRunningScene();
    local layer;
    local secenTag = sene:getTag();
    if (secenTag == g_lglobal.SCENEID_PVE) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_PVE), "DNDScenePVESelectMap");
        return 1, layer;
    elseif (secenTag == g_lglobal.SCENEID_PVP) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_PVP), "DNDSceneHall");
        return 2, layer;
        -- 副本 3
    elseif (secenTag == g_lglobal.SCENEID_COPY) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_COPY), "DNDSceneSelectBossmap");
        return 3, layer;
        -- 试炼 4
    elseif (secenTag == g_lglobal.SCENEID_EXERCISE) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_EXERCISE), "DNDSceneExercise");
        return 4, layer;
        -- 召唤BOSS 5
    elseif (secenTag == g_lglobal.SCENEID_PKBOSS) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_PKBOSS), "DNDScenePKBoss");
        return 5, layer;
    else
        local params = g_lglobal:getGotoSceneParams();
        if (params == nil) then return; end
        if (params.paramA == g_lglobal.SCENEID_COPY) then
            layer = clscast(clscast(sene, "CCNode"):getChildren():objectAtIndex(0), "DNDSceneSelectBossmap");
            return 3, layer;
        end
    end

    return 0, nil;
end

-- 闯关按钮和关闭按钮
function LSceneSelectBDY:lChuangGuangAndCloseBtn()
    -- 回调
    -- 关闭回调
    local onCloseBtn = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            self:lSetBodyBDYId(false);
            clscast(self, "CCNode"):removeFromParentAndCleanup(true);
            local pSysMsg = g_lglobal:getSysMsg()
            pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
            pSysMsg:publish(g_lglobal.tConstant.MSG_CHOOSEDRESSCLOSE)

            if (g_lglobal:getIsNewMustTeach() and g_lglobal:getOptionsTeachStep() == 2 and
                (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FRIEND_FIGHTING or g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_TRIALS_AWARD)
                ) then
                self:updateTeachVectorPos()
            end
        end
    end

    local guang = function(pSend, iType)
        local img = self.pUILayer:getWidgetByName('imgChuang_g');
        if (iType == TOUCH_EVENT_MOVED) or(iType == TOUCH_EVENT_CANCELED) or(iType == TOUCH_EVENT_ENDED) then
            img:setVisible(false);
        else
            if (clscast(img, 'CCNode'):isVisible() == true) then
                img:setVisible(false);
            else
                img:setVisible(true);
            end
        end
    end

    local onChuangGuangBtn = function(pSender, eventType)
        guang(pSender, eventType);
        if (eventType == TOUCH_EVENT_ENDED) then
            local layer = nil;
            local iType = 0;
            iType, layer = self:lParentTypeAndParentClass();
            if (iType == 0) then
                cclog("err.....not lua run");
                clscast(self, "CCNode"):removeFromParentAndCleanup(true);
                return;
            end

            if (g_lglobal:getIsNewMustTeach() and g_lglobal:getOptionsTeachStep() == 2 and
                (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FRIEND_FIGHTING or g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_TRIALS_AWARD)
                ) then
                self:updateTeachVectorPos()
            end

            local run = function()
                self:lSetBodyBDYId(true);
                if (iType == 1) then
                    layer:onChallengeClick(pSender);
                elseif (iType == 2) then
                    layer:intoRoom();
                elseif (iType == 3) then
                    -- 副本
                    layer:onSendCreateRoom(pSender);
                elseif (iType == 4) then
                    -- 试炼
                    pSender:setTag(self.trialPretenId);
                    layer:onSendChallenge(pSender);
                elseif (iType == 5) then
                    -- 召唤BOSS
                    if layer:isOpenCallPanel() then
                        layer:onSendCallMyBoss(pSender);
                        -- 自己的
                    else
                        layer:onSendFightOtherBoss(pSender);
                        -- 助战好友
                    end
                    clscast(self, "CCNode"):removeFromParentAndCleanup(true);
                end

                -- 回调c++
                local pSysMsg = g_lglobal:getSysMsg()
                pSysMsg = clscast(pSysMsg, 'DNDSysMessage')
                pSysMsg:publish(g_lglobal.tConstant.MSG_INTOBATTLE);

            end
            pSender:setTouchEnabled(false);
            pSender:setBright(false);

            self.effect:registerEndHandler(run);
            clscast(self.effect, 'DNDSprite'):runAnimationsForSequenceNamed(B_CCBI_B_SEQ);

        end
    end
    -- 按钮
    local pCGBtn = self.pUILayer:getWidgetByName('btnChuang');

    local sene = CCDirector:sharedDirector():getRunningScene();
    local secenTag = sene:getTag();
    if (secenTag ~= g_lglobal.SCENEID_PVE) then
        if (pCGBtn ~= nil) then
            pCGBtn:setEnabled(false);
        end
        pCGBtn = self.pUILayer:getWidgetByName('btnKaizhan');
    else
        local pKzBtn = self.pUILayer:getWidgetByName('btnKaizhan');
        pKzBtn:setEnabled(false);
    end

    if (pCGBtn ~= nil) then
        pCGBtn:setTouchEnabled(true);
        pCGBtn:addTouchEventListener(onChuangGuangBtn);
    end
    local pCloseBtn = self.pUILayer:getWidgetByName('btnBack');
    if (pCloseBtn ~= nil) then
        pCloseBtn:setName("btnClose");
        pCloseBtn:setTouchEnabled(true);
        pCloseBtn:addTouchEventListener(onCloseBtn);
    end

    self.effect = DNDUiHelper:createCCBEffect("Ui_start.ccbi");
    clscast(self.effect, 'DNDSprite'):runAnimationsForSequenceNamed(DEF_CCBI_DEFAULT_SEQ);
    pCGBtn:addNode(clscast(self.effect, 'CCNode'));
    -- +1
    self.effect:retain();

    -- 新手引导
    if ((g_lglobal:getIsNewMustTeach() and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP and g_lglobal:getOptionsTeachStep() == 2) or
        (g_lglobal:getIsNewMustTeach() and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FRIEND_FIGHTING and g_lglobal:getOptionsTeachStep() == 2) or
        (g_lglobal:getIsNewMustTeach() and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_PVP_COMPETE and g_lglobal:getOptionsTeachStep() == 2) or
        (g_lglobal:getIsNewMustTeach() and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_BOSSMAP and g_lglobal:getOptionsTeachStep() == 2) or
        (g_lglobal:getIsNewMustTeach() and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_TRIALS_AWARD and g_lglobal:getOptionsTeachStep() == 2) or
        (g_lglobal:getIsNewMustTeach() and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FRIEND_BOSS and g_lglobal:getOptionsTeachStep() == 2)
        ) then
        self:updateTeachVectorPos()
    end

    local lodingTxtPre = self.pUILayer:getWidgetByName('Image_16');
    local txt = _.getLabelByName(lodingTxtPre, 'Label_20');
    txt:setText(g_lglobal:getClientText("E_SYSTEM_LOADING"));

end

-- 找到外装的数据
function LSceneSelectBDY:lFindBDYData()
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local sex = player:getPlayerSex();
    local job = player:getJobType();
    local iType = ITEM_TYPE_PRETEND;

    len = g_lglobal:getOriginalNum();
    self.iZBIndex = 0;
    self.isZB = false;
    self.isFirstTimeBuildHero = true;

    local tData1 = { };
    local tData2 = { };
    local tTrial = { };

    for i = 0, len - 1 do
        local goods = g_lglobal:getOriginalGoodsIndex(i);
        if (goods ~= nil) then
            if (goods.type == iType) then
                if (goods.role == job) or(goods.role == 0) then
                    if (goods.sex == sex) or(goods.sex == 2) then
                        local t = { };
                        t.pGoods = goods;

                        local propId = goods.ref_item_id;
                        t.pPropData = g_lglobal:getOriginalGoodsById(propId);

                        t.sort = goods.sort_index;
                        t.iPropNum = pDNDAccount:getBagGoodsNumByShopId(propId);

                        local dress = g_lglobal:getMyDressByItemId(goods.id);
                        if (dress ~= nil) then
                            t.leftTime = dress.leftTime;
                            if (dress.leftTime ~= 0) then
                                t.isBuy = true;
                                t.iUniqId = dress.uniqId;
                            else
                                t.isBuy = false;
                                t.iUniqId = dress.uniqId;
                            end
                        else
                            t.leftTime = -1;
                            t.isBuy = false;
                            t.iPropNum = pDNDAccount:getBagGoodsNumByShopId(propId);
                            t.iUniqId = 0;
                        end

                        if (self:lIsTrial(goods.id) == true) then
                            t.isTrial = true;
                            table.insert(tTrial, t);
                        elseif (t.isBuy == true) then
                            t.isTrial = false;
                            table.insert(tData1, t);
                        else
                            t.isTrial = false;
                            table.insert(tData2, t);
                        end

                    end
                end
            end
        else
            break;
        end
    end

    local comps = function(a, b)
        return a.sort < b.sort;
    end

    table.sort(tData1, comps)
    table.sort(tData2, comps)

    for k, v in pairs(tData2) do
        table.insert(tData1, v);
    end

    for k, v in pairs(tTrial) do
        self.isExercise = true;
        table.insert(tData1, 1, v);
    end

    self.tPretendData = tData1;

end

function LSceneSelectBDY:lIsTrial(pretendId)
    for k, v in pairs(self.trialPretend) do
        if (v == pretendId) then
            return true;
        end
    end
    return false;
end

-- 设置外装内容
function LSceneSelectBDY:setPropContent(index)
    clscast(self, 'CCNode'):stopAllActions();

    local propGoods = nil;
    if (self.tPretendData[index] ~= nil) then
        propGoods = self.tPretendData[index].pPropData;
    end
    if (propGoods ~= nil) then
        local str = propGoods.item_desc;
        clscast(self.pSkillCent, 'Label'):setText(str);
    else
        local str = g_lglobal:getClientText("E_NOT_DBY_D");
        clscast(self.pSkillCent, 'Label'):setText(str);
    end


    local goods = nil;
    if (self.tPretendData[index] ~= nil) then
        goods = self.tPretendData[index].pGoods;
    end
    if (goods ~= nil) then
        clscast(self.pBDYname, 'Label'):setText(goods.name);
    else
        local pDNDAccount = g_lglobal:getAccount();
        local player = pDNDAccount:getPlayer();
        local name = player:getPlayerName();
        clscast(self.pBDYname, 'Label'):setText(name);
    end

    -- 等级
    local pLeveTxt = self.pUILayer:getWidgetByName('nlbShu');
    local dress = nil;
    if (goods ~= nil) then
        dress = g_lglobal:getMyDressByItemId(goods.id);
        g_lglobal:checkPlayerFightSkin(goods.id);
    else
        g_lglobal:checkPlayerFightSkin(0);
    end

    local pLeveTitle = self.pUILayer:getWidgetByName('img9di');

    local pFightPraent = self.pUILayer:getWidgetByName('imgZLdi');
    local pFight = pFightPraent:getChildByName('txtMyZhanliVal');

    if (goods == nil) then
        clscast(pFight, 'LabelAtlas'):setStringValue(0);
        pLeveTitle:setVisible(false);
    else
        local isFree = false;
        if (self:lIsTrial(goods.id) == true) then
            isFree = true;
        end
        if (dress ~= nil) or(isFree == true) then
            pLeveTitle:setVisible(true);
            if (isFree == true) then
                clscast(pLeveTxt, 'LabelAtlas'):setStringValue(g_lglobal.tConfig['trialPretendLevel']);
                clscast(pFight, 'LabelAtlas'):setStringValue(g_lglobal:getAccount():getPretendFight(goods.quality, g_lglobal.tConfig['trialPretendLevel'], g_lglobal.tConfig['trialPretendStar']));
            else
                clscast(pLeveTxt, 'LabelAtlas'):setStringValue(dress.level);
                clscast(pFight, 'LabelAtlas'):setStringValue(g_lglobal:getAccount():getMyPretendFight(dress.itemId));
            end
        else
            pLeveTitle:setVisible(false);
            clscast(pFight, 'LabelAtlas'):setStringValue(0);
        end
    end


    if (goods == nil) then
        self.pShadow:setVisible(true);
    else
        self.pShadow:setVisible(false);
    end

    if (self.pHeroImgae:isVisible() == false) then
        self.pHeroImgae:setVisible(true);
    end

    if (goods ~= nil) then
        self:playAutio(goods.showId);
    else
        local info = g_lglobal:getAccount():getBuildHeroInfo();
        local suitInfo = g_lglobal:getClothInfo(info.accessories, false);
        if suitInfo ~= nil then
            self:playAutio(suitInfo.showId);
        end
    end

    local hero = nil;
    local pHero = clscast(self.pHeroImgae, 'ImageView'):getNodeByTag(114);
    if (pHero ~= nil) then
        clscast(pHero, 'DNDHero'):remove();
    end
    if (self.isFirstTimeBuildHero == false) or(self.isLowDev == false) then
        local run = function()
            clscast(self.pHeroImgae, 'ImageView'):removeAllNodes();
            if (goods ~= nil) then
                local effect = DNDUiHelper:createCCBEffect("UI_Shengji_A.ccbi");
                clscast(self.pHeroImgae, 'ImageView'):addNode(clscast(effect, 'CCNode'), 102);
                clscast(effect, 'CCNode'):setScale(0.7);
                clscast(effect, 'CCNode'):setPosition(CCPoint(0, -30));
            end
        end

        local pDelayTime = CCDelayTime:create(0.3)
        local pCallFunc = CCCallFunc:create(run);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);

    else
        self.pShadow:setVisible(true);
    end

    local build = function()
        self.pShadow:setVisible(false);
        local id = 0;
        if (goods ~= nil) then
            id = goods.id;
        end
        hero = DNDHero:BuildHero(self:buildHeroData(id));
        clscast(hero, 'CCNode'):setScale(1.3);
        clscast(self.pHeroImgae, 'ImageView'):addNode(clscast(hero, 'CCNode'), 100, 114);
    end

    local pDelayTime = nil;
    pDelayTime = CCDelayTime:create(0.65);

    if (self.isFirstTimeBuildHero == true) then
        if (self.isLowDev == true) then
            pDelayTime = CCDelayTime:create(4);
            self.isFirstTimeBuildHero = false;
        end
    end

    local pCallFunc = CCCallFunc:create(build);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);

    if (goods ~= nil) then
        self:lRefAtrr(goods.id);
    else
        self:lRefAtrr(0);
    end

end


function LSceneSelectBDY:playAutio(showId)
    local pMusic = DNDAudioManager:shareAudio();
    pMusic:StopSound(self.musicId);
    local info = g_lglobal:getRoleShowInfoById(showId);
    if (info ~= nil) then
        self.musicId = pMusic:PlaySound(info.vSoundBeSelect);
    end
end

function LSceneSelectBDY:proloadHero()
    -- 获取身上穿的id
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local pretendId = player:getSuitPretend();
    --    预加载英雄
    -- DNDHero:preloadHero(self:buildHeroData(pretendId), self, nil);
end

function LSceneSelectBDY:buildHeroData(pretendId)
    local pDNDAccount = g_lglobal:getAccount();
    local info = pDNDAccount:getBuildHeroInfo();
    info.accessories:push_back(pretendId);
    if (pretendId > 0) then
        info.isWearPretend = true;
    else
        info.isWearPretend = false;
    end
    local player = pDNDAccount:getPlayer();
    local win = player:getSuitWing();
    info.accessories:push_back(win);
    info.randEffect:clear();

    if g_lglobal:lGetWingIsFly(win) == true then
        info.mode = DEF_HERO_MODE_E;
        info.randEffect:push_back(DNDHero.DEF_FLOAT_POSE);
        info.randEffect:push_back(DNDHero.DEF_FLY_NORMAL);
        info.hasWing = true;
    else
        info.mode = DEF_HERO_MODE_A;
        info.randEffect:push_back(DNDHero.DEF_STANDING);
        info.randEffect:push_back(DNDHero.DEF_POSE);
        info.hasWing = false;
    end

    return info;
end

-- 初始化列表
function LSceneSelectBDY:lInitListe()
    self.iSelectPage = -1;
    self.pSelectItem = nil;
    -- 翻页容器
    local pPageView = self.pUILayer:getWidgetByName('pagetView');
    -- 页面 模板
    local pPageTemplate = self.pUILayer:getWidgetByName('Panel_Page');
    -- item 模板
    self.pItemTemplate = self.pUILayer:getWidgetByName('item');
    self.pItemTemplate:retain();

    -- 英雄
    self.pHeroImgae = self.pUILayer:getWidgetByName('Image_202');
    self.pShadow = self.pUILayer:getWidgetByName('Image_16');
    self.pHeroImgae:retain();
    clscast(self.pHeroImgae, 'ImageView'):setOpacity(0);
    clscast(self.pHeroImgae, 'ImageView'):removeAllNodes();
    -- 外装名字
    self.pBDYname = self.pUILayer:getWidgetByName('Label_209');
    self.pBDYname:retain();
    -- 外装说明
    -- 道具描述
    self.pSkillCent = self.pUILayer:getWidgetByName('Label_210_0');
    -- +1--
    self.pSkillCent:retain();

    self:proloadHero();

    -- 获取身上穿的id
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local pretendId = player:getSuitPretend();

    if (self.isExercise == true) then
        pretendId = 0;
    end


    -- 页数
    local itmeNum = 4;
    local tableLen = table.getn(self.tPretendData);
    local pageCount = math.ceil(tableLen / itmeNum);
    self.nowDot, self.originX = self:lInitPageDot(pageCount);

    if (pretendId > 0) then
        for i = 1, tableLen do
            local goods = self.tPretendData[i].pGoods;
            if (goods.id == pretendId) then
                local dress = g_lglobal:getMyDressByItemId(goods.id);
                if (dress == nil) then
                    self:lStripPretend(i, pretendId);
                    pretendId = 0;
                    self:setPropContent(0);
                    break;
                else
                    if (dress.leftTime == 0) then
                        self:lStripPretend(i, pretendId);
                        pretendId = 0;
                        self:setPropContent(0);
                        break;
                    end
                end
                self:setPropContent(i);
                break;
            end
        end
    else
        self:setPropContent(0);
    end

    self.tIsLoad = { };
    for i = 1, pageCount do
        local pPage = pPageTemplate:clone();
        clscast(pPageView, 'PageView'):addPage(clscast(pPage, 'Layout'));
        table.insert(self.tIsLoad, false);
    end

    -- 加载函数
    local loadPage = function(page)
        if (self.tIsLoad[page] ~= false) then return; end
        self.tIsLoad[page] = true;
        local pPageNode = clscast(pPageView, 'PageView'):getPage(page - 1);
        pPageNode = clscast(pPageNode, 'Layout');
        local len = page * itmeNum;
        local point = 0;
        for n = len -(itmeNum - 1), len do
            if (n > tableLen) then break; end;
            local item = self:lCreateItem(n);
            pPageNode:addChild(item);
            item:setPosition(CCPoint(point * 150 + 6, 40));
            point = point + 1;
        end
    end

    local delayLoad = function(page, sce)
        local run = function()
            loadPage(page);
        end
        local pDelayTime = CCDelayTime:create(sce);
        local pCallFunc = CCCallFunc:create(run);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
    end


    local loadPageA = function(page)
        delayLoad(page, 0.1);
        delayLoad(page + 1, 0.45);
        delayLoad(page - 1, 0.45);
    end


    -- 左右按钮
    self.pLiftBtn = self.pUILayer:getWidgetByName('btnYoujian');
    self.pRightBtn = self.pUILayer:getWidgetByName('btnZuojian');

    -- 回调
    local noLiftBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local page = clscast(pPageView, 'PageView'):getCurPageIndex() -1;
        if (page < 0) then return; end
        clscast(pPageView, 'PageView'):scrollToPage(page);
    end

    local onRightBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local page = clscast(pPageView, 'PageView'):getCurPageIndex() + 1;
        if (page >= pageCount) then return; end
        clscast(pPageView, 'PageView'):scrollToPage(page);
    end

    local onPageView = function(pSend, iType)
        if (iType ~= PAGEVIEW_EVENT_TURNING) then return; end;
        local page = clscast(pPageView, 'PageView'):getCurPageIndex();
        if (page ~= self.iSelectPage) then
            if (page <= 0) then
                self.pLiftBtn:setVisible(false);
            else
                self.pLiftBtn:setVisible(true);
            end

            if (page >= pageCount - 1) then
                self.pRightBtn:setVisible(false);
            else
                self.pRightBtn:setVisible(true);
            end
            self.iSelectPage = page;
            self:lRefPageDot(page);
            loadPageA(page + 1);
        end
    end

    if (self.pLiftBtn ~= nil) and(self.pRightBtn ~= nil) then
        -- +1--
        self.pLiftBtn:retain();
        self.pRightBtn:retain();
        self.pLiftBtn:setTouchEnabled(true);
        self.pRightBtn:setTouchEnabled(true);
        self.pLiftBtn:addTouchEventListener(noLiftBtn);
        self.pRightBtn:addTouchEventListener(onRightBtn);
    end

    clscast(pPageView, 'PageView'):addEventListenerPageView(onPageView);

    -- 翻到那页
    local page = 0;

    for i = 1, tableLen do
        if (self.tPretendData[i].pGoods.id == pretendId) then
            page = math.ceil(i / itmeNum) -1;
        end
    end
    clscast(pPageView, 'PageView'):moveToPage(page);
    if (self.isExercise == true) then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_END_TRIAL_HERO_TITLE"));
    end
end

-- 创建item
function LSceneSelectBDY:lCreateItem(index)
    local id = g_lglobal:getAccount():getPlayer():getSuitPretend();
    if (self.isExercise == true) then
        id = 0;
    end
    local item = self.pItemTemplate:clone();
    local goods = self.tPretendData[index].pGoods;
    if (goods == nil) then return item; end
    item:setTag(index);
    local pImage = item:getChildByName('imgWaidi');
    pImage:setTag(goods.id);

    -- 外装
    local pBDYIcon = pImage:getChildByName('imgWaix');
    clscast(pBDYIcon, 'ImageView'):loadTexture(UI_PATH_ICON .. goods.icon);
    pBDYIcon:setVisible(true);

    -- 道具
    local pPropIcon = pImage:getChildByName('imgT_R');
    local pKuang = pImage:getChildByName('imgBDJNkuang2');

    -- 数量
    local pNumImage = pImage:getChildByName('img9Cw');
    pNumImage:setVisible(false);
    local pNumLabel = pNumImage:getChildByName('nlbShu');

    -- 是否免费
    local isFree = self:lIsTrial(goods.id);

    -- 是否屏蔽掉
    local isShield = false;
    if (self.isExercise == true) and(isFree == false) then
        isShield = true;
    end

    -- item 回调
    local onItem = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        -- PVP新手引导時禁用點擊事件
        if (g_lglobal:getIsNewMustTeach() and g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_OPEN_PVP) then
            return;
        end

        if (isShield == true) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_END_TRIAL_HERO"));
        else
            self:lSelectItem(clscast(item, 'ImageView'));
        end
    end

    pBDYIcon:addTouchEventListener(onItem);
    pBDYIcon:setTouchEnabled(true);

    -- 是否显示购买按钮
    local isShowBuy = true;

    if (self.tPretendData[index].pPropData ~= nil) then
        local propGoods = self.tPretendData[index].pPropData;

        clscast(pKuang, 'ImageView'):loadTexture(UI_PATH_HUD .. "imgBDJNkuang2" .. ".png");

        clscast(pNumLabel, 'LabelAtlas'):setStringValue(self.tPretendData[index].iPropNum);
        pKuang:setVisible(true);

        if (isFree == false) then
            pNumImage:setVisible(true);
        end

        clscast(pPropIcon, 'ImageView'):setOpacity(0);
        clscast(pPropIcon, 'ImageView'):removeAllNodes();

        if (propGoods ~= nil) then
            local dressInfo = g_lglobal:getMyDressByItemId(goods.id);
            local dressLevel = 1;
            if (dressInfo ~= nil) then
                local skillTitle = pImage:getChildByName('titleSkill');
                if (dressInfo.star < self.iSkillOpenLeve) and(isShield == false) and(isFree == false) then
                    isShowBuy = false;
                    skillTitle:setVisible(true);
                else
                    skillTitle:setVisible(false);
                end
                dressLevel = dressInfo.level;
            end
            if (isFree == true) then
                dressLevel = g_lglobal.tConfig['trialPretendLevel'];
            end
            local dressIcon = DNDSkillIcon:create(goods.addition_skill_id, dressLevel, true);
            if (dressIcon ~= nil) then
                dressIcon:hideSkillBorder(true);
                clscast(pPropIcon, 'CCNode'):addNode(clscast(dressIcon, 'CCNode'), 1, 888);
                if ((self.tPretendData[index].iPropNum <= 0) and(isFree == false)) or(isShield == true) then
                    dressIcon:setBright(false);
                    DNDUiHelper:addColorGray(clscast(pKuang, "ImageView"):getVirtualRenderer());
                end
            end
            -- 背景
            pPropIcon:setVisible(true);
        end
    end

    -- 装备中, 选中
    local pSelectImage = pImage:getChildByName('imgXuanzhong');
    local pZB = pImage:getChildByName('imgWjzs');
    pZB:setVisible(false);
    local pZBFnt = pZB:getChildByName('fntZi');
    if (pZBFnt ~= nil) and(isFree == true) then
        clscast(pZBFnt, 'LabelBMFont'):setText(g_lglobal:getClientText("E_END_TRIAL"));
    end

    if (id == goods.id) then
        pZB:setVisible(true);
        pSelectImage:setVisible(true);
        self.pSelectImage = pSelectImage;
        self.pZBImage = pZB;
        -- 记录索引
        self.iZBIndex = index;
        self.isZB = true;
        self:addEffect();
        clscast(pBDYIcon, 'ImageView'):addNode(clscast(self.pXZEffect, 'CCNode'), 102);
        clscast(self.pXZEffect, 'CCNode'):setPosition(CCPoint(2, -63));
    end

    -- 召唤图标
    local pNodeTitle = pImage:getChildByName('imgJishi');
    if (self.tPretendData[index].isBuy == false) and(isFree == false) then
        pNodeTitle:setVisible(true);
        local pZh = pNodeTitle:getChildByName('fntMai');
        pZh:setVisible(true);
        DNDUiHelper:addColorGray(clscast(pBDYIcon, "ImageView"):getVirtualRenderer());
    end

    if (isShield == true) then
        pNodeTitle:setVisible(false);
        DNDUiHelper:addColorGray(clscast(pBDYIcon, "ImageView"):getVirtualRenderer());
    end

    if (isFree == true) then
        local pFree = pNodeTitle:getChildByName('fntFree');
        pFree:setVisible(true);
        if (id ~= goods.id) then
            pNodeTitle:setVisible(true);
        else
            pNodeTitle:setVisible(false);
            self.pTrialImage = pNodeTitle;
        end
    end

    -- 等级
    local pLV = pImage:getChildByName('imgLv');
    local level = pLV:getChildByName('nlbShu');
    pLV:setVisible(false);
    if (isFree == false) then
        local dress = g_lglobal:getMyDressByItemId(goods.id);
        if (dress ~= nil) then
            pLV:setVisible(true);
            clscast(level, 'LabelAtlas'):setStringValue(dress.level);
        end
    else
        pLV:setVisible(true);
        clscast(level, 'LabelAtlas'):setStringValue(g_lglobal.tConfig['trialPretendLevel']);
    end

    -- 星星
    local starParent = pImage:getChildByName('starParent');
    local star = pImage:getChildByName('imgStar1');
    self:lRefStraNum(goods.id, starParent, star);

    -- 道具购买
    local pBtn = item:getChildByName('btnBuy');
    pBtn:setEnabled(false);


    if (self.tPretendData[index].isBuy == true) and(self.tPretendData[index].iPropNum < 3) and(isFree == false) and(isShield == false) and(isShowBuy == true) then

        pBtn:setEnabled(true);
        pBtn:setVisible(true);
        local onBtn = function(pSend, iType)
            if (iType ~= TOUCH_EVENT_ENDED) then return; end;
            self:lBuyPropHint(item, index);
        end
        pBtn:addTouchEventListener(onBtn);
    end

    local timeTitle = pImage:getChildByName('titleTime');
    -- 是否在到期
    if (self.tPretendData[index].leftTime > 0) and(isFree == false) and(isShield == false) then
        local day, h = self:lGetPretendState(self.tPretendData[index].leftTime);
        if (day > 0) then
            str = string.format(g_lglobal:getClientText("E_END_DUE_D"), day);
        elseif (h > 0) then
            str = string.format(g_lglobal:getClientText("E_END_DUE_H"), h);
        else
            str = g_lglobal:getClientText("E_END_DUE");
        end

        local txt = timeTitle:getChildByName('txtShuzi');
        clscast(txt, 'Label'):setText(str);
        timeTitle:setVisible(true);
    else
        timeTitle:setVisible(false);
    end

    return item;
end

function LSceneSelectBDY:lRefStraNum(pretendId, parentNode, starNode)

    local imgParentStars = clscast(parentNode, 'ImageView');
    imgParentStars:removeAllNodes();
    local imagStar = clscast(starNode, 'ImageView');
    imagStar:setVisible(true);
    if (pretendId <= 0) then
        imgParentStars:setVisible(false);
        return;
    end

    local star = 0;

    -- 是否免费
    local isFree = self:lIsTrial(pretendId);
    if (isFree == true) then
        star = g_lglobal.tConfig['trialPretendStar'];
    else
        local dress = g_lglobal:getMyDressByItemId(pretendId);

        if (dress ~= nil) then
            star = dress.star;
            if (dress.leftTime > 0) then
                imagStar:loadTexture(UI_NORMAL_PATH .. 'imgXing4.png');
            end
        end
    end

    local width = starNode:getSize().width;
    local tPostX = { };

    if (star == 1) or(star == 3) or(star == 5) then
        table.insert(tPostX, 0);
        if (star >= 3) then
            table.insert(tPostX, 0 - width);
            table.insert(tPostX, 0 + width);
        end
        if (star >= 5) then
            table.insert(tPostX, 0 - width * 2);
            table.insert(tPostX, 0 + width * 2);
        end
    elseif (star == 2) or(star == 4) then
        table.insert(tPostX, 0 + width * 0.5);
        table.insert(tPostX, 0 - width * 0.5);
        if (star >= 4) then
            table.insert(tPostX, 0 + width * 1.5);
            table.insert(tPostX, 0 - width * 1.5);
        end
    end

    for k, v in pairs(tPostX) do
        local node = imagStar:clone();
        node = clscast(node, 'CCNode');
        imgParentStars:addChild(node);
        node:setPosition(CCPoint(v, 0));
    end

    imagStar:setVisible(false);
end


function LSceneSelectBDY:addEffect()
    if (self.pXZEffect ~= nil) then
        clscast(self.pXZEffect, 'CCNode'):removeFromParentAndCleanup(true);
    end
    self.pXZEffect = DNDUiHelper:createCCBEffect("UI_waizhuangxuan.ccbi");
    clscast(self.pXZEffect, 'CCNode'):setScale(0.9);
end

-- 选中item
function LSceneSelectBDY:lSelectItem(pSend)
    local index = pSend:getTag();
    local pImage = pSend:getChildByName('imgWaidi');
    local goods = self.tPretendData[index].pGoods;
    local pBDYIcon = pImage:getChildByName('imgWaix');
    local pSelectImage = pImage:getChildByName('imgXuanzhong');
    local pTitleImage = pImage:getChildByName('imgJishi');
    local isFree = self:lIsTrial(pImage:getTag());
    -- 装备中
    local pZB = pImage:getChildByName('imgWjzs');
    if (self.tPretendData[index].isBuy == true) or(isFree == true) then
        local isShow = false;
        if (self.pZBImage ~= nil) then
            self.pZBImage:setVisible(false);
            if (self.pZBImage == pZB) then
                -- 记录索引
                self.iZBIndex = index;
                self.isZB = false;
                self.pZBImage = nil;

                if (self.pXZEffect ~= nil) then
                    clscast(self.pXZEffect, 'CCNode'):removeFromParentAndCleanup(true);
                end

                self.pXZEffect = nil;

                if (self.pSelectImage ~= nil) then
                    self.pSelectImage:setVisible(false);
                end
                self.pSelectImage = nil;

                if (self.pTrialImage ~= nil) then
                    self.pTrialImage:setVisible(true);
                end
                self.pTrialImage = nil;

                self:setPropContent(0);
                return;
            end
            isShow = true;
        else
            isShow = true;
        end

        if (isShow == true) then
            -- 记录索引
            self.iZBIndex = index;
            pZB:setVisible(true);
            self.pZBImage = pZB;
            self.isZB = true;
            self:setPropContent(index);

            -- 选中
            if (self.pSelectImage ~= nil) then
                self.pSelectImage:setVisible(false);
            end
            self.pSelectImage = pSelectImage;
            pSelectImage:setVisible(true);


            --
            if (self.pTrialImage ~= nil) then
                self.pTrialImage:setVisible(true);
            end
            self.pTrialImage = nil;

            if isFree == true then
                self.pTrialImage = pTitleImage;
                pTitleImage:setVisible(false);
            end

            self:addEffect();
            clscast(pBDYIcon, 'ImageView'):addNode(clscast(self.pXZEffect, 'CCNode'), 102);
            clscast(self.pXZEffect, 'CCNode'):setPosition(CCPoint(2, -63));
        end
    else
        local pDNDAccount = g_lglobal:getAccount();
        local player = pDNDAccount:getPlayer();
        local playerLv = player:getPlayerCurLevel();
        local pretendLv = goods.level;
        if (pretendLv > playerLv) then
            local str = string.format(g_lglobal:getClientText("E_NOT_BUY_DBY_LV"), goods.name, pretendLv);
            DNDUiHelper:showMessage(str);
        else
            if (goods ~= nil) then
                self:playAutio(goods.showId);
            end
            self:lBuyBDYHint(pSend, index);
        end
    end

end

-- 购买道具提示
function LSceneSelectBDY:lBuyPropHint(pSend, index)
    if (self.tPretendData[index].iPropNum < 3) then
        self.pSelectItem = pSend;
        self:lBuyProp(index);
    end
end

-- 购买外装提示
function LSceneSelectBDY:lBuyBDYHint(pSend, index)
    self.pSelectItem = pSend;
    self:lBuyBDY(index);
end


-- 脱外装
function LSceneSelectBDY:lStripPretend(index, pretendId)
    local pData = LNetPlayerTakeOnEequipment.new();
    local uniqId = self.tPretendData[index].iUniqId;
    pData.iItemId = uniqId;
    pData.shopItemId = pretendId;
    pData.iItemMainType = ITEM_TYPE_PRETEND;
    lSend(pData, self, false);
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local pretendId = player:getSuitPretend();
    player:setSuitPretend(0);
    player:setAvatarId(player:getJobType());
    local str = string.format(g_lglobal:getClientText("E_DBY_VALIDITY"), self.tPretendData[index].pGoods.name)
    DNDUiHelper:showMessage(str, 2);
end

-- 设置外装的id
function LSceneSelectBDY:lSetBodyBDYId(isInto)
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local pretendId = player:getSuitPretend();
    local battGlobal = g_lglobal:getBattleGlobal();
    battGlobal:setIsTrialPretend(false);
    self.trialPretenId = 0;
    if (self.isExercise == true) and(self.iZBIndex > 0) and(isInto == true) then
        battGlobal:setIsTrialPretend(true);
        self.trialPretenId = self.tPretendData[self.iZBIndex].pGoods.id;
        return;
    end

    local send = function(id)
        local pData = LNetPlayerTakeOnEequipment.new();
        local uniqId = self.tPretendData[self.iZBIndex].iUniqId;
        pData.iItemId = uniqId;
        pData.shopItemId = id;
        pData.iItemMainType = ITEM_TYPE_PRETEND;
        lSend(pData, self, false);
    end

    if (self.iZBIndex > 0) then
        local id = self.tPretendData[self.iZBIndex].pGoods.id;
        if (pretendId ~= id) then
            if (self.isZB == true) then
                send(id);
                player:setSuitPretend(id);
                player:setAvatarId(id);
            else
                send(pretendId);
                player:setSuitPretend(0);
                player:setAvatarId(player:getJobType());
            end
        else
            if (self.isZB == false) then
                send(id);
                player:setSuitPretend(0);
                player:setAvatarId(player:getJobType());
            end
        end
    end

end

-- 购买外装
function LSceneSelectBDY:lBuyBDY(index)
    if (g_lglobal.pDBYClass == nil) then
        local pGotoParams = DNDGotoSceneParams:create();
        if (pGotoParams == nil) then return; end

        pGotoParams:setParamA(self.tPretendData[index].pGoods.id);
        self:lSetMainPalenShow(false);
        g_lglobal.pDBYClass = self;

        g_lglobal:lGotoScene(g_lglobal.SCENEID_BUYDRESS, pGotoParams)
    end
end

function LSceneSelectBDY:lBuyPropSend(index)
    local goods = self.tPretendData[index].pPropData;
    if (goods ~= nil) then
        local pData = LNetTimeLimitMallBuyItems.new();
        pData.iCount = 3;
        pData.iTemId = goods.id;
        pData.bShopType = 4;
        lSend(pData, self, true);
    end
end

function LSceneSelectBDY:lBuyProp(index)
    self:lSetMainPalenShow(false);
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_waitishi.json");
    if (pLayout ~= nil) then
        pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(pUILayer);
    pUILayer:setTag(1942);

    -- 道具图标
    local pIcon = pUILayer:getWidgetByName('imgT_R');
    local pKuang = pUILayer:getWidgetByName('imgBDJNkuang2');
    clscast(pKuang, 'ImageView'):loadTexture(UI_PATH_HUD .. "imgBDJNkuang2" .. ".png");
    pKuang:setVisible(true);

    -- 道具名字
    local pName = pUILayer:getWidgetByName('txtZi_0');

    -- 道具说明
    local pContent = pUILayer:getWidgetByName('txtZi');

    local goods = self.tPretendData[index].pGoods;
    local propGoods = self.tPretendData[index].pPropData;

    clscast(pIcon, 'ImageView'):setOpacity(0);
    clscast(pIcon, 'ImageView'):removeAllNodes();
    if (propGoods ~= nil) then
        local dressInfo = g_lglobal:getMyDressByItemId(goods.id);

        if (propGoods ~= nil) then
            clscast(pName, 'Label'):setText(propGoods.name);
        end

        local dressIcon = nil;
        if (dressInfo ~= nil) then
            dressIcon = DNDSkillIcon:create(goods.addition_skill_id, dressInfo.level, true);
        else
            dressIcon = DNDSkillIcon:create(goods.addition_skill_id, 1, true);
        end
        if (dressIcon ~= nil) then
            dressIcon:hideSkillBorder(true);
            clscast(pIcon, 'CCNode'):addNode(clscast(dressIcon, 'CCNode'));
        end
        local str = g_lglobal:getClientText("E_PROP") .. propGoods.item_desc;
        clscast(pContent, 'Label'):setText(str);
        pIcon:setVisible(true);
    end

    -- 价格
    local pPriceLabel = pUILayer:getWidgetByName('Label_24');
    local price = 0;
    for k, v in pairs(g_lglobal.tViewPrice) do
        if (v.shopItemId == propGoods.id) and(v.shop_type == 0) then
            price = v.costUseTickets;
            break;
        end
    end
    price = price * 3;
    clscast(pPriceLabel, 'Label'):setText(price);


    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local iMyDiam = player:getTickets();

    -- 动画---
    local pPanlen = pUILayer:getWidgetByName('imgDis');
    local ainmation = DNDAnimation:create(clscast(pPanlen, 'CCNode'));
    ainmation:easebackout();

    -- 回调---
    -- 3个
    local onBuyBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        if (price > iMyDiam) then
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_NOT_BUYPOWER"));
            return;
        end

        pSend:setTouchEnabled(false);
        pSend:setBright(false);
        local diam = iMyDiam - price;
        player:setTickets(diam);
        self:lBuyPropSend(index);

    end
    -- 免费
    local onGetBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setParamA(propGoods.id);
        pGotoParams:setTaskId(1);
        g_lglobal:lGotoScene(g_lglobal.SCENEID_MERGE, pGotoParams);

    end
    -- 关闭
    local onCloseBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        self:lSetMainPalenShow(true);
        clscast(self, 'CCNode'):removeChildByTag(1942, true);

    end

    -- 按钮---
    -- 3个
    local pBuyBtn = pUILayer:getWidgetByName('btnGoumai');
    if (pBuyBtn ~= nil) then
        pBuyBtn:setTouchEnabled(true);
        pBuyBtn:addTouchEventListener(onBuyBtn);
    end
    -- 免费
    local pGetBtn = pUILayer:getWidgetByName('btnMianfei');
    if (pGetBtn ~= nil) then
        pGetBtn:setTouchEnabled(true);
        pGetBtn:addTouchEventListener(onGetBtn);
    end
    -- close
    local pCloseBtn = pUILayer:getWidgetByName('btnClose');
    if (pCloseBtn ~= nil) then
        pCloseBtn:setName("btnClose");
        pCloseBtn:setTouchEnabled(true);
        pCloseBtn:addTouchEventListener(onCloseBtn);
    end
end


function LSceneSelectBDY:lOnNetRecv(buf)
    if (buf.iMainType == MAIN_TRATE) then
        if (buf.iSubType == TRATE_BuyPretendOk) then
            local index = self.pSelectItem:getTag();
            self.tPretendData[index].isBuy = true;
            self.tPretendData[index].iPropNum = buf.toolsItemNum;
            self.tPretendData[index].iUniqId = buf.iPretendId;
            self.tPretendData[index].leftTime = buf.leftTime;
            self:lSelectItem(self.pSelectItem);
            self:lRefItem(self.pSelectItem);
            self:lSetMainPalenShow(true);
        elseif (buf.iSubType == TRATE_BuyItemsOk) then
            local index = self.pSelectItem:getTag();
            self.tPretendData[index].iPropNum = buf.itemNum;
            self:lRefItem(self.pSelectItem);
            self:lSetMainPalenShow(true);
            clscast(self, 'CCNode'):removeChildByTag(1942, true);
        end
    end
end

function LSceneSelectBDY:lRefItem(pSend)
    local index = pSend:getTag();
    local pImage = pSend:getChildByName('imgWaidi');
    -- 外装
    local pBDYIcon = pImage:getChildByName('imgWaix');

    -- 道具
    local pPropIcon = pImage:getChildByName('imgT_R');
    local pKuang = pImage:getChildByName('imgBDJNkuang2');

    DNDUiHelper:removeColorGray(clscast(pBDYIcon, "ImageView"):getVirtualRenderer());
    DNDUiHelper:removeColorGray(clscast(pKuang, "ImageView"):getVirtualRenderer());

    local node = clscast(pPropIcon, "ImageView"):getNodeByTag(888);

    if (node ~= nil) then
        clscast(node, 'DNDSkillIcon'):setBright(true);
    end

    -- 数量
    local pNumImage = pImage:getChildByName('img9Cw');
    local pNumLabel = pNumImage:getChildByName('nlbShu');

    clscast(pNumLabel, 'LabelAtlas'):setStringValue(self.tPretendData[index].iPropNum);

    -- 购买
    local pBuyImage = pImage:getChildByName('imgJishi');
    pBuyImage:setVisible(false);

    local pBtn = pSend:getChildByName('btnBuy');
    pBtn:setEnabled(false);

    local goods = self.tPretendData[index].pGoods;
    if (goods ~= nil) then
        -- 星星
        local starParent = pImage:getChildByName('starParent');
        local star = pImage:getChildByName('imgStar1');
        self:lRefStraNum(goods.id, starParent, star);
    end

end

function LSceneSelectBDY:lOnExit()
    g_lglobal:lOnSceneExit(g_lglobal.SCENEID_SELECT_BDY);
    CC_SAFE_RELEASE(self.pUILayer);
    CC_SAFE_RELEASE(self.pItemTemplate);

    CC_SAFE_RELEASE(self.pLiftBtn);
    CC_SAFE_RELEASE(self.pRightBtn);

    CC_SAFE_RELEASE(self.effect);

    CC_SAFE_RELEASE(self.pSkillCent);
    CC_SAFE_RELEASE(self.pHeroImgae);
    CC_SAFE_RELEASE(self.pBDYname);


    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);
    self:removeNetEventListener(MAIN_TRATE, TRATE_BuyItemsOk);
    g_lglobal.pDBYClass = nil;

    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end

end

function LSceneSelectBDY:lAnimotion()
    local item = self.pUILayer:getWidgetByName('img9tishi2');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
    local item2 = self.pUILayer:getWidgetByName('img9tishi_zuo');
    local ainmation2 = DNDAnimation:create(clscast(item2, 'CCNode'));
    ainmation2:easebackout();


end

function LSceneSelectBDY:lSetMainPalenShow(isShow)
    local item = self.pUILayer:getWidgetByName('img9tishi2');
    local bodyItem = self.pUILayer:getWidgetByName('img9tishi_zuo');
    if (isShow == nil) then isShow = true; end
    item:setVisible(isShow);
    bodyItem:setVisible(isShow);
end


function LSceneSelectBDY:updateTeachVectorPos()
    if (self.iTeachStep == 0) then
        local m_teachVector = DNDUiHelper:createCCBEffect("XUI_jiantou.ccbi")
        m_teachVector = clscast(m_teachVector, 'DNDSprite')
        m_teachVector:playRepeat()
        m_teachVector:setTag(9999)
        local pCGBtn = self.pUILayer:getWidgetByName('btnChuang');
        if (pCGBtn ~= nil) then
            local btnPos = pCGBtn:getWorldPosition()
            local newPos = self._Layout:convertToNodeSpace(btnPos)
            m_teachVector:setPosition(newPos)
        end
        self._Layout:addNode(m_teachVector, 9999)

        self._teachVector = m_teachVector
        self.iTeachStep = self.iTeachStep + 1
    elseif (self.iTeachStep == 1) then
        -- 结束好友助战引导
        if (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FRIEND_FIGHTING) then
            g_lglobal:setTeachStep(g_lglobal.DEF_NEWTEACH_GUIDE_FRIEND_FIGHTING);
            g_lglobal:setOptionsTeachStep(1)
            -- 结束试练引导
        elseif (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_TRIALS_AWARD) then
            g_lglobal:setTeachStep(g_lglobal.DEF_NEWTEACH_GUIDE_TRIALS_AWARD);
            g_lglobal:setOptionsTeachStep(1)
        elseif (g_lglobal:getNewTeachStep() == g_lglobal.DEF_NEWTEACH_GUIDE_FRIEND_BOSS) then
            g_lglobal:setNewTeachStep(g_lglobal.DEF_NEWTEACH_GUIDE_PK_FRIEND_BOSS)
            g_lglobal:setOptionsTeachStep(1)
        end
    end
end

function LSceneSelectBDY:lInitPageDot(pageCount)
    local pPanlen = self.pUILayer:getWidgetByName('panelPageDot');
    local pBlackDot = self.pUILayer:getWidgetByName('imgDiandi');
    local pWhiteDot = self.pUILayer:getWidgetByName('imgDiandiCur');
    local width = clscast(pWhiteDot, 'ImageView'):getSize().width * 0.5;
    pPanlen = clscast(pPanlen, 'Layout');
    local x = pPanlen:getSize().width * 0.5 -(pageCount - 1) * width;

    for i = 1, pageCount do
        local dot = pBlackDot:clone();
        dot = clscast(dot, 'CCNode');
        pPanlen:addChild(dot);
        dot:setPosition(CCPoint(x +(i - 1) *(width * 2), 15));
    end

    local nowDot = clscast(pWhiteDot:clone(), 'CCNode');
    pPanlen:addChild(nowDot);
    nowDot:setPosition(CCPoint(x, 15));

    pBlackDot:setVisible(false);
    pWhiteDot:setVisible(false);
    return nowDot, x;
end

function LSceneSelectBDY:lRefPageDot(page)
    local width = clscast(self.nowDot, 'ImageView'):getSize().width;
    self.nowDot:setPosition(CCPoint(self.originX + page * width, 15));
end

function LSceneSelectBDY:lRefAtrr(pretendId)
    local tData = { 0, 0, 0, 0, 0 };
    local tAttr = { 0, 0, 0, 0, 0 };
    local ratio = 1;
    local goods = g_lglobal:getOriginalGoodsById(pretendId);
    if (goods ~= nil) then
        local dress = g_lglobal:getMyDressByItemId(pretendId);
        local isFree = false;
        if (self:lIsTrial(pretendId) == true) then
            isFree = true;
        end
        if (dress ~= nil) or(isFree == true) then
            local info = nil;
            local updateInfo = nil;
            if (isFree == true) then
                info = g_lglobal:getEquipmentAttrInfoSkin(g_lglobal.tConfig['trialPretendLevel'], goods.quality);
                updateInfo = g_lglobal:getUpdateStarData(g_lglobal.tConfig['trialPretendStar'], goods.quality);
            else
                info = g_lglobal:getEquipmentAttrInfoSkin(dress.level, goods.quality);
                updateInfo = g_lglobal:getUpdateStarData(dress.star, goods.quality);
            end
            if (info ~= nil) then
                tData = { };
                table.insert(tData, info.hp);
                table.insert(tData, info.defend);
                table.insert(tData, info.attack);
                table.insert(tData, info.crit);
                table.insert(tData, info.crit_rate);
            end
            if (updateInfo ~= nil) then
                ratio = updateInfo.iAttrRate;
            end
        end

        local itemIdA = g_lglobal:getBagGoodsItemIdByUniqId(dress.equiAUnqid);
        local itemIdB = g_lglobal:getBagGoodsItemIdByUniqId(dress.equiBUnqid);

        local goodsA = g_lglobal:getOriginalGoodsById(itemIdA);
        local goodsB = g_lglobal:getOriginalGoodsById(itemIdB);

        if (goodsA ~= nil) then
            local curLv = g_lglobal:getBagGoodsStarLvByUniqId(dress.equiAUnqid);
            local info = g_lglobal:getEquipmentAttrInfo2(curLv, goodsA.type, goodsA.quality);
            if (info ~= nil) then
                tAttr[1] = tAttr[1] + info.hp;
                tAttr[2] = tAttr[2] + info.defend;
                tAttr[3] = tAttr[3] + info.attack;
                tAttr[4] = tAttr[4] + info.crit;
                tAttr[5] = tAttr[5] + info.crit_rate;
            end
        end

        if (goodsB ~= nil) then
            local curLv = g_lglobal:getBagGoodsStarLvByUniqId(dress.equiBUnqid);
            local info = g_lglobal:getEquipmentAttrInfo2(curLv, goodsB.type, goodsB.quality);
            if (info ~= nil) then
                tAttr[1] = tAttr[1] + info.hp;
                tAttr[2] = tAttr[2] + info.defend;
                tAttr[3] = tAttr[3] + info.attack;
                tAttr[4] = tAttr[4] + info.crit;
                tAttr[5] = tAttr[5] + info.crit_rate;
            end
        end
    end

    for k, v in pairs(tData) do
        local str = 'panelAtrr' .. k;
        local node = self.pUILayer:getWidgetByName(str);
        if (node ~= nil) then
            local font = node:getChildByName('fntShengming');
            font = clscast(font, 'LabelBMFont');
            local add = node:getChildByName('imgJia');
            add = clscast(add, 'ImageView');
            local num = node:getChildByName('txtMyShenMingVal');
            num = clscast(num, 'LabelAtlas');
            local val = math.floor(v * ratio + tAttr[k]);

            if (val > 0) then
                DNDUiHelper:removeColorGray(add:getVirtualRenderer());
                DNDUiHelper:removeColorGray(font:getVirtualRenderer());
                DNDUiHelper:removeColorGray(num:getVirtualRenderer());
                num:setStringValue(val);
            else
                DNDUiHelper:addColorGray(add:getVirtualRenderer());
                DNDUiHelper:addColorGray(font:getVirtualRenderer());
                DNDUiHelper:addColorGray(num:getVirtualRenderer());
                num:setStringValue(0);
            end
        end
    end
end

function LSceneSelectBDY:lGetPretendState(time)

    local day = time / 86400;
    day = self:lMath(day);

    local h = time / 3600;
    h = math.floor(h);

    return day, h;
end

function LSceneSelectBDY:lMath(mum)
    if (mum < 1) then mum = 0; end
    local a, b = math.modf(mum);
    if (b > 0.5) then
        return a + 1;
    else
        return a;
    end
end


-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_SELECT_BDY] = LSceneSelectBDY;
-- endregion

-- endregion
