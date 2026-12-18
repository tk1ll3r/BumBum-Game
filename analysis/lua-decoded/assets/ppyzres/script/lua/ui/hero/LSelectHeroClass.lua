-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/10
-- 此文件由[BabeLua]插件自动生成
LSelectHeroClass = class("LSelectHeroClass", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_PRETEND), "CCNode"):getChildByTag(g_lglobal.SCENEID_PRETEND), "DNDScene");
end );

local m = LSelectHeroClass;
m.pUILayer = nil;


m._pItemTemplate = nil;
m._tPretendData = nil;

m._pSelectItem = nil;
m._selectImage = nil;
m._selectEquip = nil;
m._selectEffect = nil;

m._allStarNum = 0;

m._pHeroInfo = nil;
m._pHeroStar = nil;
m._pHeroName = nil;
m._pHeroSkill = nil;
m._pHeroImage = nil;
m.tMsgUuid = { };
m.uuId = 0;
m.tTableRedDot = { };
m.tTableNumLabel = { };
m.pHeroInfoBtn = nil; -- 详细属性按钮
m.pChangeTeamBtn = nil; -- 调整队伍按钮
-- m.pHeroInfoPanel = nil; --详细属性面板
-- m.pHeroInfoPanelBg = nil; --详细属性背景
m.iCurPretendId = -1;   -- 当前选中的外装id

m.pZhanHunHelpBtn = nil;


function LSelectHeroClass:lInit()
    self._pItemTemplate = nil;
    self._tPretendData = nil;

    self._pSelectItem = nil;
    self._selectImage = nil;
    self._selectEquip = nil;
    self._selectEffect = nil;

    self._allStarNum = 0;

    self._pHeroInfo = nil;
    self._pHeroStar = nil;
    self._pHeroName = nil;
    self._pHeroSkill = nil;
    self._pHeroImage = nil;

    return self:lInitData('UI_wai_zhuye03');
end


-- 初始化ui  传json 的名字
function LSelectHeroClass:lInitData(name)
    self.sCocosJsonName = name;
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/" .. name .. ".json");
    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);

    self:lInitClone();

    return false;
end

-- 全局属性
function LSelectHeroClass:lInitClone()
    self._pItemTemplate = self.pUILayer:getWidgetByName('item');
    self._pHeroInfo = self.pUILayer:getWidgetByName('panelHeroInfo');
    self._pHeroStar = self.pUILayer:getWidgetByName('panelHeroStar');
    self._pHeroName = self.pUILayer:getWidgetByName('imgHeroName');
    self._pHeroSkill = self.pUILayer:getWidgetByName('imgHeroSkill');
    self._pHeroImage = self.pUILayer:getWidgetByName('img9tishi_zuo');
    self.pHeroInfoBtn = clscast(self.pUILayer:getWidgetByName('btnShuxing'), 'Button');
    self.pChangeTeamBtn = clscast(self.pUILayer:getWidgetByName('btnTiaozheng'), 'Button');
    self.pZhanHunHelpBtn = clscast(self.pUILayer:getWidgetByName('btnHelpZH'), 'Button');
    --    self.pHeroInfoPanelBg = self.pUILayer:getWidgetByName('panelHeroInfoBg');
    --    self.pHeroInfoPanelBg:setScale(0);
    --    self.pHeroInfoPanel = self.pUILayer:getWidgetByName('imgXiangxi');
    --    self.pHeroInfoPanel:setVisible(false);
    -- 详细信息点击回调
    local onHeroInfoBtnClick = function(pSened, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        -- 新手引导屏蔽期它时装的点击事件
        if (self.teachGoodsId ~= nil) then
            return;
        end
        self:lOpenHeroInfoPanel();
    end
    self.pHeroInfoBtn:addTouchEventListener(onHeroInfoBtnClick);
    self.pHeroInfoBtn:setTouchEnabled(true);


    -- 详细信息点击回调
    local onZhanHunBtnClick = function(pSened, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        -- 战斗魂帮助点击回调
        self:lOnZhanHunBtnClick();
    end
    self.pZhanHunHelpBtn:addTouchEventListener(onZhanHunBtnClick);
    self.pZhanHunHelpBtn:setTouchEnabled(true);

    -- 调整队伍按钮点击
    local onChangeTeamBtnClick = function(pSened, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        -- 穿戴时装引导
        local newTeachStep = g_lglobal:getNewTeachStep()
        if (g_lglobal:getIsNewMustTeach() and
            g_lglobal:getOptionsTeachStep() == 2
            and self.teachElement ~= nil) then
            --            local pNode = clscast(self.teachElement, 'CCNode')
            if newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION then
                self._Layout:removeNodeByTag(9999);
            end
        end

        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setTaskId(1);
        pGotoParams:setParamC(1);
        g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD_SELECTHERO, pGotoParams);
    end
    self.pChangeTeamBtn:addTouchEventListener(onChangeTeamBtnClick);
    self.pChangeTeamBtn:setTouchEnabled(true);

    --    --背景点击回调
    --    local onBgClick = function(pSened, iType)
    --        if (iType ~= TOUCH_EVENT_ENDED) then return; end

    --        self:lCloseHeroInfoPanel();
    --    end

    --    self.pHeroInfoPanelBg:addTouchEventListener(onBgClick);
    --    self.pHeroInfoPanelBg:setTouchEnabled(true);


end


function LSelectHeroClass:lOnEnter()

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgZizhiRank.plist");

    self._pHeroStar:setVisible(false);
    self:lToucBtn();
    local run = function()
        local dressInfo = g_lglobal:getMyDressData();
        g_lglobal.pSysMessge:unsubscribe(self.uuId);
        self.uuId = 0;

        local callback = function()
            g_lglobal.pSysMessge:unsubscribe(self.uuId);
            self.uuId = 0;
            self:lLoadHeroInfo();
            self:lOnEnterSon();
        end

        if (dressInfo ~= nil) then
            callback();
            self:lCheckDressData();
        else
            g_lglobal.isCheckDress = true;
            -- 监听消息--
            self.uuId = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_GETMYDRESSOK, callback);
            table.insert(self.tMsgUuid, self.uuId);
        end
    end

    -- 监听消息
    self.uuId = g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_ALLBAGDATA, run);
    table.insert(self.tMsgUuid, self.uuId);
    g_lglobal:getAccount():getBagData();

    local callback2 = function()
        -- 刷新技能数量显示
        self:lRefAllSkillNum();
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_UPDATEBAGCACHE, callback2));


    local msgCallback = function()
        -- 刷新我的战队
        self:lLoadHeroInfo();
    end

    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_INTOBATTLE, msgCallback));
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_CHOOSEDRESSCLOSE, msgCallback));

