-- region LDNDSceneMail.lua
-- Author : Administrator
-- Date   : 2014/12/3

LSceneSelectActor = class("LSceneSelectActor", function()
    return clscast(clscast(SceneSelectActor:scene(g_lglobal.SCENEID_SELECTACTOR), "CCNode"):getChildByTag(g_lglobal.SCENEID_SELECTACTOR), "SceneSelectActor");
end );

local m = LSceneSelectActor;

m.m_LUIlayer = nil;
m.m_cacheActorListData = nil;
m.m_selectActorItemTmp = nil;
m.createActorBtn = nil;
-- 最大创建玩家个数
m.m_maxCreatAcotrCount = 4;
m.m_curSelectIndex = -1;

-- 当前玩家个数
m.m_curPlayerCount = 0;

-- 英雄
m.tHero = { };

--
m.index = 0;

-- 声音id
m.musicId = 0;

-- 初始化函数
function LSceneSelectActor:lInit()
    self.tHero = { };
    self.index = 0;
    self.musicId = 0;
    -- 获取列表数据
    self.m_cacheActorListData = clscast(g_lglobal:getCacheRoleActorList(), "AccountSendRoleActorList");

    if (g_lglobal.tConstant.DEBUG == true) then
        local playerNames = self.m_cacheActorListData:getPlayerName();
        self:enterGame(playerNames[0]);
        return false;
    end
end

function LSceneSelectActor:lOnEnter()
    -- 注册回调
    self:setEndMoveCallback(self:lMoveEndCallback());

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgXJ4.plist");

    self.m_LUIlayer = clscast(self:getSceneUIlayer(), "TouchGroup");

    -- 玩家个数
    local playerNames = self.m_cacheActorListData:getPlayerName();
    self.m_curPlayerCount = playerNames:size();

    -- cclog(self.m_curPlayerCount);

    -- 角色选择item
    self.m_selectActorItemTmp = clscast(self:getSelectActorItem(), "Button");
    self.m_selectActorItemTmp:setVisible(false);
    self.m_selectActorItemTmp:setTouchEnabled(false);
    self.createActorBtn = clscast(self:getCreateActorItem(), "Button");
    self.createActorBtn:setVisible(false);
    self.createActorBtn:setTouchEnabled(false);

    -- 返回按钮
    local backBtn = clscast(self.m_LUIlayer:getWidgetByName("btnBack"), "Button");
    backBtn:addTouchEventListener(self:backBtnClick());

    -- 进入游戏按钮
    local enterBtn = clscast(self.m_LUIlayer:getWidgetByName("btnQue01"), "Button");
    enterBtn:addTouchEventListener(self:enterGameBtnClick());

    -- 创建角色选择列表
    self:buildSelectItem();
end

function LSceneSelectActor:lOnExit()

end 
 
function LSceneSelectActor:buildSelectItem()
    if (self.m_cacheActorListData ~= nil) then

        -- 获取滑动层
        local listviewActor = clscast(self.m_LUIlayer:getWidgetByName("ListViewXuan"), "ListView");


        local playerCount = self.m_curPlayerCount;

        -- 玩家名称
        local playerNames = self.m_cacheActorListData:getPlayerName();

        -- 玩家等级
        local playerLevels = self.m_cacheActorListData:getPlayerLevel();

        -- 职业
        local playerJob = self.m_cacheActorListData:getPlayerJob();

        -- cclog("test vector:" .. testVec:size());

        -- 创建列表
        for i = 0, playerCount - 1 do
            local listItemTmp = self.m_selectActorItemTmp:clone();
            listItemTmp:setVisible(true);
            listItemTmp:setTouchEnabled(true);

            listItemTmp:setTag(i);

            -- 选中背光
            local lightBg = clscast(UIHelper:seekWidgetByName(listItemTmp, "imgZsx_x"), "ImageView");
            -- lightBg:setVisible(false);
            -- if i == self.m_curSelectIndex then
            --    lightBg:setVisible(true);
            -- end

            -- 名称
            local nameLab = clscast(UIHelper:seekWidgetByName(listItemTmp, "txtZi"), "Label");
            nameLab:setText(playerNames[i]);
            -- 等级
            local levelLab = clscast(UIHelper:seekWidgetByName(listItemTmp, "nlbjinbi"), "LabelAtlas");
            levelLab:setStringValue(playerLevels[i]);
            -- 职业
            local jobImg = clscast(UIHelper:seekWidgetByName(listItemTmp, "imgZYlogo"), "ImageView");
            if playerJob[i] == 1 then
                jobImg:loadTexture("imgJlogo.png", 1);
            elseif playerJob[i] == 2 then
                jobImg:loadTexture("imgQlogo.png", 1);
            elseif playerJob[i] == 3 then
                jobImg:loadTexture("imgZlogo.png", 1);
            elseif playerJob[i] == 4 then
                jobImg:loadTexture("imgBlogo.png", 1);
            end

            listItemTmp:addTouchEventListener(self:selectBtnClick());

            listviewActor:pushBackCustomItem(listItemTmp);
        end


        -- 如果小于最大创建玩家个数，添加创建按钮
        if (playerCount < self.m_maxCreatAcotrCount) then
            local createBtn = clscast(self.createActorBtn:clone(), "Button");
            createBtn:setVisible(true);
            createBtn:setTouchEnabled(true);

            local createFunc = self:createBtnClick();
            createBtn:addTouchEventListener(self:createBtnClick());

            listviewActor:pushBackCustomItem(createBtn);
        end

        -- 创建动画
        self:buildHeroAnimation();

        -- 默认选中
        self:tabActorIndex(self:getPreLoadHeroName());



    end
