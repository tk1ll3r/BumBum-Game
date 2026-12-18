-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LSceneBossmapRoom = class('LSceneBossmapRoom', function()
    return clscast(clscast(DNDSceneBossmapRoom:scene(g_lglobal.SCENEID_BOSSMAPROOM), "CCNode"):getChildByTag(g_lglobal.SCENEID_BOSSMAPROOM), "DNDSceneBossmapRoom");
end )

local m = LSceneBossmapRoom;
m.curMapInfo = nil;
m.lUiLayer = nil;
m.tPlayerArea = { };

-- 初始化函数
function LSceneBossmapRoom:lInit()

end

function LSceneBossmapRoom:lOnNetRecv(buf)
    if buf.iMainType == MAIN_BOSSMAPROOM then
        if buf.iSubType == BOSSMAPROOM_EnterRoomOk then
            if #self.tPlayerArea <= 0 then
                self:lGetAreaPanlen();
            end
            self:lRefPlayerArea(buf);
        end
    end
end

-- 最小化回调
function LSceneBossmapRoom:lOnMinWaitBtnClick(roomId, playerNum, mapId, difficulty)
    g_lglobal.partyTable = { partyNum = playerNum, roomId = roomId, mapId = mapId, difficulty = difficulty };
    g_lgameLogic:AddNetEventListener(MAIN_BOSSMAPROOM, BOSSMAPROOM_GameQueueOk);
    g_lglobal.partyRemainingTime = -1;
end


function LSceneBossmapRoom:lOnEnter()
    g_lglobal.partyTable = { partyNum = 0, roomId = 0, mapId = 0, difficulty = 0 };

    self.lUiLayer = clscast(self:getUilayer(), "TouchGroup")

    self:lInitMapInfo();

    self.tPlayerArea = { };

    self:lInitPlayerArea();
end

function LSceneBossmapRoom:lInitPlayerArea()
    local run = function()
        if #self.tPlayerArea <= 0 then
            self:lGetAreaPanlen();
            for k, v in pairs(g_lglobal.tFbArea) do
                local site = v.iSiteNo + 1;
                local pPan = self.tPlayerArea[site];
                local pAreaIcon = _.getImageViewByName(pPan, 'imgFlag');
                local pAreaTitle = _.getLabelByName(pPan, 'txtFwq_2');

                local tAreaStr = string.split(v.sAreaId, '_')
                pAreaTitle:setText("(S" .. tAreaStr[2] .. ")")
                pAreaIcon:loadTexture(UI_PATH_FLAG .. v.sAreaCode .. '.png')
            end
        end
    end

    local pDelayTime = CCDelayTime:create(0.1)
    local pCallFunc = CCCallFunc:create(run)
    local arr = CCArray:create()
    arr:addObject(pDelayTime)
    arr:addObject(pCallFunc)
    local pSequence = CCSequence:create(arr)
    clscast(self, 'CCNode'):runAction(pSequence)
end

function LSceneBossmapRoom:lRefPlayerArea(buf)
    for k, v in pairs(buf.tPlayerId) do
        local site = buf.tSiteNo[k] + 1;
        local pPan = self.tPlayerArea[site];
        local pAreaIcon = _.getImageViewByName(pPan, 'imgFlag');
        local pAreaTitle = _.getLabelByName(pPan, 'txtFwq_2');

        local tAreaStr = string.split(buf.tAreaId[k], '_')
        pAreaTitle:setText("(S" .. tAreaStr[2] .. ")")
        pAreaIcon:loadTexture(UI_PATH_FLAG .. buf.tAreaCode[k] .. '.png')
    end
end

function LSceneBossmapRoom:lGetAreaPanlen()
    local pPane = self.lUiLayer:getWidgetByName('imgJuesedi0');
    pPane = pPane:getParent();
    for i = 0, 2 do
        local node = pPane:getChildByTag(i);
        node = clscast(node, "ImageView");
        table.insert(self.tPlayerArea, node);
    end
end