end


function LSelectHeroClass:lInitYield()
    -- 这个函数已经在LSelectHeroScene.lua中重写

end

function LSelectHeroClass:lCheckDressData()
    if (g_lglobal.isCheckDress == true) then return; end

    local tData = self:lFindBDYData();
    local count = 0;
    local zhLevel = 0;
    local zz = 0;
    local level = 0;
    local star = 0;

    for k, v in pairs(tData) do
        if (v.isBuy == true) then
            local dress = g_lglobal:getMyDressByItemId(v.iItemId);
            if (dress ~= nil) then
                star = dress.star + star;
                level = dress.level + level;
                count = count + 1;
                zhLevel = dress.pretendStrengthenLevel + zhLevel;
                zz = dress.iQuailty + zz;
            end
        end
    end

    local pData = LNetCheckPlayerPretend.new()
    pData.totalNum = count;
    pData.totalZh = zhLevel;
    pData.totalZZ = zz;
    pData.totalLevel = level;
    pData.totalStars = star;

    lSend(pData, self, false);

    g_lglobal.isCheckDress = true;

end

function LSelectHeroClass:lOnExit()
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    self:lOnExitSon();


end

function LSelectHeroClass:lOnEnterSon()

end

function LSelectHeroClass:lOnExitSon()

end

function LSelectHeroClass:lOnNetRecv(buf)

end