end

-- 创建角色回调
function LSceneSelectActor:createBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            g_lglobal:loadNameStruct();
            g_lglobal:lGotoScene(g_lglobal.SCENEID_CREATEACTOR, nil);
        end
    end
end

-- 返回按钮点击回调
function LSceneSelectActor:backBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            -- g_lglobal:lGotoScene(g_lglobal.SCENEID_CHOOSEACCOUNT, nil);
            g_lglobal:lCallJavaSdkFun(6, "SDK-logout");

            g_lglobal:gotoFirstScene();
        end
    end
end

-- 角色选择按钮回调
function LSceneSelectActor:selectBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local curSelect = clscast(pSender, "Button");
            self:tabActorIndex(curSelect:getTag());
        end
    end
end

-- 进入游戏点击回调
function LSceneSelectActor:enterGameBtnClick()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            local curSelect = clscast(pSender, "Button");

            -- 玩家名称
            local playerNames = self.m_cacheActorListData:getPlayerName();
            local curSelectIndex = self.m_curSelectIndex;
            self:enterGame(playerNames[curSelectIndex]);

            curSelect:setTouchEnabled(false);
            curSelect:setBright(false);
        end
    end
end


-- 切换角色选择
function LSceneSelectActor:tabActorIndex(index)

    if self.m_curSelectIndex == index then
        return;
    end

    self.m_curSelectIndex = index;

    -- 玩家个数
    local playerCount = self.m_curPlayerCount;
    -- 获取滑动层
    local listviewActor = clscast(self.m_LUIlayer:getWidgetByName("ListViewXuan"), "ListView");

    for i = 0, playerCount - 1 do
        local selectItem = clscast(listviewActor:getItem(i), "Button");
        local lightBg = clscast(UIHelper:seekWidgetByName(selectItem, "imgZsx_x"), "ImageView");
        if i == index then
            lightBg:setVisible(true);
        else
            lightBg:setVisible(false);
        end

    end

    self:onTabSelectCallBack(index);
    self.index = index;
    local pMusic = DNDAudioManager:shareAudio();
    pMusic:StopSound(self.musicId);
end

function LSceneSelectActor:lMoveEndCallback()
    return function()
        local k = self.index + 1;
        local pHero = self.tHero[k];
        if (pHero ~= nil) then
            local info = clscast(pHero, 'DNDHero'):getRoleInfo();
            if (info ~= nil) then
                local pMusic = DNDAudioManager:shareAudio();
                pMusic:StopSound(self.musicId);
                self.musicId = pMusic:PlaySound(info.vSoundBeSelect);
            end
        end
    end
end

-- 初始化角色动画
function LSceneSelectActor:buildHeroAnimation()
    -- 玩家个数
    local playerCount = self.m_curPlayerCount;

    -- 装备信息
    local suitHead = self.m_cacheActorListData:getSuitHead();
    local suitFace = self.m_cacheActorListData:getSuitFace();
    local suitBody = self.m_cacheActorListData:getSuitBody();
    local suitWeapon = self.m_cacheActorListData:getSuitWeapon();
    local suitPretend = self.m_cacheActorListData:getSuitPretend();
    local skinId = self.m_cacheActorListData:getSkinId();
    local battleSpiritsLv = self.m_cacheActorListData:getBattleSpiritsLv();
    local suitWing = self.m_cacheActorListData:getSuitWing();
    local playerJob = self.m_cacheActorListData:getPlayerJob();

    for i = 0, playerCount - 1 do
        local heroAniBg = clscast(self.m_LUIlayer:getWidgetByName("imgjuese0" ..(i + 1)), "ImageView");
        heroAniBg:setVisible(true);



        -- 创建角色
        local pDNDAccount = g_lglobal:getAccount();
        local info = self:getBuildHeroInfo();
        local wingId = suitWing[i];
        info.accessories:clear();
        info.accessories:push_back(suitHead[i]);
        info.accessories:push_back(suitFace[i]);
        info.accessories:push_back(suitBody[i]);
        info.accessories:push_back(suitWeapon[i]);
        info.accessories:push_back(suitPretend[i]);
        info.accessories:push_back(wingId);
        info.isWearPretend = suitPretend[i] > 0;
        info.name = "";
        info.sex = 0;
        info.role = playerJob[i];
        info.pretendId = suitPretend[i];
        info.skinId = skinId[i];
        info.zhLevel = battleSpiritsLv[i];

        if g_lglobal:lGetWingIsFly(wingId) == true then
            info.hasWing = true;
            info.mode = DEF_HERO_MODE_E;
        else
            info.hasWing = false;
            info.mode = DEF_HERO_MODE_A;
        end

        local accessories = info.accessories;
        local pHero = clscast(LDNDHero:lBuildHero(info), "CCNode");

        if pHero ~= nil then
            pHero:setScale(1.5);
            pHero:setPositionY(20);
            heroAniBg:addNode(pHero);
            table.insert(self.tHero, pHero);
        end
    end

end

-- 获取上一次登录角色
function LSceneSelectActor:getPreLoadHeroName()
    local preIndex = 0;
    local preName = DNDUiHelper:getStringForKey("Default_name");

    -- 玩家名称
    local playerNames = self.m_cacheActorListData:getPlayerName();
    local playerCount = self.m_curPlayerCount;

    if preName ~= "" then
        for i = 0, playerCount - 1 do
            if playerNames[i] == preName then
                preIndex = i;
            end
        end
    end

    return preIndex;
end


-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_SELECTACTOR] = LSceneSelectActor;
-- endregion