function LSceneBossmapRoom:lOnBackBtnClick(mapId)
    local mapInfo = g_lglobal:getMapInfoById(mapId);
    if (mapInfo ~= nil) then
        if (mapInfo.chapterType == DEF_CHAPTER_TYPE_CHRISTMAS) then
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASENTRANCE, nil, true);
            return true;
        elseif (mapInfo.chapterType == DEF_CHAPTER_TYPE_GUILPWAR) then
            g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_GULIDGVE, nil, true);
            return true;
        else
            g_lglobal:lGotoScene(g_lglobal.SCENEID_COPY, nil, true);
            return true;
        end
    end
    return false;
end

-- 初始化地图信息
function LSceneBossmapRoom:lInitMapInfo()
    -- 当前地图id
    local curMapId = self:getNetMapId();
    local mapInfo = g_lglobal:getMapInfoById(curMapId);
    if mapInfo ~= nil then

        if mapInfo.mapType == DEF_MAP_TYPE_BOSSMAP and mapInfo.chapterType == DEF_MAP_TYPE_BOSSMAP then
            -- 后台等待
            clscast(self.lUiLayer:getWidgetByName("btnMinWait"), "Button"):setScale(0);
            clscast(self.lUiLayer:getWidgetByName("imgMinWaitTip"), "ImageView"):setScale(0);
            clscast(self.lUiLayer:getWidgetByName("txtFBcishu"), "Label"):setVisible(true);
            clscast(self.lUiLayer:getWidgetByName("fntSycs"), "LabelBMFont"):setVisible(true);
        end
        -- 小地图
        -- 活动图panel
        local huoDongPanel = clscast(self.lUiLayer:getWidgetByName("panelHuodong"), "Layout");
        huoDongPanel:setVisible(false);
        -- 副本图panel
        local fubenPanel = clscast(self.lUiLayer:getWidgetByName("panelFubeng"), "Layout");
        fubenPanel:setVisible(false);

        -- 标题
        local mapTitle1 = clscast(self.lUiLayer:getWidgetByName("fntFbTitle"), "LabelBMFont");
        mapTitle1:setText(mapInfo.name);

        -- 后台等待
        local backgroundWaitBtn = clscast(self.lUiLayer:getWidgetByName("btnMinWait"), "Button");
        local waitTipImg = clscast(self.lUiLayer:getWidgetByName("imgMinWaitTip"), "ImageView");
        -- 描述
        local mapDescLab = clscast(self.lUiLayer:getWidgetByName("txtDtMiaShu"), "Label");

        if self:lIsHuoDong() then

            local imageIcon = _.getImageViewByName(huoDongPanel, 'imgWanted');
            local iconPh = string.gsub(mapInfo.icon, '.jpg', '.png');
            local mapPath = UI_PATH_COCOUINEW .. 'huodong/Christ/' .. iconPh;
            imageIcon:loadTexture(mapPath);

            local txtDesc = mapInfo.desc;
            local tText = string.split(txtDesc, '#');

            local name = _.getTextFieldByName(huoDongPanel, 'txtWantedName');
            name:setTouchEnabled(false);
            name:setText(tText[1]);
            mapDescLab:setText(tText[2]);

            huoDongPanel:setVisible(true);
            -- 隐藏后台等待
            backgroundWaitBtn:setScale(0);
            waitTipImg:setScale(0);
        else
            -- 小地图
            local smallMapImg = clscast(self.lUiLayer:getWidgetByName("imgDituPic"), "ImageView");
            local mapPath = UI_PATH_MAPICONNEW .. mapInfo.icon;
            smallMapImg:loadTexture(mapPath);
            fubenPanel:setVisible(true);
            mapDescLab:setText(mapInfo.desc);
        end

        -- 等级
        local mapLevelLab = clscast(self.lUiLayer:getWidgetByName("txtLevelValue"), "Label");
        mapLevelLab:setText(mapInfo.level);
        --        --剩余次数
        --        local freeTimes = clscast(self.lUiLayer:getWidgetByName("txtFBcishu"), "Label");
        --        freeTimes:setText(self.iCurFreeTime);
        -- 推荐战力
        local recomFightingLab = clscast(self.lUiLayer:getWidgetByName("txtTJZhanliValue"), "Label");
        -- 获取地图额外信息
        local curMapExtInfo = g_lglobal.lGetMapExtraInfo(mapInfo.id, self:getNetDifficulty());
        if curMapExtInfo ~= nil then
            recomFightingLab:setText(curMapExtInfo.recom_combat);
        end


    end

    -- 难度文本
    local difficultyLab = clscast(self.lUiLayer:getWidgetByName("txtGHnanduValue"), "Label");

    -- 难度
    if self:getNetDifficulty() == 1 then
        difficultyLab:setText(g_lglobal:getClientText("E_GUILDBATTLE_DIFFICULT1"));
        --        self:selectMapLevel(0);
    elseif self:getNetDifficulty() == 2 then
        --        self:selectMapLevel(1);
        difficultyLab:setText(g_lglobal:getClientText("E_GUILDBATTLE_DIFFICULT2"));
    elseif self:getNetDifficulty() == 3 then
        --        self:selectMapLevel(2);
        difficultyLab:setText(g_lglobal:getClientText("E_GUILDBATTLE_DIFFICULT3"));
    elseif self:getNetDifficulty() == 4 then
        --        self:selectMapLevel(3);
        difficultyLab:setText(g_lglobal:getClientText("E_DIFFICULT_CHASM"));
    end