function LSelectHeroClass:lToucBtn()
    local onBtnArifact = function(pSened, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        -- 新手引导屏蔽期它时装的点击事件
        if (self.teachGoodsId ~= nil) then
            return;
        end

        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setBackSceneId(g_lglobal.SCENEID_PRETEND);
        g_lglobal:lGotoScene(g_lglobal.SCENEID_ARTIFACT, pGotoParams);
    end

    if (btnArtifact ~= nil) then
        btnArtifact:setTouchEnabled(true);
        btnArtifact:addTouchEventListener(onBtnArifact);
    end

    local lodingTxtPre = self._pHeroImage:getChildByName('Image_16');
    local txt = _.getLabelByName(lodingTxtPre, 'Label_20');
    txt:setText(g_lglobal:getClientText("E_SYSTEM_LOADING"));

end

------------------------------------------ 外装信息 --------------------------------------


-- 获取所有外装数据
function LSelectHeroClass:lGetAllPretendData()

    if (self._tPretendData == nil) then
        self._tPretendData = self:lFindBDYData();
    end

    return self._tPretendData;

end

-- 获取一个外装数据
function LSelectHeroClass:lGetPretendData(pretendId)
    if (self._tPretendData == nil) then
        self:lGetAllPretendData();
    end

    for k, v in pairs(self._tPretendData) do
        if (v.iItemId == pretendId) then
            return v;
        end
    end

    return nil;
end

-- 设置一个外装数据
function LSelectHeroClass:lSetPretendData(pretendId, tData)
    if (self._tPretendData == nil) then
        self:lGetAllPretendData();
    end

    for k, v in pairs(self._tPretendData) do
        if (v.iItemId == pretendId) then
            v = tData;
            break;
        end
    end
end

-- 找到外装的数据
function LSelectHeroClass:lFindBDYData()
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local sex = player:getPlayerSex();
    local job = player:getJobType();
    local iType = ITEM_TYPE_PRETEND;

    local tBuyData = { };
    local tData1 = { };
    local tData2 = { };
    local star = 0;
    len = g_lglobal:getOriginalNum();
    for i = 0, len - 1 do
        local goods = g_lglobal:getOriginalGoodsIndex(i);
        if (goods ~= nil) then
            if (goods.type == iType) then
                if (goods.role == job) or(goods.role == 0) then
                    if (goods.sex == sex) or(goods.sex == 2) then

                        local t = { };
                        t.iItemId = goods.id;
                        t.iPropId = goods.ref_item_id;
                        t.sort = goods.sort_index;
                        t.iPropNum = pDNDAccount:getBagGoodsNumByShopId(goods.ref_item_id);

                        local dress = g_lglobal:getMyDressByItemId(goods.id);
                        if (dress ~= nil) then
                            if (dress.leftTime ~= 0) then
                                t.isBuy = true;
                                t.iUniqId = dress.uniqId;
                                if (dress.leftTime == -1) then
                                    star = star + dress.star;
                                end
                            else
                                t.isBuy = false;
                                t.iUniqId = dress.uniqId;
                            end
                        else
                            t.isBuy = false;
                            t.iPropNum = pDNDAccount:getBagGoodsNumByShopId(goods.ref_item_id);
                            t.iUniqId = 0;
                        end

                        if (t.isBuy == true) then
                            table.insert(tData1, t);
                        else
                            if (self:lCountIsGetPretned(t.iItemId) == true) then
                                table.insert(tBuyData, t);
                            else
                                table.insert(tData2, t);
                            end
                        end

                    end
                end
            end
        else
            break;
        end
    end
    self._allStarNum = star;

    local comps = function(a, b)
        return a.sort < b.sort;
    end

    table.sort(tBuyData, comps);
    table.sort(tData1, comps)
    table.sort(tData2, comps)

    for k, v in pairs(tData1) do
        table.insert(tBuyData, v);
    end

    for k, v in pairs(tData2) do
        table.insert(tBuyData, v);
    end

    return tBuyData;
end

-- 是否可以获取外装
function LSelectHeroClass:lCountIsGetPretned(pretendId)
    local goods = g_lglobal:getOriginalGoodsById(pretendId);
    if (goods) then
        local info = g_lglobal:getUpdateStarData(1, goods.quality, goods.type);
        if info ~= nil then
            local itemId = info.iItemId;
            local itemNum = info.iItemNum;
            local num = g_lglobal:getAccount():getBagLastNumByItemId(itemId);
            if (num >= itemNum) then
                return true;
            end
        end
    end

    return false;
end

-- 点击卡片英雄回调 -- 非继承
function LSelectHeroClass:lOnHeroIconCallback_parent(pretendId)
    self:lOnHeroIconCallback(pretendId);
end

-- 点击卡片英雄回调 --继承
function LSelectHeroClass:lOnHeroIconCallback(pretendId)

end

-- 点击加道具按钮 -- 非继承
function LSelectHeroClass:lonBuyPropHint_parent(propId)
    self:lOnBuyPropHint(propId);
end

-- 点击加道具按钮 -- 继承
function LSelectHeroClass:lOnBuyPropHint(propId)

end

-- 加选中的特效
function LSelectHeroClass:lAddEffectLoop(node, tag)
    -- clscast(pBDYIcon, 'ImageView'):addNode(clscast(self.pXZEffect, 'CCNode'), 102);
    -- clscast(self.pXZEffect, 'CCNode'):setPosition(CCPoint(2, -63));
    return effect;
end

-- 获取选择的Item
function LSelectHeroClass:lGetSelectItem()
    return self._pSelectItem;
end

-- 去掉上一个item 的选中效果
function LSelectHeroClass:lRemoveItemEffect()

    if (self._selectImage ~= nil) then
        self._selectImage:setVisible(false);
        self._selectImage = nil;
    end

    if (self._selectEquip ~= nil) then
        self._selectEquip:setVisible(false);
        self._selectEquip = nil;
    end

    if (self._selectEffect ~= nil) then
        local node = self._selectEffect:getParent();

        if (node ~= nil) then
            node = clscast(node, 'CCNode');
            if (node:getNodeByTag(999) ~= nil) then
                node:removeNodeByTag(999);
            else
                clscast(self._selectEffect, 'CCNode'):removeFromParentAndCleanup(true);
            end
        else
            clscast(self._selectEffect, 'CCNode'):removeFromParentAndCleanup(true);
        end
        self._selectEffect = nil;
    end
end


function LSelectHeroClass:lCreateItem(tData)

    local item = self._pItemTemplate:clone();
    local goods = g_lglobal:getOriginalGoodsById(tData.iItemId);
    if (goods == nil) then return item; end
    -- 我的外装数据
    local dressInfo = g_lglobal:getMyDressByItemId(goods.id);

    local pImage = item:getChildByName('imgWaidi');
    -- 外装
    local pBDYIcon = pImage:getChildByName('imgWaix');
    clscast(pBDYIcon, 'ImageView'):loadTexture(UI_PATH_ICON .. goods.icon);
    pBDYIcon:setVisible(true);
    -- 道具
    local pPropIcon = pImage:getChildByName('imgT_R');
    pPropIcon:setVisible(true);
    local pKuang = pImage:getChildByName('imgBDJNkuang2');
    pKuang:setTouchEnabled(true);
    pKuang:setVisible(true);
    -- 数量
    local pNumImage = pImage:getChildByName('img9Cw');
    local pNumLabel = pNumImage:getChildByName('nlbShu');
    pNumLabel:setTag(tData.iItemId);
    table.insert(self.tTableNumLabel, pNumLabel)

    -- item 回调
    local onItem = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        -- 新手引导屏蔽期它时装的点击事件
        if (self.teachGoodsId ~= nil and self.teachGoodsId ~= goods.id) then
            return;
        end

        self:lOnHeroIconCallback_parent(goods.id);
    end

    pBDYIcon:addTouchEventListener(onItem);
    pBDYIcon:setTouchEnabled(true);
    pPropIcon:setTouchEnabled(true);
    clscast(pPropIcon, 'ImageView'):removeAllNodes();

    local propId = goods.ref_item_id;
    local propGoods = g_lglobal:getOriginalGoodsById(propId);

    if (propGoods ~= nil) then
        local str = propGoods.icon;
        local iLabelIndex = string.find(str, ".jpg");
        local icon = string.sub(str, 1, iLabelIndex - 1);
        clscast(pKuang, 'ImageView'):loadTexture(UI_PATH_HUD .. "imgBDJNkuang2" .. ".png");

        clscast(pNumLabel, 'LabelAtlas'):setStringValue(tData.iPropNum);
        pNumImage:setVisible(true);
        pKuang:setVisible(true);

        clscast(pPropIcon, 'ImageView'):setOpacity(0);


        local level = 1;
        if (dressInfo ~= nil) then
            level = dressInfo.level;
        end

        local dressIcon = DNDSkillIcon:create(goods.addition_skill_id, level, true);

        if (dressIcon ~= nil) then
            dressIcon:hideSkillBorder(true);
            clscast(pPropIcon, 'ImageView'):addNode(clscast(dressIcon, 'CCNode'), 1, 888);

            if (tData.iPropNum <= 0) then
                dressIcon:setBright(false);
                DNDUiHelper:addColorGray(clscast(pKuang, "ImageView"):getVirtualRenderer());
            end
        end
        pPropIcon:setVisible(true);
        pPropIcon:setTouchEnabled(true);

    end

    --    -- 装备中,选中
    --    local pDNDAccount = g_lglobal:getAccount();
    --    local player = pDNDAccount:getPlayer();
    --    local pretendId = player:getSuitPretend();

    --    local pSelectImage = pImage:getChildByName('imgXuanzhong');
    --    if (pretendId == goods.id) then
    --        pSelectImage:setVisible(true);
    --        self._pSelectItem = item;
    --        self._selectImage = pSelectImage;
    --        self._selectEffect = self:lAddEffectLoop(node, 999);
    --    end

    -- 资质
    local infoQualImg = _.getImageViewByName(item, 'imgZiZhiRank');

    if dressInfo ~= nil then
        local iconName = g_lglobal:lGetQualificationByLevel(dressInfo.iQuailty);
        infoQualImg:loadTexture(iconName, UI_TEX_TYPE_PLIST);
        infoQualImg:setVisible(true);
    else
        infoQualImg:setVisible(false);
    end

    local pImagLv = pImage:getChildByName('imgLv');
    local pImagHeroName = pImage:getChildByName('imgHeroName');

    if (tData.isBuy == false) then
        DNDUiHelper:addColorGray(clscast(pBDYIcon, "ImageView"):getVirtualRenderer());
        pImagLv:setVisible(false);
    else
        --[[  start
        --新手引导穿戴时装
        --created 15.7.22 mw
        --]]
        local newTeachStep = g_lglobal:getNewTeachStep()
        if (self.teachElement == nil and g_lglobal:getIsNewMustTeach() and g_lglobal:getOptionsTeachStep() == 2) then

            if newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION then
                self.teachElement = self.pChangeTeamBtn;
                --                self.teachGoodsId = goods.id;
            elseif (newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_UPGRADE) then
                local teachHeroUniqId = self:lGetTeachHeroUniqId();

                if teachHeroUniqId == -1 then
                    -- 如果没有满足条件的英雄就直接结束教学
                    g_lglobal:setOptionsTeachStep(0);
                else
                    self.teachElement = item;
                    self.teachGoodsId = goods.id;
                end

            elseif (newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_UPGRADE2) then
                self.teachElement = item;
                self.teachGoodsId = goods.id;
            elseif newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_ZIZHI then
                local teachHeroUniqId = self:lGetTeachHeroUniqId();

                if teachHeroUniqId == -1 then
                    -- 如果没有满足条件的英雄就直接结束教学
                    g_lglobal:setOptionsTeachStep(0);
                else
                    if tData.iUniqId == teachHeroUniqId then
                        self.teachElement = item;
                        self.teachGoodsId = goods.id;
                    end
                end
            elseif newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_ADAMWAR then
                local teachHeroUniqId = self:lGetTeachHeroUniqId();
                if teachHeroUniqId == -1 then
                    -- 如果没有满足条件的英雄就直接结束教学
                    g_lglobal:setOptionsTeachStep(0);
                else
                    if tData.iUniqId == teachHeroUniqId then
                        self.teachElement = item;
                        self.teachGoodsId = goods.id;
                    end
                end
            end
        end
        -- end
    end

    local dress = g_lglobal:getMyDressByItemId(tData.iItemId);
    if (dress ~= nil) then
        local pLv = pImagLv:getChildByName('nlbShu');
        clscast(pLv, 'LabelAtlas'):setStringValue(dress.level);

        local timeTitle = pImage:getChildByName('titleTime');
        if (dress.leftTime > 0) then
            local day, h = self:lGetPretendState(dress.leftTime);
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

    end

    local parentNode = pImage:getChildByName('starparent');
    local starNode = pImage:getChildByName('imgStar1');
    self:lRefStraNum(goods.id, parentNode, starNode);


    local redDot = _.getImageViewByName(item, 'Image_red');
    redDot:setTag(tData.iItemId);

    if (self:lCountRedDot(tData.iItemId) == true) then
        redDot:setVisible(true);
    else
        redDot:setVisible(false);
    end
    table.insert(self.tTableRedDot, redDot);
    return item;
end
-- 刷新所有外装技能数量
function LSelectHeroClass:lRefAllSkillNum()
    if (table.getn(self.tTableNumLabel) == 0) then
        return;
    end
    local len = table.getn(self.tTableNumLabel);
    for i = 1, len do
        local iTag = self.tTableNumLabel[i]:getTag();
        local pDress = g_lglobal:getMyDressByItemId(iTag);
        if (pDress ~= nil) then
            local iNum = pDress.toolsCount;
            clscast(self.tTableNumLabel[i], 'LabelAtlas'):setStringValue(iNum);
        end
    end

end
-- 刷新所有红点
function LSelectHeroClass:lRefAllRedDot()
    if (table.getn(self.tTableRedDot) == 0) then
        return;
    end
    for i = 1, table.getn(self.tTableRedDot) do
        if (self:lCountRedDot(self.tTableRedDot[i]:getTag()) == true) then
            self.tTableRedDot[i]:setVisible(true);
        else
            self.tTableRedDot[i]:setVisible(false);
        end
    end
end

function LSelectHeroClass:lCountRedDot(pretendId)
    local dress = g_lglobal:getMyDressByItemId(pretendId);
    local isShow1 = false;
    local isShow2 = false;

    if (dress) then
        local count = 0;
        if (dress.cycleTime > 0) then
            count = math.floor(dress.genTime / dress.cycleTime);
        end
        if count > 0 then isShow1 = true; end
    end

    if (g_lglobal:getAccount():countPretendRedDot(pretendId) == true) then
        isShow2 = true;
    end

    if (isShow1 == true) or(isShow2 == true) then
        return true;
    end

    return false;
end


function LSelectHeroClass:lGetPretendState(time)

    local day = time / 86400;
    day = self:lMath(day);

    local h = time / 3600;
    h = math.floor(h);

    return day, h;
end

function LSelectHeroClass:lMath(mum)
    if (mum < 1) then mum = 0; end
    local a, b = math.modf(mum);
    if (b > 0.5) then
        return a + 1;
    else
        return a;
    end
end


------------------------------------------ 玩家信息 --------------------------------------

-- 打开玩家信息面板
function LSelectHeroClass:lOpenHeroInfoPanel()
    --    cclog("lOpenHeroInfoPanel click!!");


    --    clscast(self.pHeroInfoPanel, 'CCNode'):stopAllActions();

    --    self.pHeroInfoPanel:setVisible(true);
    --    self.pHeroInfoPanel:setPosition(ccp(-460, -28));
    --    self.pHeroInfoPanelBg:setScale(1);

    --    self.pHeroInfoBtn:setTouchEnabled(false);

    --    local aniCallBack = function()
    --        self.pHeroInfoBtn:setTouchEnabled(true);
    --    end


    --    local move = CCMoveTo:create(0.2, ccp(-200, -28));
    --    local pCallFunc = CCCallFunc:create(aniCallBack);
    --    local arr = CCArray:create();
    --    arr:addObject(move);
    --    arr:addObject(pCallFunc);
    --    local pSequence = CCSequence:create(arr);


    --    clscast(self.pHeroInfoPanel, 'CCNode'):runAction(pSequence);

    --    local adamWarLayer = LDNDSceneAdamWar.new();
    --    adamWarLayer:lSetPertendId(18101);
    --    clscast(self, 'CCNode'):addChild(clscast(adamWarLayer, 'CCNode'), 999);


    local pretendInfoLayer = LDNDScenePretendInfo.new();
    pretendInfoLayer:lSetPertendId(self.iCurPretendId);
    clscast(self, 'CCNode'):addChild(clscast(pretendInfoLayer, 'CCNode'), 999);

end

----关闭玩家信息面板
-- function LSelectHeroClass:lCloseHeroInfoPanel()
--    clscast(self.pHeroInfoPanel, 'CCNode'):stopAllActions();

--    self.pHeroInfoPanel:setVisible(true);
--    self.pHeroInfoPanel:setPosition(ccp(-200, -28));
----    self.pHeroInfoPanelBg:setScale(0);

--    self.pHeroInfoBtn:setTouchEnabled(false);

--    local aniCallBack = function()
--        self.pHeroInfoBtn:setTouchEnabled(true);
--        self.pHeroInfoPanel:setVisible(false);
--    end


--    local move = CCMoveTo:create(0.2, ccp(-460, -28));
--    local pCallFunc = CCCallFunc:create(aniCallBack);
--    local arr = CCArray:create();
--    arr:addObject(move);
--    arr:addObject(pCallFunc);
--    local pSequence = CCSequence:create(arr);

--    clscast(self.pHeroInfoPanel, 'CCNode'):runAction(pSequence);
-- end

-- 加载我的战队
function LSelectHeroClass:lInitMyTeam()
    local teamPanel = self.pUILayer:getWidgetByName('imgZhandui');

    local tTeamIds = g_lglobal:lGetGuildFightTeamIds();

    local pretendIds = { };
    for i = 1, #tTeamIds do
        if tTeamIds[i] ~= -1 then
            table.insert(pretendIds, tTeamIds[i]);
        end
    end

    -- item 回调
    local onHeroItemClick = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        local curSelect = clscast(pSend, 'ImageView');

        --        -- 新手引导屏蔽期它时装的点击事件
        --        if (self.teachGoodsId ~= nil and self.teachGoodsId ~= goods.id) then
        --            return;
        --        end

        local pretendId = curSelect:getTag();
        if self.iCurPretendId ~= pretendId then
            self:lRefHreoInfo(pretendId);
        end
        -- 更新选中
        self:lRefreshSelectItem();
    end


    -- 我的战队人数
    local heroLen = #pretendIds;
    for i = 1, 3 do
        local pHeroIcon = _.getImageViewByName(teamPanel, "imgHeroIcon" .. i);
        pHeroIcon:setOpacity(0);
        pHeroIcon:setTouchEnabled(false);
        pHeroIcon:removeNodeByTag(999);
        if i <= heroLen then
            local itemId = pretendIds[i];
            if itemId == 0 then
                local myIcon = DNDUiHelper:createMyHeadImage();

                if myIcon ~= nil then
                    pHeroIcon:setTag(itemId);
                    pHeroIcon:addTouchEventListener(onHeroItemClick);
                    pHeroIcon:setTouchEnabled(true);
                    pHeroIcon:setVisible(true);
                    clscast(myIcon, 'CCNode'):setTag(999);
                    pHeroIcon:addNode(clscast(myIcon, 'CCNode'));
                end
            else
                local dress = g_lglobal:getMyDressByItemId(itemId);
                if dress ~= nil then
                    local pGoods = DNDGoods:createPretendGoods(itemId, dress.star, false);

                    pHeroIcon:setTag(itemId);
                    pHeroIcon:addTouchEventListener(onHeroItemClick);
                    pHeroIcon:setTouchEnabled(true);
                    pHeroIcon:setVisible(true);
                    clscast(pGoods, 'CCNode'):setTag(999);
                    pHeroIcon:addNode(clscast(pGoods, 'CCNode'));
                end
            end
        else
            pHeroIcon:setVisible(false);
        end
    end

    if heroLen > 0 then
        -- 如果有战队获取默认选中第一个
        self:lRefHreoInfo(pretendIds[1]);
    else
        -- 如果没有默认选中装扮
        local pDNDAccount = g_lglobal:getAccount();
        local player = pDNDAccount:getPlayer();
        local pretendId = player:getSuitPretend();
        self:lRefHreoInfo(pretendId);
    end

    -- 更新选中
    self:lRefreshSelectItem();

end

-- 更新选中按钮高亮
function LSelectHeroClass:lRefreshSelectItem()
    local teamPanel = self.pUILayer:getWidgetByName('imgZhandui');

    for i = 1, 3 do
        local pHeroIcon = _.getImageViewByName(teamPanel, "imgHeroIcon" .. i);
        local pIconLineBoder = _.getImageViewByName(pHeroIcon, "imgXuanzhong");
        local pretendId = pHeroIcon:getTag();
        if self.iCurPretendId == pretendId then
            pIconLineBoder:setVisible(true);
        else
            pIconLineBoder:setVisible(false);
        end
    end
end

-- 加载英雄数据
function LSelectHeroClass:lLoadHeroInfo()
    --    -- 装备中,选中
    --    local pDNDAccount = g_lglobal:getAccount();
    --    local player = pDNDAccount:getPlayer();
    --    local pretendId = player:getSuitPretend();
    --    self:lRefHreoInfo(pretendId);
    -- 初始化我的战队
    self:lInitMyTeam();
end

-- 刷新英雄数据
function LSelectHeroClass:lRefHreoInfo(pretendId)

    self.iCurPretendId = pretendId;

    local tData = self:lGetPretendData(pretendId);

    if (tData == nil) then tData = { iPropId = 0 }; end

    self:lRefSumStraNum(self._allStarNum);
    self:lRefHeroArtt(pretendId);

    if (CCDirector:sharedDirector():isLowDev() == true) then
        self:lRefHeroPretend(pretendId, 1.55);
    else
        self:lRefHeroPretend(pretendId, 0.65);
    end

    self:lRefHeroProp(pretendId, tData.iPropId);

    self:lRefHeroName(pretendId);

end

-- 刷新外装的英雄之星
function LSelectHeroClass:lRefSumStraNum(num)
    local pNumText = self._pHeroStar:getChildByName('nlbHeroStars2');
    clscast(pNumText, 'LabelAtlas'):setStringValue(num);
    self._pHeroStar:setVisible(true);
end 

-- 刷新英雄的属性
function LSelectHeroClass:lRefHeroArtt(pretendId)
    local tData = { 0, 0, 0, 0, 0 };
    local tAttr = { 0, 0, 0, 0, 0 };
    local tZhAttr = { 0, 0, 0, 0, 0 };
    -- 战魂属性
    local tMyAttr = { 0, 0, 0, 0, 0 };
    -- 本体属性
    local ratio = 1;
    local goods = g_lglobal:getOriginalGoodsById(pretendId);
    local dress = g_lglobal:getMyDressByItemId(pretendId);
    local allPertendRate = 0;
    -- 总属性转化

    -- 主面板资质
    local qualPanel = clscast(self.pUILayer:getWidgetByName('PanelZizhi'), 'Layout');
    local pNoHeroPanel = clscast(self.pUILayer:getWidgetByName('PanelNohero'), 'Layout');
    pNoHeroPanel:setVisible(true);

    -- 如果是本体隐藏资质信息
    if pretendId == 0 then
        qualPanel:setScale(0);
        pNoHeroPanel:setScale(1);
    else
        qualPanel:setScale(1);
        pNoHeroPanel:setScale(0);
    end

    -- 战力
    local pFightPraent = self.pUILayer:getWidgetByName('imgHeroName');
    local pFight = _.getImageViewByName(pFightPraent, 'txtMyZhanliVal');

    if pretendId == 0 then
        -- 本体
        clscast(pFight, 'LabelAtlas'):setStringValue(g_lglobal:getAccount():getPlayer():getPlayerFighting());
    else
        -- 英雄
        if (goods ~= nil) and(dress ~= nil) then
            clscast(pFight, 'LabelAtlas'):setStringValue(g_lglobal:getAccount():getMyPretendFight(dress.itemId));
        else
            clscast(pFight, 'LabelAtlas'):setStringValue(0);
        end
    end

    -- 读取资质
    if goods ~= nil then
        local mainQualImg = _.getImageViewByName(qualPanel, 'imgZizhiRank');

        if dress ~= nil then
            local iconName = g_lglobal:lGetQualificationByLevel(dress.iQuailty);
            mainQualImg:loadTexture(iconName, UI_TEX_TYPE_PLIST);
            mainQualImg:setVisible(true);

            -- 主面板总资质
            local mainAllQualLab = _.getLabelByName(qualPanel, 'LabelZizhiVal');

            -- 获取资质系数
            local zizhiInfo = g_lglobal:getUpdateStarData(dress.iQuailty, goods.quality, g_lglobal.tConstant.ITEM_TYPE_APTITUDE);
            local iAptitudeRate = 1;
            if zizhiInfo ~= nil then
                iAptitudeRate = zizhiInfo.iAttrRate;
            end

            -- 资质属性
            local tQualLab = { };
            local allQualVal = 0;
            -- 总资质


            local addHp = math.floor(goods.add_hp * iAptitudeRate);
            local addAttack = math.floor(goods.add_attack * iAptitudeRate);
            local addDefend = math.floor(goods.add_defend * iAptitudeRate);
            local addCrit = math.floor(goods.add_crit * iAptitudeRate);
            local addCritRate = math.floor(goods.add_crit_rate * iAptitudeRate);

            allQualVal = allQualVal + addHp;
            allQualVal = allQualVal + addAttack;
            allQualVal = allQualVal + addDefend;
            allQualVal = allQualVal + addCrit;
            allQualVal = allQualVal + addCritRate;

            mainAllQualLab:setText('(' .. allQualVal .. ')');

        else
            mainQualImg:setVisible(false);
        end

    end

    if (goods ~= nil) and(dress ~= nil) then
        -- 星级转化率
        local pAttr = g_lglobal:getUpdateStarData(dress.star, goods.quality, goods.type);
        -- 转化率
        local starRate = 0;
        if pAttr ~= nil then
            starRate = pAttr.hp / 100;
        end

        allPertendRate = allPertendRate + starRate;

        -- 主面板星级转化lab
        local mainStarRateLab = _.getLabelByName(qualPanel, 'LabelZhuanhuaVal');
        mainStarRateLab:setText(starRate .. '%');

        -- 战魂属性转化比例
        --        local infoZhRateLab = _.getLabelByName(self.pHeroInfoPanel, 'txtZHRateValue');
        local mainZhRateLab = _.getLabelByName(qualPanel, 'txt03ZhuanhuaTips');
        local zhLevel = g_lglobal:getDressZhLevel(goods.id);
        if zhLevel < 0 then
            zhLevel = 0;
        end
        local zhInfo = g_lglobal:getZhInfoByPretnedIdAndLevel(goods.id, zhLevel);
        if zhInfo ~= nil then
            --            infoZhRateLab:setText((zhInfo.iAttrRate / 100) .. '%');
            mainZhRateLab:setText((zhInfo.iAttrRate / 100) .. '%');

            allPertendRate = allPertendRate +(zhInfo.iAttrRate / 100);
        end

    end

end

-- 刷新英雄外装
function LSelectHeroClass:lRefHeroPretend(pretendId, delayTimes)
    local pImageTemp = self._pHeroImage:getChildByName('Image_16');
    pImageTemp:setVisible(true);
    local pHeroIcon = self._pHeroImage:getChildByName('juese');
    pHeroIcon = clscast(pHeroIcon, 'ImageView');
    pHeroIcon:setOpacity(0);

    clscast(self, 'CCNode'):stopAllActions();

    pHeroIcon:removeAllNodes();
    self.hero = nil;

    local build = function()
        pHeroIcon:setVisible(true);
        pHeroIcon:setOpacity(0);
        pImageTemp:setVisible(false);

        self.hero = DNDHero:BuildHero(self:buildHeroData(pretendId));
        if self.hero ~= nil then
            clscast(self.hero, 'CCNode'):setScale(1.15);
            pHeroIcon:addNode(clscast(self.hero, 'CCNode'), 100, 114);
        end
    end

    local pDelayTime = CCDelayTime:create(delayTimes);
    local pCallFunc = CCCallFunc:create(build);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);

    -- 星星
    local parentNode = self._pHeroImage:getChildByName('imgStars');
    local starNode = self._pHeroImage:getChildByName('imgStar1');
    self:lRefStraNum(pretendId, parentNode, starNode);

