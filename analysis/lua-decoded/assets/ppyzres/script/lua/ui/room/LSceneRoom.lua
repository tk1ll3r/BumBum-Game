-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成
LSceneRoom = class("LSceneRoom", function()
    return clscast(clscast(LSceneRoom:scene(g_lglobal.SCENEID_PVP_ROOM), "CCNode"):getChildByTag(g_lglobal.SCENEID_PVP_ROOM), "LSceneRoom");
end );

m = LSceneRoom;
m.lpUILayer = nil;
m.lpUILayerTips = nil;
m.curRoomModeId = -1;

-- 初始化函数
function LSceneRoom:lInit()
    cclog("lInit");
    self:AddNetEventListener(MAIN_ROOM, ROOM_MakePairOk);
end


function LSceneRoom:lOnNetRecv(buf)
    if buf.iMainType == MAIN_ROOM then
        if buf.iSubType == ROOM_MakePairOk then
            cclog("ROOM_MakePairOk");
            local curRoomModeId = g_lglobal:getAccount():getCurRoomModeId();

            -- 房间类型
            local curRoomInfo = LSceneHall:getHallRoomInfoById(curRoomModeId);
            if curRoomInfo ~= nil then
                g_lglobal.tConfig.sceneModel = curRoomInfo.scene_model;
                g_lglobal:getPlanConfig().sceneModel = curRoomInfo.scene_model;
            end

            -- 获取缓存索引
            local cacheIndex = LSceneHall:getCacheIndexById(curRoomModeId);
            if cacheIndex ~= -1 then
                -- 次数减一
                g_lglobal.tHallListCache.tTreetimes[cacheIndex] = g_lglobal.tHallListCache.tTreetimes[cacheIndex] -1;
            end
        end
    end
end                                                                                 
    
-- 获取UI节点
function LSceneRoom:lGetUiLayer()
    local pUiLayer = nil;
    local items = clscast(clscast(self, 'CCNode'):getChildren(), 'CCArray')
    for i = 1, items:count() do
        local item = clscast(items:objectAtIndex(i - 1), 'CCNode')
        if (item ~= nil) then
            pUiLayer = clscast(item, 'TouchGroup');
            break;
        end
    end

    return pUiLayer;
end
                                                                             
function LSceneRoom:lOnExit()

end 
                                                                                                                              
function LSceneRoom:lOnEnter()
    self.lpUILayer = self:lGetUiLayer();
    local isOpenRobotImg = self.lpUILayer:getWidgetByName("imgNoCPU");
    isOpenRobotImg:setVisible(false);
    self.curRoomModeId = g_lglobal:getAccount():getCurRoomModeId();
    local currRooModeInfo = g_lglobal.lGetHallRoomInfoById(self.curRoomModeId)
    g_lglobal:lGetBattleGlobal():lSetBattleModeType(currRooModeInfo.type)
    self:lResetBackBtn(self.lpUILayer)

    -- 地图
    local mapImage = self.lpUILayer:getWidgetByName("imgDtSmallBg")
    mapImage = clscast(mapImage, 'ImageView')
    local mapInfo = g_lglobal:getMapInfoById(g_lglobal.iPvpRoomMapId)
    if mapInfo then
        local path = UI_NORMAL_PATH .. 'ditu/small/' .. mapInfo.mapCode .. '.jpg'
        mapImage:loadTexture(path)
    end

    -- 邀请按钮
    if currRooModeInfo.type == g_lglobal.tConstant.PVP_MODE_TYPE_INDIS then
        local inviteTmp = self.lpUILayer:getWidgetByName("imgPlayerInviteTmp")
        local inviteBtn = _.getButtonByName(inviteTmp, 'btnYq')
        local inviteBtnFnt = _.getLabelBMFontByName(inviteBtn, 'BitmapLabel_9')
        inviteBtn:setTouchEnabled(false)
        inviteBtnFnt:setVisible(false)
    end
end 

-- 重置返回按钮
function LSceneRoom:lResetBackBtn(lpUILayer)
    local onBtn = function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        self:removeNetEventListener(MAIN_ROOM, ROOM_QuitRoomOK)

        local pData = LNetRoomQuitRoom.new()
        pData.iOldSeat = -1
        lSend(pData, self, true)

        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setTaskId(-101)
        g_lglobal:lGotoScene(g_lglobal.SCENEID_PVP, pGotoParams)
    end
    local btn = lpUILayer:getWidgetByName("btnBack");
    btn:addTouchEventListener(onBtn)
end                                                                                














-------------- 暂时不用的 代码 begin --------------------------
function LSceneRoom:lInitRoomModeTips()
    local pLabelName = clscast(self.lpUILayer:getWidgetByName("txtDiTuMing"), "Label");
    local pImgIcon = clscast(self.lpUILayer:getWidgetByName("imgPVPFeng"), "ImageView");
    local pBtnTips = clscast(self.lpUILayer:getWidgetByName("btnWenhao"), "Button");
    local pImgStar1 = clscast(self.lpUILayer:getWidgetByName("imgPVPwind"), "ImageView");
    local pImgStar2 = clscast(self.lpUILayer:getWidgetByName("imgPVPwind2"), "ImageView");
    -- 先把plist文件放入内存，然后使用里面的图片
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(UI_PATH_HEAD .. "cocouinew/normal/imgPVPicon.plist");
    if (self.curRoomModeId ~= -1) then
        local curRoomInfo = LSceneHall:getHallRoomInfoById(self.curRoomModeId);
        pLabelName:setText(curRoomInfo.icon2);
        if (curRoomInfo.icon1 == "-1") then
            pImgIcon:setVisible(false);
            pImgStar2:setVisible(false);
            if (self.curRoomModeId == 2) then
                local x, y = pImgIcon:getPosition();
                pImgStar1:loadTexture("imgPVP2v2.png", UI_TEX_TYPE_PLIST);
                pImgStar1:setPosition(ccp(x + 55, y - 15));
            elseif (self.curRoomModeId == 4) then
                local x, y = pImgIcon:getPosition();
                pImgStar1:loadTexture("imgPVP4p.png", UI_TEX_TYPE_PLIST);
                pImgStar1:setPosition(ccp(x + 55, y - 15));
            end
        else
            pImgIcon:loadTexture(UI_PATH_ICON .. curRoomInfo.icon1 .. ".png");
        end
        pBtnTips:addTouchEventListener(self:lOnBtnTipsClick());
    end
end

function LSceneRoom:lOnBtnTipsClick()
    return function(pSened, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        local curRoomInfo = LSceneHall:getHallRoomInfoById(self.curRoomModeId);
        if (curRoomInfo ~= nil) then
            local ruleType = curRoomInfo.rule_type;
            local pGotoParams = DNDGotoSceneParams:create();
            pGotoParams:setParamA(ruleType);
            g_lglobal:lGotoScene(g_lglobal.SCENEID_PKBOOSEXPLAIN, pGotoParams);
        end

    end
end

-------------- 暂时不用的 代码 end --------------------------

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_PVP_ROOM] = LSceneRoom;

-- endregion