end

-- 判断是否是活动
function LSceneBossmapRoom:lIsHuoDong()
    local iMapId = self:getNetMapId();
    local mapInfo = g_lglobal:getMapInfoById(iMapId);
    if mapInfo ~= nil then
        if mapInfo.mapType == DEF_MAP_TYPE_BOSSMAP and mapInfo.chapterType == DEF_CHAPTER_TYPE_CHRISTMAS then
            return true;
        end
    end
    return false;
end

-- 获取房间座位个数
function LSceneBossmapRoom:lGetSeatNumByMapId(mapId)
    local seatNum = 2;
    -- 默认是三个

    local mapInfo = g_lglobal:getMapInfoById(mapId);
    if mapInfo ~= nil then
        self.curMapInfo = mapInfo;
        if mapInfo.battleModel == 0 then
            -- 默认的组队模式
            seatNum = 3;
        elseif mapInfo.battleModel == 1 then
            --            if mapInfo.number == 1 then
            --            end

            -- 对战模式
            seatNum = 2;
        end

    end

    return seatNum;
end

function LSceneBossmapRoom:lIsCanStartGame()
    local isCanStart = true;

    if self.curMapInfo ~= nil then
        if self.curMapInfo.battleModel == 1 then
            -- 战斗模式需要两个人
            if self:getRoomPlayerCount() < 2 then
                isCanStart = false;
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_BOSSMAP_ROOM_NOT_READY"));
            end
        end
    end

    return isCanStart;
end

function LSceneBossmapRoom:lRefPaoPao(paopaoArr)
    paopaoArr = clscast(paopaoArr, 'CCArray');
    local tempArr = CCArray:create();
    local count = paopaoArr:count();
    for i = 0, count - 1 do
        local paopao = clscast(paopaoArr:objectAtIndex(i), 'DNDMsgPaoPao');
        if paopao then
            local hero = clscast(paopao:getCharacter(), 'DNDCharacter');
            if hero then
                local isHave = false;
                local playerId = hero:getPlayerId();
                for k, v in pairs(g_lglobal.tFbArea) do
                    if k == playerId and paopao:getTag() == v.iSiteNo then
                        isHave = true;
                        break;
                    end
                end

                if isHave == false then
                    tempArr:addObject(paopao);
                end
            end
        end
    end

    for i = tempArr:count() -1, 0, -1 do
        paopaoArr:removeObject(tempArr:objectAtIndex(i));
        local node = clscast(tempArr:objectAtIndex(i), 'CCNode');
        node:removeFromParentAndCleanup(true);
    end

end

function LSceneBossmapRoom:lSetPaopaoSeat(paopao, seat)
    local node = clscast(paopao, "DNDMsgPaoPao");
    node:setTag(seat);
end

function LSceneBossmapRoom:lOnExit()

end 

LSceneList[g_lglobal.SCENEID_BOSSMAPROOM] = LSceneBossmapRoom;


-- endregion