end

-- 刷新英雄的星星
function LSelectHeroClass:lRefStraNum(pretendId, parentNode, starNode)

    local imgParentStars = clscast(parentNode, 'ImageView');
    imgParentStars:removeAllNodes();
    imgParentStars:removeAllChildren();
    local imagStar = clscast(starNode, 'ImageView');
    imagStar:setVisible(true);
    if (pretendId <= 0) then
        imgParentStars:setVisible(false);
        imagStar:setVisible(false);
        return;
    end

    local star = 0;

    local dress = g_lglobal:getMyDressByItemId(pretendId);

    if (dress ~= nil) then
        star = dress.star;
        if (dress.leftTime > 0) then
            imagStar:loadTexture(UI_NORMAL_PATH .. 'imgXing4.png');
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
    if (star == 0) then imgParentStars:setVisible(false); end
end

function LSelectHeroClass:buildHeroData(pretendId)
    local pDNDAccount = g_lglobal:getAccount();
    local info = pDNDAccount:getBuildHeroInfo();
    local iSkinId = 0;
    local zhLevel = 0;
    local dressData = g_lglobal:getMyDressByItemId(pretendId);
    if (dressData ~= nil) then
        iSkinId = dressData.iSkinId;
        zhLevel = dressData.pretendStrengthenLevel;
    end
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
    info.pretendId = pretendId;
    info.zhLevel = zhLevel;
    info.skinId = iSkinId;

    if g_lglobal:lGetWingIsFly(win) == true then
        info.randEffect:push_back(DNDHero.DEF_FLOAT_POSE);
        info.randEffect:push_back(DNDHero.DEF_FLY_NORMAL);
        info.hasWing = true;
        info.mode = DEF_HERO_MODE_E;
    else
        info.randEffect:push_back(DNDHero.DEF_STANDING);
        info.randEffect:push_back(DNDHero.DEF_POSE);
        info.hasWing = false;
        info.mode = DEF_HERO_MODE_A;
    end

    return info;
end

-- 刷新道具信息
function LSelectHeroClass:lRefHeroProp(pretendId, propId)

    local dress = g_lglobal:getMyDressByItemId(pretendId);
    --    local title1 = self._pHeroInfo:getChildByName('panelTeji');
    --    local title2 = self._pHeroInfo:getChildByName('panelTeji2');
    if (dress == nil) or(propId <= 0) then
        self._pHeroSkill:setVisible(false);
        self._pHeroSkill:setScale(0);
        --        title1:setVisible(false);
        --        title2:setVisible(true);
        return;
    else
        self._pHeroSkill:setVisible(true);
        self._pHeroSkill:setScale(1);
        --        title1:setVisible(true);
        --        title2:setVisible(false);
    end


    local pPropIcon = self._pHeroSkill:getChildByName('imgT_R');
    pPropIcon:setVisible(true);
    local pKuang = self._pHeroSkill:getChildByName('imgBDJNkuang2');
    pKuang:setVisible(true);
    --    local pPropName = self._pHeroSkill:getChildByName('labJNname');
    --    local pPropContent = self._pHeroSkill:getChildByName('labJNMS');

    clscast(pPropIcon, 'ImageView'):setOpacity(0);
    clscast(pPropIcon, 'ImageView'):removeAllNodes();
    local tData = self:lGetPretendData(pretendId);
    local propGoods = g_lglobal:getOriginalGoodsById(propId);
    local goods = g_lglobal:getOriginalGoodsById(pretendId);

    if (propGoods ~= nil) and(goods ~= nil) and(tData ~= nil) then

        local dressInfo = g_lglobal:getMyDressByItemId(pretendId);
        local level = 1;
        if (dressInfo ~= nil) then
            level = dressInfo.level;
        end

        local dressIcon = DNDSkillIcon:create(goods.addition_skill_id, level, true);

        clscast(pKuang, 'ImageView'):loadTexture(UI_PATH_HUD .. "imgBDJNkuang2" .. ".png");

        if (dressIcon ~= nil) then
            dressIcon:hideSkillBorder(true);
            if dress.star < 2 then
                clscast(dressIcon, 'DNDSkillIcon'):setBright(false);
                DNDUiHelper:addColorGray(clscast(pKuang, "ImageView"):getVirtualRenderer());
            else
                DNDUiHelper:removeColorGray(clscast(pKuang, "ImageView"):getVirtualRenderer());
            end
            clscast(pPropIcon, 'CCNode'):addNode(clscast(dressIcon, 'CCNode'), 1, 888);
            clscast(dressIcon, 'CCNode'):setScale(0.8);
        end
        pPropIcon:setVisible(true);

        local str = propGoods.icon;
        local iLabelIndex = string.find(str, ".jpg");
        local icon = string.sub(str, 1, iLabelIndex - 1);

    end

end

-- 刷新名字信息
function LSelectHeroClass:lRefHeroName(pretendId)

    local pText = clscast(self._pHeroName:getChildByName('HeroName'), 'Label');
    local pNode = self._pHeroName:getChildByName('img9di');
    local pLevel = clscast(pNode:getChildByName('nlbShu'), 'LabelAtlas');

    if (pretendId < 0) then
        self._pHeroName:setVisible(false);
        return;
    end

    self._pHeroName:setVisible(true);

    if pretendId == 0 then
        -- 本体
        pText:setText(g_lglobal:getAccount():getPlayer():getPlayerName());
        pLevel:setStringValue(g_lglobal:getAccount():getPlayer():getPlayerCurLevel());
    else
        -- 是英雄
        local goods = g_lglobal:getOriginalGoodsById(pretendId);

        if (goods == nil) then return; end


        pText:setText(goods.name);


        local dress = g_lglobal:getMyDressByItemId(pretendId);
        if (dress ~= nil) then
            pLevel:setStringValue(dress.level);
        end
    end
end

function LSelectHeroClass:lOnZhanHunBtnClick()
    local pGotoParams = DNDGotoSceneParams:create();
    pGotoParams:setParamA(11);
    g_lglobal:lGotoScene(g_lglobal.SCENEID_PKBOOSEXPLAIN, pGotoParams);
    cclog('onZhanHunBtnClick');
end

-- 获取新手引导的英雄uniqId
function LSelectHeroClass:lGetTeachHeroUniqId()
    local tHeroData = self:lGetAllPretendData();
    -- 已购买的英雄
    local tBuyData = { };
    -- 排序的数据
    local tSortData = { };

    local newTeachStep = g_lglobal:getNewTeachStep();

    for k, v in pairs(tHeroData) do
        if (v.isBuy == true) then
            -- 获取已经获得的英雄
            if newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_ZIZHI then
                if self:lCheckHasWater(v.iItemId) == true then
                    table.insert(tBuyData, v);
                end
            elseif newTeachStep == g_lglobal.DEF_NEWTEACH_GUIDE_FASHION_ADAMWAR then
                local dress = g_lglobal:getMyDressByItemId(v.iItemId);
                if dress ~= nil then
                    if dress.star >= g_lglobal.tConfig.tZHOpenStar then
                        table.insert(tBuyData, v);
                    end
                end

            else
                table.insert(tBuyData, v);
            end

        end
    end
    -- 去掉材料不足的英雄



    -- 获取英雄数据
    for k, v in pairs(tBuyData) do
        local pData = v;
        local goods = g_lglobal:getOriginalGoodsById(pData.iItemId);
        if (goods ~= nil) then
            -- 我的外装数据
            local dressInfo = g_lglobal:getMyDressByItemId(goods.id);
            if dressInfo ~= nil then
                pData.sortStar = dressInfo.star;
                pData.sortQuailty = dressInfo.iQuailty;
                pData.sortZhLevel = g_lglobal:getDressZhLevel(goods.id);
                pData.sortLevel = dressInfo.level;
                table.insert(tSortData, pData);
            end
        end
    end

    -- 排序
    local sortFunc = self:lTeachHeroSort();
    table.sort(tSortData, sortFunc);

    if #tSortData > 0 then
        return tSortData[1].iUniqId;
    else
        return -1;
    end
end

-- 判断圣水是否足够
function LSelectHeroClass:lCheckHasWater(iItemId)
    local has = false;

    -- 判断圣水是否足够
    local goods = g_lglobal:getOriginalGoodsById(iItemId);
    local dressInfo = g_lglobal:getMyDressByItemId(goods.id);
    if goods ~= nil and dressInfo ~= nil then
        local info = g_lglobal:getUpdateStarData(dressInfo.iQuailty + 1, goods.quality, g_lglobal.tConstant.ITEM_TYPE_APTITUDE);
        if info ~= nil then
            local num = g_lglobal:getAccount():getBagLastNumByItemId(info.iItemId);
            if num >= info.iItemNum then
                -- 圣水不足
                has = true;
            end
        end
    end

    return has;
end

function LSelectHeroClass:lTeachHeroSort(a, b)
    return function(a, b)
        local ret;
        -- 星级
        local aStar = tonumber(a.sortStar);
        local bStar = tonumber(b.sortStar);
        -- 资助
        local aQuailty = tonumber(a.sortQuailty);
        local bQuailty = tonumber(b.sortQuailty);
        -- 战魂
        local aZh = tonumber(a.sortZhLevel);
        local bZh = tonumber(b.sortZhLevel);
        -- 等级
        local aLevel = tonumber(a.sortLevel);
        local bLevel = tonumber(b.sortLevel);

        if aStar == bStar then
            if aQuailty == bQuailty then
                if aZh == bZh then
                    ret = aLevel > bLevel;
                else
                    ret = aZh > bZh;
                end
            else
                ret = aQuailty > bQuailty;
            end
        else
            ret = aStar > bStar;
        end

        return ret;
    end
end

-- endregion
